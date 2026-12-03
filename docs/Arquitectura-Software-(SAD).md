# Documento de Arquitectura de Software

## Proyecto: MargenX — Control de Márgenes en Tiempo Real
**Versión:** 3.3 (Release v1.0.0 — Cierre de cursada)
**Fecha de Actualización:** 1 de Diciembre de 2026

---

## 0. Estructura del Equipo

El equipo está compuesto por 4 personas. El Scrum Master asume los roles de **Scrum Master, DevOps y Arquitecto de Automatización (n8n)**. Los 3 roles restantes se asignan de forma estratégica para cubrir todo el ciclo de vida del producto sin solapamientos innecesarios ni cuellos de botella.

El rol de Scrum Master es **rotativo** por indicación de la cátedra, mientras que DevOps y la arquitectura de automatización permanecen en Darío Giménez durante todos los sprints. La rotación vigente es:

| Sprint | Scrum Master |
| :--- | :--- |
| Sprint 0 y Sprint 1 | Darío Giménez |
| Sprint 2 | Mauricio Barreras |
| Sprint 3 | Leandro Herrera |
| Sprint 4 | Federico Paal |
| Sprint 5 en adelante | Darío Giménez |

### Rol 1 — Scrum Master, DevOps & Arquitecto de Automatización

**Responsabilidad principal:** dueño de la infraestructura y el despliegue continuo en la VPS Donweb, la arquitectura de automatizaciones satélite con n8n, la gobernanza técnica del repositorio y la facilitación del marco ágil (Scrum). Es quien garantiza la estabilidad operativa del entorno, la seguridad perimetral, la ejecución atómica de migraciones y la eliminación de bloqueos técnicos y de flujo para el equipo.

