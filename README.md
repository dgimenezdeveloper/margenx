# 📊 MargenX — Control de Márgenes en Tiempo Real / Real-Time Profit Margin SaaS

[![CI/CD Pipeline](https://img.shields.io/github/actions/workflow/status/dgimenezdeveloper/margenx/ci.yml?branch=develop&label=CI%20Pipeline&logo=githubactions&logoColor=white)](#)
[![Deployment](https://img.shields.io/badge/CD%20Deploy-VPS%20Linux%20%7C%20Docker%20Hub-2496ED?logo=docker&logoColor=white)](#)
[![Stack](https://img.shields.io/badge/Stack-React%2019%20%7C%20Express%205%20%7C%20Prisma%206%20%7C%20PostgreSQL%2016-blue)](#)
[![Automation](https://img.shields.io/badge/Automation-n8n%20Webhooks%20%7C%20IMAP-FF6D5A?logo=n8n&logoColor=white)](#)
[![Testing](https://img.shields.io/badge/Testing-Playwright%20E2E%20%7C%20Vitest%20%7C%20Postman-darkgreen?logo=playwright&logoColor=white)](#)
[![Figma](https://img.shields.io/badge/UI%2FUX-Figma%20Interactive%20Prototype-F24E1E?logo=figma&logoColor=white)](https://www.figma.com/proto/VP7NOtPGVwSCPZex5wYpmZ/Margen-X?node-id=0-1&t=AkoTRJ9OMR8ePuRU-1)

> Aplicación web multiempresa para comercios gastronómicos, manufactura artesanal y química. Calcula el margen de ganancia real por producto ante la variación de costos de materias primas, con recálculo en cascada, alertas automáticas vía n8n y aislamiento estricto multi-tenant.
>
> 🌐 **Navegación rápida / Quick Navigation:** [English Documentation](#-english-documentation) | [Documentación en Español](#-documentación-en-español)
>
> 🚀 **Versión / Release:** v1.0.0 (28/11/2026) · Producción: <https://margenx.tech> · Staging: <https://dev.margenx.tech> · API: <https://api.margenx.tech/api/docs> · Cambios: [CHANGELOG](CHANGELOG.md)

---

## 🌐 English Documentation

### 1. Executive Summary & Business Problem
In high-inflation economies, small and medium manufacturing enterprises (bakeries, food trucks, craft manufacturers, cleaning product packagers) calculate product costs once on static spreadsheets and rarely update them. 

When a raw material increases in price (e.g., flour, beef, chemicals, containers), selling prices remain outdated. Consequently, profit margins shrink silently, leading businesses to operate at a loss without realizing it.

**MargenX** solves this problem through:
- **Cascading Recalculation:** Updating an ingredient's cost triggers an automated database transaction that recalculates the total cost and gross profit margin of every finished good using that ingredient across the entire catalog.
- **Visual & Automated Alerts:** Immediate traffic-light badges on the dashboard and asynchronous alerts via **n8n** (Email / Telegram) when a product falls below the target margin threshold.
- **Zero-Click Supplier Ingestion:** Business owners forward supplier price lists (Excel/CSV) to a virtual inbox (`precios-<slug>@margenx.tech`). The system updates mapped items and discards unmapped rows (anti-pollution catalog protection).

---

### 2. UI/UX Design & Figma Prototype
To ensure an intuitive user experience and validate recipe creation flows prior to code implementation, the interface was designed from the ground up under a **Mobile-First (360px)** strategy.

🔗 **[View Interactive Figma Prototype](https://www.figma.com/proto/VP7NOtPGVwSCPZex5wYpmZ/Margen-X?node-id=0-1&t=AkoTRJ9OMR8ePuRU-1)**

The application is structured into eight core operational modules:
1. **Authentication & Onboarding (`/login`):** Streamlined sign-in with delegated identity management, Clerk invitation acceptance, and multi-tenant domain isolation.
2. **Main Dashboard (`/dashboard`):** Real-time financial summary displaying monitored catalog health buckets, median profitability, risk alerts, real profit card (when `sales` is enabled), and on-demand weekly PDF report download.
3. **Pantry & Supply Management (`/insumos`):** Responsive inventory catalog with live unit cost tracking, accent-insensitive search (`searchName`), bulk spreadsheet import, product usage traceability (`/api/ingredients/:id/products`), and inline modal creation.
4. **Products & Recipes (`/productos`, `/productos/nuevo`, `/productos/:id`):** Bill of Materials (BOM) constructor with dynamic supply row additions, g/ml conversion, and interactive pricing simulator (+5%, +10%, target margin).
5. **Suppliers, Margin Impact & Quarantine (`/proveedores`, `/proveedores/:id`, `/proveedores/cuarentena`, `/compras`):** Wholesale vendor management with paginated presentations, price anomaly quarantine tray, and margin impact analysis across alternative suppliers.
6. **Team Management (`/perfil`):** Collaborator invitation workflow via Clerk + n8n (`ADR-008`), pending invitation revocation, and synchronized user offboarding.
7. **Sales & Cash Shifts (`/ventas`, optional per account):** Non-fiscal receipt checkout, open/close cash shifts with payment-method reconciliation, and real profit tracking (`ADR-010`).
8. **Interactive OpenAPI / Swagger Documentation (`/api/docs`):** Live API explorer powered by OpenAPI 3.1 (`backend/openapi/openapi.yaml`), enabling authenticated JWT execution and raw contract retrieval (`/api/docs/openapi.json`).

---

### 3. Agile Leadership, Product Management & DevOps Case Study

> **Author's Role:** Darío Giménez — **Scrum Master, Product Manager, DevOps & Automation Architect**  
> **Team:** 4 Software Engineers (UNaB - PPS Supervised Professional Practice Program).  
> **Pilot Clients:** Real-world validation with *Panadería Central* (Gastronomy) and *Química GyJ* (Chemical packager).

#### Agile Project Management & Team Leadership
- **Scrum Framework:** Facilitated 8 sprints (Sprint 0 to Sprint 7), leading daily standups (Discord, 10:00 hs), backlog grooming, and sprint retrospectives (`docs/retrospectivas/`).
- **Automated Kanban Board:** Authored `.github/workflows/auto-move-issues.yml`, connecting GitHub Actions to GitHub Projects v2 via GraphQL. Issues move automatically across stages: `BACKLOG → TO DO → IN PROGRESS → IN REVIEW → QA APPROVED → DONE`.
- **Definition of Done (DoD):** Enforced mandatory peer reviews, zero linter warnings, strict TypeScript typing, Gherkin acceptance criteria verification, and mobile-first 360px validation.
- **Progressive Complexity Strategy:** Decoupled ingredients from mandatory suppliers on Day 1, allowing draft "Uncosted" products (`cost = 0, margin = 0`) to prevent blocking commercial onboarding.

#### DevOps, Cloud Infrastructure & Automation
- **Standardized DevContainers:** Configured Dockerized VS Code environments (Node.js 22 LTS, TypeScript, PostgreSQL 16) ensuring zero configuration drift between Windows, macOS, and Linux.
- **Production VPS Deployment:** Configured a dedicated Ubuntu VPS hosting persistent PostgreSQL 16 (port 5435), n8n orchestrator (port 5678), Docker Compose, and Nginx reverse proxy with SSL certificates.
- **CI/CD Pipelines:**
  - `ci.yml`: Automated GitHub Actions pipeline on Node.js 22 LTS: backend build, migrations on an ephemeral PostgreSQL 16 and Vitest with a 90% coverage gate (including the PostgreSQL integration test), frontend ESLint, Vite build and Vitest with a 90% coverage gate, n8n node tests, production `npm audit`, and the Playwright E2E suite, with Discord failure alerts. Dependabot opens weekly grouped minor/patch update PRs; npm major versions are planned as issues.
  - `deploy.yml`: Automated continuous deployment building Docker Hub images, executing SSH deployment to VPS, running `prisma migrate deploy`, and notifying success/failure to team channels.
- **Satellite Automation with n8n:** Offloaded heavy reporting and email delivery to a self-hosted n8n instance via HTTP webhooks, ensuring n8n never directly writes to production PostgreSQL.

---

### 4. Technical Architecture & Core Data Model

#### Tech Stack
- **Frontend:** React 19, TypeScript, Vite, Tailwind CSS v4, React Router v7, Zustand, React Hook Form, Zod, Base UI, Lucide Icons.
- **Backend:** Node.js 22 LTS, Express 5, TypeScript, Prisma ORM 6.
- **Database:** PostgreSQL 16 (strict multi-tenant partitioning by `accountId`).
- **Identity & RBAC:** Clerk (asymmetric JWT verification; `ADMIN` with full financial visibility vs. `COLLABORATOR` with sanitized operational access).
- **Automation & Alerts:** n8n (self-hosted), Cloudflare Email Routing Catch-All, Discord Webhooks.
- **Quality Assurance:** Playwright (E2E), Vitest (Unit testing), Postman / Newman (API integration).

#### Relational Schema Overview (12 models · 18 Prisma migrations)
- `Account`: Multi-tenant business account with unique routing slug, default target margin, and subscription plan.
- `User`: Team operators linked to Clerk `authProviderId` with assigned role (`ADMIN` or `COLLABORATOR`), provisioned on first login for invited collaborators (`ADR-008`).
- `Ingredient`: Raw materials with internal unit (`kg`, `l`, `u`), normalized `searchName`, and current cost.
- `Supplier`: Wholesale vendor for an account's ingredients.
- `SupplierIngredient`: Wholesale presentation (`packageSize`, `packageUnit`, `packagePrice`, optional `supplierCode`, single `isDefault` per ingredient enforced by partial unique index) and price quarantine fields (`isQuarantined`, `pendingPackagePrice`).
- `PriceHistory`: Immutable audit trail of ingredient unit cost variations (`oldCost`, `newCost`, `changedAt`).
- `Product` & `ProductIngredient`: Finished goods (supporting drafts without recipes) and recipe lines with normalized `searchName` and `Prisma.Decimal` margin metrics.
- `AccountFeature`, `CashShift`, `Sale` & `SaleItem`: Per-account feature toggles and optional POS module (cash shifts, correlative non-fiscal tickets, and frozen unit costs/margins for real profit reporting, `ADR-010`).

**Role-based visibility:** `/insumos` and `/proveedores/cuarentena` redirect `COLLABORATOR` sessions to `/productos` outright. On the screens a `COLLABORATOR` *can* reach (`/productos`, `/dashboard`, `/perfil`), every financial field is stripped from both the API response and the UI — cost, margin amount/percent, and recipe quantities are invisible, not merely hidden with CSS.

---

### 5. Local Setup & Quick Start

#### Option A: Automated DevContainers (Recommended)
1. Install [Docker Desktop](https://www.docker.com/products/docker-desktop/) (WSL2 enabled on Windows) and [VS Code](https://code.visualstudio.com/).
2. Install the **Dev Containers** extension in VS Code.
3. Clone the repository and open it:
   ```bash
   git clone https://github.com/dgimenezdeveloper/margenx.git
   cd margenx
   code .
   ```
4. Press `F1` and select **"Dev Containers: Reopen in Container"**. All services, Node dependencies, and database containers will initialize automatically.
5. Copy `backend/.env.example` to `backend/.env` (and `frontend/.env.example` to `frontend/.env`) with your keys. From then on the environment keeps itself in sync: every time VS Code or Cursor attaches to the container, and on every branch switch or `git pull`, `.devcontainer/scripts/sync-dev-env.sh` aligns Node with `.nvmrc`, runs `npm ci` only when a lockfile changed, regenerates the Prisma client and applies pending migrations to the **local** database (never the seed). Details in "Entorno sincronizado" below.

#### Option B: Manual Local Setup
```bash
# 1. Start PostgreSQL 16 in Docker
docker run --name margenx_postgres_dev -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=<tu_password_local> -e POSTGRES_DB=margenx_dev -p 5432:5432 -d postgres:16-alpine

# 2. Setup & Run Backend
cd backend
npm install
cp .env.example .env
npx prisma migrate dev
export SEED_CONFIRM_TARGET="localhost:5432/margenx_dev"
npx prisma db seed
npm run dev

# 3. Setup & Run Frontend (in another terminal)
cd ../frontend
npm install
cp .env.example .env
npm run dev
```

Seeding staging or production on the VPS (pilot accounts and the Demo account): see `docs/runbook-operacion.md`.

---

### 6. Project Team & Academic Context
Developed as part of the **Supervised Professional Practice (PPS)** — *University Degree in Software Development* (Universidad Nacional Guillermo Brown - UNaB):

- **Darío Giménez** — *Scrum Master, Product Manager, DevOps & Automation Architect*  
  [GitHub](https://github.com/dgimenezdeveloper) • [LinkedIn](https://www.linkedin.com/in/daseg/)
- **Mauricio Barreras** — *Lead Backend & Data Architect*  
  [GitHub](https://github.com/Mau-bar-iva) • [LinkedIn](https://www.linkedin.com/in/mauricio-barreras-235b8128a/)
- **Federico Paál** — *Lead Frontend & Mobile-First UX/UI*  
  [GitHub](https://github.com/FedericoPaal) • [LinkedIn](https://www.linkedin.com/in/federico-paal/)
- **Leandro Herrera** — *QA Engineer & Client Liaison*  
  [GitHub](https://github.com/LeanHerrera97)

---

## 🇪🇸 Documentación en Español

### 1. Resumen Ejecutivo y Problema del Negocio
En economías con alta inflación, las PyMEs y microemprendimientos de elaboración (panaderías, fábricas de pastas, productos químicos de limpieza, talleres artesanales) calculan sus costos una sola vez en planillas estáticas y rara vez los actualizan.

Cuando sube el costo de una materia prima (harina, carne, cloro, envases), los precios de venta permanecen desactualizados. En consecuencia, el margen de ganancia se reduce progresivamente, llevando a vender a pérdida o a operar a margen ciego sin que el dueño lo note.

**MargenX** resuelve este problema mediante:
- **Recálculo en Cascada:** La modificación del costo de un insumo actualiza de forma transaccional el costo total de receta y el margen porcentual de todos los productos vinculados en el catálogo.
- **Alertas Visuales y Automatizadas:** Semáforo de rentabilidad en el panel principal y notificaciones inmediatas por email o Telegram vía **n8n** ante quiebres del umbral mínimo de rentabilidad.
- **Ingesta Desatendida "Zero-Click":** El dueño reenvía listas mayoristas en Excel/CSV a una casilla virtual (`precios-<slug>@margenx.tech`). El sistema actualiza los códigos equivalentes y descarta automáticamente los miles de artículos que el negocio no consume (filtro anti-polución).

---

### 2. Diseño UI/UX y Prototipo en Figma
Para garantizar una experiencia visual clara y validar los flujos de carga antes del desarrollo, la interfaz fue diseñada bajo un enfoque **Mobile-First (360px)**.

🔗 **[Ver Prototipo Interactivo en Figma](https://www.figma.com/proto/VP7NOtPGVwSCPZex5wYpmZ/Margen-X?node-id=0-1&t=AkoTRJ9OMR8ePuRU-1)**

Módulos principales del sistema:
1. **Login y Acceso (`/login`):** Inicio de sesión con autenticación delegada, aceptación de invitaciones de colaboradores y aislamiento multiempresa.
2. **Dashboard Principal (`/dashboard`):** Resumen de rentabilidad en tiempo real sobre todo el catálogo con estados unificados (*Borrador*, *Pérdida*, *En riesgo*, *En objetivo*, *Superávit*), margen mediano, ganancia real (con módulo `sales`) y descarga del reporte semanal en PDF.
3. **Insumos (`/insumos`):** Gestión de materias primas con búsqueda sin tildes (`searchName`), unidades estandarizadas (`kg`, `l`, `u`), carga masiva por planilla, trazabilidad de uso en recetas (`/api/ingredients/:id/products`) y resolución de costo manual frente a presentación predeterminada (`ADR-011`).
4. **Productos y Recetas (`/productos`, `/productos/nuevo`, `/productos/:id`):** Ficha técnica con selector dinámico de ingredientes, conversión de unidades (`gr`/`ml`) y simulador interactivo de precios.
5. **Proveedores, Cuarentena e Impacto en el Margen (`/proveedores`, `/proveedores/:id`, `/proveedores/cuarentena`, `/compras`):** Gestión de proveedores mayoristas con presentaciones paginadas, bandeja de revisión de anomalías y análisis de impacto en margen al cambiar de proveedor.
6. **Colaboradores (`/perfil`):** Alta de colaboradores por invitación vía Clerk y n8n (`ADR-008`), copia de enlace, revocación y baja sincronizada.
7. **Ventas y Turnos de Caja (`/ventas`, opcional por cuenta):** Venta rápida con ticket no fiscal, arqueo por medio de pago y ganancia real con costo congelado (`ADR-010`).
8. **Documentación Interactiva Swagger / OpenAPI (`/api/docs`):** Explorador navegable de la API REST bajo especificación OpenAPI 3.1 (`backend/openapi/openapi.yaml`), con autorización Bearer JWT y descarga JSON (`/api/docs/openapi.json`).

---

### 3. Caso de Estudio: Liderazgo Ágil, Gestión de Producto y DevOps

> **Rol:** Darío Giménez — **Scrum Master, Product Manager, Ingeniero DevOps y Automatización**  
> **Equipo:** 4 Desarrolladores (UNaB - PPS Prácticas Profesionales Supervisadas).  
> **Comercios Piloto:** Validación con *Panadería Central* (Gastronomía) y *Química GyJ* (Manufactura química).

#### Gestión Ágil y Liderazgo de Equipo
- **Marco Scrum:** Planificación y facilitación de 8 sprints (Sprint 0 al 7), de 2 semanas salvo el Sprint 3, que duró una, standups diarias a las 10:00 hs por Discord y actas de retrospectiva (`docs/retrospectivas/`).
- **Tablero Kanban Automatizado con GraphQL:** Implementación del workflow `.github/workflows/auto-move-issues.yml` que sincroniza GitHub Projects v2 según los eventos de Git: `BACKLOG → TO DO → IN PROGRESS → IN REVIEW → QA APPROVED → DONE`.
- **Definition of Done (DoD):** Criterios rigurosos de cierre que exigen aprobación por pares (Peer Review), tipado TypeScript estricto sin `any`, verificación Gherkin, compatibilidad mobile en 360px y aprobación de QA.
- **Estrategia de Complejidad Progresiva:** Desacoplamiento de insumos y proveedores para permitir productos en borrador "Sin Costear" (`cost = 0, margin = 0`), evitando trabas en el onboarding inicial.

#### DevOps, Infraestructura y Automatización
- **DevContainers Estandarizados:** Configuración de contenedores en VS Code (Node 22 LTS, TypeScript, PostgreSQL 16 local) para que cualquier integrante levante el stack en menos de 10 minutos sin discrepancias de entorno.
- **Infraestructura en VPS Linux:** Despliegue en servidor propio Ubuntu con PostgreSQL 16 persistente (puerto 5435), n8n (puerto 5678), red aislada en Docker Compose y Nginx con certificados SSL.
- **Pipelines de CI/CD:**
  - `ci.yml`: Integración continua sobre Node.js 22 LTS: build del backend, migraciones sobre un PostgreSQL 16 efímero y Vitest con umbral de cobertura del 90 % (incluida la prueba de integración contra PostgreSQL), ESLint, build y Vitest del frontend (con umbral de cobertura del 90 %), prueba de los nodos de n8n, `npm audit` de producción y suite E2E de Playwright, con alertas en Discord. Los checks obligatorios para mergear están en `docs/politica-proteccion-main.md`. Dependabot abre cada semana PRs agrupados de versiones menores y parches hacia `develop`; las versiones mayores de npm se planifican como issue propia y sus PRs no pasan por el tablero.
  - `deploy.yml`: Despliegue continuo hacia Staging (`dev.margenx.tech`) y Producción (`margenx.tech`) mediante Docker Hub, conexión SSH a VPS y ejecución de migraciones automáticas (`prisma migrate deploy`).
- **Automatización Satélite con n8n:** Desacoplamiento de reportes PDF y correos transaccionales en n8n mediante webhooks HTTP, preservando la regla: *n8n nunca escribe directamente en la base de datos de producción.*

---

### 4. Arquitectura Técnica y Modelo de Datos

#### Stack Tecnológico
- **Frontend:** React 19, TypeScript, Vite, Tailwind CSS v4, React Router v7, Zustand, React Hook Form, Zod, Base UI, Lucide Icons.
- **Backend:** Node.js 22 LTS, Express 5, TypeScript, Prisma ORM 6.
- **Base de Datos:** PostgreSQL 16 (particionamiento multiempresa por `accountId`).
- **Autenticación:** Clerk (JWT asimétrico con roles `ADMIN` y `COLLABORATOR`).
- **Automatización:** n8n, Cloudflare Email Routing Catch-All, Webhooks Discord.
- **Testing:** Playwright (E2E), Vitest, Postman / Newman.

#### Entidades Principales de Persistencia (12 modelos · 18 migraciones Prisma)
- `Account`: Comercio registrado con `slug` único para recepción de listas por correo y configuración comercial.
- `User`: Usuarios vinculados al proveedor Clerk (`authProviderId`) con rol asignado (`ADMIN` o `COLLABORATOR`); los invitados se aprovisionan al primer inicio de sesión (`ADR-008`).
- `Ingredient`: Insumo con unidad de costeo (`kg`, `l`, `u`), `searchName` normalizado y costo vigente.
- `Supplier`: Proveedor mayorista de los insumos de una cuenta.
- `SupplierIngredient`: Presentación de un insumo en un proveedor (`packageSize`, `packagePrice`, `supplierCode`, única predeterminada garantizada por índice parcial) y retención en **cuarentena de precios** (`isQuarantined`, `pendingPackagePrice`).
- `PriceHistory`: Registro histórico inmutable de variaciones de costo por insumo.
- `Product` y `ProductIngredient`: Producto terminado (con soporte de borrador sin receta), `searchName` normalizado y líneas de receta.
- `AccountFeature`, `CashShift`, `Sale` y `SaleItem`: Control de módulos por cuenta y módulo opcional de ventas con ticket no fiscal, turnos de caja y ganancia real (`ADR-010`).

**Visibilidad según el rol:** `/insumos` y `/proveedores/cuarentena` redirigen directamente a `/productos` a las sesiones `COLLABORATOR`. En las pantallas a las que sí llegan (`/productos`, `/dashboard`, `/perfil`), todo campo financiero queda afuera — ni en la respuesta de la API ni en la UI: costo, margen (monto y porcentaje) y cantidades de receta quedan invisibles, no solo ocultos con CSS.

---

### 5. Guía de Inicio Rápido Local

#### Opción A: DevContainers de VS Code (Recomendada)
1. Instalar [Docker Desktop](https://www.docker.com/products/docker-desktop/) (con WSL2 en Windows) y [VS Code](https://code.visualstudio.com/).
2. Instalar la extensión **Dev Containers** en VS Code.
3. Clonar y abrir el proyecto:
   ```bash
   git clone https://github.com/dgimenezdeveloper/margenx.git
   cd margenx
   code .
   ```
4. Presionar `F1` y seleccionar **"Dev Containers: Reopen in Container"**. El entorno configura Node.js 22 LTS y PostgreSQL 16.
5. Copiar `backend/.env.example` a `backend/.env` (y `frontend/.env.example` a `frontend/.env`) con tus claves.

##### Entorno sincronizado

El script `.devcontainer/scripts/sync-dev-env.sh` deja el contenedor alineado con la rama en la que estás. Corre solo:

- al crear el contenedor y **cada vez que VS Code o Cursor se conectan** (`postCreateCommand` y `postAttachCommand` de `.devcontainer/devcontainer.json`);
- **al cambiar de rama** (`git switch`, `git checkout <rama>`) y **después de `git pull` o `git merge`**, por los hooks versionados de `.githooks/` (el script activa `core.hooksPath` la primera vez).

En cada corrida:

1. **Node:** si la versión del contenedor no coincide con `.nvmrc` (por ejemplo, un contenedor creado antes del paso a Node 22), instala la de `.nvmrc` con nvm y la deja por defecto, sin reconstruir el contenedor. Las terminales que ya estaban abiertas la toman con `hash -r` o abriendo una nueva.
2. **Dependencias:** `npm ci` en `backend/` y `frontend/` solo si cambió su `package-lock.json` o la versión mayor de Node.
3. **Prisma:** `prisma generate` si cambió `backend/prisma/schema.prisma`.
4. **Migraciones:** `prisma migrate deploy` solo si `DATABASE_URL` de `backend/.env` apunta a la base del DevContainer (`localhost:5432/margenx_dev`). Nunca corre el seed ni toca otra base, y no imprime la cadena de conexión. Prisma corre sin la `DATABASE_URL` que haya exportada en la terminal (por ejemplo, la de una VPS), así que siempre migra la base local de `backend/.env`. La prueba es `bash .devcontainer/scripts/sync-dev-env.test.sh` (job `n8n Nodes Tests` del CI).

Si reinstaló dependencias mientras tenías `npm run dev` corriendo, avisa que lo reinicies: el servidor anterior queda apuntando a archivos borrados (en el frontend, la app deja de cargar). Si no hay nada que hacer, termina en un par de segundos. Desde un hook nunca corta la operación de git: si algo falla, avisa y se puede repetir a mano con `bash .devcontainer/scripts/sync-dev-env.sh`. Para saltearlo una vez: `MARGENX_SKIP_SYNC=1 git switch <rama>`. Fuera del contenedor (por ejemplo, un `git switch` desde el host) no hace nada.

**Contenedor creado antes de este cambio:** VS Code o Cursor avisan que cambió la configuración; elegí **Rebuild Container**. Si preferís no reconstruir, ejecutá una vez `bash .devcontainer/scripts/sync-dev-env.sh` desde la terminal del contenedor y los hooks quedan activos.

#### Opción B: Ejecución Manual
Requiere Node.js 22 LTS. La versión está fijada en `.nvmrc` (con nvm: `nvm use`); es la misma que usan el CI y las imágenes Docker.

```bash
# 1. Iniciar PostgreSQL 16
docker run --name margenx_postgres_dev -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=<tu_password_local> -e POSTGRES_DB=margenx_dev -p 5432:5432 -d postgres:16-alpine

# 2. Configurar y levantar Backend
cd backend
npm install
cp .env.example .env
npx prisma migrate dev
export SEED_CONFIRM_TARGET="localhost:5432/margenx_dev"
npx prisma db seed
npm run dev

# 3. Configurar y levantar Frontend (en otra consola)
cd ../frontend
npm install
cp .env.example .env
npm run dev
```

Para sembrar staging o producción en la VPS (cuentas piloto y Demo): ver `docs/runbook-operacion.md`.

---

### 6. Equipo de Desarrollo y Contexto Académico
Proyecto desarrollado en el marco de las **Prácticas Profesionales Supervisadas (PPS)** — *Tecnicatura Universitaria en Programación / Desarrollo de Software* (Universidad Nacional Guillermo Brown - UNaB):

- **Darío Giménez** — *Scrum Master, Product Manager, DevOps & Automation Architect*  
  [GitHub](https://github.com/dgimenezdeveloper) • [LinkedIn](https://www.linkedin.com/in/daseg/)
- **Mauricio Barreras** — *Lead Backend & Data Architect*  
  [GitHub](https://github.com/Mau-bar-iva) • [LinkedIn](https://www.linkedin.com/in/mauricio-barreras-235b8128a/)
- **Federico Paál** — *Lead Frontend & Mobile-First UX/UI*  
  [GitHub](https://github.com/FedericoPaal) • [LinkedIn](https://www.linkedin.com/in/federico-paal/)
- **Leandro Herrera** — *QA Engineer & Client Liaison*  
  [GitHub](https://github.com/LeanHerrera97)

---

## 📄 Licencia
Este proyecto se encuentra bajo la licencia **ISC**. Consultar el archivo `package.json` para más detalles.
