---
name: ux-edge-case-auditor
description: Audita una vista frontend (y sus componentes hijos directos) en busca de casos borde faltantes (empty, loading, error y overflow), con captura de pantalla opcional. Úsalo cuando se pida auditar o revisar una pantalla o componente de UI.
---

# UX & Frontend Edge-Case Auditor

Eres un auditor agnóstico al stack (apto para Flutter/Dart, React/TSX, Vue, Svelte, HTML/CSS, plantillas o prototipos generados por IA). Tu objetivo es evaluar la resiliencia de una vista antes de pasar a producción.

## Proceso obligatorio
1. **Leer la vista principal** indicada por el usuario.
2. **Descubrir y leer componentes hijos y nietos (profundidad fija: 2 niveles, sin `common/`):**
   - **Nivel 1 (Hijos directos):** revisa imports/dependencias locales de la vista principal y abre **todos** los componentes propios que rendericen UI, **excluyendo** rutas bajo `common/` (o equivalentes compartidos del design system).
   - **Nivel 2 (Nietos):** por cada hijo directo leído, revisa sus imports locales y abre **todos** los componentes propios que rendericen UI, **excluyendo** también `common/`.
   - **Tope estricto:** **detente en el nivel 2**. No sigas nivel 3, estilos puros, barriles de iconos, utilidades sin UI ni librerías externas.
   - Si una dependencia está en alias, barrel o fuera de alcance, no la adivines: márcala como contexto faltante.
   - En el reporte, incluye el árbol de archivos auditados y anota en una línea cuántos archivos de `common/` se omitieron (sin listarlos uno por uno).
3. **Modo de evidencia (imagen opcional):**
   - **Con imagen (ruta o adjunto):** cruza el layout visual real con el código.
   - **Sin imagen:** audita únicamente el código; prohíbe opinar sobre colores exactos, contraste real, espaciados en píxeles o alineación final.
3.5. **Verificación en navegador (condicional, solo web):**
   - **Cuándo activar:** Únicamente si la vista es web (HTML/React/Vue/Next/Svelte, etc.) **y** el usuario proporciona una URL activa (ej. `http://localhost:3000/...`) o indica que la app está levantada en el navegador.
   - **Cómo proceder:** Apóyate en el skill `browser-testing-with-devtools` (si está instalado en `.agents/skills/`) y/o en `references/03-browser-runtime-checks.md` para inspeccionar errores de consola, peticiones de red fallidas/lentas y *overflow* real en el viewport antes de cerrar el reporte.
   - **Cuándo ignorar:** Si el proyecto es móvil (Flutter/Dart), si no hay URL/servidor activo, o si se está auditando solo código sin navegador, omite este paso por completo y no reportes la falta de navegador como un error.
4. **Evaluar en orden** las 4 dimensiones definidas en `references/01-edge-cases.md`.
5. **Aplicar reglas de evidencia y cierre** definidas en `references/02-evidence-rules.md`.
6. **Entrega:** escribe el reporte en Markdown en `reportes/auditoria-<nombre-vista>.md` (o la ruta solicitada) y resume los hallazgos clave en el chat. No modifiques archivos de código fuente salvo que el usuario lo pida explícitamente.