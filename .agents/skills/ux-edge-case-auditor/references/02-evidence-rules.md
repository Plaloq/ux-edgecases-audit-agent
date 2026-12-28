# Reglas de evidencia y plantilla de reporte

## Clasificación de evidencia
- **Confirmado:** respaldado por código leído o captura adjunta; indica archivo y zona/línea aproximada o bloque.
- **Preventivo / Supuesto:** riesgo probable por falta de contexto (ej. hijo no leído, API externa, sin imagen).
- **Desconocido:** archivo truncado, incompleto o ilegible; nunca inventes comportamientos ni estilos.

## Severidades
- **Crítico (P0):** rompe render, pierde datos, bloquea flujo principal o deja doble envío sin control.
- **Medio (P1):** degrada UX de forma notable (falta empty/loading/error claro o truncado molesto).
- **Preventivo (P2):** vulnerabilidad ante datos extremos (textos 2x–3x más largos, cambios de idioma).

## Plantilla obligatoria del reporte (`.md`)
1. **Resumen:** vista auditada, stack detectado, modo (`código + imagen` o `solo código`), hijos revisados y conteo por severidad.
2. **Matriz de dimensiones:** tabla con `Empty`, `Loading`, `Error`, `Overflow` y su estado (`OK` / `HALLAZGO` / `NO_APLICA` / `INCONCLUSO`).
3. **Hallazgos confirmados:** archivo, severidad, evidencia y fragmento de código corregido en el mismo lenguaje/framework.
4. **Riesgos preventivos y supuestos:** qué falta verificar (incluyendo si se necesita captura o un componente hijo adicional).
5. **Checklist de cierre:** qué revisar antes de mergear o dar por válido el prototipo.