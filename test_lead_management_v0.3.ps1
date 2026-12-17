param(
    [string]$Url = 'http://127.0.0.1:5678/webhook/agencyflow/v3/leads',
    [switch]$ConcurrencyOnly,
    [string]$RunSuffix = ([DateTime]::UtcNow.ToString('yyyyMMddTHHmmssfffZ'))
)
$ErrorActionPreference = 'Stop'
$uri = [uri]$Url
if ($uri.Scheme -ne 'http' -or $uri.Host -notin @('localhost','127.0.0.1','::1') -or $uri.Port -ne 5678 -or $uri.AbsolutePath -ne '/webhook/agencyflow/v3/leads') { throw 'Only local v0.3 webhook is allowed.' }
$source = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'lead_management_v0.3_test_cases.json') -Raw -Encoding UTF8
if ($RunSuffix) {
  if ($RunSuffix -notmatch '^[A-Za-z0-9-]{1,30}$') { throw 'Invalid run suffix.' }
  $source = $source.Replace('@example.com',("-$RunSuffix@example.com")).Replace('AFV03-',("AFV03-$RunSuffix-"))
}
$cases = @( ($source | ConvertFrom-Json) | ForEach-Object { $_ })
$send = {
param($item,$endpoint)
try {
  $raw = if ($item.PSObject.Properties.Name -contains 'raw') {$item.raw} else {ConvertTo-Json -InputObject $item.body -Compress -Depth 20}
  $request = [Net.HttpWebRequest]::Create($endpoint); $request.Method='POST'; $request.ContentType='application/json'; $request.Proxy=$null; $request.Timeout=30000
  if ($item.key) {$request.Headers.Add('Idempotency-Key',[string]$item.key)}
  $bytes=[Text.Encoding]::UTF8.GetBytes($raw); $request.ContentLength=$bytes.Length; $stream=$request.GetRequestStream();try {$stream.Write($bytes,0,$bytes.Length)} finally {$stream.Dispose()}
  try {$http=$request.GetResponse()} catch [Net.WebException] {if (-not $_.Exception.Response) {throw}; $http=$_.Exception.Response}
  try {$status=[int]$http.StatusCode; $reader=New-Object IO.StreamReader($http.GetResponseStream());try {$content=$reader.ReadToEnd()} finally {$reader.Dispose()}} finally {$http.Dispose()}
  [pscustomobject]@{id=$item.id;expected=$item.expected;status=$status;body=($content | ConvertFrom-Json)}
} catch {[pscustomobject]@{id=$item.id;expected=$item.expected;error=$_.Exception.Message}}
}
$results=@()
if (-not $ConcurrencyOnly) { foreach($item in @($cases | Where-Object { -not $_.concurrent })) { $results += & $send $item $Url } }
foreach($group in @('D15','D16')) {
  $jobs=@(foreach($item in @($cases | Where-Object {$_.concurrent -eq $group})) { Start-Job -ScriptBlock $send -ArgumentList $item,$Url })
  foreach($job in $jobs) { $results += Receive-Job -Job $job -Wait; Remove-Job -Job $job }
}
$results | ConvertTo-Json -Depth 30
$failed = @($results | Where-Object { $_.error -or ($_.expected -is [ValueType] -and $_.status -ne $_.expected) }).Count -gt 0
foreach ($group in @('D15','D16')) {
  $pair = @($results | Where-Object { $_.id -like "$group-*" })
  $other = if ($group -eq 'D15') { 200 } else { 409 }
  if ($pair.Count -ne 2 -or @($pair | Where-Object { $_.status -eq 201 }).Count -ne 1 -or @($pair | Where-Object { $_.status -eq $other }).Count -ne 1) { $failed = $true }
}
if ($failed) { exit 1 }
