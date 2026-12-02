# Manual de Usuario — Ventas, ticket y caja

Con **Ventas** cobrás en el mostrador en segundos y le das un ticket al cliente: cada venta queda registrada, con su número, y ya no hace falta el cuaderno. Lo usan el **Administrador** y el **Colaborador**.

**Es un módulo opcional.** Si en el menú no aparece **Ventas**, tu cuenta no lo tiene prendido. Por ahora lo prende el equipo de MargenX para cada comercio.

**El ticket no es una factura.** Dice "Comprobante no válido como factura". Si tu comercio tiene que facturar, seguí usando tu sistema de facturación.

## Antes de vender: abrir el turno de caja

Para cobrar tiene que haber un **turno de caja abierto** en el comercio. Lo abre el Administrador o el Colaborador, al empezar el día o el turno:

1. Entrá a **Ventas** (`/ventas`). Arriba ves **No hay un turno abierto**.
2. Escribí el **monto inicial en caja**: la plata que hay para dar cambio (por ejemplo, **10.000**).
3. Tocá **Abrir turno**.

Con el turno abierto, arriba de **Ventas** ves quién lo abrió, desde cuándo, cuántas ventas lleva y cuánto se vendió. Hay un solo turno abierto por comercio: si otra persona ya lo abrió, la app lo avisa y te muestra ese turno. Si entrás a **Nueva venta** sin un turno abierto, la app lo avisa y ofrece **Abrir el turno**.

![Ventas en el celular con el turno abierto: desde cuándo y quién lo abrió, las ventas del turno, los botones Cerrar turno y Ver turnos, y Nueva venta](capturas/09-ventas-turno.webp)

## Cobrar una venta

En **Ventas → Nueva venta** (`/ventas/nueva`):

1. Buscá el producto por su nombre (no hace falta poner tildes: "cafe" encuentra "Café con leche").
2. Tocá **+** para sumar una unidad y **−** para sacarla. Arriba de cada tarjeta ves el precio.
3. Abajo, la barra de cobro muestra el **total** y cuántas unidades llevás.
4. Elegí el medio de pago: **Efectivo**, **Transferencia** o **Mercado Pago**. MargenX solo lo anota: no cobra ni se conecta con Mercado Pago ni con el banco.
5. Tocá **Cobrar**. La venta queda registrada y se abre el ticket.

Solo aparecen los productos que se pueden vender: los que tienen receta y precio de venta. Un producto en **borrador** (sin receta) o con precio en $0 no se ofrece.

![Nueva venta en el celular: la búsqueda, la grilla de productos con los botones menos y más, y la barra de cobro con el total de $20.200,00, el medio de pago y el botón Cobrar](capturas/09-ventas-nueva.webp)

## El ticket

El ticket muestra el nombre del comercio, el número (por ejemplo, **N.º 000008**; es correlativo en tu comercio), la fecha y la hora, cada producto con su cantidad y su importe, el total, el medio de pago y la leyenda **"Comprobante no válido como factura"**. Arriba lleva el logo de MargenX y al pie, "Emitido con MargenX · margenx.tech". En la ticketera el logo sale en negro; en A4 y en el PDF, en color.

- **Imprimir:** elegí el formato (**Ticketera 58 mm**, **Ticketera 80 mm** u **Hoja A4**) y tocá **Imprimir**. Se imprime solo el ticket, sin el menú. Con la ticketera, elegila en la ventana de impresión: el papel es el rollo de la impresora.
- **Descargar PDF:** abre la ventana de impresión en tamaño A4. Ahí elegí **Guardar como PDF**.
- **Compartir por WhatsApp:** abre WhatsApp con el texto del ticket listo para mandarle al cliente.
- **Nueva venta:** vuelve a la pantalla de cobro.

![Ticket N.º 000656 en el celular: tres productos, el total de $45.822,00 en efectivo, la leyenda "Comprobante no válido como factura" y los botones Imprimir, Descargar PDF y Compartir por WhatsApp](capturas/09-ventas-ticket.webp)

## Historial y anulación

En **Ventas** (`/ventas`) ves las ventas de **Hoy**, **Del turno** (con un turno abierto) o **Todas**, la más reciente primero, con el número de ticket, la hora, el medio de pago y el total. El Administrador ve las de todo el comercio; el Colaborador, solo las que cobró él. Tocá una venta para abrir su ticket.

Para **anular** una venta (por ejemplo, si la cobraste dos veces): abrí su ticket, tocá **Anular venta**, escribí el motivo y confirmá.

- La venta **no se borra**: queda en el historial como **Anulada**, con el motivo.
- Solo se anulan ventas del **turno abierto**. Cuando el turno se cierra, sus ventas ya no se pueden anular, tampoco el Administrador: así el arqueo del cierre no cambia nunca.
- El **Colaborador** puede anular solo sus ventas; el **Administrador**, cualquier venta del turno.

## Cerrar la caja

Al terminar el turno, contá la plata y cerrá la caja. Lo puede hacer el Administrador o el Colaborador.

1. En **Ventas**, tocá **Cerrar turno**.
2. Para cada medio de pago ves lo **esperado**:
   - **Efectivo:** el monto inicial más las ventas en efectivo;
   - **Transferencia** y **Mercado Pago:** lo que se cobró por cada uno.

   Las ventas anuladas no cuentan.
