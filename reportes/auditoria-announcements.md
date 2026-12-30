# Auditoría UX: Anuncios

## 1. Resumen

- Fecha: 28 de diciembre de 2026.
- Vista: `src/app/admin/announcements/page.jsx`.
- Stack: React / Next.js, JSX y clases Tailwind / DaisyUI.
- Modo: **solo código**. No se proporcionó imagen, URL activa ni indicación de servidor levantado; no se activó la revisión en navegador.
- Alcance: 13 archivos de UI: vista principal, 6 hijos y 6 nietos. Profundidad máxima: 2.
- Hallazgos confirmados: **2 P0 y 7 P1**. Riesgo preventivo adicional: **1 P2**.
- No se modificó código fuente. Los fragmentos siguientes son propuestas parciales para integrar y verificar.

### Árbol de archivos auditados

Las rutas se expresan desde `src/`; los alias `@/` se resolvieron mediante la configuración explícita de `jsconfig.json` (`@/*` → `./src/*`).

```text
app/admin/announcements/page.jsx
├── features/Inventory/infraestructure/ui/organisms/BillboardsAdminTable.jsx
│   ├── features/Inventory/infraestructure/ui/molecules/billboardcard/BillboardAdminCard.jsx
│   ├── features/Inventory/infraestructure/ui/molecules/billboardrow/BillboardRow.jsx
│   ├── features/Inventory/infraestructure/ui/organisms/BillboardsTableLoading.jsx
│   ├── features/Inventory/infraestructure/ui/organisms/ModalRequestBlocking.jsx
│   ├── features/Inventory/infraestructure/ui/organisms/ModalInventoryShares.jsx
│   └── features/Inventory/infraestructure/ui/molecules/billboardcard/ModalAvailabilityList.jsx
├── features/Inventory/infraestructure/ui/organisms/BillboardsAdminFilters.jsx
├── features/Quote/infraestructure/ui/ModalCreateQuote.js
├── features/Quote/infraestructure/ui/ModalAddBillboardsToQuote.js
├── features/Inventory/infraestructure/ui/organisms/ModalShareInventory.jsx
└── features/Inventory/infraestructure/ui/organisms/ModalCreateBulk.jsx
```

Se omitieron **10 archivos únicos de UI bajo `common/`**, incluidos los iconos compartidos, sin expandirlos.

`FilterSection` y `CheckboxOption` están definidos dentro de `BillboardsAdminFilters.jsx` y se revisaron allí. No se expandieron hooks, servicios, utilidades, librerías externas ni estilos puros. En nivel 2 se detectaron dependencias de nivel 3 (`BlockedDateCard`, `DateRangePicker` y `Textarea`); quedaron fuera del alcance. El comportamiento interno de hooks, permisos, sesión, modales y controles compartidos constituye contexto faltante: no se presupone su contrato ni su tratamiento de errores.

## 2. Matriz de dimensiones

| Dimensión | Estado | Evidencia principal |
| --- | --- | --- |
| Empty | HALLAZGO | La lista principal no tiene rama de cero resultados; el selector de pautas sí muestra un mensaje genérico. |
| Loading | HALLAZGO | Hay skeleton en tarjetas, pero no en tabla; los filtros no consumen el estado de carga de sus catálogos. |
| Error | HALLAZGO | Variable no declarada, acceso inseguro a datos de pautas, selección inconsistente y fallos de recuperación en carga masiva/disponibilidad. |
| Overflow | HALLAZGO | Riesgo preventivo P2 por anchos fijos y textos sin contención; el desbordamiento visual real permanece sin verificar. |

Coberturas presentes: skeleton de tarjetas; bloqueo de filtros durante la consulta de inventarios; estados de carga/vacío en los modales de pautas, fichas hijas y disponibilidad; tabla principal con scroll horizontal; títulos de tarjetas con `truncate` y `title`. `ModalShareInventory` incorpora validación, candado con `useRef`, resultados por proveedor y manejo de éxito parcial. La efectividad de las props de bloqueo de los controles compartidos no se verificó.

