# Auditoría UX: pautas

## Resumen

- **Vista:** `src/app/admin/quotes/page.jsx` (Next.js / React client).
- **Evidencia:** solo código. Se proporcionó `http://localhost:3000/admin/quotes`, pero el host de navegador no estuvo disponible y no hay DevTools MCP configurado; runtime queda inconcluso.
- **Componentes UI propios revisados:** `ModalCreateQuote`, `QuotesListTemplate`, `NoPermissionPage`, `QuotesStats`, `QuotesFilters`, `QuotesList`, `ModalDuplicateQuote`, `QuoteCard`, `QuoteMultiSelect`, `QuoteListIcon`.
- **Conteo:** 0 críticos, 3 medios (P1), 1 preventivo (P2).

## Árbol de archivos auditados

```text
src/app/admin/quotes/page.jsx
├── src/components/molecules/modalcreateQuote/ModalCreateQuote.js
├── src/features/Permissions/infraestructure/ui/templates/NoPermissionPage.jsx
└── src/features/Quote/infraestructure/ui/templates/QuotesListTemplate.jsx
    ├── src/features/Quote/infraestructure/ui/organisms/QuotesStats.jsx
    │   └── src/features/Quote/infraestructure/ui/atoms/QuoteListIcon.jsx
    ├── src/features/Quote/infraestructure/ui/molecules/quotesfilters/QuotesFilters.jsx
    │   └── src/features/Quote/infraestructure/ui/molecules/quotesfilters/QuoteMultiSelect.jsx
    ├── src/features/Quote/infraestructure/ui/organisms/QuotesList.jsx
    │   └── src/features/Quote/infraestructure/ui/molecules/quotecard/QuoteCard.jsx
    └── src/features/Quote/infraestructure/ui/organisms/modalduplicatequote/ModalDuplicateQuote.jsx
```

Se omitieron 3 dependencias importadas desde `common/`; no se listan por separado. Servicios, hooks compartidos y componentes bajo `components/atoms` quedan como contexto no inspeccionado, conforme al límite de profundidad y exclusión de compartidos.

## Matriz de dimensiones

| Dimensión | Estado | Evidencia principal |
|---|---|---|
| Empty | HALLAZGO | Hay estado vacío y limpiar filtros, pero el mismo mensaje cubre colección genuinamente vacía y filtros sin coincidencias. |
| Loading | HALLAZGO | Lista y estadísticas tienen skeleton; la ruta retorna `null` mientras carga el permiso de vista. |
| Error | HALLAZGO | Lista y catálogos tienen error/reintento. Al fallar una duplicación, el modal se cierra en `finally` y se pierde el contexto del formulario. Runtime inconcluso. |
| Overflow | HALLAZGO | Código usa `min-w-0`, wrapping y truncado en lista/filtros. Un texto largo sin espacios en la tabla de anuncios seleccionados del modal de creación puede desbordar; runtime no comprobado. |

## Hallazgos confirmados

### P1 — La ruta queda vacía mientras resuelve el permiso

**Archivo:** `src/app/admin/quotes/page.jsx`, líneas 66–68.

Mientras `viewQuotePermission.loading` sea verdadero, la página retorna `null`. En una conexión lenta no hay indicador ni estructura que explique la espera.

**Ajuste sugerido:**

```jsx
if (viewQuotePermission.loading) {
  return <div role="status" aria-label="Verificando permisos">Cargando pautas…</div>;
}
```

### P1 — No se distingue catálogo vacío de filtros sin coincidencias

**Archivo:** `src/features/Quote/infraestructure/ui/organisms/QuotesList.jsx`, rama `!quotes.length`.

La rama muestra “No se encontraron pautas” y “Limpiar filtros” para ambos casos. Si realmente no hay pautas y los filtros ya están vacíos, limpiar no ofrece un siguiente paso para crear la primera. Si una búsqueda o filtro dejó cero resultados, el mensaje no aclara que los filtros son la causa.

**Ajuste sugerido:** pasar un indicador de filtros activos y separar ambos mensajes; ofrecer “Crear pauta” cuando el usuario tenga permiso y el catálogo esté vacío.

### P1 — Error al duplicar cierra el modal y descarta el formulario

**Archivo:** `src/features/Quote/infraestructure/ui/organisms/modalduplicatequote/ModalDuplicateQuote.jsx`, `handleSubmit`.

El `finally` llama siempre a `modal_duplicateQuote.close()`, incluso si `setCreateQuote` falla. El `catch` solo escribe el error en consola; el usuario pierde la posibilidad de corregir o reintentar en el formulario.

**Ajuste sugerido:** cerrar únicamente después de una respuesta exitosa, y mostrar el error en el modal o en una alerta visible. Mantener el formulario abierto en fallo.

### P2 — Texto extremo en tabla del modal de creación

**Archivo:** `src/components/molecules/modalcreateQuote/ModalCreateQuote.js`, tabla `selectInventories`.

La tabla presenta `commercialName` dentro de un `div` sin límite de ancho, wrapping forzado ni truncado. Nombres con una cadena extensa sin espacios podrían ensanchar el modal. Es preventivo: el layout exacto depende del modal compartido y no se pudo revisar en navegador.

**Ajuste sugerido:** usar `className="break-all"` o `overflow-wrap:anywhere` en la celda, o aplicar truncado con acceso al nombre completo.

## Riesgos preventivos y supuestos

- **Runtime inconcluso:** no se pudieron observar consola, respuestas de red, viewport móvil ni scroll horizontal real; el host de navegador reportó inaccesibilidad.
- `useQuotesList` convierte fallos de lectura en estados con `error` y `retry`; no se inspeccionó el comportamiento interno de `usePermission` ni de los servicios.
- No se verificaron los componentes compartidos de Modal, Input, Select y DateRangePicker; sus estados internos y restricciones de ancho quedan fuera de evidencia.
- Los textos largos ordinarios en `QuoteCard` se envuelven con `break-words`; los IDs se parten con `break-all`, y los filtros de selección truncan el resumen con `title`.

## Checklist de cierre

- [ ] Mostrar una señal visible mientras carga el permiso de acceso.
- [ ] Diferenciar lista sin pautas de filtros sin coincidencias.
- [ ] Mantener abierto el modal de duplicación cuando falle el guardado y comunicar el error.
- [ ] Probar nombre de anuncio extremadamente largo dentro del modal de creación.
- [ ] Verificar consola, peticiones y overflow en `localhost:3000/admin/quotes`, en desktop y a 375 px.