- Facilitación de ceremonias ágiles (Planning, Dailies, Review, Retrospectivas) y automatización del tablero Kanban de GitHub Projects v2 mediante GitHub Actions y GraphQL API.
- Diseño, aprovisionamiento y mantenimiento de la infraestructura consolidada en la VPS Donweb (Ubuntu 22.04 LTS, Docker Compose, red interna `margenx_network` y proxy inverso Nginx nativo en el host con certificados SSL Let's Encrypt).
- Implementación y evolución de los pipelines de CI/CD en GitHub Actions (validaciones de código, compilación de imágenes Docker inmutables en Docker Hub y despliegue continuo vía SSH con ejecución atómica de migraciones de Prisma).
- Aprovisionamiento, securización y administración del orquestador satélite n8n desacoplado del monolito, gestionando workflows de alertas de margen y reportes semanales.
- Configuración de políticas de gobierno del repositorio: reglas de protección de ramas (branch protection en main y develop), plantillas obligatorias de Pull Request y canal de notificaciones automáticas de CI/CD vía Webhook de Discord.

### Rol 2 — Lead Frontend & UX/UI Mobile-First

**Responsabilidad principal:** dueño de toda la capa de presentación (React + TypeScript + Vite + Tailwind CSS v4). Es quien traduce las historias de usuario en pantallas funcionales, garantiza el cumplimiento mobile-first (RNF-02) y mantiene la consistencia visual del dashboard de márgenes, que es la pieza central de la demo.

- Implementación de componentes reutilizables (tablas, badges de margen, formularios de receta con líneas dinámicas).
- Integración con la API del backend (fetch/React Query) y manejo de estados de carga/vacío/error en el cliente.
- Responsable de que el recálculo en vivo (RNF-04) se sienta fluido en la interfaz.
- Co-responsable, junto al Lead Backend, del cumplimiento de accesibilidad básica (labels, contraste, no depender solo del color).

### Rol 3 — Lead Backend & Data Architect

**Responsabilidad principal:** dueño del modelo de datos, la API REST y la lógica de negocio del cálculo de costos/márgenes. Es quien garantiza la integridad referencial y el correcto diseño transaccional del sistema.

- Diseño y evolución del esquema Prisma/PostgreSQL (Cuentas, Usuarios/Roles, Insumos, Productos, Recetas, Proveedores e Historial de Precios).
- Implementación de los endpoints REST y de la lógica de recálculo en cascada (RF-08).
- Implementación de la autenticación con Clerk y el control de acceso por rol a nivel de API (no solo en el frontend — clave para RNF-09).
- Disparo de los webhooks salientes hacia n8n en los eventos de negocio definidos en la Sección 2.

### Rol 4 — QA Engineer & Product Owner de Apoyo

**Responsabilidad principal:** dueño de la calidad del producto y guardián del alcance. Actúa como Product Owner de apoyo (valida que cada historia cumpla su criterio de aceptación antes de darla por cerrada) y como responsable de testing automatizado.

- Redacción y mantenimiento de los criterios de aceptación en formato Gherkin junto al Scrum Master.
- Desarrollo y mantenimiento de la suite de pruebas E2E con Playwright y colecciones de API (Postman/Newman).
- Autoría y actualización del script de seed de datos realistas basados en los comercios piloto (*Panadería Central* y *Química GyJ*).
- Responsable de la documentación funcional (README, manual de usuario básico) y de mantener la Definition of Done como checklist activo en cada sprint review.

---

## 1. Definición del MVP y Recorte de Alcance

### Problema real y modelo de negocio

Los dueños de comercios gastronómicos chicos y emprendimientos de producción artesanal fijan precios de venta a partir de una estimación inicial de costos que rara vez actualizan. Cuando sube el precio de un insumo, el margen real de un producto puede caer por debajo de lo rentable sin que el dueño lo note, hasta que ya vendió varias unidades a pérdida. **Modelo de negocio:** SaaS B2B multiempresa, monetizable por suscripción mensual por cuenta/comercio.

### Flujo Principal Impecable (Camino Feliz)

1. El usuario (Administrador o Colaborador) inicia sesión en su cuenta de comercio.
2. Actualiza el costo de un insumo existente (ej. "Harina 000" de $740 a $900/kg).
3. El backend recalcula automáticamente el costo y margen de **todos** los productos cuya receta incluye ese insumo.
4. El Dashboard refleja en vivo la tabla de productos ordenada por margen, marcando en rojo los que cruzaron el umbral mínimo.
5. Se dispara un webhook hacia n8n, que envía una alerta por email al Administrador.
6. El Administrador entra al detalle del producto en alerta, revisa el desglose de costos y decide ajustar el precio de venta.

### Respuesta al Feedback Docente: Proveedores sin Sistemas Integrables
Ante la observación de la cátedra respecto a que las PyMEs argentinas operan con distribuidores mayoristas sin sistemas integrables ni APIs estandarizadas, MargenX implementa una **estrategia de abastecimiento en dos tiempos**:
1. **Carga Asistida en UI (Calculadora de Empaques Mayoristas):** El comerciante recibe la factura física y carga la presentación comercial adquirida (ej. Bolsa 50 kg a $35.000). La interfaz calcula en tiempo real el costo unitario equivalente ($700,00/kg) y, al seleccionarlo como predeterminado, actualiza el costo activo impactando las recetas.
2. **Ingesta Automática "Zero-Click" por Correo:** El comerciante reenvía las listas recibidas por email o WhatsApp a una casilla virtual estandarizada (`precios-<slug>@margenx.tech`). Cloudflare Catch-All redirige el correo hacia Gmail, n8n procesa el archivo adjunto (Excel/CSV) o enlace público de Google Sheets, y el backend actualiza exclusivamente los artículos mapeados descartando la polución sobrante.

### Lo que NO entra en el MVP (Out of Scope explícito)

- Lectura/OCR de remitos o facturas en papel — la carga se resuelve mediante plantilla simple de onboarding o reenvío digital de listas mayoristas (Excel/CSV).
- Pasarela de cobros o pasarelas de pago de suscripción SaaS real.
- Notificaciones mediante la API comercial de WhatsApp Business (Meta) — descartada en la fase de MVP debido a su modelo tarifario por conversación; la comunicación crítica se resuelve a costo $0 mediante relay SMTP autenticado vía Brevo, notificaciones In-App y Web Push Notifications.
- Multi-sucursal dentro de una misma cuenta de comercio.
- Facturación electrónica (ARCA): el módulo de ventas emite un ticket **no fiscal** con la leyenda "Comprobante no válido como factura" (ADR-010).
- Stock de insumos, compras con pedido a proveedores y reposición con cantidades: quedan para la Fase 2, porque exigen una carga inicial de stock por comercio y cambian el dominio de insumos y recetas (ADR-010).
- Historial exhaustivo de auditoría de modificaciones de usuarios (más allá de la trazabilidad de costos e historial de precios).

### Alcance de la cursada y Fase 2

La entrega final de la cursada es el **05/12/2026** (aviso de la docente del 12/11/2026); el congelamiento de funcionalidades se concretó el **28/11/2026** con la publicación del release `v1.0.0` (commit `317a364dca1dda0ef390fed54b71a4048f59c75f`, §6). El equipo completó dentro de la cursada Smart Purchasing, el reporte semanal en PDF, la invitación de colaboradores, la documentación OpenAPI/Swagger, la auditoría Lighthouse/axe y el módulo opcional de ventas. Esta es la **tabla única** de alcance: la especificación funcional y los entregables la citan o la copian sin cambios. El estado de cada capacidad (*Disponible* o *Propuesta*) está en `docs/especificacion-funcional.md` §11. En qué versión de la Fase 2 entra cada capacidad, con sus fechas estimadas, riesgos y milestones, está en la hoja de ruta (`docs/roadmap.md`).

| Capacidad | Alcance | Fuente |
| :---- | :---- | :---- |
| Insumos, productos en borrador, recetas y cálculo del margen en vivo | Cursada (Sprints 0 a 2) | §6, ADR-004 |
| Panel de rentabilidad con semáforo y métricas sobre todo el catálogo | Cursada (Sprints 3 y 6) | §6, especificación §6 |
| Roles `ADMIN` y `COLLABORATOR` con los datos financieros ocultos al colaborador | Cursada (Sprint 3) | ADR-007, especificación §8 |
| Proveedores, presentaciones y costo vigente desde la predeterminada | Cursada (Sprints 3 y 5) | ADR-005, especificación §4 |
| Ingesta de listas por correo, filtro de descarte y cuarentena | Cursada (Sprints 4 y 5) | ADR-005, especificación §5 |
| Recálculo en cascada y alerta de margen por correo | Cursada (Sprint 4) | §2, especificación §6 |
| PWA instalable con sesión persistente | Cursada (Sprint 5) | ADR-006 |
| Invitar y dar de baja colaboradores desde Perfil | Cursada (Sprint 6) | ADR-008, especificación §8 |
| Compras inteligentes (Smart Purchasing, RF-15) | Cursada (Sprint 6) | §6, especificación §7 |
| Reporte semanal de márgenes en PDF por correo y descarga desde la app | Cursada (Sprint 6) | §2, §6 |
| Documentación interactiva de la API (Swagger / OpenAPI) | Cursada (Sprint 7) | §6 |
| Lighthouse > 90 a 360 px (RNF-01, RNF-02) | Cursada (Sprint 7) | §6 |
| Módulo de ventas con ticket no fiscal, caja por turnos y ganancia real, detrás del control de módulos por plan y por cuenta (prendido en la cuenta Demo de staging y, desde la v1.0.0, en la de producción, por decisión del 27/11) | Cursada (Sprint 7) | ADR-010, especificación §13 |
| Compras sugeridas por impacto en el margen (sin calculadora de bultos ni pedido semanal) | Cursada (Sprint 7) | ADR-010, especificación §7 |
| Release `v1.0.0` | Cursada (Sprint 7) | §6, `docs/runbook-release.md` |
| Monitor de disponibilidad de producción y staging | Fase 2 (v1.1) | §2 |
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

## 2. Arquitectura de Integración con n8n

### Comunicación entre el backend y n8n

Las dos direcciones se autentican con la cabecera `x-margenx-webhook-secret`.

| Evento | Dirección y disparador | Payload principal | Destino | Estado |
| :---- | :---- | :---- | :---- | :---- |
| `margin.alert.triggered` | Backend → n8n, después de la transacción en la que un producto cruzó su margen mínimo (edición manual del costo, presentación predeterminada o liberación de cuarentena) | `{ accountId, accountSlug, tradeName, ownerEmail, ingredient: { id, name }, affectedProductsCount, criticalProducts, triggeredAt }` | Webhook `margin-alert` de n8n (URL en `N8N_MARGIN_ALERT_WEBHOOK_URL`) | Implementado |
| `collaborator.invitation.created` | Backend → n8n, al crear una invitación de colaborador (Clerk la crea sin su mail) | `{ email, tradeName, inviterEmail, invitationUrl, expiresInDays }` | Webhook `collaborator-invitation` de n8n (URL en `N8N_INVITATION_WEBHOOK_URL`); responde 200 recién después del envío | Implementado (ADR-008) |
| `supplier.pricelist.received` | n8n → backend, al recibir una lista mayorista por correo | `{ accountSlug, items: [{ code, description, price }] }` | `POST /api/webhooks/supplier-prices` | Implementado (reglas en ADR-005) |
| `report.weekly.requested` | n8n → backend, con un disparador semanal los lunes a las 08:00 (hora de Argentina), solo en producción | Sin cuerpo: n8n pide `GET /api/internal/reports/accounts` y, por cada cuenta, `GET /api/internal/reports/weekly/:slug`, que devuelve el reporte ya calculado | Endpoints internos del backend, por la red interna de Docker (`MARGENX_INTERNAL_API_URL`, `MARGENX_INTERNAL_DEV_API_URL`); Nginx niega `/api/internal/` desde afuera. n8n genera el PDF con Gotenberg y lo envía por Brevo al Administrador | Implementado (ADR-009) |
| Descarga del reporte desde la app | Backend → n8n, cuando el Administrador pide el PDF (`GET /api/reports/weekly.pdf`) | El mismo reporte ya calculado | Webhook `report-pdf` de n8n (URL en `N8N_REPORT_PDF_WEBHOOK_URL`); responde con el PDF, generado con el mismo Gotenberg que el del correo | Implementado (ADR-009) |
| `ingredient.cost.updated` | Backend, en cada actualización de costo de insumo | `{ accountId, ingredientId, previousCost, newCost, updatedBy }` | A definir | Propuesta (no planificado) |

### Tareas resueltas por n8n

1. **Alertas de margen bajo:** al recibir `margin.alert.triggered`, n8n responde inmediatamente con `200 OK` al backend y procesa de forma asíncrona una plantilla HTML responsive con diseño accesible (WCAG AA). Despacha el correo a través del relay SMTP autenticado de Brevo (`smtp-relay.brevo.com:587`, STARTTLS) firmado por `alertas@margenx.tech`.
2. **Invitación de colaboradores:** al recibir `collaborator.invitation.created`, n8n valida que el enlace sea de aceptación de Clerk, arma el mail en español con la plantilla de MargenX y lo envía por Brevo desde `alertas@margenx.tech`. Responde 200 al backend solo después del envío; si falla, el backend informa que el mail no salió y el Administrador copia el enlace desde Perfil (ADR-008).
3. **Ingesta de listas de precios:** n8n lee el adjunto recibido en `precios-<slug>@margenx.tech`, normaliza las columnas, envía el lote al backend y manda al dueño el resumen con el resultado (`infra/n8n/README.md`, ADR-005).
4. **Reporte semanal de márgenes en PDF** (ADR-009): los lunes a las 08:00 (solo producción), n8n pide al backend las cuentas activas y el reporte de cada una, arma el HTML A4 con la plantilla compartida de los mails, lo convierte a PDF con Gotenberg (contenedor solo en la red interna) y lo envía por Brevo al Administrador, con el PDF adjunto. El backend calcula todos los números con `Prisma.Decimal` y la misma lógica del panel; n8n no lee la base ni calcula márgenes. La descarga desde la app usa el mismo generador a través del webhook `report-pdf`. Una cuenta que falla (error del backend, cuenta sin correo de Administrador, PDF o envío fallido) no frena a las demás y se avisa a Discord sin datos personales. Staging se prueba con un disparador manual contra `backend-dev`. Workflow: `infra/n8n/workflows/reporte-semanal.json`.
5. **Costos sin actualizar**: el recordatorio de insumos que no cambian de costo hace más de 30 días va como una sección del reporte semanal, sin un workflow aparte.

**Regla de arquitectura:** n8n **nunca** escribe directamente en la base de datos de producción ni contiene lógica de negocio (el cálculo de margen vive exclusivamente en el backend). n8n consume eventos, orquesta notificaciones y envía las listas de precios a la API, que es la única que escribe — esto mantiene el monolito como única fuente de verdad y evita acoplamientos frágiles.

### Observabilidad de Infraestructura
Para mitigar el riesgo de saturación de memoria RAM en el servidor ante procesos masivos de ingesta, se implementó en el host de la VPS Donweb un script centinela (`/opt/margenx-infra/scripts/monitor-memory.sh`) ejecutado vía `crontab` cada 5 minutos:
- Evalúa el consumo real de memoria del host.
- Si supera el umbral del **85%**, ejecuta `docker stats --no-stream` para identificar los contenedores que más demandan memoria.
- Construye y despacha un mensaje Embed enriquecido a Discord con mención a DevOps, incorporando un periodo de bloqueo de 30 minutos para evitar saturación de notificaciones.

**Monitor de disponibilidad** · *Fase 2 (v1.1)*, pasado del Sprint 7 el 22/11/2026 porque el Scrum Master toma el módulo de ventas (ADR-010): un workflow de n8n consulta cada 5 minutos el healthcheck de la API y el frontend de producción y de staging, y avisa a Discord la caída después de 2 fallas seguidas y la recuperación. Guarda su estado en los datos estáticos del workflow, sin escribir en la base.

---

## 3. Modelado y Diseño Orientado a Objetos (OOD)

### Diagrama Entidad-Relación Consolidado (Físico y Lógico)

```mermaid
erDiagram
    ACCOUNT ||--o{ USER : "posee"
    ACCOUNT ||--o{ INGREDIENT : "gestiona"
    ACCOUNT ||--o{ PRODUCT : "cataloga"
    ACCOUNT ||--o{ SUPPLIER : "registra"
    PRODUCT ||--o{ PRODUCT_INGREDIENT : "compone"
    INGREDIENT ||--o{ PRODUCT_INGREDIENT : "utiliza"
    INGREDIENT ||--o{ PRICE_HISTORY : "audita"
    SUPPLIER ||--o{ SUPPLIER_INGREDIENT : "ofrece"
    INGREDIENT ||--o{ SUPPLIER_INGREDIENT : "se_adquiere_como"
    ACCOUNT ||--o{ ACCOUNT_FEATURE : "excepciones_de_modulo"
    ACCOUNT ||--o{ CASH_SHIFT : "abre_turnos"
    CASH_SHIFT ||--o{ SALE : "registra"
    SALE ||--o{ SALE_ITEM : "detalla"
    PRODUCT |o--o{ SALE_ITEM : "se_vende_como"

    ACCOUNT {
        string id PK "uuid"
        string businessName "Nombre comercial"
        string slug UK "Identificador URL para correos"
        string subscriptionPlan "FREE | BASIC | PRO | BUSINESS (módulos por plan: ADR-010)"
        datetime trialEndsAt "Vencimiento freemium (opcional)"
        boolean isActive "Estado de cuenta"
        decimal defaultMinMarginPercent "Decimal(5,2) Margen global inicial"
        datetime createdAt
    }

    USER {
        string id PK "uuid"
        string accountId FK "uuid"
        string email UK "Correo registrado"
        string role "ADMIN | COLLABORATOR"
        string authProviderId UK "Clerk User ID"
        datetime createdAt
    }

    INGREDIENT {
        string id PK "uuid"
        string accountId FK "uuid"
        string name "Nombre del insumo (UK con accountId, sin distinguir mayúsculas)"
        string searchName "Nombre normalizado para búsqueda sin tildes"
        string unit "Unidad base: kg, l, u"
        decimal currentCost "Decimal(10,2) Costo activo de costeo"
        datetime updatedAt
    }

    SUPPLIER {
        string id PK "uuid"
        string accountId FK "uuid"
        string name "Razón social / Nombre fantasía (UK con accountId, sin distinguir mayúsculas)"
        string contactPhone "Teléfono comercial (opcional)"
        string email "Correo de contacto (opcional)"
        string address "Dirección física (opcional)"
        boolean isActive "Estado del proveedor"
    }

    SUPPLIER_INGREDIENT {
        string id PK "uuid"
        string supplierId FK "uuid (UK con ingredientId)"
        string ingredientId FK "uuid (UK con supplierId)"
        string supplierCode "Código SKU mayorista (opcional, UK con supplierId)"
        string rawDescription "Descripción según factura (opcional)"
        decimal packageSize "Decimal(10,3) Contenido por bulto"
        string packageUnit "Unidad base: kg, l, u"
        decimal packagePrice "Decimal(10,2) Precio cerrado de bulto"
        decimal pendingPackagePrice "Decimal(10,2) Precio propuesto en cuarentena (opcional)"
        boolean isDefault "Indica si alimenta currentCost"
        boolean isQuarantined "Bandera de retención anómala"
        datetime quarantinedAt "Fecha de ingreso a cuarentena (opcional)"
        string quarantineReason "Motivo de la retención anómala (opcional)"
    }

    PRICE_HISTORY {
        string id PK "uuid"
        string ingredientId FK "uuid"
        decimal oldCost "Decimal(10,2)"
        decimal newCost "Decimal(10,2)"
        datetime changedAt "Marca de tiempo de la variación"
    }

    PRODUCT {
        string id PK "uuid"
        string accountId FK "uuid"
        string name "Denominación comercial (UK con accountId, sin distinguir mayúsculas)"
        string searchName "Nombre normalizado para búsqueda sin tildes"
        decimal salePrice "Decimal(10,2) Precio de venta al público"
        decimal minMarginPercent "Decimal(5,2) Umbral de alerta"
        decimal cost "Decimal(10,2) Costo total de receta"
        decimal marginAmount "Decimal(10,2) Ganancia bruta nominal"
        decimal marginPercent "Decimal(8,2) Porcentaje de rentabilidad"
        datetime updatedAt
    }

    PRODUCT_INGREDIENT {
        string id PK "uuid"
        string productId FK "uuid (UK con ingredientId)"
        string ingredientId FK "uuid (UK con productId)"
        decimal quantity "Decimal(10,3) Cantidad usada en receta"
    }

    ACCOUNT_FEATURE {
        string id PK "uuid"
        string accountId FK "uuid (UK con feature)"
        string feature "sales"
        boolean enabled "Excepción: manda sobre el plan"
    }

    CASH_SHIFT {
        string id PK "uuid"
        string accountId FK "uuid (un solo turno OPEN por cuenta: índice parcial único)"
        string status "OPEN | CLOSED"
        string openedById FK "uuid (null si se da de baja al usuario)"
        decimal openingAmount "Decimal(12,2) Monto inicial"
        decimal expectedCash "Decimal(12,2) Esperado al cierre (también transferencia y Mercado Pago)"
        decimal countedCash "Decimal(12,2) Contado al cierre (también transferencia y Mercado Pago)"
        decimal difference "Decimal(12,2) Contado total menos esperado total"
        datetime openedAt
        datetime closedAt
    }

    SALE {
        string id PK "uuid"
        string accountId FK "uuid"
        string cashShiftId FK "uuid"
        string soldById FK "uuid (null si se da de baja al usuario)"
        int ticketNumber "Correlativo por cuenta (UK con accountId)"
        string paymentMethod "CASH | TRANSFER | MERCADO_PAGO (solo registrado)"
        decimal total "Decimal(12,2)"
        string status "COMPLETED | VOIDED (no se borra: se anula con motivo)"
        datetime soldAt
    }

    SALE_ITEM {
        string id PK "uuid"
        string saleId FK "uuid"
        string productId FK "uuid (null si se borra el producto)"
        string productName "Copia del nombre al vender"
        int quantity
        decimal unitPrice "Decimal(10,2) Precio del momento"
        decimal unitCost "Decimal(10,2) Costo del momento"
        decimal marginPercent "Decimal(8,2) Margen del momento"
        decimal lineTotal "Decimal(12,2)"
        decimal lineCost "Decimal(12,2)"
    }
```

**Módulo de ventas (ADR-010).** `ACCOUNT_FEATURE`, `CASH_SHIFT`, `SALE` y `SALE_ITEM` son tablas nuevas, con una migración solo aditiva. Cada renglón de venta congela el precio, el costo y el margen del momento, para que la ganancia histórica no cambie cuando cambian los costos (ADR-005). El control de módulos (`backend/src/lib/features.ts`) resuelve primero la excepción de la cuenta y después el plan. Hoy ningún plan trae módulos: se prenden por cuenta. Con el módulo apagado, `/api/sales` y `/api/cash-shifts` responden 404.

---

### Diagrama de Clases UML del Dominio

```mermaid
classDiagram
    class Account {
        +String id
        +String businessName
        +String slug
        +Decimal defaultMinMarginPercent
        +Boolean isActive
        +getAdminUser() User
    }

    class User {
        +String id
        +String accountId
        +String email
        +Role role
        +String authProviderId
    }

    class Ingredient {
        +String id
        +String accountId
        +String name
        +String searchName
        +String unit
        +Decimal currentCost
        +DateTime updatedAt
        +getDefaultSupplier() SupplierIngredient
    }

    class Supplier {
        +String id
        +String accountId
        +String name
        +String contactPhone
        +String email
        +Boolean isActive
    }

    class SupplierIngredient {
        +String id
        +String supplierId
        +String ingredientId
        +Decimal packageSize
        +String packageUnit
        +Decimal packagePrice
        +Boolean isDefault
        +String supplierCode
        +String rawDescription
        +Decimal pendingPackagePrice
        +Boolean isQuarantined
        +DateTime quarantinedAt
        +String quarantineReason
        +calculateUnitCost() Decimal
    }

    class PriceHistory {
        +String id
        +String ingredientId
        +Decimal oldCost
        +Decimal newCost
        +DateTime changedAt
    }

    class Product {
        +String id
        +String accountId
        +String name
        +String searchName
        +Decimal salePrice
        +Decimal minMarginPercent
        +Decimal cost
        +Decimal marginAmount
        +Decimal marginPercent
        +isUnderMargin() Boolean
    }

    class ProductIngredient {
        +String id
        +String productId
        +String ingredientId
        +Decimal quantity
        +calculateItemCost(unitCost) Decimal
    }

    class MarginCalculatorService {
        <<Service>>
        +calculateItemCost(quantity, unitCost) Decimal
        +calculateRecipeTotal(items) Decimal
        +calculateMarginAmount(salePrice, totalCost) Decimal
        +calculateMarginPercent(salePrice, totalCost) Decimal
        +calculateUnitCost(packagePrice, packageSize) Decimal
        +applyIngredientCostChange(tx, ingredientId, oldCost, newCost) CriticalProduct[]
    }

    class MarginAlertDispatcher {
        <<Service>>
        +dispatchMarginAlertEvent(payload) Promise~void~
        -resolveRecipient(accountId) AdminContact
    }

    Account "1" --> "*" User : posee
    Account "1" --> "*" Ingredient : gestiona
    Account "1" --> "*" Product : cataloga
    Account "1" --> "*" Supplier : registra
    Product "1" --> "*" ProductIngredient : compone
    Ingredient "1" --> "*" ProductIngredient : utilizada en
    Supplier "1" --> "*" SupplierIngredient : comercializa
    Ingredient "1" --> "*" SupplierIngredient : abastecido por
    Ingredient "1" --> "*" PriceHistory : audita
    MarginCalculatorService ..> Product : actualiza
    MarginAlertDispatcher ..> MarginCalculatorService : escucha eventos
```

---

### Justificación de Integridad Relacional: DB Cascade vs. Aplicación 409 Conflict

A nivel de base de datos relacional, la relación `ProductIngredient -> Ingredient` se declara con `onDelete: Cascade`.

1. **Justificación en PostgreSQL (`onDelete: Cascade`):** Al procesar la baja de una cuenta completa (`Account`), PostgreSQL resuelve las eliminaciones en cascada sin un orden determinístico entre tablas hermanas (`Ingredient` vs `Product`). Si existiese un `onDelete: Restrict` en `ProductIngredient -> Ingredient`, la eliminación de la cuenta fallaría si PostgreSQL intenta purgar `Ingredient` antes de haber vaciado `ProductIngredient`. Por ende, el esquema relacional declara cascada completa.
2. **Protección Defensiva en Aplicación (`409 Conflict`):** Para proteger al usuario de borrar accidentalmente un insumo del cual dependen recetas activas, la validación se ejecuta en el controlador Express (`DELETE /api/ingredients/:id`). El sistema verifica previamente si existen registros en `ProductIngredient`; de existir dependencias, aborta la operación respondiendo `409 Conflict` con el detalle de productos afectados.

### Casos de Uso Principales con Manejo de Transacciones

**CU-01: Actualizar costo de insumo y recalcular márgenes en cascada**

- Actor: Administrador (el Colaborador recibe 403, CU-02).
- Precondición: el insumo existe y pertenece a la cuenta del usuario autenticado.
- Flujo:
  1. El sistema valida que el nuevo costo sea numérico y positivo (RNF-05).
  2. Si el costo no varió (`previousCost.equals(nextCost)`), la guarda Zero-Variation retorna inmediatamente sin abrir transacciones.
  3. Se actualiza `Ingredient.currentCost` dentro de una **transacción de base de datos** (`prisma.$transaction`) y se registra la variación en `PriceHistory`.
  4. Dentro de la misma transacción, se recorren todos los `ProductIngredient` que referencian ese insumo, se recalcula `Product.cost` y `Product.marginPercent` con `Prisma.Decimal` para cada producto afectado.
  5. Se hace commit de la transacción solo si todos los recálculos fueron exitosos (evita estados intermedios inconsistentes si falla un cálculo a mitad de camino).
  6. Tras el commit, se dispara de forma asíncrona (fuera de la transacción) el dispatcher `marginAlertDispatcher.ts`, enriqueciendo el payload con el nombre del comercio y correo del administrador antes de golpear el webhook de n8n.
- Flujo alternativo, costo que contradice la presentación predeterminada (ADR-011): si el costo cambia, el insumo tiene una presentación predeterminada y el costo nuevo no coincide con su costo unitario, la API responde `409` sin guardar nada hasta que el Administrador elige qué hacer con esa presentación:
  - **Actualizar su precio:** en la misma transacción que el paso 3, el precio del bulto pasa a costo × tamaño, redondeado al centavo, y el insumo guarda el costo unitario que da ese bulto. Si el precio del bulto no entra en el rango admitido, responde `422` y no guarda nada.
  - **Dejar de usarla como predeterminada:** en la misma transacción, la presentación deja de ser la predeterminada y el insumo queda con el costo cargado, sin presentación predeterminada hasta que el Administrador elija otra.
- Postcondición: todos los productos afectados reflejan su margen actualizado; se registran los eventos de alerta correspondientes.

**CU-02: Control de acceso por rol y visibilidad operativa**

- Actor: Colaborador.
- Flujo: el Colaborador solicita el detalle o catálogo de productos. El backend valida el rol del token antes de resolver la consulta y devuelve una respuesta con los campos de margen y costos de receta omitidos mediante el middleware `sanitizeFinancialData` con cabecera `Cache-Control: private, no-store` (validado a nivel de API, según RNF-09). Se permite la visualización del precio de venta al público vigente, garantizando que el personal de salón pueda actualizar pizarras y sistemas de cobro sin acceder a la rentabilidad del negocio.

**CU-03: Alta de ficha de producto (receta)**

- Actor: Administrador o Colaborador.
- Flujo: se crea el producto y, en la misma operación transaccional, se insertan las filas de `ProductIngredient` correspondientes a la receta, calculando el costo inicial antes de persistir.

**CU-04: Ingesta automatizada de listas de precios mayoristas ("Zero-Click") y Filtro Anti-Pollution**

- Actor: Administrador (remitente vía correo) / Satélite n8n.
- Precondición: La cuenta posee un slug configurado y existen códigos de artículo vinculados a insumos.
- Flujo:
  1. Recepción de correo en Cloudflare Catch-All y reenvío a Gmail.
  2. n8n lee por IMAP, parsea los adjuntos (CSV/XLSX) y normaliza las columnas.
  3. n8n ejecuta un POST al webhook del backend con cabecera de secreto criptográfico.
  4. El backend valida el secreto en tiempo constante y ejecuta un matching implícito por `supplierCode` en lote.
  5. **Filtro Anti-Pollution:** El sistema actualiza los artículos mapeados y descarta las filas sobrantes o ambiguas sin contaminar la base de datos.
  6. Si el precio varía dentro de parámetros normales (<= 50%), actualiza el costo activo y dispara el recálculo en cascada.
  7. n8n responde al dueño con un resumen ejecutivo de la importación.
- Postcondición: Los costos mayoristas se actualizan y las recetas se recalculan sin intervención manual en la plataforma.

**CU-05: Auditoría, retención y resolución de precios en Cuarentena**

- Actor: Administrador.
- Precondición: Existen precios retenidos en cuarentena por el webhook de ingesta.
- Flujo:
  1. El webhook detecta una suba brusca (> 50%) o un precio unitario irrisorio (<= $0.01).
  2. **Retención en Cuarentena:** El sistema guarda el valor propuesto en `pendingPackagePrice` y marca `isQuarantined = true`, manteniendo intacto el `packagePrice` anterior para no romper las recetas.
  3. El Administrador accede a la vista de Cuarentena.
  4. Si elige **"Liberar"**, el sistema transaccional aplica el nuevo precio, actualiza el insumo y recalcula los márgenes de los productos afectados.
  5. Si elige **"Rechazar"**, se descarta el precio propuesto, se limpia el estado de cuarentena y se preserva el costo histórico seguro.
- Postcondición: La anomalía de precio queda resuelta, protegiendo la rentabilidad de variaciones erróneas o extremas.

**CU-06: Alta y baja de colaboradores por invitación**

- Actor: Administrador.
- Precondición: la cuenta existe y está activa; el correo invitado no tiene usuario en MargenX ni una invitación pendiente.
- Flujo:
  1. El Administrador ingresa el correo en Perfil. El backend crea una invitación en Clerk con la cuenta del usuario autenticado y el rol `COLLABORATOR` en `publicMetadata`; el cliente nunca envía la cuenta ni el rol (ADR-008).
  2. Clerk crea la invitación sin mandar su mail y devuelve el enlace de aceptación. El backend lo despacha a n8n, que envía el mail de MargenX (evento `collaborator.invitation.created`). Si el mail no sale, la invitación igual queda y el Administrador copia el enlace desde Perfil para mandarlo por otro medio. El enlace abre `/login` con el ticket de la invitación, y el invitado completa el alta en Clerk.
  3. En su primera llamada a la API, `authMiddleware` no encuentra fila en `User`, lee `publicMetadata` con la clave secreta y crea el `User` con esa cuenta y ese rol. Si los metadatos no son válidos, el rol no es `COLLABORATOR` o la cuenta no existe o está inactiva, responde 401 sin crear nada.
  4. Desde ese momento, el colaborador opera con las restricciones de CU-02.
  5. El Administrador puede revocar una invitación pendiente o dar de baja a un colaborador. La baja borra el usuario en Clerk (cierra sus sesiones e impide que la invitación lo vuelva a dar de alta) y después su fila en `User`.
- Postcondición: el colaborador queda vinculado a una sola cuenta con rol `COLLABORATOR`, o sin acceso tras la baja.

**CU-07: Venta con ticket no fiscal y caja por turnos** *(módulo opcional, ADR-010)*

- Actores: Administrador y Colaborador.
- Precondición: la cuenta tiene el módulo de ventas prendido (`AccountFeature` o plan); si no, `/api/sales` y `/api/cash-shifts` responden 404.
- Flujo:
  1. Al empezar el turno, cualquiera de los dos roles abre la caja con el monto inicial. Hay un solo turno abierto por cuenta: lo garantiza un índice parcial único, y una segunda apertura responde 409.
  2. Para cada venta, en una transacción, el backend toma un bloqueo compartido sobre la fila del turno abierto (`FOR SHARE`), toma el precio y el costo vigentes de cada producto desde la base, congela precio, costo y margen en cada renglón y asigna el número de ticket correlativo de la cuenta. Sin turno abierto responde 409. El colaborador nunca recibe costos ni márgenes (CU-02).
  3. Una venta se anula con su motivo, sin borrarse, solo mientras su turno siga abierto (403 si está cerrado). La anulación toma el mismo bloqueo compartido.
  4. Al cerrar, en una transacción, el backend pasa el turno a `CLOSED`, suma las ventas completadas por medio de pago y guarda lo esperado (en efectivo, el monto inicial más las ventas en efectivo), lo contado y la diferencia. La actualización del turno espera a las ventas y anulaciones en curso, y una venta que llega durante el cierre encuentra el turno cerrado: ninguna venta queda afuera del arqueo.
  5. El Administrador consulta la ganancia real del día, la semana o el mes: ventas completadas menos el costo congelado de cada renglón, y el margen ponderado por lo vendido. Con el módulo prendido, el reporte semanal suma la misma cuenta para su período.
- Postcondición: cada venta queda con su ticket y sus valores congelados para la ganancia real, y cada turno cerrado con un arqueo que ya no cambia.

---

## 4. Arquitectura de Despliegue y CI/CD

### Diagrama de Despliegue

```mermaid
graph TB
    subgraph CLIENTES ["Dispositivos Clientes"]
        Mobile["Smartphone (Mobile-First 360px)"]
        Desktop["Navegador Escritorio"]
    end

    subgraph CLOUDFLARE ["Cloudflare Edge (margenx.tech)"]
        DNS["DNS Nube Gris (DNS Only → VPS)"]
        EmailRouting["Email Routing Catch-All (*@margenx.tech)"]
    end

    subgraph EXT_SERVICES ["Servicios Cloud Externos"]
        Clerk["Clerk IdP (Autenticación JWT)"]
        Brevo["Brevo SMTP Relay (smtp-relay.brevo.com:587)"]
        Gmail["Gmail (margenx.saas@gmail.com)"]
    end

    subgraph VPS ["VPS Donweb (Ubuntu 22.04 LTS)"]
        Nginx["Nginx Reverse Proxy Host (SSL Let's Encrypt)"]
        CronHost["Cron Host (monitor-memory.sh cada 5 min)"]

        subgraph STACK_PROD ["Entorno Producción (margenx_network)"]
            FrontP["frontend-prod (128 MB)"]
            BackP["backend-prod (512 MB)"]
            DB_Prod[("PostgreSQL 16 (1024 MB)")]
        end

        subgraph STACK_DEV ["Entorno Staging / Develop"]
            FrontD["frontend-dev (128 MB)"]
            BackD["backend-dev (512 MB)"]
        end

        subgraph AUTOMATION ["Servicios Satélite"]
            N8N["n8n Engine (1024 MB | Heap 768 MB)"]
            Gotenberg["Gotenberg — HTML a PDF (512 MB, solo red interna)"]
        end
    end

    Mobile -->|HTTPS| Nginx
    Desktop -->|HTTPS| Nginx
    Nginx -->|Proxy pass| FrontP
    Nginx -->|Proxy pass| BackP
    Nginx -->|Proxy pass| FrontD
    Nginx -->|Proxy pass| BackD
    Nginx -->|Proxy pass| N8N

    BackP -->|Prisma Pool| DB_Prod
    BackD -->|Prisma Pool| DB_Prod
    BackP -.->|Verify JWT| Clerk
    BackP -->|Webhooks HTTP| N8N
    N8N -->|SMTP STARTTLS| Brevo
    N8N -->|"Reportes /api/internal (red interna)"| BackP
    N8N -->|"HTML a PDF"| Gotenberg
    EmailRouting -->|Reenvío Catch-All| Gmail
    N8N -.->|IMAP SSL 993| Gmail
    CronHost -.->|Supervisa RAM > 85%| Discord["Canal Discord Equipo"]
```

---

### Flujo del Pipeline de GitHub Actions

1. **Trigger:** push o merge a la rama `main` (despliegue a producción, `margenx.tech`) o `develop` (despliegue al entorno de staging, `dev.margenx.tech`).
2. **Job 1 — Determinar entorno y tags:** según la rama de origen, resuelve dinámicamente el entorno destino (`production`/`staging`), el tag de imagen (`latest`/`dev`), los nombres de servicio (`backend-prod`/`backend-dev`, `frontend-prod`/`frontend-dev`) y la URL de API a inyectar en el build del frontend.
3. **Job 2 — Lint & Test:** instala dependencias, corre linter (ESLint), aplica las migraciones sobre un PostgreSQL efímero, corre los tests del backend con cobertura (`vitest run --coverage`, umbral del 90 % de líneas) junto con la prueba de integración contra esa base, y la suite E2E de Playwright contra un entorno efímero con base de datos de prueba.
4. **Job 3 — Build & Push a Docker Hub:** construye las imágenes Docker de frontend y backend, y las publica en Docker Hub (`dgimenezdeveloper/margenx-backend` y `margenx-frontend`) con el tag correspondiente al entorno.
5. **Job 4 — Deploy vía SSH a la VPS:** se conecta por SSH seguro (puerto no estándar con clave pública) a la VPS y ejecuta `docker compose pull` sobre los servicios del entorno correspondiente. La VPS nunca clona código fuente ni corre `npm install`: solo descarga las imágenes ya construidas.
6. **Job 5 — Migraciones:** ejecuta `docker compose run --rm <servicio-backend> npx prisma migrate deploy` contra la base de datos del entorno correspondiente (`margenx_dev` o `margenx_prod`), con mecanismo de fallo seguro, como paso previo al reinicio de contenedores.
7. **Job 6 — Reinicio de contenedores:** ejecuta `docker compose up -d --no-deps` sobre los servicios de frontend y backend del entorno correspondiente, sin afectar los contenedores de PostgreSQL ni n8n.

**Regla de DevOps:** ningún cambio llega a `main` sin pasar por Pull Request desde `develop` y con el pipeline de Lint & Test en verde (ver Sección 7). El ruleset de `main` no pide aprobaciones: el PR de release reúne cambios que ya se aprobaron uno por uno en `develop`.

### Confinamiento de Recursos y Memoria en la VPS

Para sostener los 6 contenedores de Staging y Producción dentro de los recursos de la VPS Donweb (8 GB de RAM total), se aplican las siguientes directivas en `/opt/margenx-infra/docker-compose.yml` e `infra/vps/docker-compose.prod.yml`:

- **Límites de memoria** (`deploy.resources.limits.memory`):
  - Postgres: 1024 MB (`1024M`).
  - n8n (`margenx_n8n_prod`): **1024 MB (`1024M`)** con reserva de 384 MB y **`NODE_OPTIONS=--max-old-space-size=768`**, eliminando caídas por agotamiento de heap de Node.js.
  - Backend (prod y dev): 512 MB c/u.
  - Frontend (prod y dev): 128 MB c/u.
  - Techo total del stack: ~3.3 GB, garantizando más de 4.5 GB libres en el servidor.
  - Gotenberg (reporte semanal en PDF, ADR-009): 512 MB con reserva de 128 MB (`gotenberg/gotenberg:8.40.0`). Chromium arranca con la primera conversión y se apaga tras 60 s sin uso, así que en reposo ocupa ~25 MB; en la medición previa llegó a 257 MB durante la conversión. Con él, el techo sube a ~3.8 GB, manteniéndose operativo en producción dentro de los 8 GB de la VPS.
- **Rotación de logs** (`json-file`, `max-size: 10m`, `max-file: 3`) en todos los servicios, para evitar desbordes de disco.
- **Postgres protegido:** el puerto se vincula a `127.0.0.1:5435:5432` (solo loopback del host), eliminando exposición pública directa a internet.
- **`DATABASE_URL` por entorno:** cada servicio de backend la toma de su propio archivo de entorno (`.env.prod` / `.env.dev`).

### Estrategia de Caché del Frontend (PWA)

El frontend registra un service worker generado con `vite-plugin-pwa` (Workbox, modo `generateSW`) solo en el build de producción. La configuración vive en `frontend/pwa.config.ts` y la prueba `frontend/src/__tests__/service-worker.test.ts` la valida en cada `npm test`. Los datos de costos y márgenes dependen del rol (`COLLABORATOR` no los ve, `docs/especificacion-funcional.md` §8), así que la regla es que **ningún dato del comercio queda en caché del navegador**:

| Recurso | Estrategia | Motivo |
|---|---|---|
| JS, CSS e íconos del build | Precache, se sirven desde caché | Abren rápido. Llevan hash (o revisión de Workbox) y no contienen datos. |
| `offline.html` | Precache | Página de respaldo "Sin conexión" con botón Reintentar. Es autónoma: no carga React, Clerk ni la API. |
| Navegaciones de la app (`/dashboard`, `/productos`, ...) | `NetworkOnly`, con `offline.html` si falla la red | `index.html` siempre se pide a la red: con conexión se carga la versión publicada; sin conexión se ve "Sin conexión" y nunca una pantalla con datos viejos. |
| API (`/api/...`, en `api.margenx.tech` o en el mismo origen) | `NetworkOnly` | Las respuestas nunca se guardan. Las mutaciones (POST, PUT, DELETE) no pasan por ninguna regla y van directo a la red. |
| Denylist: `/api`, `/login` y sus pasos, `/__clerk` y URLs con parámetros `__clerk_*` | Sin intercepción para la navegación | Nunca reciben la página Sin conexión ni contenido en caché. La API de Clerk está en otro dominio y el service worker no la toca. |

* **Actualización:** modo `prompt`. La versión nueva queda en espera y la app muestra el aviso "Hay una versión nueva de MargenX" con **Actualizar** y **Más tarde** (`frontend/src/components/pwa-update-prompt.tsx`); no recarga sola en medio de un formulario. La app busca la versión nueva al abrirse y al volver a primer plano. Al actualizar, Workbox borra el precache de la versión anterior.
* **Cierre de sesión:** todos los caminos de cierre (manual, inactividad, sesión huérfana) llaman a `clearSessionCaches()` (`frontend/src/lib/serviceWorkerCache.ts`), que borra toda caché que no sea el precache. El precache se conserva porque solo tiene el shell del build y es lo que permite mostrar "Sin conexión" después de cerrar sesión.
* **Nginx** (`frontend/nginx.conf`): `sw.js`, `offline.html` e `index.html` no llevan hash y se sirven con `expires -1`, igual que el manifest, para que la versión nueva se detecte en la próxima apertura y el navegador no reutilice un HTML viejo. Los assets con hash conservan la caché de un año.

---

## 5. Estrategia de Pruebas y Calidad (QA)

### Plan de pruebas E2E con Playwright — Flujo crítico

**Suite 1: Recálculo de márgenes en cascada**

Escenario: Actualizar el costo de un insumo recalcula el margen de todos los productos relacionados
  Dado que existe una cuenta con el producto "Hamburguesa Clásica" que usa el insumo "Carne picada" (200g, costo $3.500/kg)
  Y el producto tiene un precio de venta de $4.500 y margen mínimo configurado en 30%
  Cuando el Administrador actualiza el costo de "Carne picada" a $4.200/kg
  Entonces el margen de "Hamburguesa Clásica" se recalcula automáticamente
  Y el producto se muestra marcado visualmente como "en alerta" si su nuevo margen es menor al 30%
  Y el Dashboard refleja el cambio sin necesidad de recargar la página

**Suite 2: Control de acceso del rol Colaborador y protección financiera**

Escenario: Un usuario Colaborador visualiza precios de salón pero no costos ni márgenes
  Dado que el usuario "colaborador@comercio.com" tiene rol COLLABORATOR en la cuenta
  Cuando accede al catálogo o vista de productos
  Entonces el sistema debe mostrar el nombre y el precio de venta al público
  Y no debe mostrar el campo de margen, costo de insumos ni costo total de receta
  Y una solicitud directa a la API debe responder con dichos campos financieros omitidos

**Suite 3: Aislamiento multiempresa**

Escenario: Un usuario de una cuenta no puede acceder a datos de otra cuenta
  Dado que existen dos cuentas distintas, "Cafetería A" y "Panadería B", cada una con sus propios productos
  Cuando un usuario autenticado de "Cafetería A" intenta acceder al ID de un producto perteneciente a "Panadería B"
  Entonces el sistema debe responder con un error de acceso no autorizado (403/404), sin exponer datos de la otra cuenta

Estas 3 suites son las **mínimas obligatorias** para el DoD del proyecto. Se ejecutan en cada Pull Request hacia `main` como parte del pipeline de CI.

### Estrategia del Script de Seed

- Ubicado en `backend/prisma/seed.ts`, ejecutable con `npx prisma db seed`.
- Genera al menos **2 cuentas distintas** (para demostrar y testear el aislamiento multiempresa) con datos realistas:
  - Cuenta 1 ("Panadería Central"): 10 insumos típicos y 4 productos con recetas cargadas.
  - Cuenta 2 ("Química GyJ"): 10 insumos y 4 productos de limpieza, para reforzar que los datos no se mezclan entre cuentas.
- Al menos 2 productos quedan deliberadamente con margen bajo o negativo desde la carga inicial, para que las alertas y el estado "en riesgo" sean visibles sin necesidad de editar nada primero.
- El script es **idempotente** (se puede correr varias veces sin duplicar datos), usando `upsert` de Prisma.

---

## 6. Backlog de Producto y Sprint Planning (Sprint 0 al 7)

Para mitigar riesgos técnicos, evitar dependencias bloqueantes y asegurar el cumplimiento de los hitos académicos exigidos tanto por la cátedra de Práctica Profesional Supervisada (Product Owner) como por Metodologías Ágiles (Cliente), el proyecto se estructura en un **Sprint 0 de fundaciones** y **7 Sprints de desarrollo**, de 2 semanas cada uno salvo el Sprint 3, que duró una (15 semanas en total, del 22/08 al 04/12/2026). El Sprint 7 se agregó cuando la cátedra movió la entrega final al 05/12/2026 (aviso de la docente del 12/11/2026); las fechas de cada sprint son las del campo Sprint del tablero.

La distribución del trabajo adopta un enfoque **Contract-First**: en los primeros días de cada iteración se definen los contratos TypeScript y schemas de Zod, permitiendo al Frontend avanzar en vistas desacopladas mediante **Zustand** mientras el Backend implementa las transacciones de base de datos, garantizando integraciones limpias hacia el final de cada sprint.

### Definition of Done (DoD) — Matriz aplicable a toda historia de usuario

| Criterio | Obligatorio |
| :---- | :---: |
| Código revisado y aprobado en Pull Request por al menos 1 compañero (Peer Review) | Sí |
| Pipeline de CI (lint + typecheck estricto + tests unitarios y de compilación) en verde | Sí |
| Funcionalidad probada manualmente en el entorno estandarizado de DevContainers | Sí |
| Criterios de aceptación redactados en formato Gherkin cumplidos al 100% | Sí |
| Sin errores de consola ni advertencias críticas de linter en navegador o terminal | Sí |
| Diseño Mobile-First verificado desde 360px de ancho sin desbordes horizontales | Sí (historias Frontend) |
| Endpoints documentados formalmente con contratos TypeScript y códigos HTTP | Sí (historias Backend) |
| Desplegado y verificado en la VPS Donweb (`dev.margenx.tech` o `margenx.tech`) | Sí (Sprint 1 en adelante) |
| Colección de Postman o suite de Playwright actualizada según el módulo | Sí |

---

### Historias de Usuario y Tareas Técnicas por Sprint (Sprint 0 al 7)

#### Sprint 0: Setup Técnico y Arquitectura (22/08 al 04/09) — [Completado]
* **Hito Cátedra:** Requerimientos, backlog, diseño y arquitectura (Clase 05/09).
* **Entregable:** Entorno estandarizado con DevContainers, PostgreSQL 16 y n8n desplegados en VPS Donweb con SSL, esquema Prisma migrado, autenticación base con Clerk y módulo inicial de Insumos.
* **Tareas completadas:**
  * [FE] Setup base de Tailwind CSS y React Router (Completado).
  * [FE] Wireframes en Figma y maquetado estático inicial (Completado).
  * [BE] Migración inicial de Prisma y spike técnico con Clerk (Completado).
  * [BE] Endpoints CRUD para Insumos y extensión del modelo Account (Completado).
  * [QA] Planilla de Seed con comercios reales, casos Gherkin y setup de Playwright (Completado).
  * [DEVOPS] Setup VPS y n8n, Acta de Equipo, branch rules, plantilla PR y DNS/SSL (Completado).
  * [SCRUM/DOCS] Acta de Cierre Sprint 0, inicialización de ADRs y CHANGELOG (Completado).

#### Sprint 1: Gestión de Insumos, Productos Base y CI/CD en VPS (05/09 al 18/09) — [Completado]
* **Hito Cátedra:** Repositorio, ramas, Pull Requests y CI/CD configurado (Clase 19/09).
* **Entregable:** Módulo de Insumos y Productos base funcionando de punta a punta, validados con Zod, testeados en Postman, poblados con Seed idempotente y desplegados en la VPS Donweb (entornos dev y prod) con CD automático vía Docker Hub.
* **Frontend (Federico Paal):**
  * [FE] Maquetado de vista de Insumos y Productos con tablas responsive y Empty States (Completado).
  * [FE] Formularios con validación estricta Zod y React Hook Form (Completado).
  * [FE] Integración Frontend / Backend: ClerkProvider, capa de servicios y consumo de API (Completado).
  * [FE] Integración de API con manejo de estados de carga (Skeletons) y error (Completado).
* **Backend (Mauricio Barreras):**
  * [BE] Middleware global de manejo y estandarización de errores HTTP (Completado).
  * [BE] Paginación y Ordenamiento (Sorting) nativo para la API de Insumos (Completado).
* **QA / PO (Leandro Herrera):**
  * [QA/BE] Script de Seed idempotente en `prisma/seed.ts` para comercios piloto (Completado).
  * [QA] Redacción de Casos de Prueba manuales en Gherkin para Insumos y Productos (Completado).
  * [QA] Colección de Pruebas Automatizadas de API para Insumos en Postman/Newman (Completado).
  * [QA] Colección de Pruebas Automatizadas de API para Productos en Postman/Newman (Completado).
* **DevOps / SM (Darío Giménez):**
  * [DEVOPS] Pipeline de Despliegue Continuo (CD) a VPS vía Docker Hub y Nginx (Completado).
  * [DEVOPS] Automatización de migraciones de Prisma en el pipeline de deploy (Completado).
  * [DEVOPS] Configuración de notificaciones de CI/CD en Discord vía Webhooks (Completado).

#### Sprint 2: MVP Core — Recetas Compuestas y Cálculo en Vivo (19/09/2026 al 02/10/2026) — [Completado]
* **Hito Cátedra:** Demo del MVP Core desplegado en Producción (`https://margenx.tech`).
* **Entregable:** Ficha de producto terminada con receta compuesta, cálculo matemático en tiempo real, soporte para productos borrador sin costear, vista de detalle/edición dinámica y suite E2E de Playwright operativa.
* **Backend (Mauricio Barreras):**
  * [BE] Endpoints CRUD de Productos y Recetas con soporte de estado "Sin Costear" (RF-02 a RF-05, RF-16, Completado).
  * [BE] Motor de cálculo financiero con tipos `Prisma.Decimal` y tests unitarios de precisión aritmética (RF-04, RF-05, Completado).
* **Frontend (Federico Paal):**
  * [FE] Editor interactivo de recetas con selector dinámico de insumos y cálculo reactivo en Zustand (RF-03, RNF-04, Completado).
  * [FE] Vista dinámica de Detalle, Edición y Eliminación de Producto en `/productos/:id` para consultar y modificar fichas técnicas individuales (RF-02, RF-09, Completado).
  * [FE] Conexión de API para guardar productos con receta compuesta y manejo de estados de carga y error (RF-02, RF-03, Completado).
* **QA (Leandro Herrera):**
  * [QA] Suite de pruebas automatizadas E2E de Recálculo de Margen y Aislamiento en Playwright (TC-MRG-01, TC-SEC-01, Completado).
  * [QA] Validación de precisión aritmética en fórmulas financieras y casos borde de recetas (Completado).
* **DevOps (Darío Giménez):**
  * [DEVOPS] Integración de Playwright en GitHub Actions con bloqueo de PRs defectuosos y reportes HTML (Completado).
  * [DEVOPS] Puesta a punto y despliegue del entorno de Producción (`https://margenx.tech`) para la Demo oficial del MVP (Completado).

#### Sprint 3: Dashboard de Rentabilidad, Roles (RBAC) y Dominio Multi-Proveedor (03/10 al 10/10) — [Completado]
* **Hito Cátedra:** Pruebas en clase con usuarios reales y QA (Clase 17/10).
* **Entregable:** Dashboard con semáforo de rentabilidad, rol Colaborador restringido a nivel de API y UI sin acceso a costos/márgenes, modelo de base de datos multi-proveedor con historial de precios y factores de conversión de empaque, y optimización de imágenes Docker con límites de memoria en la VPS (Release v0.4.0).
* **Backend (Mauricio Barreras):**
  * [BE] Migración Prisma de los modelos `Supplier`, `SupplierIngredient` y `PriceHistory` (RF-13, Completado).
  * [BE] CRUD de Proveedores con registro automático de historial de precios (RF-13, RNF-08, Completado).
  * [BE] Lógica de conversión de empaques mayoristas a costo unitario equivalente (RF-13, Completado).
  * [BE] Middleware RBAC de sanitización financiera para el rol `COLLABORATOR` (RF-11, RF-12, RNF-09, Completado).
  * [BE] Endpoints de métricas agregadas para el Dashboard (RF-06, RF-09, Completado).
  * [BE] Upsert de precios de presentación de proveedor, reemplazando el 409 Conflict al reasociar un insumo con un proveedor ya existente (RF-13, Completado).
* **Frontend (Federico Paal, con colaboración de Darío Giménez):**
  * [FE] Dashboard integrado con métricas reales de la API (RF-09, Completado).
  * [FE] Semáforo de Margen con Recharts y histograma de distribución de salud financiera (RF-07, Completado).
  * [FE] Adaptación de UI por Rol: ocultamiento estricto de columnas financieras a Colaboradores (RF-12, Completado).
  * [FE] Gestión de proveedores por insumo con calculadora de empaques mayoristas (RF-13, Completado).
  * [FE] Visualización del historial de variaciones de costo en el insumo (RF-13, Completado).
  * [FE] Blindaje defensivo de UI ante campos ausentes/sanitizados para `COLLABORATOR` (RNF-09, Completado).
  * [FE] Comparativa de proveedores y conmutación de predeterminado en la ficha de insumo (RF-13, Completado).
* **QA / PO (Leandro Herrera):**
  * [QA/PO] Redacción del protocolo de pruebas in-situ con clientes reales en mobile 360px (Completado).
  * [QA] Suite E2E en Playwright (`rbac-security.spec.ts`) para verificación de seguridad RBAC (Completado).
  * [QA] Colección Postman/Newman de precisión en factores de conversión mayorista (Completado).
* **DevOps (Darío Giménez):**
  * [DEVOPS] Optimización de imágenes Docker con multi-stage builds, límites de memoria por contenedor y rotación de logs en la VPS (RNF-01, Completado).

#### Sprint 4: Recálculo en Cascada y Automatización n8n "Zero-Click" (11/10 al 24/10) — [Completado]
* **Hito Cátedra:** Presentación para el Product Owner y Pitch de venta comercial (Clase 31/10).
* **Entregable:** Motor transaccional de recálculo masivo en backend ante variaciones de costos de insumos, automatización de alertas por email en n8n y pipeline de ingesta masiva de listas de precios con descarte estricto anti-polución y reglas de cuarentena.
* **Backend (Mauricio Barreras):**
  * [BE] Recálculo en cascada transaccional masivo con guarda Zero-Variation (RF-08, Completado).
  * [BE] Endpoint de ingesta masiva con cabecera de secreto criptográfico y validación Zod (RF-14, Completado).
  * [BE] Disparo asíncrono de Webhook `margin.alert.triggered` tras commit transaccional enriquecido con contacto de comercio (Completado).
  * [BE] Lógica de Filtro Anti-Pollution batch y bandeja de Cuarentena para aumentos anómalos >50% (RF-14, Completado).
* **Frontend (Federico Paal):**
  * [FE] Refactorización y modularización de la Ficha Técnica de Producto en subcomponentes desacoplados (Completado).
  * [FE] Modularización de Catálogo de Insumos y Dashboard (Completado).
  * [FE] Reflejo reactivo en UI ante recálculos en cascada y sistema global de Toasts de alerta (RF-08, RNF-04, Completado).
* **DevOps / n8n (Darío Giménez):**
  * [DEVOPS] Infraestructura de Correo Catch-All en Cloudflare y relay SMTP autenticado en Brevo (Completado).
  * [DEVOPS] Workflow n8n de despacho de alertas críticas vía Brevo SMTP con plantilla HTML responsive y sin imágenes externas (RF-08, RNF-10, Completado).
  * [DEVOPS] Script de monitoreo preventivo de memoria RAM en VPS Donweb (`monitor-memory.sh`) con alertas Embed a Discord (Completado).
  * [DEVOPS] Workflow n8n para ingesta automatizada de listas mayoristas adjuntas por correo (CSV/Excel/Google Sheets) (RF-14, Completado).
* **QA / PO (Leandro Herrera):**
  * [QA] Ejecución presencial del protocolo de pruebas in-situ en 360px con Química GyJ (Completado).
  * [QA] Suite E2E en Playwright para validación del flujo integral de recálculo en cascada (Completado).
  * [QA] Pruebas de concurrencia y estrés sobre recálculos masivos de recetas (Completado).

#### Sprint 5: Proveedores, PWA, Deuda Técnica y Endurecimiento (25/10 al 07/11) — [Completado]
* **Hito Cátedra:** Entrega 6 a la cátedra y release `v0.6.0` (07/11).
* **Entregable:** Vista y detalle de proveedores con cuarentena integrada, código de artículo y carga masiva de insumos (camino B); PWA instalable con sesión persistente y página offline; accesibilidad de diálogos y formularios; backup diario con ensayo de restauración; endurecimiento de la VPS y de Nginx; Node 22 LTS con CI completo; documentación sincronizada con el código. Smart Purchasing, el reporte PDF semanal y la meta de Lighthouse se reprogramaron al Sprint 6.
* **Backend:**
  * [BE] Integridad de datos en la base (unicidad y validación de decimales).
  * [BE] Código de artículo en el alta de presentaciones y detalle de proveedor.
  * [BE] Carga masiva de insumos por plantilla (camino B).
  * [BE] Recálculo en cascada en lote.
  * [BE] Límites de cuerpo, error 413 y cabeceras de seguridad con helmet.
  * [BE] Receta sin cantidades ni costos para el colaborador.
* **Frontend:**
  * [FE] Guards de rutas y nombres de producto; entrada numérica en formato es-AR; asociar empaque sin pisar el predeterminado.
  * [FE] Vista de proveedores, detalle de proveedor, cuarentena integrada y dirección de ingesta.
  * [FE] Carga masiva de insumos (camino B).
  * [FE] PWA instalable, sesión persistente en modo standalone, service worker y página offline; página de privacidad y guía de instalación (RNF-11).
  * [FE] Errores con reintento, diálogos accesibles y teclado, etiquetas y validación de formularios.
* **DevOps / n8n:**
  * [DEVOPS] Clerk de producción en una cuenta empresarial y cuenta Demo en producción.
  * [DEVOPS] Backup diario de PostgreSQL y ensayo de restauración.
  * [DEVOPS] Endurecimiento de la VPS y de Nginx (cabeceras, www y vencimientos de certificados).
  * [DEVOPS] Node 22 LTS, CI completo con auditoría de dependencias y Dependabot.
  * [N8N] Activación de la ingesta automática y rediseño del correo de resumen.
* **QA / Documentación:**
  * [QA] Cobertura unitaria del 90 % en backend y frontend; colecciones de Postman al contrato vigente.
  * [QA] Recorrido por rol en dispositivos reales y regresión del sprint con matriz de defectos.
  * [DOCS] ADR del costo vigente, la cuarentena y el canal de ingesta; especificación funcional unificada; convención de docs como código; documentos históricos; READMEs, runbook y manual de usuario.

#### Sprint 6: Smart Purchasing, Reporte PDF, Invitación de Colaboradores y Pulido de la App (07/11 al 20/11) — [Completado]
* **Hito Cátedra:** Clase de pre-entrega (21/11), con la Sprint Review.
* **Entregable:** Compras inteligentes (API y pantalla), reporte semanal de márgenes en PDF por correo y descarga desde la app, invitación de colaboradores desde Perfil, búsqueda y paginación de todo el catálogo, métricas del panel sobre todo el catálogo, retoques visuales, avisos y pie de página, y correcciones de usabilidad, formato y accesibilidad. El detalle está en `docs/retrospectivas/acta-cierre-sprint-6.md`.
* **Frontend:**
  * [FE] Pantalla de compras sugeridas en `/compras` (RF-15). *Reprogramado desde el Sprint 5.*
  * [FE] Descarga del reporte en PDF y estado real del reporte en Perfil. *Reprogramado desde el Sprint 5.*
  * [FE] Paginación y búsqueda en insumos, productos, recetas y detalle de proveedor.
  * [FE] Panel: histograma, catálogo y margen promedio sobre todo el catálogo.
  * [FE] Ficha del insumo: editar nombre y unidad, ver dónde se usa e historial reciente primero.
  * [FE] Cantidades de receta en gramos o mililitros; formato es-AR en importes, porcentajes, cantidades y plantilla Excel.
  * [FE] Selector de insumos de la receta, un solo nombre para cada estado de margen y accesibilidad de los campos de producto.
  * [FE] Modales y barras fijas en mobile, Perfil sin interruptores que no guardan y pantallas públicas con sesión iniciada.
  * [FE] Retoques visuales en panel, insumos y proveedores; pie de página con Soporte y Documentación; avisos de error, de cambios sin guardar y de colaborador redirigido.
  * [FE] Zona segura de iOS en la app instalada.
* **Backend:**
  * [BE] API de compras sugeridas y vista previa de pedido, agrupadas por proveedor más conveniente (RF-15). *Reprogramado desde el Sprint 5.*
  * [BE] API del reporte semanal de márgenes: endpoints internos para n8n y descarga desde la app. *Reprogramado desde el Sprint 5.*
  * [BE] Invitación de colaboradores por mail desde Perfil (ADR-008).
  * [BE] Búsqueda por nombre en insumos y productos, paginación de presentaciones y productos que usan un insumo.
  * [BE] Buckets del histograma y margen promedio robusto (mediana) en las métricas del panel.
  * [BE] Unidad de los insumos unificada en `u`.
* **DevOps / n8n:**
  * [N8N] Workflow semanal del reporte de márgenes en PDF con Gotenberg. *Reprogramado desde el Sprint 5.*
  * [N8N] Rediseño del correo de resumen de ingesta y enlace de respaldo del correo de alerta.
  * [DEVOPS] Vitest y su cobertura en la misma versión mayor en backend y frontend; DevContainer sincronizado con la rama.
* **QA / Documentación / Scrum:**
  * [QA] Enlace del correo de alerta probado en iPhone y capturas de la guía de instalación.
  * [DOCS] SAD, especificación funcional y plan de entregas alineados en alcance y calendario.
  * [SCRUM] Retrospectiva pendiente del Sprint 5, Sprint Review del 21/11 y acta de cierre del Sprint 6.

#### Sprint 7: Release v1.0.0 y Defensa (21/11 al 04/12) — [Completado — Tag v1.0.0]
* **Hito Cátedra:** Entrega final de la cursada (05/12/2026).
* **Congelamiento de funcionalidades:** concretado el 28/11/2026 (tag `v1.0.0`, commit `317a364dca1dda0ef390fed54b71a4048f59c75f`).
* **Entregable:** Release `v1.0.0` en producción, documentación interactiva de la API (`/api/docs`), regresión completa con matriz de trazabilidad (0 defectos graves, 13/13 colecciones Newman en verde), documentos finales actualizados, video demo comercial y defensa.
* **Cambio de alcance del 22/11/2026:** entra el módulo de ventas con ticket no fiscal, caja por turnos y ganancia real, detrás del control de módulos (ADR-010). El 27/11 se decidió mostrarlo también en la cuenta Demo de producción, desde la v1.0.0. El monitor de disponibilidad pasa a la Fase 2 (v1.1).
* **Backend:**
  * [BE] Documentación interactiva de la API con Swagger / OpenAPI en `/api/docs`.
  * [BE] Compras sugeridas por impacto en el margen (sin calculadora de bultos ni pedido semanal).
* **Full stack (módulo de ventas, ADR-010):**
  * [BE] Control de módulos por plan y por cuenta, modelo de ventas y caja (migración aditiva) y seed de ventas de la cuenta Demo.
  * [FS] Venta rápida con ticket no fiscal; turnos y cierre de caja; ganancia real en el panel y en el reporte semanal.
* **DevOps / n8n:**
  * [DEVOPS] Release `v1.0.0`: congelamiento, merge a `main`, etiqueta, rotación de credenciales y runbook de release corregido.
* **QA / PO:**
  * [QA] Auditoría de Lighthouse > 90 a 360 px (RNF-01, RNF-02). *Reprogramado desde el Sprint 6.*
  * [QA] Regresión final completa y matriz de trazabilidad de RF-01 a RF-20 y de RNF-01 a RNF-11, incluida la compatibilidad de navegadores (RNF-07).
* **Documentación / Scrum (todo el equipo):**
  * [DOCS] Entregables finales: documentación técnica, manual de usuario, presentación y TPI de Metodologías Ágiles, con la tabla de alcance de §1.
  * [SCRUM] Balance de impacto en los comercios piloto, video demo de 3 minutos, ensayo de la defensa y acta final.

---

## 7. Estructura del Repositorio y Reglas de Trabajo

### 7.1. Estructura de Carpetas del Proyecto

El proyecto está organizado bajo la modalidad de monorepositorio ordenado, separando claramente la capa de presentación (Frontend SPA), la capa de servicios y datos (Backend REST con Prisma), la automatización satélite (n8n en VPS) y los entornos estandarizados de desarrollo (DevContainers):
[![Estructura de Carpetas](https://drive.google.com/file/d/1TD8Mm97lGAnoF1H6eJ6Eto_Ltv8FDxgG/view?usp=sharing)](https://drive.google.com/file/d/1TD8Mm97lGAnoF1H6eJ6Eto_Ltv8FDxgG/view?usp=sharing)
[Clic sobre el diagrama o este link para abrirlo en alta resolución](https://drive.google.com/file/d/1TD8Mm97lGAnoF1H6eJ6Eto_Ltv8FDxgG/view?usp=sharing)

### 7.2. Convención de Ramas (GitFlow Simplificado)

Para garantizar la estabilidad del código en producción y permitir integración continua sin bloqueos, se adopta un flujo GitFlow simplificado con ramas protegidas:

* **main:** Rama de producción. No acepta push directo: solo recibe código por Pull Request desde develop o ramas de release (el rol de administrador tiene bypass en el ruleset, `docs/politica-proteccion-main.md` §1.1). Cada merge exitoso dispara el despliegue automático hacia producción en la VPS Donweb (`margenx.tech`).
* **develop:** Rama de integración continua del equipo. Es la base de trabajo diaria donde convergen todas las funcionalidades finalizadas y verificadas por CI. Cada merge dispara el despliegue automático hacia staging (`dev.margenx.tech`).
* **`N-slug` (ramas de trabajo):** Una rama aislada por cada issue del tablero de GitHub Projects, sea funcionalidad, corrección de defectos o documentación. Se crea desde la issue con el botón **Create a branch** de GitHub, con base `develop`, y se reintegra exclusivamente hacia `develop` mediante Pull Request. `N` es el número de la issue y `slug` su título en minúsculas ASCII con guiones (ej. `31-fe-maquetado-insumos`); si el título tiene tildes o eñes, se editan en el diálogo del botón. El número de la issue debe ser el primer número del nombre, porque es el que usa la automatización del tablero (ver `docs/definition-of-done.md` §1).

### 7.3. Reglas de Pull Requests

1. **Prohibición de Push Directo:** Nadie hace push directo a main o develop: todo cambio ingresa por Pull Request. Los rulesets tienen como bypass al rol de administrador y GitHub no se lo impide (`docs/politica-proteccion-main.md` §1.1), así que para ese rol es una regla del equipo, no un bloqueo.
2. **Revisión por Pares Obligatoria (Peer Review):** Todo Pull Request hacia develop requiere la aprobación formal de al menos un compañero de equipo antes de habilitar su fusión (no se permite la autoaprobación). El Pull Request de release hacia main no pide aprobaciones en el ruleset: reúne cambios que ya se aprobaron uno por uno y lo controla la lista de verificación de `docs/runbook-release.md`.
3. **Integración Continua Obligatoria (CI en Verde):** El pipeline automatizado de GitHub Actions (linters, typecheck estricto de TypeScript y compilación de producción) debe finalizar con éxito. El botón de merge permanece bloqueado si el CI falla.
4. **Trazabilidad con el Backlog:** Todo Pull Request debe utilizar la plantilla estándar (`.github/PULL_REQUEST_TEMPLATE.md`) y vincular explícitamente el número de issue correspondiente mediante palabras clave de cierre (ej. `Closes #<numero-issue>`). El Pull Request de release (`develop` → `main`) usa `Refs #<numero-issue>` por cada issue incluida, porque esas issues ya se cerraron al integrarse en develop (`CONTRIBUTING.md` §3).
5. **Método de Merge según la Rama Destino:** Hacia develop se usa obligatoriamente Squash and Merge, que condensa los commits intermedios de trabajo en un único commit descriptivo. Hacia main (release) se usa únicamente "Create a merge commit", sin squash ni rebase, para que main y develop conserven la misma historia (`docs/politica-proteccion-main.md` §2.4). El procedimiento completo del release está en `docs/runbook-release.md`.
6. **Convención de Commits Semánticos:** Los mensajes de commit siguen la convención internacional Conventional Commits con la estructura `tipo(módulo): descripción breve` (ej. `feat(ingredients): agregar paginación y ordenamiento`, `fix(auth): corregir expiración del token jwt`).

### 7.4. Estándares de Documentación y Gobernanza Técnica (Docs-as-Code)

Para evitar la obsolescencia documental y garantizar que la arquitectura evolucione a la par del código fuente, el equipo adopta el estándar industrial de Docs-as-Code:

* **Registros de Decisiones de Arquitectura (ADRs):** Las decisiones de diseño no reversibles se documentan en archivos Markdown bajo `docs/adr/` con estructura de Contexto, Decisión y Consecuencias. Decisiones ya adoptadas:
  * **ADR-001:** Adopción de Clerk para autenticación delegada y control RBAC.
  * **ADR-002:** Despliegue Consolidado 100% en VPS Donweb (Frontend, Backend, PostgreSQL 16 interno y n8n bajo Docker Compose con Nginx Host y doble entorno Staging/Prod a costo $0), reemplazando la arquitectura híbrida Azure + VPS evaluada inicialmente.
  * **ADR-003:** Orquestador satélite n8n desacoplado del monolito vía Webhooks HTTP asíncronos para alertas y generación de PDFs.
  * **ADR-004:** Adopción del Margen Comercial sobre Precio de Venta (Profit Margin) en lugar del Recargo sobre Costo (Markup).
  * **ADR-005:** Costo vigente desde la presentación predeterminada, retención en cuarentena de precios anómalos y canal de ingesta desatendida.
  * **ADR-006:** Sesión persistente en la app instalada (PWA standalone), regida solo por la duración configurada en Clerk, y URL de retorno tras el login.
  * **ADR-007:** Modelo RBAC con dos roles fijos (`ADMIN` y `COLLABORATOR`) en lugar de permisos granulares, con sanitización de datos financieros en el backend.
  * **ADR-008:** Alta de colaboradores por invitación de Clerk: el ADMIN invita por mail, la cuenta y el rol viajan en `publicMetadata` y el `User` se crea en el primer inicio de sesión. La creación de cuentas sigue en Concierge MVP.
  * **ADR-009:** Reporte semanal en PDF generado en n8n con Gotenberg (`gotenberg/gotenberg:8.40.0`) y endpoints internos `/api/internal/reports/*` protegidos en Nginx.
  * **ADR-010:** Módulo de ventas con ticket no fiscal, caja por turnos y ganancia real detrás de un control de módulos por plan y por cuenta (`AccountFeature`), y reenfoque de Compras sugeridas por impacto en el margen.
  * **ADR-011:** Resolución transaccional del costo manual de un insumo cuando contradice su presentación predeterminada (`update-presentation` o `clear-default`).
* **Contratos de API Vivos (Living Documentation):** La documentación de endpoints se mantiene sincronizada con el código mediante la especificación OpenAPI 3.1 (`backend/openapi/openapi.yaml`), servida en vivo en `/api/docs` y `/api/docs/openapi.json` con verificación automática contra Express (`backend/src/docs/routeInspector.ts`), además de las 13 colecciones de Postman/Newman versionadas en `backend/tests/postman/`.
* **Registro de Cambios y Versionado Semántico (CHANGELOG):** Se adopta el estándar Keep a Changelog en el archivo raíz `CHANGELOG.md` junto a versionado semántico (SemVer), etiquetando cada cierre de sprint con tags anotados en Git (ej. `v0.1.0`, `v0.4.0`, `v1.0.0`).
* **README como Fuente Única de Onboarding:** El archivo `README.md` principal garantiza que cualquier desarrollador levante el stack local completo en menos de 10 minutos utilizando Docker DevContainers, documentando variables de entorno (`.env.example`), diagramas y comandos de test.