## 3. Hallazgos confirmados

### F1 · P1 · Lista principal vacía sin explicación ni recuperación contextual

**Archivo:** `src/features/Inventory/infraestructure/ui/organisms/BillboardsAdminTable.jsx:343–404`.

**Evidencia:** ambos layouts renderizan `inventories?.map(...)`; no existe una rama `inventories.length === 0`. Esto ocurre tanto con inventario vacío como al excluir todos los resultados mediante búsqueda, estados o interruptores locales. La tabla conserva solo los encabezados y la cuadrícula no muestra contenido. Hay «Limpiar filtros» en el panel, pero no una explicación junto a los resultados.

**Propuesta:** pasar un indicador de filtros activos y una acción de recuperación desde el padre; incluir también los estados predeterminados y los interruptores locales al calcular dicho indicador.

```jsx
// Props nuevas: hasActiveFilters, onResetFilters, onCreate, canCreate.
if (!loadingInventories && inventories?.length === 0) {
  return (
    <div role="status">
      <p>{hasActiveFilters ? "Sin resultados para estos filtros." : "Aún no hay anuncios."}</p>
      {hasActiveFilters && <button onClick={onResetFilters}>Limpiar filtros</button>}
      {!hasActiveFilters && canCreate && <button onClick={onCreate}>Crear anuncio</button>}
    </div>
  );
}
```

### F2 · P1 · El modo tabla no comunica la recarga

**Archivo:** `src/features/Inventory/infraestructure/ui/organisms/BillboardsAdminTable.jsx:344–390`.

**Evidencia:** `loadingInventories` solo decide entre skeleton y tarjetas en la rama `listLayout === false`. Con la tabla abierta, cambiar filtros no introduce ningún indicador en el listado. Dependiendo del hook, podrían permanecer filas anteriores o desaparecer sin explicación; ese detalle es desconocido.

```jsx
<tbody aria-busy={loadingInventories}>
  {loadingInventories ? (
    <tr><td colSpan={6} role="status">Cargando anuncios…</td></tr>
  ) : (
    inventories.map((inventory) => (
      <BillboardRow key={inventory.id} inventory={inventory} {...rowProps} />
    ))
  )}
</tbody>
```

`rowProps` representa las props ya existentes. Deshabilitar también las acciones sobre filas mientras no esté disponible el conjunto actualizado.

### F3 · P1 · Los catálogos de filtros confunden carga con ausencia de opciones

**Archivo:** `src/features/Inventory/infraestructure/ui/organisms/BillboardsAdminFilters.jsx:51–54, 210–260, 278–290`.

**Evidencia:** solo se extrae `selectInfoForm` de `useFetch`; no su estado de carga. «Sin estados» se muestra cuando el catálogo aún no existe, mientras proveedores y tipos simplemente no aparecen. La prop `loading` proviene de inventarios, una consulta distinta. No hay recuperación local del catálogo.

```jsx
const [selectInfoForm, reloadInfoForm, loadingInfoForm] = useFetch({
  functionFetch: getInfoForm,
  args: infoFormArgs,
});

// infoFormArgs conserva los argumentos actuales de la consulta.
{loadingInfoForm ? (
  <p role="status">Cargando opciones…</p>
) : (
  <>
    {selectInfoForm?.states?.length ? renderStates() : <p>Sin estados disponibles.</p>}
    <button onClick={() => reloadInfoForm(infoFormArgs)}>Actualizar opciones</button>
  </>
)}
```

`renderStates()` representa el mapeo actual. Separar además error y vacío una vez comprobado el contrato del hook; no convertir un fallo de red en un catálogo válido vacío.

### F4 · P0 · El modo tabla puede romper el render por `id` no declarado

**Archivo:** `src/features/Inventory/infraestructure/ui/molecules/billboardrow/BillboardRow.jsx:14, 51–54, 90–93`.

