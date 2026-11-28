# Recorrido en celulares (Android e iPhone), 28/11/2026

Issue #399. Staging (`dev.margenx.tech`, el mismo commit que `develop`) con la cuenta Demo y la lista de 14 ítems del Scrum Master. Lo recorrió Leandro con la app instalada en los dos celulares:

- **Android, Chrome:** de 09:55 a 10:44.
- **iPhone, Safari:** de 12:01 a 12:22. Es el recorrido completo con capturas que pidió el Scrum Master; antes se había hecho sin capturas, con el mismo resultado.

**Capturas:** van achicadas a la mitad. En las de Colaboradores, el correo personal de la invitación está tapado ("correo oculto"). De la pantalla de inicio del iPhone queda solo el ícono de MargenX. En Android, los ítems 1, 2 y 4 se verificaron a la vista, sin captura.

## Resultado por ítem

| Ítem | Android | iPhone |
|---|---|---|
| 1 Portada, claro y oscuro | ✅ sin captura | ✅ [portada](18-iphone-01-portada-safari.png) |
| 2 Instalar la app | ✅ sin captura | ✅ [ícono](18-iphone-02a-icono-inicio.png), [app abierta](18-iphone-02b-app-panel-claro.png) |
| 3 Panel y PDF | ✅ [panel](18-android-03a-panel.png), [PDF](18-android-03b-pdf-reporte.png) | ✅ [panel en oscuro](18-iphone-03a-app-panel-oscuro.png), [PDF](18-iphone-03b-pdf-visor-listo.png) |
| 4 Menú y Más | ✅ sin captura | ✅ [Más](18-iphone-04-menu-mas.png) |
| 5 Manteca (demo) | ✅ [captura](18-android-05-manteca.png) | ✅ [captura](18-iphone-05-manteca.png) |
| 6 Simulador | ✅ [captura](18-android-06-simulador-sugerir-28.png) | ✅ [captura](18-iphone-06-simulador-sugerir-28.png) |
| 7 Cuarentena | ✅ [captura](18-android-07-cuarentena-cacao.png) | ✅ [captura](18-iphone-07-cuarentena-cacao.png) |
| 8 Impacto en el margen | ✅ [antes](18-android-08a-impacto-antes.png), [aceite](18-android-08b-impacto-aceite-4-productos.png), [después](18-android-08c-impacto-despues.png) | ✅ [pantalla](18-iphone-08a-impacto.png), [detalle](18-iphone-08b-impacto-detalle-manteca.png) |
| 9 Ventas, día completo | ✅ [abrir turno](18-android-09a-abrir-turno-error-monto.png), [anulada](18-android-09b-ticket-anulado.png), [arqueo](18-android-09c-arqueo.png), [cierre](18-android-09d-cierre.png), [ventas del día](18-android-09e-ventas-del-dia.png) | ✅ [transferencia](18-iphone-09a-ticket-transferencia.png), [anulada](18-iphone-09b-ticket-anulado.png), [arqueo](18-iphone-09c-arqueo.png), [cierre](18-iphone-09d-cierre.png) |
| 10 Alerta de margen | ✅ [en riesgo](18-android-10a-alfajores-en-riesgo.png), [mail](18-android-10b-mail-alerta.png), [restaurado](18-android-10c-alfajores-restaurado.png) | ✅ [en riesgo](18-iphone-10a-alfajores-en-riesgo.png), [mail](18-iphone-10b-mail-alerta.png), [Ajustar](18-iphone-10c-ajustar-abre-safari.png), [restaurado](18-iphone-10d-alfajores-restaurado.png) |
| 11 Colaboradores | ✅ [pendiente y 409](18-android-11-invitacion-pendiente-409.png) | ✅ [pendiente y 409](18-iphone-11a-invitacion-pendiente-409.png), [revocada](18-iphone-11b-invitacion-revocada.png) |
| 12 Lo que no ve el colaborador | ✅ [panel](18-android-12a-colaborador-panel.png), [productos](18-android-12b-colaborador-productos.png), [ruta](18-android-12c-colaborador-ruta-redirige.png) | ✅ [panel](18-iphone-12a-colaborador-panel.png), [ruta](18-iphone-12b-colaborador-ruta-redirige.png) |
| 13 Ventas como colaborador | ✅ [ticket](18-android-13a-colaborador-ticket.png), [cierre](18-android-13b-colaborador-cierre.png) | ✅ [ticket](18-iphone-13a-colaborador-ticket.png), [arqueo](18-iphone-13b-colaborador-arqueo.png), [cierre](18-iphone-13c-colaborador-cierre.png) |
| 14 `/api/docs` | ✅ [captura](18-android-14-api-docs.png) | ✅ [captura](18-iphone-14-api-docs.png) |