3. Escribí lo **contado**. El efectivo lo contás en la caja. Transferencia y Mercado Pago ya vienen con lo esperado: si en la app del banco o de Mercado Pago ves otro monto, corregilo.
4. Al lado de cada medio y abajo, en el total, ves la **diferencia**:
   - **Falta** (en rojo, con un signo menos): hay menos plata de la esperada;
   - **Sobra** (en ámbar): hay más;
   - **Justo** (en verde): coincide.
5. Tocá **Cerrar turno** y confirmá. **Es definitivo:** en ese turno ya no se puede vender ni anular. Para seguir cobrando, abrí un turno nuevo.

   Si mientras contabas otra persona cobró o anuló una venta, la app no cierra: actualiza lo esperado, te avisa y la diferencia se recalcula. Transferencia y Mercado Pago se actualizan solos si no los habías corregido. Revisá lo contado y volvé a tocar **Cerrar turno**.

Por ejemplo: si abriste con **$10.000**, vendiste **$25.000** en efectivo y al cerrar contás **$34.500**, lo esperado es $35.000 y la diferencia es **Falta −$500,00**.

**Tené en cuenta:**

- **El fondo es parte de lo contado.** Al cerrar contás toda la plata de la caja, también el fondo con el que abriste. Si vas a dejar un fondo para el turno siguiente, contalo igual: después, quien abre el turno nuevo lo escribe como monto inicial.
- **Varios vendedores, una caja.** Si en un turno venden varias personas, todas cobran en el mismo turno y el arqueo es de la caja entera, no de cada una. Para tener un arqueo por persona, que cada una abra y cierre su propio turno, uno después del otro.
- **Gastos pagados con la caja.** Si sacás plata de la caja durante el turno (por ejemplo, para pagarle al proveedor), por ahora no hay dónde anotarlo y va a aparecer como **Falta** en el arqueo. Anotá el gasto aparte. Registrar gastos y retiros está planificado para la v1.1.

![Arqueo de caja en el celular: el efectivo esperado ($10.000 iniciales más $34.786 de ventas) igual a lo contado, la transferencia en $0, y la diferencia "Justo $0,00" con el botón Cerrar turno](capturas/09-ventas-cierre.webp)

### El resumen del cierre

Al cerrar se abre el **resumen del turno** con el comercio, quién abrió y cerró y cuándo, el monto inicial, las ventas, las anuladas, lo vendido, el arqueo de cada medio de pago y la diferencia total.

- **Imprimir:** elegí **Ticketera 58 mm**, **Ticketera 80 mm** u **Hoja A4** y tocá **Imprimir** (o guardalo como PDF desde la ventana de impresión). Con la ticketera, elegila en la ventana de impresión: el papel es el rollo de la impresora.
- **Ver las ventas del turno:** abre el historial con solo las ventas de ese turno.

En **Ventas → Ver turnos** (`/ventas/turnos`) están todos los turnos, el más reciente primero, con lo vendido y la diferencia de cada cierre. El Administrador ve todos; el Colaborador, el turno abierto y los que abrió, cerró o en los que vendió.

## Ganancia real

La **ganancia real** es lo que vendiste menos lo que te costó cada producto el día que lo vendiste. A diferencia del margen de cada producto (que es teórico), te dice cuánto ganaste de verdad con lo que vendiste. No cuenta las ventas anuladas. La ve solo el Administrador.

- **En el Panel**, la tarjeta **Ganancia real** muestra lo de hoy y lo de la semana: la ganancia, cuántas ventas y por cuánto, y el margen. Si la ganancia es negativa, dice **Pérdida**.
- Tocá **Ver el detalle** para abrir la pantalla **Ganancia real** (`/ventas/ganancia`):
  - elegí **Hoy**, **Semana** (hoy y los 6 días anteriores) o **Mes** (hoy y los 29 anteriores);
  - ves las ventas, el costo, la ganancia y el margen, y cuánto cambió la ganancia contra el período anterior;
  - abajo, los 5 productos **más vendidos** y los 5 que **más ganancia dejan**.
- El **reporte semanal en PDF** suma la sección **Ventas de la semana**, y el mail del lunes, la ganancia real de la semana.

Por ejemplo: si en la semana vendiste **$100.000** y esos productos te costaron **$62.000**, la ganancia real es **$38.000** y el margen, **38,0 %**.

![Ganancia real de la semana en el celular: ventas, costo, ganancia real y margen, la comparación con la semana anterior, los productos más vendidos y los que más ganancia dejan](capturas/09-ventas-ganancia.webp)

## Qué ve cada rol

| | Administrador | Colaborador |
|---|---|---|
| Cobrar y ver el ticket | Sí | Sí |
| Historial | Todas las ventas del comercio | Solo las suyas |
| Anular (solo con el turno abierto) | Cualquier venta del turno | Las suyas |
| Abrir y cerrar la caja | Sí | Sí |
| Historial de turnos | Todos | El abierto y los que abrió, cerró o en los que vendió |
| Ganancia real | Sí | **Nunca** la ve |
| Costo y margen de cada venta | Los guarda MargenX para la ganancia real | **Nunca** los ve |

El precio y el costo de cada producto quedan **guardados en la venta**: si mañana cambia el precio de un insumo, el ticket y la ganancia de las ventas de hoy no cambian.
