# Borrador: capturas para el manual de usuario

> **Borrador de trabajo (21/11/2026). No es parte del manual publicado.**
> Reúne las capturas del recorrido de cliente en staging (`docs/qa/evidencias/recorrido-cliente/`) y dice en qué capítulo y sección del manual va cada una, qué texto alternativo lleva y qué falta capturar.
> Antes de pasarlas al manual: convertirlas a `.webp`, guardarlas en la carpeta de imágenes del manual con el nombre del marcador `CAPTURA SUGERIDA` que reemplazan, y rehacer las que muestran un defecto todavía abierto (columna "Rehacer después de").
> Ninguna captura tiene correos, fotos de perfil ni datos personales. Las direcciones `.example` de los proveedores son ficticias.

## Estado al 30/11/2026

Pasaron al manual las capturas del recorrido en celulares de la regresión de la v1.0.0 (28/11, staging, cuenta Demo; evidencia en `docs/qa/evidencias/399/18-celulares.md`). Son de un Android y un iPhone reales, en `.webp` a 720 px de ancho como las del capítulo 07. En la de Colaboradores, el correo de la invitación está tapado.

| Capítulo | Marcador o sección | Captura del manual |
|---|---|---|
| 01 | `01-landing-mobile` | portada en Safari |
| 01 | `01-modal-edicion-insumo` | edición de Manteca (demo), con "Se usa en" |
| 02 | `02-rutas-bottom-nav-comparativa` | menú del administrador, panel de Más y menú del colaborador |
| 03 | `03-colaborador-productos` | productos del colaborador |
| 03 | "Aviso al abrir una pantalla del administrador" | `03-colaborador-aviso-admin.webp` |
| 04 | `02-bandeja-cuarentena` | cacao amargo retenido (+75,0 %) |
| 05 | `05-colaboradores-invitar` | invitación pendiente, aviso del 409 y colaborador activo |
| 06 | `06-panel-mobile` | panel con la ganancia real, las tarjetas y el histograma |
| 08 | `08-reporte-descarga` | botón "Descargar reporte (PDF)" del panel (sin el aviso de error) |
| 08 | "Qué trae el PDF" | `08-reporte-pdf.webp` |
| 09 | `09-ventas-ticket` | ticket con Imprimir, Descargar PDF y WhatsApp |
| 09 | `09-ventas-cierre` | arqueo con "Justo $0,00" |

**Siguen sin captura** (el marcador queda en el capítulo): `01-modal-nuevo-insumo`, `01-carga-masiva-preview`, `03-colaborador-detalle-producto`, `02-proveedores-lista-mobile`, `02-modal-alta-proveedor`, `02-dialogo-baja-proveedor`, `02-detalle-proveedor-presentaciones`, `09-ventas-turno`, `09-ventas-nueva` y `09-ventas-ganancia`. El aviso de error de `08-reporte-descarga` tampoco tiene captura.

Las tablas de abajo quedan como estaban el 22/11.

## Cómo usar este borrador

1. Elegí el capítulo.
2. Para cada fila con estado **Lista**, copiá la imagen, reemplazá el marcador `<!-- [CAPTURA 360PX SUGERIDA: …] -->` del capítulo por `![texto alternativo](ruta)` y borrá el marcador.
3. Las filas **Rehacer** esperan a que se cierre la issue indicada. Las filas **Falta** son capturas que todavía no existen.

---

## 01 · Primeros pasos (`01-primeros-pasos.md`)

