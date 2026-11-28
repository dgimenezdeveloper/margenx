# Reporte de Calidad Final — v1.0.0 (issue #399)

**Estado: regresión completa el 28/11/2026 sobre `develop` congelado
(`f152b45`): la parte automática y la manual (escritorio, mails y los dos
celulares).** Las pruebas automáticas, el CI y las 13 colecciones de Postman
dan 0 fallas. No hay defectos graves; el único importante es RNF-01 en frío
(§6). Este reporte bloquea al
release (#400): todo defecto grave abierto lo posterga (§8).

## 1. Objetivo

Correr una regresión completa y trazable sobre el candidato a v1.0.0, para
entregar el 05/12 sabiendo que cada requisito tiene su prueba en verde:

- las 13 colecciones de Postman, con la salida real de Newman;
- Vitest del backend y del frontend con cobertura, el E2E completo de
  Playwright y las pruebas de los nodos de n8n;
- el caso `[RV371-I3]` en staging;
- el recorrido manual por rol en Android, iPhone y los navegadores de
  escritorio;
- la matriz de trazabilidad de RF-01 a RF-20 y de RNF-01 a RNF-11, y la
  matriz de defectos fechada.

## 2. Candidato

| Dato | Valor |
|---|---|
| Rama y commit | `develop` congelado, `f152b45` (incluye #509, el último PR antes del release) |
| Staging | `dev.margenx.tech`, con ese mismo commit desplegado (`.github/workflows/deploy.yml`) |
| Cuenta en staging | Demo MargenX, administrador y colaborador |
| Base local para Postman | Postgres 16 con `npx prisma db seed` (Panadería Central y Química GyJ) |

## 3. Método

### 3.1 Precondiciones

1. **Usuarios de Química GyJ en Clerk.** Sin ellos, las carpetas de
   aislamiento multiempresa (Cuenta B) de Insumos, Productos y Proveedores
   fallan con 401, como en los Sprints 5 y 7
   ([Sprint 5 §3.5](reporte-calidad-sprint5.md#35-lo-no-cubierto),
   [Sprint 7 §2.4](reporte-calidad-sprint7.md#24-lo-no-cubierto)). Los crea el
   equipo; los pasos están en
   [`ejecutar-colecciones-postman.md`](ejecutar-colecciones-postman.md#antes-de-la-regresión-final-usuarios-de-química-gyj-en-clerk).
2. **Base local recién sembrada** con el commit congelado, y backend en
   `localhost:3000`.
3. **Ventas prendido** para Panadería Central en la base local
   (`README-Ventas.md`).

### 3.2 Colecciones de Postman

Se corren las 13 en la base local, con el commit congelado:

```bash
cd backend/tests/postman
INTERNAL_WEBHOOK_SECRET=<el del .env del backend> ./run-regresion.sh ../../../docs/qa/evidencias/399
```

- **Qué hace el script** (`run-regresion.sh`):
  - corre las 12 colecciones de la guía y, al final, la de estrés, que
    cambia precios del seed;
  - pide un token nuevo de Clerk para cada una;
  - guarda por colección la salida de consola (`.txt`) y el reporte JUnit
    (`.xml`), con los tokens y el secreto tapados, más `00-resumen.md`.
- **Por qué en local y no en staging**, como decía la issue:
  - las colecciones están hechas para la base sembrada, con los usuarios de
    Panadería Central y Química GyJ;
  - Ventas modifica datos ("correrla solo contra la base local", según
    `ejecutar-colecciones-postman.md`);
  - la issue misma prohíbe modificar los datos de la cuenta Demo.

  En staging se hacen `[RV371-I3]` (§3.4) y el recorrido manual (§3.5). Es una
  propuesta de corrección de la issue para el Tech Lead.

### 3.3 Pruebas automáticas

| Suite | Cómo | Evidencia |
|---|---|---|
| Backend | `npm run build` y `npm run test:coverage` en `backend/` | Resumen de Vitest y la fila `All files` |
| Frontend | `npm run lint`, `npm run test:coverage` y `npm run build` en `frontend/` | Resumen de Vitest y la fila `All files` |
| E2E de Playwright | Job `E2E Tests Suite (Playwright)` del CI sobre el commit congelado (`chromium` y `chromium-collaborator`, con Clerk y el seed reales) | Enlace al job y su resumen (`passed`, `failed`, `skipped`) |
| Nodos de n8n | `node infra/n8n/tests/<suite>.test.mjs` para `ingesta`, `alertas`, `invitacion` y `reporte` | Salida de cada suite |
| Lighthouse | Job `Lighthouse CI (360 px, no bloquea)` del mismo commit | Enlace al job |

### 3.4 Caso `[RV371-I3]` en staging

Script `backend/tests/regresion/verificar-unidades-y-costo.js`, pegado en la
consola de `dev.margenx.tech` con la sesión del administrador de la Demo:

- **Conteo:** cuenta los insumos por unidad y marca cualquiera fuera de `kg`,
  `l` y `u`. La salida tiene solo conteos, sin nombres.
- **Costo:** crea un insumo de prueba, le cambia el costo con `PUT`,
  comprueba que quedó guardado y lo borra. No toca los datos existentes de la
  Demo: el insumo no está en ninguna receta, así que no recalcula productos ni
  manda alertas.
- **Después del release:** el mismo script en `margenx.tech` hace solo el
  conteo, sin escribir nada.

Su prueba (`verificar-unidades-y-costo.test.ts`) corre con el `npm test` del
backend.

### 3.5 Recorrido manual

**Dónde:**
- staging con la cuenta Demo, como administrador, como colaborador y como
  visitante;
- en un Android real con Chrome y un iPhone real con Safari, en claro y
  oscuro;
- en Chrome, Firefox y Edge de escritorio, en sus dos últimas versiones
  (RNF-07).

La base es el [checklist del Sprint 5](checklist-roles-sprint5.md) y la
[guía de dispositivos](guia-dispositivos-sprint5.md). Se suman las pantallas
nuevas desde entonces:

- [x] **Menú del celular** (#437): 4 pestañas y **Más**, el panel con el
  arrastre, y el colaborador sin **Más**.
- [x] **Impacto en el margen** (`/compras`): confirmar una alternativa como
  administrador, y que el colaborador vuelva a `/productos`.
- [x] **Reporte semanal:** la descarga del PDF desde el panel y el mail del
  reporte del lunes (contenido, enlaces y que se lea en el celular).
- [x] **Ventas, caja y ganancia real** (si el módulo está prendido en la
  Demo): abrir turno, vender, ver el ticket, anular y cerrar. Como
  colaborador, el ticket sin costos.
- [x] **Colaboradores desde Perfil:** invitar con un correo del equipo, ver
  el 409 de invitación pendiente y revocarla. No se usa un correo ficticio:
  el mail de invitación sale por n8n y Brevo (una sola instancia de n8n para
  staging y producción, `docs/process/revision-de-prs.md` §5), y un rebote
  perjudica la reputación del remitente.
- [x] **`/api/docs`:** la documentación interactiva carga y lista los
  módulos.
- [x] **Mail de alerta de margen:** llega, se lee en el celular y el enlace
  **Ajustar** abre la app instalada. En el iPhone abre Safari: iOS no abre
  una app web instalada desde un enlace de otra app (§4.4).

**Mediciones manuales:**

- **RNF-01, carga inicial en menos de 2 s.**
  - **Cómo:** en Chrome con DevTools, un perfil de red de 20 Mbps y la CPU 4×
    más lenta (gama media), medir el LCP de `/dashboard`, `/insumos`,
    `/productos`, `/productos/:id`, `/compras` y `/ventas`, dos veces cada
    una.
  - **Criterio:** el 90 % de las vistas, por debajo de 2 s.
- **RNF-04, recálculo en menos de 1 s con hasta 50 productos.**
  - **Cómo:** en la base local, editar el costo del insumo que usan más
    productos y medir en DevTools → Network el `PUT /api/ingredients/:id`.
  - **Qué registrar:** la cantidad de productos afectados
    (`affectedProductsCount`), y que la tarjeta cambie sin recargar.

## 4. Resultados

### 4.1 Colecciones de Postman

| # | Colección | Pedidos | Aserciones | Resultado | Evidencia |
|---|---|---|---|---|---|
| 01 | Insumos API | 22 (0 fallas) | 50 (0 fallas) | ✅ 0 fallas | [01-newman-insumos.txt](evidencias/399/01-newman-insumos.txt) |
| 02 | Productos API | 15 (0 fallas) | 38 (0 fallas) | ✅ 0 fallas | [02-newman-productos.txt](evidencias/399/02-newman-productos.txt) |
| 03 | Proveedores y Conversiones | 23 (0 fallas) | 59 (0 fallas) | ✅ 0 fallas | [03-newman-proveedores.txt](evidencias/399/03-newman-proveedores.txt) |
| 04 | Webhooks API | 5 (0 fallas) | 10 (0 fallas) | ✅ 0 fallas | [04-newman-webhooks.txt](evidencias/399/04-newman-webhooks.txt) |
| 05 | Colaborador RBAC API | 5 (0 fallas) | 11 (0 fallas) | ✅ 0 fallas | [05-newman-rbac-colaborador.txt](evidencias/399/05-newman-rbac-colaborador.txt) |
| 06 | Alertas de margen (Insumos) | 6 (0 fallas) | 18 (0 fallas) | ✅ 0 fallas | [06-newman-alertas-margen.txt](evidencias/399/06-newman-alertas-margen.txt) |
| 07 | Cuarentena API | 23 (0 fallas) | 38 (0 fallas) | ✅ 0 fallas | [07-newman-cuarentena.txt](evidencias/399/07-newman-cuarentena.txt) |
| 08 | Dashboard API | 3 (0 fallas) | 9 (0 fallas) | ✅ 0 fallas | [08-newman-dashboard.txt](evidencias/399/08-newman-dashboard.txt) |
| 09 | Colaboradores API | 16 (0 fallas) | 35 (0 fallas) | ✅ 0 fallas | [09-newman-colaboradores.txt](evidencias/399/09-newman-colaboradores.txt) |
| 10 | Compras API | 19 (0 fallas) | 36 (0 fallas) | ✅ 0 fallas | [10-newman-compras.txt](evidencias/399/10-newman-compras.txt) |
| 11 | Reportes API | 12 (0 fallas) | 20 (0 fallas) | ✅ 0 fallas | [11-newman-reportes.txt](evidencias/399/11-newman-reportes.txt) |
| 12 | Ventas API | 34 (0 fallas) | 65 (0 fallas) | ✅ 0 fallas | [12-newman-ventas.txt](evidencias/399/12-newman-ventas.txt) |
| 13 | Estrés de ingesta | 34 (0 fallas) | 50 (0 fallas) | ✅ 0 fallas | [13-newman-ingesta-estres.txt](evidencias/399/13-newman-ingesta-estres.txt) |

Corrida del 28/11/2026 a las 12:03, en la base local recién sembrada, con
newman 6.2.1 y Node 22. El script anota el commit de la rama de esta issue
(`4104351`): es `f152b45` más los arreglos de la herramienta (§7), con los IDs
nuevos de Química GyJ en el seed y en `get-test-token.ts`, sin cambios en la
aplicación. Resumen del script en
[`00-resumen.md`](evidencias/399/00-resumen.md); cada colección tiene su salida
de consola (`.txt`) y su reporte JUnit (`.xml`), sin tokens ni secreto.

- **Química GyJ en Clerk (precondición §3.1), hecha el 28/11.** El Tech Lead
  creó los dos usuarios en la instancia de Clerk de QA, y sus IDs quedaron en
  `backend/prisma/seed.ts` y `backend/scripts/get-test-token.ts`. En la base
  local se actualizaron las dos filas, porque el seed conserva el ID de un
  usuario que ya existe. Con eso, las carpetas de aislamiento entre cuentas
  de la 01, la 02 y la 03 pasan.
- **Dos fallas de la herramienta, corregidas en esta issue** (§6 y §7):
  la 09 y la 12 necesitaban el módulo de ventas en estados opuestos, y la 13
  no recibía el secreto del webhook (37 aserciones en 401). Con los arreglos,
  las dos pasan en la misma corrida completa.

### 4.2 Pruebas automáticas

| Suite | Resultado | Evidencia |
|---|---|---|
| Backend: build | ✅ OK | `npm run build` (`tsc`), salida 0 |
| Backend: Vitest con cobertura | ✅ 38 archivos, 676 pasan y 3 omitidas; **94,77 %** de líneas (2012/2123) | Las 3 omitidas son las pruebas contra PostgreSQL real (`prisma/seed-units.test.ts`, `prisma/default-supplier-ingredient.test.ts`); en el CI corren: 39 archivos y 679 pasan |
| Frontend: lint | ✅ 0 errores y 0 advertencias | `npm run lint` |
| Frontend: Vitest con cobertura | ✅ 136 archivos, 1097 pruebas; **98,71 %** de líneas (922/934) | `npm run test:coverage` |
| Frontend: build | ✅ OK | `npm run build`, con el service worker |
| E2E de Playwright (CI) | ✅ 56 pasan, 0 fallan, 0 omitidas (2,4 min) | [Corrida 46139127503](https://github.com/dgimenezdeveloper/margenx/actions/runs/46139127503), job `E2E Tests Suite (Playwright)` |
| n8n: ingesta, alertas, invitación y reporte | ✅ Las 4 suites OK | `node infra/n8n/tests/<suite>-nodos.test.mjs` |
| Lighthouse (CI, no bloquea) | ✅ Sin fallas; aviso de Best Practices en 0,77 en las 4 URL | Mismo run. Es la instancia de desarrollo de Clerk, ya explicada en el [Sprint 7 §3](reporte-calidad-sprint7.md#3-lighthouse-a-360-px-issue-398); en producción da 96 |
| CI completo de `f152b45` | ✅ Los 6 jobs requeridos en verde | Mismo run; el deploy a staging del mismo commit también terminó bien |

Backend, frontend y n8n se corrieron el 28/11 en el entorno de desarrollo, con
Node 22 y el commit `f152b45`.

**Corrida de ensayo del 25/11 (antes del congelamiento, no es la evidencia
final).** Sobre la rama de esta issue (`develop` al 25/11 más las pruebas de
§7), en el entorno de desarrollo, con Node 22:

| Suite | Resultado |
|---|---|
| Backend: `npm run build` | OK |
| Backend: `npm run test:coverage` | 38 archivos, 674 pasan y 1 omitida; 94,77 % de líneas |
| Frontend: `npm run lint` | 0 errores y 0 advertencias |
| Frontend: `npm run test:coverage` | 132 archivos, 1029 pruebas; 98,71 % de líneas |
| Frontend: `npm run build` | OK |
| n8n: `ingesta`, `alertas`, `invitacion` y `reporte` | Las 4 suites OK |

### 4.3 Caso `[RV371-I3]`

| Ambiente | Conteo por unidad | Unidades fuera de `kg`, `l` y `u` | Alta, `PUT`, lectura y baja | Resultado |
|---|---|---|---|---|
| Staging (28/11, 09:52 ART) | kg 185, l 32, u 9: 226 de 226 | Ninguna | Alta 201, `PUT` 200 sin productos afectados, costo guardado `1250`, baja 200 y después 404 | ✅ [14-rv371-i3-staging.json](evidencias/399/14-rv371-i3-staging.json) |
| Producción (después del release) | | | No aplica: solo conteo | Pendiente |

### 4.4 Recorrido manual

| Rol | Android (Chrome) | iPhone (Safari) | Chrome escritorio | Firefox escritorio | Edge escritorio |
|---|---|---|---|---|---|
| Administrador | ✅ | ✅ | ✅ | ✅ | ✅ |
| Colaborador | ✅ | ✅ | ✅ | ✅ | ✅ |
| Visitante | ✅ | ✅ | ✅ | ✅ | ✅ |

**Escritorio (28/11):**
- **Cómo:** Playwright sobre staging, con la cuenta Demo y en modo solo lectura, en Chrome 159 (Chromium), Firefox 159 y Edge 158.
- **Administrador:** 8 pantallas.
- **Colaborador:** 4 pantallas, incluidas las redirecciones, y sin costo ni margen.
- **Visitante:** la portada, `/instalar` y `/dashboard` sin sesión.
- **Resultado:** sin errores de la app. Solo aparecieron los avisos de la CSP (§6).
- **Límite:** se probó una versión por navegador, no las dos últimas.
- **Detalle y capturas:** [15-navegadores-escritorio.md](evidencias/399/15-navegadores-escritorio.md).

**Celulares (28/11, staging):**
- **Cómo:** Leandro recorrió los 14 ítems de la lista del Scrum Master con la app instalada: en un Android con Chrome, de 09:55 a 10:44, y en un iPhone con Safari, de 12:01 a 12:22.
- **Administrador:** panel y PDF, menú, Insumos, simulador, Cuarentena, Impacto en el margen, el día completo de ventas, la alerta de margen, Colaboradores y `/api/docs`.
- **Colaborador:** el panel y los productos sin costos ni márgenes, las rutas del administrador que vuelven a Productos, y una venta con su cierre.
- **Visitante:** la portada, en claro y en oscuro, y la instalación.
- **Resultado:** los 14 ítems ✅ en los dos celulares. Los números de cada pantalla cierran con el cálculo: márgenes, precios sugeridos del PDF, arqueos y cascada. No apareció ningún defecto grave ni importante, solo observaciones menores (§6).
- **Diferencia del iPhone:** **Ajustar** del mail de alerta abre el producto en Safari, no en la app instalada, porque iOS no abre una app web instalada desde un enlace de otra app. No es un defecto de MargenX.
- **Detalle y capturas:** [18-celulares.md](evidencias/399/18-celulares.md). El correo personal de las capturas de Colaboradores está tapado.

**Mails (28/11, 11:49 a 11:56, staging):** los hizo el Tech Lead con Demo Admin, en un Android.

| Mail | Resultado | Evidencia |
|---|---|---|
| Alerta de margen | ✅ Ver el detalle debajo de la tabla | `17-alerta-01` a `17-alerta-05` |
| Invitación de colaborador | ✅ Ver el detalle debajo. El aviso de la invitación revocada sale en inglés (§6) | `17-invitacion-revocada.png`. Las capturas de Perfil no se suben porque muestran un correo personal |
| Descarga del reporte (PDF) | ✅ Ver el detalle debajo | `17-reporte-01-pdf-descargado.png` |
| Mail del reporte semanal | ✅ Ver el detalle debajo. En producción falta verlo el lunes 30/11 con el nodo `Lunes 08:00` reactivado (#400) | `17-reporte-02-mail-semanal.png`, `17-reporte-03-bandeja.png` |

- **Alerta de margen:**
  - "Manteca (demo)" pasó de 9.500 a 10.450 por kg, y se actualizaron 3 recetas.
  - Los alfajores bajaron a 26,5 %, debajo del mínimo de 28 %, con costo $3.823,50.
  - El mail "1 producto quedó debajo de su margen mínimo" llegó en menos de un minuto. Tiene remitente MargenX, la tabla con 26,47 % y el mínimo de 28,00 %, el botón "Ajustar", y se lee bien en el celular. "Ajustar" abre la ficha de los alfajores en `dev.margenx.tech`.
  - La manteca volvió a 9.500 con el diálogo de la presentación predeterminada.
- **Invitación de colaborador:**
  - La invitación quedó pendiente.
  - Repetirla dio "Ya hay una invitación pendiente para ese correo" (409).
  - Se revocó, y el enlace del mail ya no permite el alta.
- **Descarga del reporte:** "Descargar reporte (PDF)" bajó `margenx-reporte-2026-11-28.pdf`, que muestra "Para revisar" con los productos debajo del mínimo. Muestra 20 de 118 y remite al resto en la app.
- **Mail del reporte semanal:** "Prueba Manual (Staging)" de n8n mandó "MargenX · Reporte semanal · Demo MargenX" (y el de Panadería Central) con el PDF adjunto. El resumen incluye la ganancia real de la semana, el margen mediano, los productos del catálogo, los cambios de costo, las oportunidades de ahorro y el botón "Abrir MargenX".

| Medición | Resultado |
|---|---|
| RNF-01, LCP a 20 Mbps y CPU 4× | ⚠️ **En caliente, ✅:** las 12 mediciones de las vistas con sesión, con la app ya visitada, dan entre 0,9 y 1,6 s. **En frío, ❌:** en la primera visita, sin caché ni *service worker*, 9 de 28 mediciones bajan de 2 s. La portada da 1,5 a 1,7 s, y las vistas con sesión, 1,7 a 2,9 s, con picos de 5,7 a 7,0 s en `/insumos`, `/compras` y `/ventas`. El FCP de 0,45 a 0,8 s muestra que el LCP espera a Clerk y a la API. Ver [15-navegadores-escritorio.md](evidencias/399/15-navegadores-escritorio.md#rnf-01) y [16-rnf01-lcp.json](evidencias/399/16-rnf01-lcp.json) |
| RNF-04, recálculo | ✅ `PUT /api/ingredients/:id` de "Azúcar común tipo A", el insumo que más productos usa en el seed: 5 cambios de costo entre **20 y 29 ms**, con `affectedProductsCount` 9. En la base local, con el backend de desarrollo; el seed no tiene 50 productos con un mismo insumo, así que el tope de 50 no se midió. El costo quedó como estaba (`1198.14`). Que la tarjeta cambie sin recargar lo prueba el E2E TC-CASCADA-01 |

## 5. Matriz de trazabilidad

**Fuentes de cada requisito:**
- **RF-01 a RF-12 y RNF-01 a RNF-09:** `docs/propuesta-proyecto.md` §7 y §8.
  Donde los reemplaza, manda `docs/especificacion-funcional.md`: RF-07 (§6),
  RF-12 y RNF-09 (§8) y RF-15 (§7).
- **RF-13, RF-14, RF-16 a RF-20, RNF-10 y RNF-11:** no tienen texto en esos
  documentos. Se toma el rótulo de la entrega del Sprint 5
  (`docs/entregables/entrega-pps-sprint-5.md` §1).

**Abreviaturas:** "Vitest B" es el backend y "Vitest F", el frontend. Las
rutas de Vitest B son relativas a `backend/src/`, y las de Vitest F, a
`frontend/src/`.

### 5.1 Requisitos funcionales

| Requisito | Pruebas asociadas | Resultado (28/11) | Evidencia |
|---|---|---|---|
| **RF-01** Alta, edición y baja de insumos con nombre, unidad y costo | Vitest B: `routes/ingredients.test.ts` (POST, PUT y DELETE). Vitest F: `IngredientUpsertSheet.test.tsx`, `SuppliesPageContent.test.tsx`. Postman: Insumos API. Manual: `/insumos` | ✅ Automáticas; manual pendiente | §4.1 y §4.2 |
| **RF-02** Alta de productos con nombre y precio | Vitest B: `routes/products.test.ts` (POST). Vitest F: `app/productos/nuevo/page.test.tsx`. Postman: Productos API | ✅ | §4.1 y §4.2 |
| **RF-03** Receta: insumos y cantidad de cada uno | Vitest B: `routes/products.test.ts` (POST y PUT con insumos). Vitest F: `ProductRecipeBOM.test.tsx`, `ProductAddIngredientModal.test.tsx`, `RecipeQuantityField.test.tsx`. Postman: Productos API | ✅ | §4.1 y §4.2 |
| **RF-04** Costo total por la cantidad de cada insumo | Vitest B: `services/marginCalculator.test.ts` (`calculateItemCost`, `calculateRecipeTotal` y los casos de frontera); `backend/tests/postman/precision-aritmetica.test.ts`. E2E: TC-MRG-01 | ✅ | §4.1 y §4.2 |
| **RF-05** Margen en pesos y en porcentaje sobre el precio | Vitest B: `marginCalculator.test.ts` (`calculateMarginAmount`, `calculateMarginPercent`). Vitest F: `simulador-formato.test.tsx`. Postman: Productos API | ✅ | §4.1 y §4.2 |
| **RF-06** Margen mínimo, general o por producto | Vitest B: `routes/ingredients.test.ts` ("Mínimo propio", #440); `marginCalculator.test.ts` (`classifyProductHealthBucket`). Vitest F: `app/perfil/page.test.tsx` (margen global), `app/productos/nuevo/page.test.tsx`. Manual: Perfil y ficha del producto | ✅ Automáticas; manual pendiente | §4.1 y §4.2 |
| **RF-07** Marca visual bajo el mínimo (especificación §6: Pérdida, En riesgo, En objetivo y Superávit, con el mínimo de cada producto) | Vitest B: `classifyProductHealthBucket`. Vitest F: `components/__tests__/MarginBadge.test.tsx`, `lib/__tests__/healthBucket.test.ts`, `HealthDistributionHistogram.test.tsx`. E2E: TC-CASCADA-01, TC-MRG-01 | ✅ | §4.1 y §4.2 |
| **RF-08** Recálculo de los productos al editar un insumo | Vitest B: `marginCalculator.test.ts` (`applyBatchIngredientCostChanges`), `routes/ingredients.test.ts` (PUT), `services/marginAlertDispatcher.test.ts`. E2E: TC-CASCADA-01, TC-MRG-01, TC-QUA-01. Postman: Alertas de margen (Insumos) | ✅ | §4.1 y §4.2 |
| **RF-09** Listado ordenable por margen, costo o precio | Vitest B: `routes/products.test.ts` ("RF-09: el ADMIN ordena por…", agregado en esta issue). Vitest F: `MonitoredCatalogGrid.test.tsx` (de menor a mayor margen). Postman: Productos API (paginación). Ver O-1 | ✅ API y panel; ver O-1 | §4.1 y §4.2 |
| **RF-10** Cada cuenta, un comercio con sus datos aislados | Vitest B: `middlewares/auth.test.ts`, `services/purchasingService.test.ts` (aislamiento por cuenta). E2E: TC-SEC-01. Postman: carpetas de aislamiento de Insumos, Productos y Proveedores (precondición §3.1) | ✅ | §4.1 y §4.2 |
| **RF-11** Rol Administrador o Colaborador por usuario | Vitest B: `middlewares/rbac.test.ts`, `routes/collaborators.test.ts`. Vitest F: `collaborators-section.test.tsx`, `hooks/__tests__/useUserRole.test.ts`. Postman: Colaboradores API, Colaborador RBAC API | ✅ | §4.1 y §4.2 |
| **RF-12** (especificación §8) El colaborador no ve costo ni margen y no edita costos | Vitest B: `routes/products.test.ts` (sanitización RBAC), `middlewares/rbac.test.ts`. E2E: TC-RBAC-01, TC-RBAC-03, TC-RBAC-09, TC-VENTAS-02. Postman: Colaborador RBAC API | ✅ | §4.1 y §4.2 |
| **RF-13** Varios proveedores por insumo y conversión del empaque | Vitest B: `calculateUnitCost`, `routes/suppliers.test.ts` (alta o actualización de presentaciones). Vitest F: `IngredientSupplierList.test.tsx`, `lib/__tests__/recipeConversion.test.ts`. Postman: Proveedores y Conversiones | ✅ | §4.1 y §4.2 |
| **RF-14** Ingesta por correo con filtro y cuarentena | Vitest B: `routes/webhooks.test.ts`, `middlewares/internalWebhookAuth.test.ts`, `routes/suppliers.test.ts` (rechazo). Vitest F: `QuarantineList.test.tsx`. n8n: `ingesta-nodos.test.mjs`. E2E: TC-QUA-01, TC-QUA-02. Postman: Webhooks API, Cuarentena API, Estrés de ingesta | ✅ | §4.1 y §4.2 |
| **RF-15** (especificación §7) Compras: impacto en el margen por insumo | Vitest B: `routes/purchasing.test.ts`, `services/purchasingService.test.ts`. Vitest F: `app/compras/page.test.tsx`. E2E: TC-COMPRAS-01, TC-RBAC-07. Postman: Compras API | ✅ | §4.1 y §4.2 |
| **RF-16** Productos borrador, sin receta | Vitest B: `routes/products.test.ts` (borrador con precio 0; el colaborador sin borradores, #428). Vitest F: `ProductStatusBanner.test.tsx`. E2E: TC-RBAC-09 | ✅ | §4.1 y §4.2 |
| **RF-17** Alta, edición y baja de proveedores | Vitest B: `routes/suppliers.test.ts` (GET, POST, PUT y DELETE). Vitest F: `SupplierFormDialog.test.tsx`, `SupplierDeleteDialog.test.tsx`, `SuppliersPageContent.test.tsx`. E2E: TC-RBAC-05. Postman: Proveedores y Conversiones | ✅ | §4.1 y §4.2 |
| **RF-18** Calculadora de empaques mayoristas | Vitest F: `supplier-packaging-modal.test.tsx`, `schemas/__tests__/supplierPackagingSchema.test.ts`. Vitest B: `calculateUnitCost`. Postman: Proveedores y Conversiones | ✅ | §4.1 y §4.2 |
| **RF-19** Historial de precios | Vitest B: `routes/ingredients.test.ts` (`GET /:id/history`). Vitest F: `price-history-modal.test.tsx`, `SuppliesPageContent.variaciones.test.tsx` | ✅ | §4.1 y §4.2 |
| **RF-20** Proveedor predeterminado | Vitest B: `routes/ingredients.test.ts` (costo manual con presentación predeterminada, #427). Vitest F: `make-default-dialog.test.tsx`, `SuppliesPageContent.default.test.tsx`, `ingredientService.defaultPresentation.test.ts`. Postman: Alertas de margen (`defaultPresentationAction`) | ✅ | §4.1 y §4.2 |

### 5.2 Requisitos no funcionales

| Requisito | Pruebas asociadas | Resultado (28/11) | Evidencia |
|---|---|---|---|
| **RNF-01** El 90 % de las vistas, en menos de 2 s a 20 Mbps y en gama media | Lighthouse en el CI (no bloquea) y [Sprint 7 §3](reporte-calidad-sprint7.md#3-lighthouse-a-360-px-issue-398): LCP de 0,9 a 3,5 s con el perfil móvil de Lighthouse, más lento que 20 Mbps. [Sprint 7 §4](reporte-calidad-sprint7.md#4-tiempo-de-respuesta-con-y-sin-búsqueda-issue-444): la API responde en unos 55 ms. Manual: medición a 20 Mbps (§3.5). Ver O-3 | ⚠️ En caliente ✅ (12 de 12 por debajo de 2 s); en frío ❌ (9 de 28) | §4.4 y §6 |
| **RNF-02** Usable desde 360 px | E2E: TC-LAYOUT-01 a TC-LAYOUT-04; axe a 360 px (TC-AXE). Vitest F: `__tests__/ios-safe-area.test.tsx`, `bottom-nav-alto.test.tsx`, `menu-movil.test.tsx`. Manual: Android e iPhone | ✅ Automáticas; dispositivos reales pendientes | §4.1 y §4.2 |
| **RNF-03** Autenticación externa (Clerk); una cuenta no ve los datos de otra | Vitest B: `middlewares/auth.test.ts` (401 sin token o con un token inválido), `lib/clerk.test.ts`. Vitest F: `protected-route.test.tsx`. E2E: `auth.setup.ts`, `smoke.spec.ts`, TC-SEC-01 | ✅ | §4.1 y §4.2 |
| **RNF-04** Recálculo sin recargar, en menos de 1 s con hasta 50 productos | E2E: TC-CASCADA-01 (sin recargar; su umbral es de 15 s para todo el flujo). Vitest B: `applyBatchIngredientCostChanges`. Manual: medición del `PUT` (§3.5). Ver O-2 | ✅ 20 a 29 ms con 9 productos (§4.4) | §4.1 y §4.2 |
| **RNF-05** Costos, cantidades y precios, numéricos y positivos | Vitest F: `schemas/__tests__/ingredientSchema.test.ts`, `productSchema.test.ts`, `supplierPresentationSchema.test.ts`, `components/NumericInput.test.tsx`. Vitest B: `routes/ingredients.test.ts` (400 con costo negativo). Postman: Insumos API, Productos API | ✅ | §4.1 y §4.2 |
| **RNF-06** Errores comprensibles, sin detalles técnicos | Vitest B: `middlewares/errorHandler.test.ts`. Vitest F: `components/error-state.test.tsx`, `toast-alert.test.tsx`. E2E: `smoke.spec.ts` (error con botón de reintentar) | ✅ | §4.1 y §4.2 |
| **RNF-07** Chrome, Firefox y Edge, últimas dos versiones | Manual: recorrido en los tres navegadores (§3.5). El CI corre solo Chromium (`ci.yml`); `playwright.config.ts` define Firefox y WebKit, pero el CI no los corre. Ver O-4 | ✅ Chrome 159, Firefox 159 y Edge 158, los tres roles; una versión por navegador | §4.4 |
| **RNF-08** Integridad referencial: no borrar un insumo usado sin advertir | Vitest B: `routes/ingredients.test.ts` (DELETE con 409 si está en una receta), `routes/products.test.ts` (schema y migración), `routes/suppliers.test.ts` (DELETE). Postman: Insumos API (409 al cambiar la unidad de un insumo en uso) | ✅ | §4.1 y §4.2 |
| **RNF-09** (especificación §8) El colaborador no llega ni por URL a las vistas o datos de margen | E2E: TC-RBAC-02, TC-RBAC-04 a TC-RBAC-08. Vitest F: `admin-only-route.test.tsx`. Vitest B: `middlewares/rbac.test.ts`, `routes/products.test.ts` ("RNF-09: el COLLABORATOR no puede ordenar…", agregado en esta issue). Postman: Colaborador RBAC API | ✅ | §4.1 y §4.2 |
| **RNF-10** Alertas por correo | Vitest B: `services/marginAlertDispatcher.test.ts`, `services/invitationMailDispatcher.test.ts`. n8n: `alertas-nodos.test.mjs`, `reporte-nodos.test.mjs`, `invitacion-nodos.test.mjs`. Manual: mail de alerta y mail del reporte semanal | ✅ Automáticas y los cuatro mails en staging (alerta, invitación, PDF y reporte semanal) | §4.4 |
| **RNF-11** Memoria de los contenedores acotada en la VPS (entregas de los Sprints 4 y 5) | Revisión de la configuración: los límites `deploy.resources` de `infra/vps/docker-compose.prod.yml`. `docker stats` en la VPS: lo corre el Tech Lead (QA no tiene acceso). El SAD le asigna RNF-11 a la PWA, con sus pruebas: Vitest F `__tests__/pwa.test.ts`, `__tests__/service-worker.test.ts` y `app/instalar/page.test.tsx`, y la instalación en el recorrido manual. Ver O-5 | ✅ Configuración y pruebas de la PWA; `docker stats` pendiente (Tech Lead) | §4.1 y §4.2 |

### 5.3 Observaciones de la matriz

- **O-1 · RF-09 en la interfaz.**
  - **Qué hay:** la API ordena por margen, costo y precio. En la interfaz, la
    grilla del panel ordena de menor a mayor margen y el catálogo, por nombre.
  - **Qué falta:** no hay forma de elegir el orden por costo o por precio. La
    especificación no define cómo se ordena en la interfaz.
  - **Decisión del PO y el Tech Lead:** dar RF-09 por cumplido con el panel y
    la API, o anotarlo para la v1.1. Con el congelamiento no entra una
    pantalla nueva.
  - **Lo que suma esta issue:** como no había prueba del orden por margen y
    por costo, ni de que al colaborador se le ignore ese orden (que le
    revelaría el margen), se agregaron en `routes/products.test.ts` (§7).
- **O-2 · RNF-04 sin medición del umbral.** Ninguna prueba automática mide
  1 s con 50 productos: el E2E comprueba que no recarga y tolera 15 s para
  todo el flujo. Se mide a mano en la regresión (§3.5).
- **O-3 · RNF-01 con otro perfil de red.** Lighthouse mide con su perfil
  móvil, más lento que los 20 Mbps del requisito. Se mide a mano a 20 Mbps
  (§3.5).
- **O-4 · RNF-07 sin navegadores en el CI.** El E2E del CI corre solo en
  Chromium. Firefox y Edge se cubren en el recorrido manual.
- **O-5 · RNF-11 con dos definiciones.** Las entregas de los Sprints 4 y 5
  dicen "memoria de contenedores acotada en la VPS", y el SAD le asigna
  RNF-11 a la PWA. La matriz cubre las dos. Se propone al Tech Lead dejar una
  sola.

## 6. Matriz de defectos (fechada)

| Fecha | Defecto | Severidad | Pantalla o módulo | Cómo reproducirlo | Evidencia | Issue | Estado |
|---|---|---|---|---|---|---|---|
| 28/11 | La colección Colaboradores (09) espera el módulo de ventas apagado para Panadería Central y Ventas (12) lo necesita prendido: en una misma corrida, una de las dos falla (5 aserciones en la 09) | Menor (herramienta de QA, no del producto) | `backend/tests/postman/run-regresion.sh` | Correr las 13 con Ventas prendido, como pide la precondición §3.1 | Primera corrida del 28/11 | #399 | Corregido: el script apaga el módulo antes de la 09 y lo prende antes de la 12, solo contra la base local |
| 28/11 | El wrapper de Estrés no pasaba `INTERNAL_WEBHOOK_SECRET` a Newman: 37 aserciones en 401 | Menor (herramienta de QA) | `backend/tests/postman/run-tests-ingesta-estres.sh` | `INTERNAL_WEBHOOK_SECRET=<secreto> ./run-regresion.sh <carpeta>` | Primera corrida del 28/11 | #399 | Corregido: el wrapper lo toma del entorno, como Webhooks y Cuarentena |
| 28/11 | La política de seguridad (CSP, en modo "solo reporte") que sirve la VPS no es la del repositorio: le falta `worker-src 'self' blob:` (la consola de staging avisa que Clerk crea *workers* desde `blob:`), y `margenx.tech` sirve la de staging (`*.clerk.accounts.dev`). El repositorio ya tiene la correcta desde #473; en la VPS no se copió | Menor: es solo reporte, no bloquea nada | `infra/vps/nginx/margenx.conf` en la VPS | `curl -sI https://margenx.tech/` y la consola de `dev.margenx.tech` | Log de la consola del 28/11 | #400 | **Corregido el 28/11:** el archivo del repositorio se copió a la VPS (con respaldo del anterior), pasó `nginx -t` y se recargó. Desde afuera: `margenx.tech` sirve su política con `clerk.margenx.tech` y `worker-src 'self' blob:`, `dev.margenx.tech` la suya, los cuatro sitios responden 200 y `/api/internal/` sigue en 403. Con el archivo se sumaron también `listen [::]` y las cabeceras `Upgrade`/`Connection` de los frontends, que la VPS no tenía |
| 28/11 | RNF-01 en frío: en la primera visita (sin caché ni *service worker*), con 20 Mbps y la CPU 4× más lenta, las vistas con sesión tardan de 1,7 a 2,9 s, con picos de 5,7 a 7,0 s en `/insumos`, `/compras` y `/ventas`. Solo 9 de 28 mediciones bajan de 2 s. En caliente, que es el uso normal con la app instalada, las 12 bajan de 2 s | Importante: no impide usar la app y en el uso habitual se cumple, pero el requisito no distingue primera visita | Carga inicial de las vistas con sesión | [15-navegadores-escritorio.md](evidencias/399/15-navegadores-escritorio.md#rnf-01) | [16-rnf01-lcp.json](evidencias/399/16-rnf01-lcp.json) | A crear | Abierto: el Tech Lead decide si entra o va a la v1.1. Propuesta: investigar los picos de unos 6 s, que se repiten en las mismas vistas, y que el contenido principal no espere a la API para pintarse |
| 28/11 | Al abrir el enlace de una invitación revocada, el formulario de alta muestra "The invitation was revoked." en inglés. El código de error de Clerk no está entre los que `frontend/src/lib/clerkLocalization.ts` traduce | Menor: el alta se bloquea bien; solo el texto no está en español | Alta por invitación (`/login`, ADR-008) | Invitar, revocar y abrir el enlace del mail | `17-invitacion-revocada.png` | #399 | **Corregido el 28/11:** Clerk responde 400 con `"code": "revoked_invitation"` (leído en DevTools → Network). Se sumó a `ERRORES_SIN_TIPO` con "Esta invitación ya no es válida. Pedile una nueva al administrador del comercio.", con su prueba en `clerkLocalization.test.ts` |
| 28/11 | El mail de alerta y el PDF escriben "26,47%" y "$ 3.823,50"; la app, "26,5 %" y "$3.823,50" | Menor | Mail de alerta y reporte PDF | Bajar el costo de un insumo hasta una alerta y comparar el mail con la ficha del producto | [18-celulares.md](evidencias/399/18-celulares.md), ítems 3 y 10 | A crear | Abierto |
| 28/11 | Cuarentena muestra "Aumento > 50%" sin espacio, al lado de "+75,0 %" | Menor | Cuarentena | Abrir la pestaña Cuarentena de la Demo | `18-iphone-07-cuarentena-cacao.png`; texto fijo en `QuarantineList.tsx:89` | A crear | Abierto |
| 28/11 | Impacto en el margen muestra "51 pp" sin decimal, al lado de "34,5 pp" | Menor | Impacto en el margen | Abrir el detalle del aceite de girasol con Lácteos y Frescos del Oeste | `18-android-08b-impacto-aceite-4-productos.png` | A crear | Abierto |
| 28/11 | En el detalle de Impacto en el margen, Cancelar y Confirmar quedan después de la lista: con 27 productos no se ven sin bajar todo el diálogo | Menor | Impacto en el margen | Abrir el detalle de Manteca El Trébol en la Demo | `18-iphone-08b-impacto-detalle-manteca.png`; `MarginImpactDialog.tsx:64` hace scroll del diálogo entero | A crear | Abierto |
| 28/11 | Los montos del turno de caja no muestran "$" ni el punto de mil mientras se escriben, y "Escribí el monto inicial…" sigue en rojo después de escribir un monto válido, hasta el siguiente envío | Menor | Ventas, abrir y cerrar turno | Tocar **Abrir turno** con el campo vacío y después escribir el monto | `18-android-09a-abrir-turno-error-monto.png`; `cash-shift-panel.tsx:45` | A crear | Abierto |
| 28/11 | El arqueo y el cierre del turno muestran el correo de quien lo abrió y lo cerró, en lugar del nombre | Menor | Ventas, cierre de caja | Cerrar un turno | `18-iphone-09d-cierre.png` | #501 | Ya registrado (v1.1) |

**Datos de prueba viejos en staging (no es un defecto del producto):** el PDF de la Demo de staging muestra "Medialunas rellenas de dulce de leche — media docena" a $13 (−84.768 %). Es un resto de las pruebas del 21/11 que sigue en el volumen de prueba, porque `seed-remoto.sh dev todo` resiembra la Demo pero no el volumen. Antes de que la gente use staging en la defensa (el QR lleva a `dev.margenx.tech`): `seed-remoto.sh dev volumen-limpiar` y después `ventas` de la Demo (#400).

En el producto no apareció ningún defecto grave, ni en la parte automática ni en la
manual. El recorrido en celulares (§4.4) sumó solo observaciones menores. También
quedan en staging otros restos de pruebas: "Alfajores de chocolate" a $58 y a
$38.333, "CAJADEBONOBON", "Sandwich de Miga" y el margen mínimo sugerido de la Demo
en 80 % (el de fábrica es 30 %).

**Severidades:**
- **Grave:** bloquea el release y se convierte en issue.
- **Importante:** se convierte en issue y se decide si entra.
- **Menor:** queda registrado.

## 7. Cambios de esta issue antes de la regresión

- **`run-regresion.sh`:** corre las 13 colecciones con `--reporters cli,junit`
  y guarda la evidencia sin tokens ni secreto. Los wrappers `run-tests*.sh`
  aceptan opciones extra de Newman después de sus argumentos, como ya lo
  hacían Colaboradores y Estrés. Estrés no agrega `htmlextra` cuando quien lo
  llama elige sus propios reporters.
- **`verificar-unidades-y-costo.js`:** el script del caso `[RV371-I3]` (§3.4),
  con su prueba.
- **Pruebas nuevas en `routes/products.test.ts`:** el orden por margen, costo
  y precio del administrador (RF-09), y el bloqueo de ese orden para el
  colaborador (RNF-09). Con la protección quitada, las dos del colaborador
  fallan.

Durante la regresión del 28/11 (§6):

- **`run-regresion.sh`:** apaga el módulo de ventas de Panadería Central antes
  de Colaboradores (09) y lo prende antes de Ventas (12), con la sentencia de
  `README-Ventas.md`. Solo lo hace si `DATABASE_URL` apunta a `localhost`; si
  no, avisa y no toca nada.
- **`run-tests-ingesta-estres.sh`:** toma `INTERNAL_WEBHOOK_SECRET` del
  entorno y lo pasa con `--env-var`, como Webhooks y Cuarentena.

## 8. Recomendación de publicación

Criterio de la issue: 0 defectos graves abiertos, o el release se posterga
con la causa registrada.

**Parte automática (28/11, `f152b45`): sin defectos graves.** El CI completo,
Vitest del backend y del frontend con más del 90 % de líneas, las 4 suites de
n8n, el E2E y las 13 colecciones de Postman están en verde.

**Parte manual hecha (28/11):** `[RV371-I3]` en staging ✅ (§4.3), los tres
navegadores de escritorio con los tres roles ✅ (§4.4) y RNF-01 medido. RNF-01
se cumple en caliente pero no en la primera visita: es un defecto importante,
no grave (§6). Su decisión, que entre o vaya a la v1.1, no bloquea el release.

**Celulares (28/11):** Android e iPhone con los tres roles ✅, sin defectos
graves ni importantes; solo observaciones menores (§4.4 y §6).

**Recomendación: publicar v1.0.0.** No queda ningún defecto grave abierto.

## 9. Lo no cubierto

Pendiente al cerrar la parte automática (28/11):

- **`[RV371-I3]` en producción** (§3.4): después del release, el mismo script
  en `margenx.tech` hace solo el conteo. En staging ya pasó (§4.3).
- **Reporte semanal real en producción:** el mail del lunes 30/11. Los mails
  y el recorrido en Android e iPhone ya se hicieron en staging (§4.4).
- **E2E en Firefox y WebKit:** no se corrió el E2E completo en esos motores,
  porque el entorno de desarrollo no tiene las credenciales de E2E de Clerk;
  están solo como secretos del CI. Firefox y Edge se cubrieron con el recorrido
  de escritorio (§4.4); Safari, con el iPhone.
- **Las dos últimas versiones de cada navegador** (RNF-07): se probó solo la
  actual.
- **`docker stats` en la VPS** (RNF-11): lo corre el Tech Lead.

## 10. Definition of Done de #399

- [x] 100 % de las colecciones corridas, cada una con su evidencia (§4.1).
- [x] Matriz de trazabilidad completa (§5): cada RF y RNF tiene sus pruebas y
  su resultado.
- [x] 0 defectos graves abiertos, o el release se posterga con su causa
  registrada (§6 y §8).
