# Verificaciones en navegador en tiempo de ejecución (solo web)

Aplica este checklist **solo** cuando se audite una vista web con una URL/servidor activo.

## 1. Consola y errores en ejecución (respalda *Error state*)
- Verifica si hay errores de JavaScript (`uncaught exceptions`, `TypeError`, `ReferenceError`) o advertencias críticas de hidratación/renderizado.
- Si aparece un error al cargar o interactuar, cítalo textualmente en el reporte junto con el archivo/componente probable.

## 2. Red y tiempos de respuesta (respalda *Loading* y *Error*)
- Revisa peticiones con estado `4xx` o `5xx`, o peticiones bloqueadas por CORS.
- Observa si durante la carga inicial (o al simular/esperar respuesta lenta) la interfaz muestra *skeleton*/spinner o se queda en blanco / permite doble clic.

## 3. Layout y desbordamiento real (respalda *Overflow*)
- Comprueba que no exista scroll horizontal accidental en desktop ni en viewport móvil (ej. `375px` de ancho).
- Revisa visualmente si textos largos, botones o tablas se cortan, enciman o salen de su contenedor.

## Regla de evidencia
- Si las herramientas de navegador/DevTools no están disponibles en el entorno actual, márcalo como `INCONCLUSO (sin acceso a DevTools)` y continúa con el análisis de código e imagen.