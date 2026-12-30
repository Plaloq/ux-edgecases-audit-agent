# Auditoría UX: anuncios

## Resumen

- **Vista:** `src/app/admin/announcements/page.jsx` (Next.js / React client).
- **Evidencia:** código + captura `images/test.png` (3584 × 1982). No se hizo verificación en navegador porque no se proporcionó URL activa.
- **Componentes propios revisados:** tabla, filtros, modal compartir, modal carga masiva, modal crear pauta y modal agregar anuncios a pauta; además de dependencias UI propias indicadas en el árbol.
- **Conteo:** 0 críticos, 3 medios (P1), 1 preventivo (P2).

## Árbol de archivos auditados

```text
src/app/admin/announcements/page.jsx
├── src/features/Inventory/infraestructure/ui/organisms/BillboardsAdminTable.jsx
│   ├── .../molecules/billboardcard/BillboardAdminCard.jsx
│   ├── .../molecules/billboardrow/BillboardRow.jsx
│   ├── .../organisms/BillboardsTableLoading.jsx
│   ├── .../organisms/ModalRequestBlocking.jsx
│   ├── .../organisms/ModalInventoryShares.jsx
│   └── .../molecules/billboardcard/ModalAvailabilityList.jsx
├── src/features/Inventory/infraestructure/ui/organisms/BillboardsAdminFilters.jsx
├── src/features/Inventory/infraestructure/ui/organisms/ModalShareInventory.jsx
├── src/features/Inventory/infraestructure/ui/organisms/ModalCreateBulk.jsx
├── src/features/Quote/infraestructure/ui/ModalCreateQuote.js
└── src/features/Quote/infraestructure/ui/ModalAddBillboardsToQuote.js
```

Dependencias propias de segundo nivel sin UI (por ejemplo `InventoryShare.helpers`) y dependencias `common/` quedan fuera de lectura por regla de alcance; **se omitieron 17 imports/rutas de `common/`**. No se auditaron hooks, servicios ni el contrato de API.

## Matriz de dimensiones

| Dimensión | Estado | Evidencia principal |
|---|---|---|
| Empty | HALLAZGO | La lista no distingue cero resultados de filtros de ausencia total; en tabla no hay rama vacía. |
| Loading | HALLAZGO | Skeleton solo en tarjetas; el modo tabla omite filas mientras carga. |
| Error | HALLAZGO | La vista no recibe ni presenta error de `useFetch`; la tabla y la carga de filtros pueden quedar vacías si falla la petición. |
| Overflow | HALLAZGO | La captura no muestra cortes en tarjetas ni filtros; la vista móvil y selecciones largas tienen riesgos preventivos de ancho/altura. |

## Hallazgos confirmados

### P1 — Falta estado vacío diferenciado

**Archivos:** `page.jsx` líneas 81–97; `BillboardsAdminTable.jsx` líneas 335–389.

El filtrado local puede producir `[]` (pantallas y disponibilidad) y la respuesta del fetch puede no contener registros. En ninguna presentación hay un mensaje de lista vacía ni una acción contextual. La captura enseña anuncios, por lo que este estado no se puede validar visualmente en la imagen.

**Cambio sugerido:**

```jsx
{!loadingInventories && inventories?.length === 0 && (
  <div role="status" className="rounded-xl bg-white p-8 text-center">
    <p>No encontramos anuncios con estos filtros.</p>
    <button onClick={onClearFilters}>Limpiar filtros</button>
  </div>
)}
```

Conviene distinguir resultado de API vacío de resultado filtrado local (`filteredInventories.length === 0`) para ofrecer una acción que efectivamente restaure resultados.

### P1 — Loading no cubre el modo tabla

**Archivo:** `BillboardsAdminTable.jsx` líneas 335–389.

`BillboardsTableLoading` se monta únicamente en la rama de tarjetas. En `listLayout`, el `<tbody>` solo hace `inventories?.map(...)`; mientras el fetch no haya devuelto datos, el usuario ve encabezados sin filas. Agregar skeleton de filas o indicador equivalente en esa rama.

### P1 — Error de carga sin salida visible

**Archivos:** `page.jsx` líneas 41–49; `BillboardsAdminFilters.jsx` líneas 69–75; `ModalAddBillboardsToQuote.js` en `handleAddToQuote`.

La vista consume `loadingInventories`, pero no recibe un estado de error ni una acción de reintento. La carga de `getInfoForm` tampoco muestra error; sus opciones parecen simplemente ausentes si la petición falla. En el modal de pautas, el error de actualización se limita a `console.error`. Confirmado en el código; el comportamiento interno de `useFetch` no se inspeccionó, así que no se afirma que oculte alertas globales.

**Cambio sugerido:** exponer el error desde el hook y mostrar un mensaje junto a la lista con `Reintentar`; evitar depender de consola como única señal de fallo.

### P2 — Riesgos de overflow en pantallas estrechas y selecciones largas

**Archivos:** `page.jsx` líneas 137–174; `BillboardsAdminTable.jsx` líneas 117–160 y 335–389.

La captura de escritorio muestra las tarjetas y el panel de filtros dentro del viewport, sin recortes evidentes. En móvil, el panel de filtros usa `fixed` a ancho completo, mientras conserva un ancho fijo duplicado de 300 px; validar viewport estrecho. El menú de selección tiene ancho fijo `w-96` y puede exceder el viewport móvil. La tabla sí tiene `overflow-x-auto` y los nombres del menú usan `truncate`, lo que reduce el riesgo en escritorio.

## Riesgos preventivos y supuestos

- `useFetch` y los servicios están fuera del alcance de componentes UI: no se verificó si normalizan errores, devuelven `[]` o conservan datos anteriores durante una petición.
- El árbol solicitado llega hasta nietos; las dependencias locales de segundo nivel no se expandieron más allá de ese límite. Los aliases `@/common`, hooks y servicios se consideran contexto faltante.
- La captura es un estado poblado de escritorio, no demuestra estados de error, carga, filtros sin coincidencias o comportamiento móvil.
- La UI móvil cambia en `resize`; cambios del ancho del viewport al abrir teclado o rotar dispositivo requieren validación en navegador.

## Mockup

La herramienta generó una imagen, pero no fue posible guardarla en el workspace porque el transporte de datos superó el límite de argumentos del proceso. Se dejó listo el prompt de fallback en `reportes/mockup-page.prompt.md`, basado en `images/test.png`; no representa código aplicado.

## Checklist de cierre

- [ ] Definir empty para respuesta vacía y para filtros sin coincidencias, con acción efectiva.
- [ ] Mostrar loading equivalente en tarjetas y tabla.
- [ ] Exponer error de inventario y ofrecer reintento; dar feedback visible en cargas auxiliares y actualización de pauta.
- [ ] Revisar menú de selección y filtros en viewport móvil estrecho y textos largos.
- [ ] Validar los estados anteriores en navegador con datos reales y fallos simulados.
