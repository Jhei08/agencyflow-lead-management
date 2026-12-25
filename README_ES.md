# Automatización de gestión de prospectos — Demostración técnica

Proyecto independiente de portafolio que recibe prospectos sintéticos mediante un webhook de n8n, valida y normaliza los datos, calcula una puntuación determinista y los almacena en Google Sheets.

**Estado:** demostración. Se verificaron la deduplicación y la recuperación idempotente secuenciales. Las solicitudes simultáneas generaron duplicados y dos filas fueron sobrescritas en la primera ronda concurrente. El append nativo conservó las cuatro filas de una segunda ronda, pero no impidió duplicados. No es un sistema listo para producción concurrente.

[Ver el vídeo](https://youtu.be/o1-6I7-BwiA) o [probar la simulación interactiva](https://jhei08.github.io/agencyflow-interactive-demo/). El simulador utiliza datos sintéticos y funciona de forma independiente del flujo de n8n. Narración generada por inteligencia artificial con Supertonic 3.

## Capacidades demostradas

- Webhook de estilo REST con respuestas estructuradas 201, 200, 400, 409 y 500; n8n rechazó JSON malformado con 422.
- Validación, normalización y puntuación determinista; UUID v4 de prospecto y solicitud.
- Huella SHA-256 de campos normalizados; consulta idempotente secuencial antes de deduplicar por correo y servicio.
- Google Sheets mediante OAuth2, mapeo explícito y escritura RAW; textos similares a fórmulas verificados como cadenas.
- Errores de consulta que detienen la escritura y respuestas genéricas de almacenamiento; sin reintentos automáticos.

Proyecto independiente con datos sintéticos. No se presenta como trabajo contratado ni se atribuyen clientes, ahorros o testimonios.

## Evidencia

Se evaluaron veinte casos v0.3: **16 aprobados, 2 fallidos y 2 parciales**. Quedaron doce filas sintéticas; dos respuestas 201 de la primera ronda concurrente no tenían fila sobreviviente. Consulta [TEST_REPORT.md](TEST_REPORT.md) y [LIMITATIONS.md](LIMITATIONS.md).

### Demostraci?n de portafolio con datos sint?ticos

Un workflow local independiente proces? cinco prospectos sint?ticos de forma secuencial: **cinco respuestas HTTP 201 y cinco filas almacenadas correspondientes**. Tres obtuvieron 100/high, uno 50/medium y uno 20/low. Es una demostraci?n propia, no un proyecto contratado. Consulta los [datos de entrada sint?ticos](portfolio_demo_inputs.json) y una [respuesta HTTP real sanitizada](portfolio_demo_response_sanitized.json). Estos resultados secuenciales no resuelven los fallos hist?ricos de concurrencia.

### Capturas

**Vista general del workflow**

![Vista general del workflow](screenshots/01-workflow.png)

**Ejecuci?n sint?tica exitosa**

![Resultado de ejecuci?n sint?tica](screenshots/02-execution.png)

**Prospectos sint?ticos almacenados**

![Prospectos y prioridades](screenshots/03-results.png)

Incluye [arquitectura](ARCHITECTURE.md), [instalación](INSTALLATION.md), [workflow sanitizado](workflow.sanitized.json), [ejemplos](examples.json), [casos](lead_management_v0.3_test_cases.json), [script local](test_lead_management_v0.3.ps1) y [caso de estudio](CASE_STUDY_ES.md). El script escribe filas sintéticas, no publica ni despublica y requiere un entorno local aislado y autorización.

[README / Inicio](README.md) ? [Inventory / Inventario](INVENTORY.md)
