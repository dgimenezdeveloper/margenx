# Balance de impacto en los comercios piloto (v1.0.0)

**Issue:** #402 · **Fecha:** 30/11/2026 (cerrado el 05/12/2026) · **Estado:** versión final, presentada en la defensa del 05/12/2026 (lámina 4)

Regla de este documento (#402): **cada cifra tiene su fuente** (un acta, un reporte de QA o un dato de la base). Si una métrica no existe, no se muestra: se dice que no hay dato.

## 1. Los dos comercios

| Comercio | Qué es | Cómo se presenta |
|---|---|---|
| **Química GyJ** | Comercio real de productos de limpieza. Proveedor real: Limpikorn. | Uso real: precios confirmados por el responsable del comercio y una sesión presencial con acta. |
| **Panadería Central** | Cuenta de demostración con precios reales de mayoristas tomados de fuentes públicas, sin local físico (`docs/qa/bitacora-pruebas-insitu-quimica-gyj.md`, nota de alcance). | **Cuenta de demostración**, nunca como uso real. |

## 2. Química GyJ

### 2.1 Márgenes que MargenX detectó debajo del mínimo

Con los costos reales de Limpikorn (los 10 insumos coinciden con su lista; `docs/qa/seed-data-comercios.md`) y las recetas del comercio, MargenX calcula el margen de cada producto. Dos de diez productos estaban debajo del mínimo que el propio comercio había fijado:

| Producto | Precio de venta | Costo calculado | Margen | Mínimo | Precio que devuelve el mínimo |
|---|--:|--:|--:|--:|--:|
| Suavizante (Vivere / Johnson Bebé / Lavadero / Confort Lila), 1 L | $750,00 | $539,28 | **28,1 %** | 40 % | $898,80 |
| Desodorante de piso concentrado, 1 L | $1.200,00 | $929,63 | **22,5 %** | 35 % | $1.430,20 |

- **Fuente:** base sembrada con `backend/prisma/seed.ts` (datos de Química GyJ), consultada el 30/11/2026. El 28,1 % del suavizante es la cifra que muestra la portada de `margenx.tech`.
- **Precio sugerido:** costo ÷ (1 − mínimo), la misma cuenta que el botón "Sugerir" del simulador. MargenX **evalúa** el margen; el precio final lo decide el comercio según su mercado.
- **Lo que no sabemos:** si el comercio subió esos precios después. No hay registro; no se afirma.

### 2.2 Tiempo para actualizar un costo

Sesión presencial del 16/10/2026 en el local, con un Motorola Edge 50 Pro y un iPhone (`docs/qa/acta-pruebas-insitu-quimica-gyj.md`, TC-INSITU-01):

- Cambio de costo de "Pasta suavi" de $15.400 a $16.000, con una sola mano.
- **No se cronometró.** La cita del encargado: *"Tardé lo que tardaría en buscar el insumo y modificar el precio."*
- El colaborador no vio ningún costo ni margen en Productos ni en el Panel (TC-INSITU-02): *"Nada raro, todo súper bien y agradable."*
- Se encontró un defecto real que el E2E no ve (el fondo se movía detrás de los modales en iOS Safari) y se corrigió.

### 2.3 Lo que no tiene dato todavía

| Métrica que pide #402 | Estado |
|---|---|
| Listas procesadas por mail | **Sin dato.** Limpikorn no tiene códigos de proveedor publicados (`seed-data-comercios.md`), así que su lista no se puede procesar sola. |
| Precios retenidos en cuarentena | **Sin dato** de uso real; depende de lo anterior. |
| Alertas enviadas | **Sin dato de uso real.** La consulta de §4 no se corrió antes de la entrega; si se corre y los cambios de costo salen solo del seed, se informa "sin uso real registrado en producción". |
| Mejora detectada en Impacto en el margen | **No aplica:** Química GyJ tiene un solo proveedor (Limpikorn) para sus 10 insumos, y la pantalla compara proveedores. |
| Segunda visita con la v1.0.0 | **No se hizo.** La única sesión presencial con acta es la del 16/10/2026. |

## 3. Panadería Central y la Demo (cuenta de demostración)

Sirven para mostrar el flujo completo con precios reales de mayoristas, **sin uso real de un comercio**:

- **Recálculo y alerta:** en la Demo, la manteca sube de $19.000 a $21.000 el pan de 2 kg, y la docena de alfajores de dulce de leche pasa de $3.681 a $3.831 de costo y de 29,2 % a 26,3 % de margen, debajo de su mínimo de 28 %. Llega la alerta por mail y "Ajustar" abre el simulador (`backend/prisma/seed-demo.ts`; prueba en producción del 29/11).
- **Cuarentena:** una lista con el azúcar a +58 % queda retenida hasta que se revisa (mismo seed).
- **Impacto en el margen:** el azúcar del proveedor sin códigos sale $11.500 contra $12.000 la bolsa de 10 kg (−4,2 %); la pantalla muestra cuánto mejora cada producto que lo usa.
- **Ventas y ganancia real:** los 21 días de ventas de la Demo son **sembrados** (`seed-ventas-demo.ts`). La ganancia real que muestra el reporte (por ejemplo, $1.764.293 en la semana del 23 al 30/11 en producción) es un dato de demostración, no de un comercio.

## 4. Consulta para medir el uso real en producción

En la VPS, como root. Solo cuenta filas; no muestra datos personales:

```bash
docker exec -i margenx_postgres_prod sh -c 'psql -U "$POSTGRES_USER" -d margenx_prod -At' <<'SQL'
SELECT 'cambios de costo', count(*) FROM "PriceHistory" ph JOIN "Ingredient" i ON i.id = ph."ingredientId" JOIN "Account" a ON a.id = i."accountId" WHERE a.slug = 'quimica-gyj'
UNION ALL
SELECT 'en cuarentena', count(*) FROM "SupplierIngredient" si JOIN "Ingredient" i ON i.id = si."ingredientId" JOIN "Account" a ON a.id = i."accountId" WHERE a.slug = 'quimica-gyj' AND si."isQuarantined";
SQL
```

Si los cambios de costo salen solo del seed, se informa "sin uso real registrado en producción" y no se suma nada.

## 5. Calidad de la versión que se entrega

`docs/qa/reporte-calidad-final.md` (#399), sobre `f152b45`:

- 13 de 13 colecciones de Postman, Vitest del backend y del frontend con más del 90 % de líneas, las 4 suites de n8n y el E2E: **0 fallas**.
- Recorrido manual en Chrome, Firefox y Edge de escritorio, Android e iPhone, y los 4 mails: aprobado.
- **0 defectos graves.** Uno importante: RNF-01 (LCP) en frío.

## 6. Conclusión para la defensa

- **Lo que se puede afirmar:** con costos reales de un comercio real, MargenX encontró dos productos vendidos debajo del margen que el propio dueño había fijado, y le dijo a qué precio volver. Actualizar un costo en el celular le llevó al encargado "lo que tardaría en buscar el insumo y modificar el precio", y quien atiende no ve costos.
- **Lo que no se afirma:** ahorro en pesos, uso sostenido ni listas procesadas en Química GyJ. Todo el flujo automático (listas por mail, cuarentena, Impacto en el margen y ventas) se muestra con la cuenta de demostración.
