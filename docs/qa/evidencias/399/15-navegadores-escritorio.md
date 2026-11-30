# Recorrido en navegadores de escritorio (RNF-07) y medición de RNF-01, 28/11/2026

Issue #399. Corrido en `dev.margenx.tech` (staging, el mismo commit que `develop`) con la cuenta Demo, a 1366 × 768, con Playwright desde el entorno de desarrollo.

**Cómo se inicia sesión:** con el inicio de sesión de prueba de Clerk (`@clerk/testing`), el mismo que usa el E2E, para `demo-admin@margenx.tech` y `demo-colab@margenx.tech`. Como no pasa por la pantalla de login, la prueba pone la marca de sesión del navegador (`margenx_session=active`) que pone esa pantalla; sin ella, `ProtectedRoute` cierra la sesión por huérfana (ADR-006).

**Solo lectura:** se navega y se lee; no se guarda ni se cambia nada en staging.

**Qué se controla en cada pantalla:**
- la ruta final, incluida la redirección del colaborador;
- un título visible;
- cero errores de página;
- cero errores de consola, salvo los avisos conocidos: claves de desarrollo de Clerk y la CSP en modo "solo reporte" (§6 del reporte);
- cero respuestas ≥ 400 de la API.

## Navegadores

| Navegador | Versión | Administrador (8 pantallas) | Colaborador (4 pantallas y sin costo ni margen) | Visitante (portada, `/instalar` y `/dashboard` sin sesión → `/login`) |
|---|---|---|---|---|
| Chrome (Chromium de Playwright) | 159.0.8154.6 | ✅ | ✅ | ✅ |
| Firefox (de Playwright) | 159.0 | ✅ | ✅ | ✅ |
| Microsoft Edge (estable) | 158.0.4370.45 | ✅ | ✅ | ✅ |

**Pantallas del administrador:**
- `/dashboard`, `/insumos`, `/productos` y la ficha de "Alfajores de dulce de leche — docena";
- `/proveedores`, `/compras`, `/ventas` y `/perfil`;
- cada una con su título visible entre 1,3 y 2,3 s.

**Colaborador:**
- `/productos` y `/ventas` cargan;
- `/compras` e `/insumos` llevan a `/productos`;
- la tabla de Productos tiene solo "Nombre del producto" y "Precio de venta", sin etiquetas de margen.

**Firefox** informa los avisos de la CSP como errores de JavaScript (`worker-src`, `connect-src` y `script-src`) y rechaza la cookie `_cfuvid` de la instancia de desarrollo de Clerk. Son el mismo hallazgo de la CSP, sin efecto en la app.

**Fuera de este recorrido:** se probó una versión por navegador, la actual, no "las dos últimas" de RNF-07. Chrome es el Chromium de Playwright, no Google Chrome.

**Capturas:** `15-<navegador>-<rol>-<pantalla>.png`. Son el panel y la ficha del administrador, Productos del colaborador, la redirección de `/compras` y la portada.

## RNF-01

**Condiciones:**
- Chromium con 20 Mbps de bajada, 5 de subida y 40 ms de latencia (CDP `Network.emulateNetworkConditions`);
- la CPU 4× más lenta (`Emulation.setCPUThrottlingRate`);
- LCP con `PerformanceObserver`;
- datos en `16-rnf01-lcp.json`.

**En frío (primera visita, sin caché ni service worker)**, dos corridas de dos mediciones cada una:

| Vista | LCP (ms), de menor a mayor |
|---|---|
| `/` (portada, sin sesión) | 1516, 1536, 1576, 1664 |
| `/dashboard` | 1788, 1800, 1912, 2056 |
| `/insumos` | 2024, 2316, 5724, 5812 |
| `/productos` | 1672, 1720, 2048, 2184 |
| `/productos/:id` | 2032, 2032, 2092, 2352 |
| `/compras` | 2732, 2764, 2876, 6952 |
| `/ventas` | 2056, 5812, 5848, 5912 |

En total, 9 de 28 por debajo de 2 s (32 %); con sesión, 5 de 24. El FCP de las vistas con sesión es de 0,45 a 0,8 s: el LCP llega cuando responden Clerk y la API.

**En caliente (app ya visitada, con el service worker cargado; recarga completa):**

| Vista | LCP (ms) |
|---|---|
| `/dashboard` | 992, 924 |
| `/insumos` | 952, 1020 |
| `/productos` | 992, 912 |
| `/productos/:id` | 1404, 1080 |
| `/compras` | 1644, 1628 |
| `/ventas` | 1052, 976 |

12 de 12 por debajo de 2 s (máximo 1644 ms).

**Límites de la medición:**
- la red simulada se suma a la latencia real entre el entorno de desarrollo y la VPS;
- staging usa la instancia de desarrollo de Clerk;
- la cuenta Demo de staging tiene el volumen de prueba cargado: 226 insumos y 344 productos.
