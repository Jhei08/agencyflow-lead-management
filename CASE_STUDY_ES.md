# Caso de estudio: recepción y puntuación de prospectos

## Problema empresarial

Un equipo B2B que recibe consultas desde distintos canales necesita comprobar de forma consistente los datos de contacto e identificar oportunidades que podrían requerir seguimiento. Los datos inválidos y los envíos repetidos dificultan una entrega ordenada al equipo comercial.

## Demostración independiente

Este es un proyecto propio de portafolio con datos sintéticos. No se presenta como un proyecto contratado y no atribuye ahorros, resultados comerciales, testimonios ni disponibilidad.

## Diseño y tecnologías

Un webhook de n8n recibe JSON, valida tipos y campos obligatorios, normaliza textos y correo y calcula puntuaciones deterministas. Los nodos Crypto nativos generan UUID v4 y SHA-256. Una conexión OAuth2 de Google Sheets lee filas de prueba y almacena nuevos prospectos con mapeo explícito y formato RAW. En ejecución secuencial, la idempotencia se comprueba antes de la regla provisional de duplicidad por correo y servicio. Los errores devuelven respuestas estructuradas sin credenciales.

## Método y resultados

Veinte comprobaciones definidas para v0.3 combinaron solicitudes HTTP locales reales, lecturas de filas y tipos de celda, y workflows aislados para errores. **16 aprobaron, 2 fallaron y 2 fueron parciales.** Se verificaron el tratamiento literal de textos similares a fórmulas, la recuperación idempotente secuencial, el formato UUID y respuestas de error. La prueba con pestaña inexistente devolvió un 500 controlado, sin simular la pérdida de confirmación tras una escritura exitosa.

Los dos pares concurrentes devolvieron dos respuestas 201. En la primera configuración sobrevivió una fila por par: dos respuestas no tenían fila sobreviviente. Se cambió a append nativo; la repetición conservó las cuatro filas, pero generó duplicados. Al finalizar había doce filas sintéticas. Consulta [TEST_REPORT.md](TEST_REPORT.md).

## Arquitectura recomendada para producción

Utilizar una base transaccional con restricciones únicas para claves de idempotencia y negocio, recuperación de transacciones inciertas, autenticación, observabilidad y pruebas de carga y fallos. Una consulta a Sheets seguida de append no proporciona unicidad atómica ni procesamiento exactamente una vez. La regla comercial de duplicidad debe acordarse con cada cliente.

[README / Inicio](README.md) ? [Inventory / Inventario](INVENTORY.md)