| Marcador | Captura del recorrido | Estado | Texto alternativo propuesto |
|---|---|---|---|
| `01-landing-mobile` | — (hay `01-landing-escritorio.jpg`, en escritorio) | Falta a 360 px | Portada de MargenX en el celular con los botones "Ingresar al sistema" y "Ver innovaciones" |
| `01-modal-nuevo-insumo` | `09-alta-rapida-insumo.jpg` | Rehacer desde Insumos (esta es el alta rápida dentro de una receta) | Formulario "Nuevo insumo" con nombre, unidad (kg, litro, unidad) y costo unitario |
| `01-carga-masiva-preview` | `07-planilla-revision.jpg` | Lista (escritorio; sumar una a 360 px) | Revisión de la planilla con las pestañas Válidas (3), Repetidas (1) y Con error (1) |
| `01-modal-edicion-insumo` | `06-insumo-se-usa-en.jpg` | Rehacer después de QA7-08 (#433) (rótulo del precio en "Se usa en") y QA7-01 (#426) (unidad bloqueada) | Ficha de un insumo con sus proveedores, nombre, unidad, costo y la lista "Se usa en" |
| (sin marcador) Historial de variaciones | `05-insumo-historial-kg-a-litro.jpg` | Rehacer después de QA7-08 (#433) (el historial no muestra la unidad) | Historial de costos de un insumo con el precio anterior tachado, el nuevo y la variación |
| (sin marcador) Borrar un insumo usado | `08-insumo-borrar-en-receta-409.jpg` | Lista | Aviso "No se puede eliminar el insumo porque forma parte de una o más recetas activas" |
| (sin marcador) Insumos en el celular | `16-insumos-360.jpg` | Lista | Lista de insumos a 360 px con el buscador, el aviso de cuarentena y el botón "+ Nuevo Insumo" |

Texto sugerido para "Borrar un insumo usado": *Si el insumo está en alguna receta, MargenX no te deja borrarlo y te avisa. Primero sacalo de las recetas que lo usan (las ves en "Se usa en").*

## 02 · Rutas y roles (`02-rutas-y-roles.md`)

| Marcador | Captura del recorrido | Estado | Texto alternativo propuesto |
|---|---|---|---|
| `02-rutas-bottom-nav-comparativa` | `15-panel-360-nav-truncada.jpg` (solo admin) | Rehacer después de QA7-12 (#437) ("Proveedo…" cortado) y sumar la del colaborador | Menú inferior del administrador con seis pestañas y el del colaborador con tres |

## 03 · Rol colaborador (`03-colaborador.md`)

| Marcador | Captura del recorrido | Estado | Texto alternativo propuesto |
|---|---|---|---|
| `03-colaborador-productos` | `20-colaborador-panel.jpg` | Rehacer después de QA7-03 (#428) (hoy muestra productos en borrador a $0,00) | Panel del colaborador con el catálogo y solo el precio de venta de cada producto |
| `03-colaborador-detalle-producto` | — | Falta | Ficha de producto vista por el colaborador, con el precio de venta y la receta sin cantidades |
| (sección "Aviso al abrir una pantalla del administrador") | `19-colaborador-redirigido.jpg` | Lista | Catálogo de productos con el aviso "Esa pantalla es solo para el administrador. Te trajimos al catálogo de productos." |

## 04 · Proveedores y listas (`04-proveedores-y-listas.md`)

| Marcador | Captura del recorrido | Estado | Texto alternativo propuesto |
|---|---|---|---|
| `02-proveedores-lista-mobile` | — | Falta a 360 px | Lista de proveedores en el celular con cantidad de insumos y estado |
| `02-modal-alta-proveedor` | — | Falta | Formulario "Nuevo proveedor": solo el nombre es obligatorio |
| `02-dialogo-baja-proveedor` | `12-proveedor-baja-confirmacion.jpg` | Rehacer después de QA7-09 (#434) (texto más corto) | Confirmación de baja con las presentaciones afectadas y el aviso de que el insumo conserva su costo |
| `02-detalle-proveedor-presentaciones` | `11-proveedor-detalle-sin-alta.jpg` (sin presentaciones) | Rehacer después de QA7-09 (#434), con un proveedor que tenga presentaciones | Ficha del proveedor con sus presentaciones, código de artículo y la marca de predeterminada |
| `02-bandeja-cuarentena` | `21-cuarentena-liberar.jpg` (confirmación de Liberar) | Rehacer con un precio retenido visible en la bandeja (hoy está vacía) | Bandeja de cuarentena con el precio actual tachado, el propuesto, la variación y los botones Liberar y Rechazar |

## 05 · Colaboradores (`05-colaboradores.md`)

| Marcador | Captura del recorrido | Estado | Texto alternativo propuesto |
|---|---|---|---|
| `05-colaboradores-invitar` | — | Falta, después de QA7-12 (#437) (cambia el mensaje del 409 de la invitación) | Sección Colaboradores en Perfil con el campo de correo, una invitación pendiente y un colaborador activo |

Cuando se cierre #437, revisar también la tabla de mensajes de la sección "Invitar a un colaborador": tiene que coincidir con los mensajes del 409 que deje esa issue.

## 06 · Panel (`06-panel.md`)

| Marcador | Captura del recorrido | Estado | Texto alternativo propuesto |
|---|---|---|---|
| `06-panel-mobile` | `15-panel-360-nav-truncada.jpg` | Rehacer después de QA7-05 (#430) ("Margen promedio") y QA7-12 (#437) | Panel a 360 px con las tres tarjetas y el histograma de cuatro columnas |
| (sección "El histograma de salud", tema claro) | `18-panel-360-claro-histograma.jpg` | Rehacer después de QA7-05 (#430) (rótulos "Riesgo" y "Objetivo") | Histograma en tema claro con Pérdida, En riesgo, En objetivo y Superávit |
| (sección "Las tarjetas", escritorio) | `03-panel-margen-promedio-mediana.jpg` | Rehacer después de QA7-05 (#430) | Panel en escritorio con las tarjetas de productos debajo de su mínimo, insumos activos y margen |

## 07 · Compras sugeridas (`07-compras-sugeridas.md`)

> El reenfoque se aprobó el 22/11/2026: Compras pasa a medir el impacto en el margen (#445 y #446) y se quitan la calculadora y el pedido semanal. La decisión queda escrita en ADR-010, que se suma con #447. Con #446, la pantalla pasa a llamarse "Impacto en el margen" (la ruta `/compras` no cambia), así que el capítulo cambia de nombre y de texto, no solo de capturas. Las capturas de este capítulo esperan a que se cierre #446.

| Marcador | Captura del recorrido | Estado | Texto alternativo propuesto |
|---|---|---|---|
| `07-compras-sugeridas-mobile` | — | Esperar #446 | — |
| `07-compras-agrupadas-proveedor` | `13-compras-confirmar-predeterminada.jpg` | Esperar #446 | Confirmación para cambiar el proveedor predeterminado de un insumo |
| `07-previsualizacion-pedido` | `14-compras-pedido-1-bulto-c-u.jpg` | No usar: la calculadora se quita en #446 | — |

## 08 · Reporte semanal (`08-reporte-semanal.md`)

| Marcador | Captura del recorrido | Estado | Texto alternativo propuesto |
|---|---|---|---|
| `08-reporte-descarga` | — (`15-panel-360-nav-truncada.jpg` tiene el botón, pero no el aviso de error que pide el marcador) | Falta | Panel a 360 px con el botón "Descargar reporte (PDF)" y el aviso de error debajo |
| (sección "Qué trae el PDF") | `04-pdf-estado-cortado.png` | Rehacer después de QA7-10 (#435) (columna Estado cortada) | Primera página del reporte semanal con los productos debajo de su margen mínimo y el precio sugerido |

## Capítulo nuevo propuesto: crear un producto y su receta

Hoy el manual no tiene un capítulo para el flujo más usado. Borrador de texto, con las capturas que ya existen:

### Crear un producto

1. En **Productos**, tocá **Nuevo Producto**.
2. Escribí el nombre (por ejemplo, *Pan de campo — 1 kg*) y el precio de venta con coma decimal (*1.500,00*).
3. El margen mínimo arranca con el que definiste en Perfil. Podés cambiarlo solo para este producto.
4. Si guardás sin receta, el producto queda en **Borrador** y no tiene margen todavía.

### Armar la receta

1. En **Composición / Receta**, elegí el insumo. Podés escribir parte del nombre y moverte con las flechas.
2. Escribí la cantidad y elegí la unidad: gramos o kilos para los insumos en kg, mililitros o litros para los insumos en litro. Los insumos por unidad se cargan en unidades.
3. Tocá **Agregar Insumo a la Receta**. Un mismo insumo no se puede agregar dos veces.
4. Si el insumo no existe, tocá **Crear nuevo insumo** sin salir de la receta.

### Probar precios con el simulador

- **+5 %** y **+10 %** suben el precio de venta para ver cómo cambia el margen.
- **Sugerir** pone el precio que alcanza tu margen mínimo.
- Nada se guarda hasta que tocás **Guardar Producto**. Si te vas con cambios sin guardar, MargenX te pregunta antes.

| Captura | Estado | Texto alternativo propuesto |
|---|---|---|
| `10-producto-superavit-en-minimo.jpg` | Rehacer después de QA7-06 (#431) (formato del simulador) | Ficha de producto con el estado de margen arriba, los datos del producto y la receta |
| `17-producto-360.jpg` | Rehacer después de QA7-06 (#431) | Ficha de producto a 360 px con la barra inferior de precio, costo, ganancia y los botones Ajustar y Guardar |
| `09-alta-rapida-insumo.jpg` | Lista | Alta rápida de un insumo desde la receta, con el nombre ya completado |
| `09b-crear-nuevo-insumo-doble-mas.png` | No usar (muestra el defecto RC-11) | — |

## Capturas que no van al manual

| Captura | Motivo |
|---|---|
| `02-privacidad-jerga.jpg` | Evidencia de RC-01 para el reporte de QA |
| `09b-crear-nuevo-insumo-doble-mas.png` | Evidencia de RC-11 |
| `14-compras-pedido-1-bulto-c-u.jpg` | Evidencia para el reenfoque de Compras |

## Pendientes para completar el manual

- [ ] Capturas a 360 px que faltan: alta de insumo desde Insumos, carga masiva, lista, alta, baja y ficha de proveedores, ficha del producto para el colaborador, el aviso de error de la descarga del reporte, y en ventas el turno abierto, la venta nueva y la ganancia real. La portada, la invitación de colaboradores y el botón de descarga ya están (30/11).
- [ ] Rehacer las capturas marcadas cuando se cierren QA7-01 (#426), QA7-03 (#428), QA7-05 (#430), QA7-06 (#431), QA7-08 (#433), QA7-09 (#434), QA7-10 (#435) y QA7-12 (#437).
- [ ] Reescribir el capítulo 07 como "Impacto en el margen" cuando se cierre #446 (reenfoque del 22/11, ADR-010 en #447).
- [ ] Si el módulo de ventas (#448, #449 y #450) entra antes del congelamiento del 28/11: sumar un capítulo de ventas y caja, y rehacer las capturas del panel (06) y del reporte (08), que suman la ganancia real con #450.
- [ ] Unificar el trato en vos en todo el manual (hoy mezcla "te ayudará" con "Entrá" y "Tocá").