**Evidencia:** las expresiones de permisos comparan `inventory?.inventoryCosts?.[0]?.userId === id`, pero `id` no se declara ni se recibe como prop. Si la evaluación alcanza una rama `ownerUser` verdadera, se produce `ReferenceError`, bloqueando el listado en modo tabla para ese caso de permisos.

```jsx
const {
  usertypeId,
  billboardproviderId: billboardproviderIdUser,
  id,
} = useUser();
```

### F5 · P1 · La selección se duplica tras renovar objetos del inventario

**Archivos:** `src/app/admin/announcements/page.jsx:46–53, 69–78`; `BillboardsAdminTable.jsx:75–80, 375–377, 396–398`.

**Evidencia:** el checkbox se considera seleccionado por `id`, pero `handleSelectInventory` usa `includes(inventory)`, que compara referencias. La selección no se reconcilia al refrescar. Si la consulta devuelve un objeto nuevo con el mismo ID, hacer clic en un checkbox marcado agrega otra entrada en lugar de retirarlo. Además, «Seleccionar todo» compara únicamente longitudes, por lo que una selección de otros resultados con igual cantidad se interpreta como selección completa.

```jsx
const handleSelectInventory = (inventory) => {
  setSelectInventories((current) =>
    current.some((item) => item.id === inventory.id)
      ? current.filter((item) => item.id !== inventory.id)
      : [...current, inventory]
  );
};

const allVisibleSelected = inventories.length > 0 && inventories.every(
  (inventory) => selectInventories.some((item) => item.id === inventory.id)
);
```

Usar `allVisibleSelected` tanto en los checkboxes como en la acción de selección global. Definir explícitamente si la selección persiste entre filtros y cómo se actualizan los datos de elementos seleccionados.

### F6 · P0 · Un cliente nulo en una pauta rompe el render

**Archivo:** `src/features/Quote/infraestructure/ui/ModalAddBillboardsToQuote.js:77–79`.

**Evidencia:** `quote.nameBuyer.toLowerCase()` no protege `quote` ni `nameBuyer`. Un registro con `nameBuyer: null` lanza una excepción durante el render. Este modal está montado desde la página siempre que la condición de permisos lo permite; su filtrado se ejecuta aunque el diálogo esté cerrado. No se verificó si el servicio garantiza ese campo.

```jsx
const filteredQuotes = (Array.isArray(quotes) ? quotes : []).filter((quote) =>
  quote != null && String(quote.nameBuyer ?? "")
    .toLowerCase()
    .includes(searchTerm.toLowerCase())
);
```

El mismo archivo también accede a `selectedQuote.inventories.map(...)` sin comprobar la colección (líneas 44–51); ese error cae en un `catch` que solo escribe en consola. Validar la estructura antes de actualizar y mostrar un error recuperable; no sustituir silenciosamente inventarios desconocidos por `[]` al guardar una pauta.

### F7 · P1 · Excel inválido y descarga fallida sin recuperación visible

**Archivo:** `src/features/Inventory/infraestructure/ui/organisms/ModalCreateBulk.jsx:53–60, 141–142, 209–214, 253–265, 267–288`.

**Evidencia:** `parseExcelToPayload` se espera fuera de un `try/catch`. Un archivo corrupto o una fecha no válida que alcance `toISOString()` rechaza el envío sin mensaje local. Un archivo sin filas con «Nombre» produce `[]` y se envía sin validación. La descarga atrapa fallos HTTP/red, pero solo llama a `console.error`.

```jsx
const [fileError, setFileError] = useState("");

const handleSubmit = async () => {
  setFileError("");
  if (!file) return setFileError("Selecciona un archivo Excel.");
  try {
    const parsed = await parseExcelToPayload(file, selectInfoForm);
    if (!parsed.length) {
      setFileError("El archivo no contiene anuncios válidos. Revisa la columna Nombre.");
      return;
    }
    // Continuar con la mutación y el manejo de éxito actuales.
  } catch {
    setFileError("No se pudo importar el archivo. Revisa el formato y las fechas.");
  }
};

// Dentro del modal:
{fileError && <p role="alert">{fileError}</p>}
```

