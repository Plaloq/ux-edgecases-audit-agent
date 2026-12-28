# Orden de evaluación de casos borde (agnóstico al stack)

Evalúa cada dimensión solo si el archivo o su contexto muestran señales de que aplica.

## Reglas globales anti-fallo
1. **Activación condicional:** si una dimensión no aplica, márcala como **`NO_APLICA`** con una justificación breve (ej. *"componente estático sin listas ni llamadas asíncronas"*).
2. **Profundidad proporcional:** si el archivo es un wrapper, tipo/DTO, export barrel o estilos puros, indícalo al inicio y evita reportar "faltan estados de red" como fallo crítico.
3. **Respeto a la captura (`--img` opcional):** sin imagen, no inventes layout visual; con imagen, contrasta código y captura.

## Equivalencias rápidas por stack
- **Listas / colecciones:** arrays vacíos, `length === 0`, `Iterable.isEmpty`, paginación vacía, tablas sin filas.
- **Carga / mutaciones:** `isLoading`, `pending`, `FutureBuilder` / `StreamBuilder` (`waiting`), `Suspense`, `disabled` en envío, `aria-busy`.
- **Errores / nulos:** `try/catch`, `.catch()`, `Result/Either`, optional chaining (`?.`), null-aware (`??`), `ErrorBoundary`.
- **Texto / layout:** `line-clamp`, `text-overflow`, `truncate`, `maxLines`, `TextOverflow.ellipsis`, `Flexible`/`Expanded`, contenedores con ancho/alto fijo.

## 1. Estado vacío (Empty state)
- **Cuándo aplica:** renderiza colecciones, búsquedas, filtros, historiales, feeds, tablas o paneles dependientes de datos.
- **Qué verificar:** rama explícita para ausencia de datos, mensaje guía y acción de recuperación (limpiar filtro, crear, reintentar); distinguir filtro sin resultados de ausencia total.

## 2. Estado de carga (Loading state)
- **Cuándo aplica:** fetches, queries, streams, futures, carga diferida o mutaciones disparadas por el usuario.
- **Qué verificar:** indicador/skeleton coherente con la estructura, bloqueo de doble envío en acciones/formularios y salida si la carga se prolonga.

## 3. Manejo de errores (Error state)
- **Cuándo aplica:** I/O, red, parseo, permisos, validación, storage o consumo de props/DTOs incompletos.
- **Qué verificar:** errores no silenciados (ni solo `console.log`/`print`), guardias ante nulos/campos faltantes y vía de recuperación sin tumbar toda la vista.

## 4. Desbordamiento y textos largos (Overflow)
- **Cuándo aplica:** textos dinámicos (títulos, nombres, correos, badges, precios) o contenedores con restricciones de espacio.
- **Qué verificar:** en código, truncado/wrap/límites de líneas; en imagen (si existe), cortes, encimados, scroll horizontal accidental o botones fuera de viewport.

## Estado obligatorio por dimensión
Usa exactamente uno: `OK`, `HALLAZGO`, `NO_APLICA` o `INCONCLUSO`.