## Qué se comprobó

- **1 y 2:** la portada se ve sin cortes ni scroll lateral, en claro y en oscuro. La app instalada abre sin la barra del navegador. En el iPhone ("Agregar a inicio" desde Safari), el encabezado queda debajo de la barra de estado y el menú, arriba de la barra de inicio.
- **3:** el panel y el PDF coinciden:
  - distribución 43/75/159/52 más 15 borradores = 344, y 118 debajo del mínimo = 43 + 75;
  - en el iPhone, un producto ya había pasado de Superávit a En objetivo (160/51);
  - el PDF lista los mismos 118, del menor al mayor margen. Por ejemplo, las Medialunas a $13 dan un sugerido de $14.710,51 (costo $11.032,88 / 0,75), y el Pan dulce con frutas de 1 kg, $11.093,37;
  - en el iPhone, **Listo** vuelve del visor del PDF a la app;
  - "Hoy" y "Semana" suman las ventas de los ítems 9 y 13.
- **4:** 4 pestañas y **Más**. El panel tiene las secciones Tu negocio, Compras y Cuenta, y se cierra arrastrando.
- **5:** costo $9.500/kg, y la presentación de 2 kg a $19.000 es la predeterminada. La unidad está bloqueada con su motivo.
- **6:** con costo $3.681, "Sugerir 28 %" da $5.113, ganancia $1.432 y 28,0 % "En objetivo". No se guardó.
- **7:** el cacao pasa de $12.000 a $21.000, con +75,0 % y "Aumento > 50%". No se aprobó ni se rechazó.
- **8:** en Android, el aceite a $800/l con otro proveedor recalcula 4 productos, por ejemplo el Pan de campo de 60,1 % a 63,0 %. Después, los indicadores pasan de 30, 146 y 2 a 29, 144 y 1. En el iPhone no se aplicó nada: el detalle de Manteca El Trébol lista 27 productos, y sus diferencias en pp coinciden con los márgenes del PDF.
- **9:** en los dos celulares, las ventas anuladas no suman al efectivo esperado, y el cierre da diferencia $0,00. En el iPhone, "Cerrar turno" queda desactivado hasta contar el efectivo.
- **10:** con la manteca a $10.450, los alfajores quedan en 26,5 % "En riesgo", con costo $3.823,50, igual al cálculo.
  - El mail llega en menos de un minuto (10:24 y 12:09) y se lee en Gmail oscuro.
  - **Ajustar** abre la app instalada en Android y Safari en el iPhone (ver abajo).
  - Se restauró en los dos: costo $3.681, precio $5.200, 29,2 %.
- **11:** la invitación queda pendiente, y repetirla da "Ya hay una invitación pendiente para ese correo. Revocala desde la lista para mandar otra.". El mail llega en el momento. Después de revocar, la lista queda sin pendientes.
- **12:**
  - El panel dice "Hola, Colaborador", con "Ver todos (329)", que es 344 menos los 15 borradores.
  - Las tarjetas muestran solo el precio, y el menú tiene 4 pestañas, sin **Más**.
  - `/compras` e `/insumos` llevan a Productos con "Esa pantalla es solo para el administrador".
- **13:** los tickets del colaborador no muestran costos y la numeración sigue (656 en Android, 660 en el iPhone). El cierre da diferencia $0,00.
- **14:** Swagger "MargenX API 1.0.0 (OAS 3.1)" con el servidor de staging, las reglas del contrato y los módulos.

## Diferencia del iPhone

**Ajustar** del mail de alerta abre el producto en Safari, no en la app instalada. iOS no abre una app web instalada desde un enlace que llega de otra app. Llega al producto correcto con la sesión de Safari. No es un defecto de MargenX.

## Observaciones

Son las observaciones menores del §6 del reporte:
- el formato de "%" y "$" del mail y del PDF;
- "Aumento > 50%";
- "51 pp";
- los botones del detalle de Impacto;
- el monto del turno de caja;
- el correo en el cierre, que es #501.

**Datos de staging, no defectos:**
- productos de pruebas anteriores en la Demo: "Alfajores de chocolate" a $58 y a $38.333, "CAJADEBONOBON" y "Sandwich de Miga";
- el margen mínimo sugerido de la cuenta en 80 %, cuando el de fábrica es 30 %.