Mostrar también un mensaje de descarga en su `catch`. Incluir fila/columna en errores de validación para permitir corregir el archivo.

### F8 · P1 · La carga masiva exitosa no refresca el listado

**Archivo:** `src/features/Inventory/infraestructure/ui/organisms/ModalCreateBulk.jsx:260–263`.

**Evidencia:** la rama de éxito contiene `setInventories;`, una referencia sin invocación. El diálogo se cierra y borra el archivo sin pedir los anuncios nuevos; el usuario no puede comprobar el resultado en la lista actual.

```jsx
if (response) {
  await setInventories();
  setFile(null);
  document.getElementById("modal_createBulk")?.close();
}
```

Separar el error de refresco del error de creación: si la creación ya terminó, ofrecer «Actualizar listado» para evitar volver a importar. El criterio actual `response` debe contrastarse con el contrato real del servicio antes de integrarlo.

### F9 · P1 · Disponibilidad cierra el formulario incluso cuando falla

**Archivo:** `src/features/Inventory/infraestructure/ui/organisms/ModalRequestBlocking.jsx:370–438`.

**Evidencia:** guardar y eliminar cierran el diálogo y refrescan desde `finally`, incluyendo la ruta del `catch`. Si la mutación rechaza, se muestra alerta pero se cierra el formulario. El listener `toggle` llama a `resetModalState`, así que también se arriesga perder el intento editable. El cierre debe depender de éxito comprobado.

```jsx
try {
  await requestBlocking({ body: { requestBody } });
  // Si el hook convierte errores en valores, validar aquí su resultado
  // de acuerdo con el contrato antes de considerar exitosa la operación.
} catch {
  setShowAlert({
    show: true,
    message: "No se pudo guardar. Conservamos tus datos para reintentar.",
    type: "error",
  });
  return;
}
document.getElementById("modalRequestBlocking")?.close();
await setInventories();
```

Aplicar la misma estructura a eliminación y manejar aparte un fallo de refresco posterior al éxito. El hook utilizado aquí (`@/hooks/useFetch`) es distinto del hook `common/`; no se presupone que rechace ni que devuelva un indicador concreto.

## 4. Riesgos preventivos y supuestos

### R1 · P2 · Anchos rígidos y texto sin contención

**Evidencia de código:** `BillboardsAdminTable.jsx:151–159` tiene toolbar horizontal sin `flex-wrap` y dropdown `w-96`. `page.jsx:137–138` usa columna `1fr` y un `main` sin `min-w-0`. `BillboardAdminCard.jsx:327–345` combina medidas/tipo y badges de proveedor en una fila sin límites de ancho ni corte de palabras para esos textos. `ModalCreateBulk.jsx:340–346` muestra el nombre completo del archivo dentro de una fila flex sin contención.

**Supuesto:** viewport estrecho, zoom elevado, proveedores muy largos o nombres de archivo sin espacios podrían producir expansión o recorte. No se confirma overflow real, alineación final, espaciado ni contraste sin evidencia visual.

```jsx
<main className="w-full min-w-0">{/* contenido */}</main>
<div className="flex flex-wrap items-center justify-between gap-4">{/* toolbar */}</div>
<div className="w-96 max-w-[calc(100vw-2rem)]">{/* seleccionados */}</div>
<div className="min-w-0 flex-1 break-words [overflow-wrap:anywhere]">{file.name}</div>
```

### Contexto pendiente, sin severidad confirmada adicional

