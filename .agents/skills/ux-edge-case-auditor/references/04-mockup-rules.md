# Reglas para Mockup Visual de Mejora (Opcional)

Este archivo aplica **únicamente** cuando el usuario solicita de forma explícita una imagen/mockup de mejora (ej. `--mockup`, "genera imagen de mejora"). Por defecto no se ejecuta.

## 1. Prerrequisito obligatorio
- Debe existir una captura de pantalla base (adjunta o ruta local) de la vista auditada.
- Si no hay imagen base, **no generes** ningún mockup ni alucines el diseño: indica en el reporte que se omitió por falta de referencia visual.

## 2. Reglas de fidelidad visual
- **Conserva:** estructura general, jerarquía, navegación, paleta de colores, tipografía y densidad de la vista original.
- **Modifica únicamente** lo necesario para resolver los hallazgos **críticos y altos** del reporte:
  - Estados `empty` (ilustración/texto breve + acción clara).
  - Estados `loading` (skeletons o indicadores consistentes con el layout actual).
  - Estados `error` (mensaje accionable con botón de reintento).
  - `overflow` / truncado (elipsis, saltos de línea controlados o scroll horizontal explícito en tablas).
- **Prohibido:** rediseñar la pantalla completa, inventar funcionalidades no pedidas, cambiar el branding o alterar componentes fuera de los hallazgos.

## 3. Formato y entrega
- Si el entorno cuenta con herramienta de generación/edición de imágenes:
  - Usa la captura base como referencia y guarda la salida en `reportes/mockup-<nombre-vista>.png`.
  - Aclara en el reporte que es una **propuesta visual ilustrativa**, no código aplicado.
- **Fallback (si no hay herramienta de imágenes disponible):**
  - No falles la auditoría.
  - Crea `reportes/mockup-<nombre-vista>.prompt.md` con un prompt listo para pegar en un generador de imágenes, listando los cambios puntuales por zona de la pantalla.