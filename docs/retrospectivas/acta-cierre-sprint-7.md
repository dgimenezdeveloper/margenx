# Acta de Cierre de Sprint y Retrospectiva Final — Sprint 7 (release v1.0.0, módulo de ventas, Impacto en el margen y defensa)

**Proyecto:** MargenX — Control de Márgenes en Tiempo Real
**Materia:** Prácticas Profesionales Supervisadas (PPS) / Metodologías Ágiles
**Período del sprint:** 21/11/2026 al 04/12/2026
**Sprint Review:** 05/12/2026, en la entrega final y defensa oral
**Fecha del acta:** 05/12/2026
**Facilitador / Scrum Master:** Darío Giménez
**Participantes:** Darío Giménez (Scrum Master y DevOps), Federico Paal (Lead Frontend), Mauricio Barreras (Lead Backend), Leandro Herrera (QA y enlace con los comercios piloto)

---

## 1. Incremento logrado

El Sprint 7 cerró la cursada con dos releases en producción (`https://margenx.tech`):

1. **Release `v1.0.0`** (tag sobre `317a364`, publicado el 28/11/2026 y verificado en producción el 29/11; `#400`, PR #508 y merge #511 a `main`):
   - **Módulo de ventas** detrás del control de módulos por plan y por cuenta (ADR-010): venta rápida con ticket no fiscal, turnos y cierre de caja con arqueo, y ganancia real en el panel, en el detalle y en el reporte semanal (`#447` a `#450`). Es el cambio de alcance que propuso la docente en la clase del 21/11 (acta del Sprint 6, §5.4).
   - **Impacto en el margen** en lugar de la calculadora de bultos: cuánto mejora cada producto si se compra un insumo al proveedor más barato (`#445` y `#446`).
   - **Documentación interactiva de la API** con OpenAPI 3.1 y Swagger UI en `/api/docs` (`#393`).
   - **Arreglos de la revisión de usabilidad, del recorrido de cliente y de las recorridas del 26 y 27/11** (`#426` a `#444`, `#486`, `#493`, `#495`, `#497` a `#499`, `#502` y `#505`).
   - **Calidad:** Lighthouse a 360 px con Accesibilidad 100 y SEO 100 (`#398`), pruebas de accesibilidad con axe en el CI (`#442`), cobertura y prueba de integración con PostgreSQL en el CI del backend (`#438`) y regresión final con matriz de trazabilidad (`#399`).
2. **Release `v1.0.1`** (03/12/2026, merge #518 a `main`): el Panel no salta al cargar el histograma (`#514`), sitemap y datos estructurados para buscadores (`#515`) y la ingesta por correo se recupera sola cuando el disparador IMAP de n8n se cuelga (`#519`).
3. **Entregables finales** (`#401`, PR #452): documentación técnica, manual de usuario con capturas de producción, presentación y TPI.
4. **Defensa** (`#402`): balance de impacto en los comercios piloto (`docs/qa/balance-impacto-comercios-piloto.md`), video demo de 3:04 grabado sobre producción, video comercial de 55 s, presentación y esta acta.

## 2. Métricas

Fuente: campo Sprint del tablero y GitHub, al 05/12/2026.

| Métrica | Valor |
|---|---|
| Issues del sprint | 45 (las 26 planificadas el 22/11 en el acta del Sprint 6, §5.2, más las del tablero que ya estaban, los seguimientos `#312` y `#313`, las recorridas del 26 y 27/11 y las 3 de la `v1.0.1`) |
| Story Points | 120 en el tablero; 115 completados al 04/12. Los 5 restantes son de `#402`, que se completa con el PR de esta acta |
| Issues cerradas | 44 de 45; queda `#402` |
| PRs mergeados a `develop` en el período | 48: 46 del equipo y 2 de Dependabot. Por autor: Darío Giménez 31, Leandro Herrera 8, Mauricio Barreras 6 y Federico Paal 1. Las coasignaciones están en §3 |
| Releases | `v1.0.0` (28/11) y `v1.0.1` (03/12) |
| Calidad de la versión entregada | Frontend: 1.097 pruebas, 98,71 % de líneas. Backend: 679 pruebas en el CI, 94,77 % de líneas. 56 pruebas E2E, 13 de 13 colecciones de Postman sin fallas y 0 defectos graves (`docs/qa/reporte-calidad-final.md`) |
| Velocidad (SP completados, con el acta de cada cierre) | Sprint 5: 140 · Sprint 6: 116 · Sprint 7: 120 |

## 3. Hitos por integrante (fichas de la defensa individual)

La docente evalúa la "defensa individual sobre el código que tocó cada uno" (consigna de la entrega final). Cada ítem lleva la issue y el PR que la cerró, con el commit en `develop`. El autor es quien abrió el PR. Cómo se prueba cada cambio está en la sección "Cómo probarlo" de su PR.

### A. Darío Giménez (Scrum Master, DevOps y módulo de ventas)
- **Ventas:** ADR-010, control de módulos y modelo de datos (`#447`, PR #453, `7ff344f`), venta rápida con ticket no fiscal (`#448`, PR #458, `f4b5795`), turnos y cierre de caja (`#449`, PR #462, `7ac3c56`) y ganancia real (`#450`, PR #468, `7b21e25`). Arreglos de la recorrida: `#495` (PR #496, `cd75092`) y `#502` (PR #503, `741dda7`).
- **Impacto en el margen (frontend):** `#446`, PR #480, `5eb5e10`, con Federico Paal como coasignado.
- **Release y operación:** release `v1.0.0` con runbook, política de `main`, CHANGELOG y README (`#400`, PR #508, `21f0ae9`), regresión final con ventas sembradas en las 3 cuentas (`#399`, PR #510, `ad7a67b`), Lighthouse y LHCI en el CI (`#398`, PR #473, `60a892d`), y la `v1.0.1`: `#514` (PR #517, `57fd5b0`), `#515` (PR #516, `e67dbd1`), `#519` (PR #520, `cfde65b`) y `#521` (PR #522, `57ffda9`).
- **Arreglos de QA7:** `#427` a `#435`, `#439`, `#441`, `#486`, `#493` y `#505` (PRs #454 a #456, #463 a #466, #469, #475, #478, #479, #487, #494 y #509).
- **Documentación:** cierre del Sprint 6 (`#396`, PR #425, `5924588`), hoja de ruta de la Fase 2 (`#451`, PR #485, `7af4db6`), entregables finales (`#401`, PR #452, `bd74fe0`) y esta acta con el balance (`#402`).

### B. Mauricio Barreras (Lead Backend)
- **API:** documentación interactiva con OpenAPI 3.1 y Swagger UI (`#393`, PR #467, `76bba90`) y endpoints de impacto en el margen por insumo (`#445`, PR #476, `5aa496c`).
- **Reglas de negocio:** bloquear el cambio de unidad de un insumo con recetas o presentaciones (`#426`, PR #472, `5719bca`) y una sola presentación predeterminada por insumo, garantizada en la base, con los defectos de la recorrida del 26/11 (`#499`, PR #507, `4ec66e8`).
- **Pruebas y contrato:** estado de margen con mínimo distinto de 30 % (`#440`, PR #489, `b085d72`) y contrato del reporte semanal en `docs/api.md` (`#443`, PR #490, `03933fa`).

### C. Federico Paal (Lead Frontend)
- Panel: el botón dice "Restablecer" con un filtro activo, también en la computadora (`#498`, PR #506, `7b24446`).
- Coasignado en Impacto en el margen (`#446`, PR #480) y en las pruebas de accesibilidad con axe (`#442`, PR #488).
- Coasignado en los entregables finales (`#401`, PR #452).

### D. Leandro Herrera (QA y enlace con los comercios piloto)
- **Calidad:** colecciones de Newman que restauran los datos que mutan (`#312`, PR #457, `3131534`), CI del backend con cobertura e integración contra PostgreSQL (`#438`, PR #474, `bbec8ad`), tiempo de respuesta con y sin búsqueda en staging (`#444`, PR #477, `b5b2ac7`), pruebas de accesibilidad con axe en el CI (`#442`, PR #488, `b8acc8f`) y preparación de la regresión final con la matriz de trazabilidad (`#399`, PR #492, `a8e2fe8`).
- **Frontend:** textos para el dueño sin jerga y Clerk en español rioplatense (`#436`, PR #460, `ada290d`), menú del celular con "Más" y mensaje claro del 409 de invitación (`#437`, PR #491, `da53673`) y 22 hallazgos visuales y de accesibilidad de la recorrida del 26 y 27/11 (`#497`, PR #504, `22e999a`).

## 4. Sprint Review (05/12/2026)

El incremento se presentó en la defensa oral del 05/12 sobre producción (`https://margenx.tech`, `v1.0.1`, cuenta Demo):

- presentación de 13 láminas: problema, caso real de Química GyJ, arquitectura, calidad, forma de trabajo, horas y hoja de ruta;
- demo en vivo en cuatro tramos: el dueño (Federico Paal), la lista por correo y la cuarentena (Darío Giménez), del aviso al precio (Mauricio Barreras) y el mostrador y el celular (Leandro Herrera);
- video comercial de 55 s al inicio y video demo de 3:04 como plan B;
- QR al final para que los asistentes prueben la cuenta Demo.

La devolución de la docente se registra cuando llegue la nota de la entrega final.

## 5. Retrospectiva final del proyecto (Start / Stop / Continue)

Borrador preparado por el Scrum Master con la evidencia del repositorio. Lo valida el equipo en el PR de esta acta.

### Cumplimiento de las acciones de la retrospectiva del Sprint 6

| Acción | Resultado |
|---|---|
| Crear la issue de cada hallazgo I al publicar la revisión | Mejoró: los hallazgos de las recorridas del 26 y 27/11 tuvieron issue el mismo día (`#495` a `#505`), y los de Lighthouse y n8n se cargaron como `#514`, `#515` y `#519` antes de la `v1.0.1`. No hubo un conteo de hallazgos I sin issue al 04/12 |
| Respetar el congelamiento del 28/11 | Cumplido en `v1.0.0`. Después del 28/11 entró un solo `feat`, `#515` (SEO, PR #516 del 02/12), sin cambios en la lógica de la app, como parte de la `v1.0.1` |
| Títulos de PR en Conventional Commits | Cumplido: 46 de 46 PRs del equipo (en el Sprint 6 hubo 7 fuera de formato) |
| Fichas de la defensa individual | Cumplido: §3 |
| Registro de horas y checklist de la entrega final | Cumplido: §6 y §7 |
| Usuarios de QA de Química GyJ en Clerk | Parcial: creados en Clerk de desarrollo el 28/11 y usados en la regresión (`#399`, 13 de 13 colecciones). Falta crearlos en Clerk de producción (§8) |

### 🟢 Continuar

1. **Backend antes que frontend, con el contrato documentado:** `#445` → `#446` (Impacto en el margen) y `#447` → `#448` a `#450` (ventas), con ADR-010 antes del código.
2. **Recorridas de cliente con hallazgos convertidos en issues el mismo día:** las del 21/11 y las del 26 y 27/11 dejaron 27 issues de arreglo (`#426` a `#444`, `#486`, `#493`, `#495`, `#497` a `#499`, `#502` y `#505`), todas cerradas antes del congelamiento.
3. **Releases con runbook y verificación en producción:** `v1.0.0` y `v1.0.1` siguieron `docs/runbook-release.md`, con rotación de credenciales y prueba de la ingesta después de cada cambio.
4. **Cada cifra con su fuente:** el balance de impacto distingue lo real (Química GyJ) de lo demostrativo (Demo) y dice "sin dato" cuando no lo hay.

### 🔴 Dejar de hacer

1. **Concentrar el trabajo en una persona:** 31 de los 46 PRs del equipo los abrió el Scrum Master, que además tomó el módulo de ventas. El monitor de disponibilidad (`#394`) pasó a la v1.1 por eso.
2. **Depender de un reinicio manual de n8n:** el disparador IMAP se colgó dos veces el 01/12 hasta que `#519` lo resolvió.
3. **Dejar la convención de nombre de archivo de los entregables sin corregir:** la docente la pidió en las Entregas 3, 4 y 5. Para la entrega final, el archivo se llama `MargenX_EntregaFinal.pdf` (§7).

### 🟡 Empezar (Fase 2)

| Acción | Responsable | Cómo se mide |
|---|---|---|
| Repartir el core de la v1.1 entre los cuatro roles | Scrum Master de la Fase 2 | Ningún integrante con más de la mitad de los PRs del sprint |
| Monitor de disponibilidad con aviso a Discord | DevOps (`#394`) | Aviso recibido ante una caída simulada |
| Medir el uso real en Química GyJ con la consulta del balance | QA y enlace con los comercios (Leandro Herrera) | Cambios de costo y alertas de producción que no salen del seed |

## 6. Registro de horas por integrante (Sprint 0 al Sprint 7)

| Integrante | Rol | Acumulado al Sprint 5 | Sprint 6 | Sprint 7 | Total |
|---|---|:-:|:-:|:-:|:-:|
| Darío Giménez | Scrum Master y DevOps | 180 h | 57 h | 83 h | **320 h** |
| Leandro Herrera | QA y enlace con los comercios piloto | 148 h | 39 h | 46 h | **233 h** |
| Mauricio Barreras | Lead Backend | 150 h | 25 h | 24 h | **199 h** |
| Federico Paal | Lead Frontend | 135 h | 31 h | 24 h | **190 h** |
| **Total** | *(horas acreditables de práctica profesional)* | **613 h** | **152 h** | **177 h** | **942 h** |

- **Sprints 0 a 5:** horas informadas en los reportes de avance (`docs/entregables/entrega-pps-sprint-5.md` §6).
- **Sprints 6 y 7:** estimación por actividad en GitHub (base de 24 h por integrante y por sprint, más un reparto por SP de las issues asignadas, PRs fusionados y revisiones; detalle del método en `#402`), confirmada por cada integrante y presentada en la defensa del 05/12 (lámina 9).

## 7. Checklist de la entrega final

Verificado el 05/12/2026 a las 20:13 (hora de Argentina).

- [x] **URL viva:** `https://margenx.tech` y `https://dev.margenx.tech` responden HTTP 200; `https://api.margenx.tech/api/health` responde `status: ok` en `production`.
- [x] **Repositorio accesible:** `https://github.com/dgimenezdeveloper/margenx`, público, con `main` en `v1.0.1`.
- [x] **README que funciona:** versión `v1.0.1`, enlaces a producción, staging, la API y el CHANGELOG, e instalación local.
- [x] **Datos de prueba cargados:** la cuenta Demo de producción y la de staging se volvieron a sembrar después de la defensa del 05/12 (`infra/scripts/seed-remoto.sh`, `docs/runbook-operacion.md`).
- [x] **Tablero cerrado:** 45 de 45 issues del Sprint 7 en `Done`; `#402` se cierra con el PR de esta acta. Lo que sigue abierto es de la Fase 2 (§8).
- [x] **Video demo de 3 a 5 minutos sobre el producto desplegado:** 3:04, grabado sobre `margenx.tech`, con subtítulos. Publicado en Drive junto con el video comercial de 55 s; los enlaces están en la entrega del campus.
- [x] **Documentación técnica y manual de usuario:** `docs/entregables/documentacion-tecnica-v1.0.0.md` y `docs/manual-usuario/`.
- [x] **Presentación final:** la de la defensa del 05/12.
- [x] **Registro de horas por integrante:** §6.
- [x] **Entrega en el campus en un solo lugar,** con el archivo `MargenX_EntregaFinal.pdf` (nombre del proyecto, guion bajo, entrega; sin mayúsculas sostenidas, guiones largos, acentos ni espacios), como pidió la docente en las Entregas 3, 4 y 5.

## 8. Lo que pasa a la Fase 2

| Issue | Tema |
|---|---|
| `#481` | Épica v1.1: stock por receta, reposición con cantidades y permisos granulares |
| `#394` | Monitor de disponibilidad de producción y staging con aviso a Discord (milestone v1.1) |
| `#459`, `#461`, `#500`, `#501` | Ticket por WhatsApp, movimientos de caja, mejoras de Insumos y Proveedores, y nombre de quien abre y cierra la caja |
| `#484`, `#483`, `#482` | Épicas v1.2 (backoffice, planes y borrado de cuenta), v1.3 (suscripciones, pedidos, ARCA) y Android |
| Dependabot `#512` y `#513` | Actualizaciones menores, postergadas hasta después de la defensa |
| Usuarios de QA de Química GyJ | Crearlos en Clerk de producción |
| Después del 05/12 | Cambiar la contraseña de la cuenta Demo publicada en el QR y reactivar los controles de Clerk de staging |
