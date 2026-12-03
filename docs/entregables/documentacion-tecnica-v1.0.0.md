## MARGENX — DOCUMENTACIÓN TÉCNICA FINAL (`v1.0.0`)

**Materia:** Prácticas Profesionales Supervisadas (PPS) · **Fecha de entrega:** 05/12/2026
**Versión publicada:** `v1.0.0` (etiqueta publicada el 28/11/2026)
**Commit del tag `v1.0.0`:** `317a364dca1dda0ef390fed54b71a4048f59c75f` · **Commit de corte documental:** `86e60c999665905083196ea3bcadaddf8d901152`
**Repositorio:** [github.com/dgimenezdeveloper/margenx](https://github.com/dgimenezdeveloper/margenx) · **Release:** [v1.0.0](https://github.com/dgimenezdeveloper/margenx/releases/tag/v1.0.0)

---

### 1. Requerimientos funcionales y no funcionales

* **RF implementados:** RF-01 (ABM de insumos), RF-02 (alta de productos), RF-03 (recetas compuestas BOM), RF-04 (costo total de elaboración), RF-05 (margen nominal y porcentual sobre precio de venta), RF-06 (margen mínimo esperado), RF-07 (semáforo de rentabilidad con estados unificados: *Borrador*, *Pérdida*, *En riesgo*, *En objetivo* y *Superávit*), RF-08 (recálculo transaccional en cascada), RF-09 (orden, búsqueda sin tildes y métricas server-side), RF-10 (aislamiento multi-tenant por `accountId`), RF-11 (roles `ADMIN` y `COLLABORATOR`), RF-12 (ocultamiento financiero al Colaborador), RF-13 (multi-proveedor y conversión de empaques), RF-14 (ingesta por correo con filtro anti-pollution y cuarentena), RF-15 (compras sugeridas por impacto en el margen), RF-16 (productos borrador sin receta), RF-17 (ABM de proveedores), RF-18 (calculadora de empaques mayoristas), RF-19 (historial de precios) y RF-20 (proveedor predeterminado).
* **Capacidades adicionales de `v1.0.0`:** reporte semanal en PDF por correo y descarga bajo demanda (ADR-009), alta y baja de colaboradores por invitación desde Perfil (ADR-008), documentación interactiva OpenAPI 3.1 en `/api/docs`, resolución de contradicciones entre costo manual y presentación predeterminada (ADR-011) y módulo opcional de ventas con ticket no fiscal, caja por turnos y ganancia real detrás del control de módulos por plan y por cuenta (ADR-010).
* **RNF:** RNF-01 (carga inicial < 2 s: **cumplido en caliente y parcial en frío**; ver evidencias y mejora pendiente en §7), RNF-02 (Mobile-First desde 360 px y accesibilidad AA), RNF-03 (autenticación JWT con Clerk), RNF-04 (recálculo reactivo en cliente y < 1 s en API), RNF-05 (validación con Zod), RNF-06 (errores HTTP uniformes `{"error": "..."}`), RNF-07 (compatibilidad Chrome, Firefox y Edge), RNF-08 (borrado seguro con `409 Conflict` y unidad fija en insumos en uso), RNF-09 (sanitización financiera server-side con `Cache-Control: private, no-store`), RNF-10 (alertas y reportes transaccionales por correo) y RNF-11 (PWA instalable con sesión persistente y memoria de contenedores acotada en la VPS).

#### Alcance de la cursada y Fase 2

| Capacidad | Alcance | Fuente |
| :---- | :---- | :---- |
| Insumos, productos en borrador, recetas y cálculo del margen en vivo | Cursada (Sprints 0 a 2) | SAD §6, ADR-004 |
| Panel de rentabilidad con semáforo y métricas sobre todo el catálogo | Cursada (Sprints 3 y 6) | SAD §6, especificación §6 |
| Roles `ADMIN` y `COLLABORATOR` con los datos financieros ocultos al colaborador | Cursada (Sprint 3) | ADR-007, especificación §8 |
| Proveedores, presentaciones y costo vigente desde la predeterminada | Cursada (Sprints 3 y 5) | ADR-005, especificación §4 |
| Ingesta de listas por correo, filtro de descarte y cuarentena | Cursada (Sprints 4 y 5) | ADR-005, especificación §5 |
| Recálculo en cascada y alerta de margen por correo | Cursada (Sprint 4) | SAD §2, especificación §6 |
| PWA instalable con sesión persistente | Cursada (Sprint 5) | ADR-006 |
| Invitar y dar de baja colaboradores desde Perfil | Cursada (Sprint 6) | ADR-008, especificación §8 |
| Compras inteligentes (Smart Purchasing, RF-15) | Cursada (Sprint 6) | SAD §6, especificación §7 |
| Reporte semanal de márgenes en PDF por correo y descarga desde la app | Cursada (Sprint 6) | SAD §2, §6, ADR-009 |
| Documentación interactiva de la API (Swagger / OpenAPI) | Cursada (Sprint 7) | SAD §6 |
| Auditoría Lighthouse a 360 px (RNF-01, RNF-02): Accesibilidad 100 y SEO 100; Rendimiento 85 en la portada y 67–68 en el Panel (medición del 01/12/2026, §7) | Cursada (Sprint 7); el Rendimiento > 90 del Panel queda como mejora (#514, v1.1) | SAD §6 |
| Módulo de ventas con ticket no fiscal, caja por turnos y ganancia real, detrás del control de módulos por plan y por cuenta (prendido en la cuenta Demo de staging y, desde la `v1.0.0`, en la de producción, por decisión del 27/11) | Cursada (Sprint 7) | ADR-010, especificación §13 |
| Compras sugeridas por impacto en el margen (sin calculadora de bultos ni pedido semanal) | Cursada (Sprint 7) | ADR-010, especificación §7 |
| Release `v1.0.0` | Cursada (Sprint 7) | SAD §6, `docs/runbook-release.md` |
| Monitor de disponibilidad de producción y staging | Fase 2 (v1.1) | SAD §2 |
| Stock de insumos descontado por receta desde las ventas, compras con pedido y reposición con cantidades | Fase 2 (v1.1) | ADR-010 |
| Planes pagos sobre el control de módulos (qué módulos trae cada plan) | Fase 2 (v1.2) | ADR-010 |
| Facturación electrónica de ARCA | Fase 2 (v1.3) | ADR-010, `docs/roadmap.md` |
| Permisos granulares y roles intermedios; invitar a otro `ADMIN` y cambiar roles | Fase 2 (v1.1) | ADR-007, ADR-008, `docs/roadmap.md` |
| Backoffice interno de cuentas, período de prueba y borrado de cuenta (mientras tanto, Concierge MVP) | Fase 2 (v1.2) | `docs/propuesta-proyecto.md` §13.1, ADR-008, `docs/roadmap.md` |
| Publicación en Google Play como Trusted Web Activity | Fase 2 (lanzamiento Android) | `docs/roadmap.md` |
| Moneda y cotización ARS/USD | Fase 2 (v1.3) | `docs/retrospectivas/acta-cierre-sprint-5.md` §5, `docs/roadmap.md` |
| Aviso al rechazar un precio en cuarentena | Fase 2 (propuesta) | ADR-005 |
| Starter pack por rubro, alta de insumo desde la receta, bandeja de códigos no mapeados, notificación en la app, Telegram y push, y vista de precios para el colaborador | Propuesta sin sprint: no comprometida en la cursada | especificación §11 |

---

### 2. Cómo levantar el proyecto

El repositorio tiene dos paquetes independientes, `backend/` (API) y `frontend/` (app web PWA instalable). Se levanta con Node.js 22 LTS (versión fijada en `.nvmrc`) y PostgreSQL 16.

| Entorno | App | API | Documentación OpenAPI | Uso |
| :--- | :--- | :--- | :--- | :--- |
| Local | `http://localhost:5173` | `http://localhost:3000/api` | `http://localhost:3000/api/docs` | Desarrollo |
| Staging | `https://dev.margenx.tech` | `https://api-dev.margenx.tech/api` | `https://api-dev.margenx.tech/api/docs` | Pruebas y evaluación con cuenta Demo |
| Producción | `https://margenx.tech` | `https://api.margenx.tech/api` | `https://api.margenx.tech/api/docs` | Comercios piloto y Demo |

**Opción A — DevContainer de VS Code (recomendada):** instalar Docker Desktop, VS Code y la extensión Dev Containers; clonar `https://github.com/dgimenezdeveloper/margenx.git`, abrir la carpeta y elegir **Dev Containers: Reopen in Container**. El script `.devcontainer/scripts/sync-dev-env.sh` alinea la versión de Node con `.nvmrc`, instala dependencias cuando cambia un lockfile, regenera el cliente Prisma y aplica migraciones pendientes sobre la base local automáticamente en cada apertura o cambio de rama.

**Opción B — Manual:**

```bash
# 1. Node de .nvmrc
nvm use

# 2. PostgreSQL 16
docker run --name margenx_postgres_dev -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=<tu_password_local> -e POSTGRES_DB=margenx_dev -p 5432:5432 -d postgres:16-alpine

# 3. Backend
cd backend && npm ci && cp .env.example .env
npx prisma migrate deploy
SEED_CONFIRM_TARGET=localhost:5432/margenx_dev npx prisma db seed
npm run dev            # API en http://localhost:3000/api y Swagger en http://localhost:3000/api/docs

# 4. Frontend, en otra consola
cd frontend && npm ci && cp .env.example .env
npm run dev            # App en http://localhost:5173
```

**Pruebas:** `npm test` y `npm run test:coverage` en cada paquete (Vitest, umbral mínimo del 90 % de líneas), `npm run test:e2e` en `frontend/` (Playwright + `@axe-core/playwright`) y `node infra/n8n/tests/<suite>-nodos.test.mjs` para los 4 workflows de n8n. La operación de la VPS está documentada en `docs/runbook-operacion.md`, `docs/runbook-backup.md`, `docs/runbook-ingesta.md` y `docs/runbook-release.md`.

**Costos de infraestructura:** lo único que se abona es la VPS Donweb (Cloud Server: 8 vCPU, 8 GB de RAM, 100 GB SSD) y el dominio `margenx.tech`. PostgreSQL, n8n, Gotenberg, Nginx, Docker, Clerk (plan Hobby), Brevo, Cloudflare Email Routing, Gmail, GitHub Actions y Docker Hub operan con software libre o planes gratuitos.

---

### 3. Variables de entorno

Cada paquete incluye su `.env.example`. Ningún secreto real reside en el repositorio.

**Backend (`backend/.env`)**

| Variable | Obligatoria | Descripción |
| :--- | :-: | :--- |
| `PORT` | No | Puerto de la API (por defecto `3000`). |
| `NODE_ENV` | No | `development` o `production`. |
| `DATABASE_URL` | Sí | Cadena de conexión a PostgreSQL utilizada por Prisma. |
| `CLERK_SECRET_KEY` | Sí | Clave secreta de Clerk para verificar tokens e invocar la Backend API (invitaciones y bajas). |
| `CLERK_JWT_KEY` | Sí | Clave pública PEM para verificación asimétrica de JWT de Clerk. |
| `INTERNAL_WEBHOOK_SECRET` | Sí, para integración n8n | Secreto compartido backend ↔ n8n (`x-margenx-webhook-secret`), validado con `crypto.timingSafeEqual`. |
| `N8N_MARGIN_ALERT_WEBHOOK_URL` | No | Webhook de n8n para alertas de margen mínimo (`margin-alert`). |
| `N8N_INVITATION_WEBHOOK_URL` | No | Webhook de n8n para envío de mails de invitación de colaboradores (`collaborator-invitation`). Sin ella, la invitación se crea en Clerk con `emailSent: false`. |
| `N8N_REPORT_PDF_WEBHOOK_URL` | No | Webhook de n8n para generar el PDF del reporte semanal bajo demanda (`report-pdf`). Sin ella, `GET /api/reports/weekly.pdf` responde `503`. |
| `APP_BASE_URL` | No | URL pública del frontend para los enlaces de alertas e invitaciones (`https://margenx.tech` o `https://dev.margenx.tech`). |
| `SEED_CONFIRM_TARGET` / `SEED_DEMO_CONFIRM` | Solo para seeds | Confirmación explícita del destino para `seed.ts` y `seed-demo.ts`. |
| `ALLOW_PRODUCTION_SEED` | Solo en producción | Habilita la ejecución controlada de seeds en producción (`npm run db:seed:prod`). |
| `SEED_DEMO_ADMIN_AUTH_ID` / `SEED_DEMO_COLAB_AUTH_ID` | Solo en producción | Identificadores de Clerk de producción para los usuarios de la cuenta Demo. |

**Frontend (`frontend/.env`)**

| Variable | Obligatoria | Descripción |
| :--- | :-: | :--- |
| `VITE_API_URL` | Sí | URL base de la API (local: `http://localhost:3000/api`). |
| `VITE_CLERK_PUBLISHABLE_KEY` | Sí | Clave pública de Clerk para el cliente React. |
| `VITE_INACTIVITY_TIMEOUT_MS` | No | Tiempo de inactividad en navegador común antes de cerrar sesión (por defecto `1800000` ms = 30 min; no aplica a la PWA instalada, regida por ADR-006). |

**Infraestructura VPS y n8n (`infra/vps/.env.example` y `infra/vps/docker-compose.prod.yml`)**

Además de las credenciales de PostgreSQL (`POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB_PROD`, `POSTGRES_DB_DEV`), claves de Clerk separadas por entorno (`*_PROD`, `*_DEV`), IMAP (`IMAP_HOST`, `IMAP_PORT`, `IMAP_USER`, `IMAP_PASSWORD`, `IMAP_SECURE`) y webhooks de Discord (`DISCORD_WEBHOOK_URL`, `DISCORD_ALERT_WEBHOOK_URL`), la capa de automatización en `n8n` incorpora:

| Variable | Valor por defecto en Compose | Descripción |
| :--- | :--- | :--- |
| `GOTENBERG_URL` | `http://gotenberg:3000` | URL interna del servicio Gotenberg para convertir HTML A4 a PDF (ADR-009). |
| `MARGENX_INTERNAL_API_URL` | `http://backend-prod:3000` | URL interna del backend de producción para consumir `/api/internal/reports/*` sin atravesar Nginx. |
| `MARGENX_INTERNAL_DEV_API_URL` | `http://backend-dev:3000` | URL interna del backend de staging para ejecuciones manuales del reporte semanal en n8n. |

---

### 4. Endpoints de la API y Swagger / OpenAPI

La API expone sus contratos completos en **Swagger UI** ([`/api/docs`](https://api.margenx.tech/api/docs)) y en formato **OpenAPI 3.1 JSON** ([`/api/docs/openapi.json`](https://api.margenx.tech/api/docs/openapi.json)), generados desde `backend/openapi/openapi.yaml` y validados automáticamente contra el árbol de rutas de Express (`backend/src/docs/routeInspector.ts`). El contrato detallado y ejemplos de error se encuentran en `docs/api.md`.

Salvo `/api/health`, `/api/docs*` y las rutas satélite autenticadas por `x-margenx-webhook-secret`, todos los endpoints exigen `Authorization: Bearer <token de Clerk>` y aíslan la consulta por `req.user.accountId`.

| Método | Ruta | Rol / Auth | Para qué |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/health` | Pública | Estado de vida de la API. |
| `GET` | `/api/docs` · `/api/docs/openapi.json` | Pública | Documentación interactiva Swagger UI y contrato OpenAPI 3.1 en JSON. |
| `GET` | `/api/auth/me` | Con sesión | Usuario autenticado, rol, datos de cuenta y módulos habilitados (`features`). |
| `PATCH` | `/api/auth/account/margin` | Admin | Margen mínimo global sugerido de la cuenta. |
| `POST` · `GET` | `/api/auth/invitations` | Admin | Invitar colaborador por mail vía Clerk + n8n y listar invitaciones pendientes (ADR-008). |
| `DELETE` | `/api/auth/invitations/:id` | Admin | Revocar una invitación pendiente en Clerk. |
| `GET` · `DELETE` | `/api/auth/users` · `/api/auth/users/:id` | Admin | Listar miembros activos y dar de baja colaboradores en Clerk y PostgreSQL. |
| `GET` | `/api/dashboard/metrics` | Admin | Buckets de salud del catálogo, productos en riesgo y margen mediano. |
| `GET` | `/api/ingredients` | Admin y colab. | Listado paginado con `search` (búsqueda sin tildes ni mayúsculas) y ordenamiento; sanitizado para colaborador. |
| `GET` | `/api/ingredients/:id` | Admin y colab. | Detalle de insumo y sus presentaciones; sanitizado para colaborador. |
| `GET` | `/api/ingredients/:id/history` | Admin | Historial cronológico de variaciones de costo (`PriceHistory`). |
| `GET` | `/api/ingredients/:id/products` | Admin | Productos paginados cuya receta usa el insumo, con cantidad, métricas y `marginStatus`. |
| `POST` | `/api/ingredients` | Admin | Crear un insumo. |
| `POST` | `/api/ingredients/bulk` | Admin | Carga masiva por planilla (hasta 500 filas en una transacción; `413` si excede el tope). |
| `PUT` | `/api/ingredients/:id` | Admin | Editar insumo con guarda *Zero-Variation*, bloqueo de unidad en uso (`409`), resolución de presentación predeterminada (`defaultPresentationAction`, ADR-011), recálculo en cascada y alerta. |
| `DELETE` | `/api/ingredients/:id` | Admin | Borrar insumo (`409 Conflict` si integra recetas activas). |
| `GET` | `/api/products` | Admin y colab. | Listado paginado con `search` (sin tildes ni mayúsculas); para colaborador filtra solo productos con receta y `salePrice > 0`. |
| `GET` | `/api/products/:id` | Admin y colab. | Detalle de producto y receta; colaborador recibe `404` en borradores y sin costos/cantidades. |
| `POST` · `PUT` · `DELETE` | `/api/products` · `/api/products/:id` | Admin | Crear, editar y borrar productos y recetas. |
| `GET` · `POST` | `/api/suppliers` | Admin | Listar proveedores (con contadores de insumos y cuarentena) y crear proveedor. |
| `GET` · `PUT` · `DELETE` | `/api/suppliers/:id` | Admin | Ver proveedor (con paginación y `search` opcional de presentaciones), editar y dar de baja. |
| `POST` | `/api/suppliers/:id/ingredients` | Admin | Crear o actualizar (upsert) presentación mayorista, código SKU y proveedor predeterminado. |
| `DELETE` | `/api/suppliers/:id/ingredients/:ingredientId` | Admin | Quitar presentación (`409` si es predeterminada y existen alternativas). |
| `GET` | `/api/suppliers/quarantine` | Admin | Precios retenidos en cuarentena. |
| `POST` | `/api/suppliers/quarantine/:id/release` · `/reject` | Admin | Liberar (aplicar y recalcular) o rechazar un precio retenido. |
| `GET` | `/api/purchasing/suggestions` | Admin | Comparativa de ahorro por insumo y por proveedor (excluye inactivos y cuarentena). |
| `GET` | `/api/purchasing/margin-impact` | Admin | Impacto proyectado en el margen por insumo al elegir alternativas más baratas. |
| `GET` | `/api/purchasing/margin-impact/:ingredientId` | Admin | Proyección de impacto para una presentación específica (`?supplierIngredientId=...`). |
| `POST` | `/api/purchasing/order-preview` | Admin | *(Deprecado en `v1.0.0`, ADR-010)* Previsualización de pedido por bultos. |
| `GET` | `/api/reports/weekly` | Admin | Reporte semanal de márgenes en JSON (incluye sección `sales` si el módulo está activo). |
| `GET` | `/api/reports/weekly.pdf` | Admin | Descarga del reporte semanal en PDF generado vía n8n + Gotenberg (`503` si falla). |
| `GET` | `/api/internal/reports/accounts` | Secreto n8n | *(Uso interno Docker, denegado en Nginx)* Cuentas activas y `ownerEmail` para el cron semanal. |
| `GET` | `/api/internal/reports/weekly/:slug` | Secreto n8n | *(Uso interno Docker, denegado en Nginx)* Reporte semanal calculado por slug de comercio. |
| `POST` | `/api/webhooks/supplier-prices` | Secreto n8n | Ingesta masiva de listas de precios (límite `5 MB` / 5.000 ítems, filtro anti-pollution y cuarentena). |
| `POST` · `GET` | `/api/sales` · `/api/sales/summary` · `/api/sales/:id` · `/api/sales/:id/void` | Módulo `sales` | Registro de ventas con ticket no fiscal, historial, ganancia real (`ADMIN`) y anulación con turno abierto (`404` si el módulo está apagado, ADR-010). |
| `POST` · `GET` | `/api/cash-shifts/open` · `/current` · `/` · `/:id` · `/:id/close` | Módulo `sales` | Apertura, consulta, historial y cierre con arqueo por medio de pago (`404` si el módulo está apagado, ADR-010). |

---

### 5. Modelo de datos y migraciones (`v1.0.0`)

* **Esquema vigente (`backend/prisma/schema.prisma`):** **12 modelos** (`Account`, `User`, `Ingredient`, `Supplier`, `SupplierIngredient`, `PriceHistory`, `Product`, `ProductIngredient`, `AccountFeature`, `CashShift`, `Sale`, `SaleItem`) y **18 migraciones** versionadas en `backend/prisma/migrations/`.
* **Migraciones incorporadas tras `v0.6.0` (migraciones 15 a 18):**
  15. `20261111120000_unify_ingredient_unit_u`: unifica la unidad de medida a `'u'` en `Ingredient` y `SupplierIngredient`.
  16. `20261111180000_add_search_name_to_ingredient_and_product`: agrega la columna `searchName`, normaliza datos existentes sin tildes ni mayúsculas e indexa `(accountId, searchName)`.
  17. `20261122135422_add_sales_module_and_account_features`: agrega `AccountFeature`, `CashShift`, `Sale`, `SaleItem`, enumeraciones e índice parcial único `CashShift_accountId_open_key` (`WHERE "status" = 'OPEN'`).
  18. `20261127130811_add_unique_default_supplier_ingredient`: sanea duplicados previos y agrega el índice parcial único `SupplierIngredient_ingredientId_default_key` (`WHERE "isDefault" = true`).
* **Reglas de integridad clave:** unicidad case-insensitive por cuenta `(accountId, lower(name))` en `Ingredient`, `Product` y `Supplier`; aritmética decimal exacta con `Prisma.Decimal` y redondeo `ROUND_HALF_UP` (ADR-004); costo vigente tomado de la presentación predeterminada con protección de cuarentena (ADR-005) y resolución explícita ante ediciones manuales (ADR-011).

---

### 6. Arquitectura, despliegue y satélite n8n + Gotenberg

* **Topología en la VPS (`infra/vps/docker-compose.prod.yml`):** todos los contenedores comparten la red interna `margenx_network` detrás de Nginx Host con SSL (Let's Encrypt). PostgreSQL 16 (`1024M`) solo escucha en `127.0.0.1:5435`; los servicios `backend-prod`/`backend-dev` (`512M` c/u) y `frontend-prod`/`frontend-dev` (`128M` c/u) se despliegan como imágenes inmutables desde Docker Hub vía GitHub Actions (`deploy.yml`).
* **Conversión HTML → PDF con Gotenberg (`gotenberg/gotenberg:8.40.0`):** corre como contenedor aislado (`margenx_gotenberg`, límite `512M`, reserva `128M`), **sin puertos expuestos** y con acceso restringido únicamente a la red Docker interna. Arranca Chromium bajo demanda (`--chromium-auto-start=false`), lo apaga tras 60 s sin uso (`--chromium-idle-shutdown-timeout=60s`), limita la concurrencia (`--chromium-max-concurrency=2`), deshabilita JavaScript (`--chromium-disable-javascript=true`) y restringe la lectura de archivos (`--chromium-allow-list=^file:///tmp/.*`), elevando el techo total del stack a ~3,8 GB sobre los 8 GB de RAM del servidor.
* **4 workflows activos en n8n (`1024M`, heap `768M`):**
  1. `alertas-margen.json`: alerta inmediata por correo ante cruce de margen mínimo.
  2. `ingesta-listas.json`: ingesta desatendida IMAP de listas de precios (`.xlsx`, `.xls`, `.csv`) y resumen al dueño.
  3. `invitacion-colaborador.json`: correo de invitación en español con marca MargenX y validación estricta de enlaces de Clerk (ADR-008).
  4. `reporte-semanal.json`: cron semanal (lunes 08:00 hs ART, solo producción) y webhook `report-pdf` (descarga bajo demanda), consumiendo `/api/internal/reports/*` por red interna y convirtiendo la plantilla A4 `mxDocumentoA4` mediante Gotenberg (ADR-009).
* **Decisiones arquitectónicas consolidadas:** ADR-001 a ADR-011 (`docs/adr/`), destacando **ADR-008** (alta de colaboradores por invitación de Clerk con `publicMetadata: { accountId, role: 'COLLABORATOR' }`, alta en PostgreSQL en el primer inicio de sesión vía `invitedUserProvisioning.ts`, revocación y baja sincronizada con Clerk), **ADR-009** (reporte semanal PDF en n8n + Gotenberg), **ADR-010** (módulo de ventas y control de módulos) y **ADR-011** (costo manual con presentación predeterminada).

---

### 7. Calidad, cobertura y evidencias de rendimiento (RNF-01)

* **Pruebas automatizadas en `v1.0.0` (`docs/qa/reporte-calidad-final.md`):**
  * **Backend (Vitest):** 676 pruebas en entorno local (679 en CI con PostgreSQL efímero), **94,77 %** de cobertura de líneas.
  * **Frontend (Vitest):** 1.097 pruebas, **98,71 %** de cobertura de líneas.
  * **Playwright E2E (CI):** 56 de 56 pruebas en verde (incluidos los 20 casos de accesibilidad automatizada con `@axe-core/playwright`, con 0 violaciones).
  * **n8n:** las 4 suites de nodos (`ingesta`, `alertas`, `invitacion`, `reporte`) en verde.
  * **Postman / Newman:** **13 de 13 colecciones** ejecutadas con **0 fallas** (`docs/qa/evidencias/399/00-resumen.md`).
* **Evidencias de rendimiento (RNF-01):**
  * **Medición RNF-01 en staging (`dev.margenx.tech`, 28/11/2026, 20 Mbps / 5 Mbps / 40 ms y CPU 4×, `docs/qa/evidencias/399/16-rnf01-lcp.json`):** en navegación **en caliente** (con *service worker* y caché activos), **12 de 12 mediciones (100 %)** quedaron por debajo de 2 s (LCP entre **912 ms y 1.644 ms**). En navegación **en frío** (primera visita sin caché), 9 de 28 mediciones bajaron de 2 s (portada en 1.516–1.664 ms; vistas autenticadas entre 1.672 ms y 2.876 ms con picos de 5.724–6.952 ms en `/insumos`, `/compras` y `/ventas` al aguardar Clerk y la API), registrado como mejora no bloqueante para `v1.1` en `docs/qa/reporte-calidad-final.md` §6.
  * **Auditoría Lighthouse a 360 px (`docs/qa/reporte-calidad-sprint7.md` §3):** reducción del 42 % en el JS inicial (de 346 KB a ~200 KB gzip mediante `lazyPage.tsx`), **100/100 en Accessibility** en todas las pantallas públicas y autenticadas medidas, **96/100 en Best Practices** en producción (`clerk.margenx.tech` de primera parte; 77 en staging/local por cookie de terceros de `accounts.dev`) y **100/100 en SEO** en producción/local.
  * **Lighthouse en producción (01/12/2026, modo celular con red 4G lenta simulada, ventana de incógnito sin extensiones, 3 corridas por pantalla, cuenta Demo):**
    * **Portada (`/`):** Rendimiento **85** en las 3 corridas; FCP 2,4 s, LCP 3,8–3,9 s, TBT 70–90 ms y CLS 0.
    * **Panel (`/dashboard`):** Rendimiento **67–68**; FCP 2,3–2,4 s, LCP 5,5–5,7 s, TBT 100–130 ms y **CLS 0,173**. Casi todo el desplazamiento (0,172) lo produce el histograma de salud financiera, cuyo esqueleto de carga es más bajo que el gráfico final: corrección en #514. El LCP del Panel es el costo de validar la sesión de Clerk antes de pintar la pantalla; su mejora (carga anticipada y división del código) queda para la v1.1.
    * Las mediciones hechas con extensiones del navegador activas (gestor de contraseñas) daban 34 a 80 y no son representativas: Lighthouse lo advierte en el propio reporte.
  * **Búsqueda en catálogo de volumen (`docs/qa/evidencias/444/01-medicion-staging-2026-11-23.json`):** sobre 225 insumos y 343 productos de la cuenta Demo en staging, la mediana total fue de **57,1 ms** para `GET /api/ingredients?search=harina` y **55,9 ms** para `GET /api/products?search=budin` (~3 ms adicionales frente al pedido sin búsqueda, muy por debajo del límite de 300 ms).