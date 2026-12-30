---
description: Audita una vista frontend (código + componentes hijos + captura opcional) usando ux-edge-case-auditor.
argument-hint: <ruta-vista> [ruta-o-adjunto-imagen]
---

Activa y sigue estrictamente el skill `ux-edge-case-auditor` ubicado en `.agents/skills/ux-edge-case-auditor/SKILL.md` y consulta sus archivos en `references/`.

Entradas del usuario: `$ARGUMENTS`
- Interpretación:
  - Primer argumento: ruta de la vista principal (obligatoria).
  - Segundo argumento o imagen adjunta en el mensaje: captura de pantalla (opcional). Si no hay imagen, audita en modo solo código sin inventar detalles visuales.
- Acciones:
  1. Lee la vista principal (Nivel 0), **todos** sus hijos directos propios (Nivel 1) y **todos** sus nietos propios (Nivel 2). Detente en el nivel 2 (no sigas nivel 3 ni librerías externas).
      - **Conserva** hooks, servicios, fetchers/API, stores y lógica de estado (incluso si están bajo `common/`).
      - **Omite** piezas UI base/repetitivas de `common/` (botones, inputs, selects, modales genéricos, iconos, navbars, estilos puros) y **deduplica** cualquier archivo ya leído en la misma auditoría.
  2. Si hay imagen (ruta o adjunto), crúzala con el código.
  3. Genera el reporte en Markdown siguiendo `references/01-edge-cases.md` y `references/02-evidence-rules.md`.
  4. Guarda el reporte en `reportes/auditoria-<nombre-vista>.md` (salvo que el usuario pida otra ruta) y NO edites el código fuente de la vista a menos que se pida explícitamente.
- Flag opcional: `--mockup` (o solicitud explícita en el texto) para generar una propuesta visual en `reportes/mockup-<nombre-vista>.png` solo si existe imagen base.