# Runbook — Backup Diario, Retención y Recuperación ante Desastres (Disaster Recovery)

**Documento:** Procedimiento de respaldos de base de datos, política de rotación y ensayo de restauración  
**Proyecto:** MargenX (Producción VPS)  
**Issue de referencia:** #239 [SPRINT5-DEVOPS-03]  
**Última actualización:** 28 de Octubre de 2026  
**Responsable:** Darío Giménez (DevOps / Tech Lead)  

---

## 1. Política de Respaldo y Rotación

- **Base de datos objetivo:** `margenx_prod` (PostgreSQL 16 en contenedor `margenx_postgres_prod`).
- **Frecuencia:** Diaria a las **06:00 hs ART** (09:00 UTC): el cron (`0 6 * * *`, en el crontab de root) usa la hora del servidor, que está en ART (UTC−3). Verificado el 28/11/2026 con la fecha de los dumps de `daily/`.
- **Formato del dump:** Formato Custom de PostgreSQL (`pg_dump -Fc`), el cual incluye compresión nativa zlib, soporta restauración selectiva de tablas y reordenamiento seguro por dependencias.
- **Ruta unificada en VPS:** `/opt/margenx-infra/backups`
  - `/opt/margenx-infra/backups/daily/`: conserva los últimos 7 dumps diarios.
  - `/opt/margenx-infra/backups/weekly/`: conserva los 4 dumps semanales más recientes (emitidos los domingos).
  - `/opt/margenx-infra/backups/logs/`: bitácora de ejecución con rotación natural.
  - `/opt/margenx-infra/backups/manual/`: respaldos previos a un seed (`infra/scripts/seed-remoto.sh`) o a un release (`docs/runbook-release.md`).
- **Permisos de seguridad:** la carpeta y sus subcarpetas son de `deploy` con permisos `700` (`drwx------`), y los archivos `600` (`-rw-------`). Solo `deploy` (el usuario de SSH, que corre los seeds y el release) y root pueden entrar. El cron diario corre como root, así que sus dumps quedan a nombre de root. Si se recrea la carpeta: `install -d -o deploy -g deploy -m 700 /opt/margenx-infra/backups/{daily,weekly,logs,manual}` (desde el 28/11/2026; antes era de root y `deploy` no podía escribir los respaldos de los seeds).

---

## 2. Configuración en Crontab del Host (VPS)

En la VPS Donweb, el backup se programa en el cron de `root` mediante:

```bash
crontab -e
```

Añadir la siguiente línea:

```cron
# MargenX: Backup diario de base de datos a las 03:00 hs (ART)
0 6 * * * /opt/margenx-infra/scripts/backup-db.sh >> /opt/margenx-infra/backups/logs/cron.log 2>&1
```

---

## 3. Ensayo de Restauración y Benchmark de Tiempos

El ensayo de restauración se ejecuta de forma controlada mediante `/opt/margenx-infra/scripts/restore-test.sh` (versionado en el repositorio como `infra/scripts/restore-test.sh`), levantando la base temporal efímera `margenx_restore_test` sin interferir con la base de staging (`margenx_dev`) ni de producción (`margenx_prod`).

> **Correr el ensayo inmediatamente después de `backup-db.sh`.** El script compara los conteos del dump restaurado con los de `margenx_prod` **en el momento del ensayo**. Si entre el backup y el ensayo hubo escrituras (un producto nuevo, un precio actualizado), va a informar `MISMATCH` aunque el backup esté bien. Ante un `MISMATCH`, primero generar un backup nuevo y repetir el ensayo enseguida.

### Resultados del Ensayo de Integridad Real (27/10/2026)

| Métrica / Ensayo | Valor Obtenido | Observaciones |
|---|---|---|
| **Base origen** | `margenx_prod` | Contenedor `margenx_postgres_prod` |
| **Tamaño del dump (-Fc)** | 24 KB | Compresión zlib nativa (`pg_dump -Fc`) |
| **Tiempo de restauración (`pg_restore`)** | **981 ms** (~0.98 s) | Medido en VPS Donweb SSD |
| **Tablas auditadas** | 8 tablas de dominio | `Account` (2), `User` (4), `Ingredient` (20), `Product` (20), `ProductIngredient` (87), `PriceHistory` (1), `Supplier` (0), `SupplierIngredient` (0) |
| **Discrepancias de tuplas** | **0 (100% MATCH)** | Coincidencia exacta sin inconsistencias referenciales |
| **Base temporal efímera** | Eliminada | `DROP DATABASE margenx_restore_test WITH (FORCE)` confirmado vía trap |

---

## 4. Procedimiento de Recuperación ante Desastres (Disaster Recovery)

Si la base de datos de producción sufre corrupción, borrado accidental o falla catastrófica:

1. **Detener temporalmente el backend de producción para congelar escrituras:**
   ```bash
   cd /opt/margenx-infra
   docker compose stop backend-prod
   ```

2. **Identificar el dump a restaurar:**
   ```bash
   ls -la /opt/margenx-infra/backups/daily/
   # Seleccionar el archivo deseado, ej: margenx_prod_2026-10-28_030000.dump
   ```

3. **Recrear y restaurar la base de producción:**
   ```bash
   # Recrear la base limpia forzando el cierre de conexiones residuales
   docker exec -i margenx_postgres_prod psql -U postgres -c "DROP DATABASE IF EXISTS margenx_prod WITH (FORCE);"
   docker exec -i margenx_postgres_prod psql -U postgres -c "CREATE DATABASE margenx_prod;"

   # Restaurar desde el dump seleccionado
   docker exec -i margenx_postgres_prod pg_restore -U postgres -d margenx_prod < /opt/margenx-infra/backups/daily/<ARCHIVO_DUMP>.dump
   ```

4. **Reactivar servicios y verificar estado:**
   ```bash
   docker compose start backend-prod
   # Aguardar 5 segundos para inicialización de pool Prisma y verificar:
   curl -I https://api.margenx.tech/api/health
   ```

---

## 5. Riesgos Identificados y Mejoras de Continuidad (Fase 2)

- **Copia Externa Fuera de la VPS (Offsite Backup):** Actualmente los dumps residen en el mismo disco SSD que el sistema operativo y las bases de datos. Si el servidor físico sufriese una destrucción total, los backups locales se perderían.
- **Uso de disco en VPS:** El volumen se encuentra al 77% de ocupación. La política de retención (7 diarios + 4 semanales) acota el espacio a menos de 50 MB adicionales, pero exige monitoreo.
- **Mitigación prevista para la Fase 2:** Automatizar el despacho cifrado de la copia semanal hacia almacenamiento S3 (Cloudflare R2 / AWS S3) a costo $0.