- `useFetch` compartido no se leyó por alcance. No se confirma su valor inicial, propagación de errores, cancelación de peticiones, timeout ni protección contra respuestas fuera de orden. La página consume datos/loading sin una rama local de error y reintento; no se afirma que falten alertas globales.
- `Modal` y `Button` compartidos no se leyeron. No se puede certificar que `loading`, `disabled`, `actionDisabled` y `preventClose` bloqueen todas las rutas de envío/cierre. En importación, el parsing ocurre antes de comenzar la mutación y no tiene un estado de trabajo propio: verificar que no permita reenvíos durante esa fase.
- `useUser` y permisos no se expandieron. El estado inicial de filtros captura los IDs una sola vez (`page.jsx:37–39`); confirmar que estén disponibles al montar o sincronizarlos al resolverse la sesión.
- El botón «Crear pauta» depende de `CanCreateQuote` (`BillboardsAdminTable.jsx:249`), mientras el modal se monta según `CanViewQuotes` y sus variantes (`page.jsx:105`). Si los permisos pueden concederse de forma independiente, el botón podría intentar abrir un elemento inexistente. Verificar las combinaciones admitidas antes de clasificarlo como fallo reproducible.
- El selector de pautas tiene mensaje vacío, pero no distingue catálogo vacío de búsqueda sin coincidencias ni ofrece acción contextual (`ModalAddBillboardsToQuote.js:156–160`). Revisar también la acción sin pauta seleccionada: el handler retorna sin mensaje y no pasa un bloqueo explícito al modal.
- `ModalInventoryShares` decide el vacío con `nestedInventories.length`, pero renderiza filas desde `nestedInventories[0].inventoryCosts`; confirmar si el servicio puede devolver un padre con costos vacíos.
- `ModalAvailabilityList` agrupa con `reduce` en `{}` y no normaliza cada elemento. Confirmar que `blockeduntils` no contenga `null` y que la descripción de estado tenga un contrato definido. Su UI descendiente de nivel 3 no se auditó.
- Las fechas de filtros se envían sin comprobar que inicio sea anterior al fin (`BillboardsAdminFilters.jsx:159–177`). Verificar validación y mensajes del servicio. También verificar la resta de un día al fin de disponibilidad con la semántica inclusiva/exclusiva de calendario y API.

## 5. Checklist de cierre

- [ ] Resolver `id` no declarado y verificar modo tabla con permisos `ownerUser`, tanto de edición como de eliminación.
- [ ] Probar cero inventarios y cero coincidencias con filtros de servidor e interruptores locales; mostrar explicación y recuperación pertinente.
- [ ] Probar consulta lenta en tabla y tarjetas, y catálogos lentos de filtros; distinguir carga, fallo y vacío.
- [ ] Seleccionar, refrescar con objetos nuevos y alternar la misma fila; comprobar IDs únicos y «Seleccionar todo» con selecciones de otros resultados.
- [ ] Probar pautas con cliente nulo y datos incompletos; impedir guardar una pauta cuya colección de inventarios no se pudo validar.
- [ ] Importar Excel corrupto, sin filas válidas y con fechas inválidas; conservar archivo y mostrar errores corregibles.
- [ ] Confirmar que una importación exitosa invoque el refresco y que un fallo posterior de consulta no sugiera repetir la importación.
- [ ] Simular fallo de descarga, guardado y eliminación de disponibilidad; conservar el formulario abierto cuando la mutación falle.
- [ ] Confirmar el contrato de ambos hooks de fetch y el bloqueo efectivo de los controles compartidos; probar doble clic durante parsing y envío.
- [ ] Verificar visualmente móvil, escritorio y zoom 200 %, con textos 2–3 veces más largos y cadenas sin espacios; revisar toolbar, dropdown, tarjetas y nombre de archivo.
- [ ] Verificar combinaciones independientes de permisos para crear/ver pautas y sesión todavía no resuelta.

Validación realizada: lectura estática del alcance completo y referencias del skill. No se ejecutaron pruebas de la aplicación; el único artefacto creado es este reporte.
