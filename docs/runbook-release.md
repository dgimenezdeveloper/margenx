# Runbook — Publicar una versión en producción (release)

**Proyecto:** MargenX (VPS: staging `dev.margenx.tech` y producción `margenx.tech`)
**Última actualización:** 28 de noviembre de 2026 (aplicado en v0.6.0; correcciones de esa aplicación y preparación de v1.0.0)
**Responsable:** DevOps

Cómo pasar `develop` a `main` sin perder datos y con una vuelta atrás ensayada. Cada release sigue estos pasos en orden. Los resultados de cada paso se dejan como comentario en la issue del release, sin credenciales, IP de la VPS ni datos personales (el repositorio es público).

Reglas que gobiernan este runbook:

- Método de merge a `main`: **"Create a merge commit"**, nunca squash ni rebase (`docs/politica-proteccion-main.md` §2.4, `CONTRIBUTING.md` §4).
- El merge a `main` despliega solo: `.github/workflows/deploy.yml` construye las imágenes `:latest`, corre `prisma migrate deploy` contra `margenx_prod` y reinicia `backend-prod` y `frontend-prod`. La etiqueta no despliega nada.
- Producción solo usa la etiqueta `:latest` de Docker Hub. La imagen anterior se pierde en el primer `docker compose pull` salvo que se conserve antes (§2.2, paso 2).

---

## 1. Antes de empezar

En los comandos, `VERSION` es la versión nueva y `ANTERIOR` la última publicada:

```bash
VERSION=1.0.0
ANTERIOR=0.6.0
SPRINT=7
```

Requisitos:

- Acceso SSH por clave a la VPS con un alias en `~/.ssh/config` (en este runbook, `vps-donweb`, igual que `docs/runbook-operacion.md`).
- `gh` autenticado con permiso para crear PRs, etiquetas y Releases.
- El CHANGELOG ya cortado en `develop`: `[Unreleased]` vacío y la sección `[VERSION] - fecha` con lo que se publica. El corte va en el PR de preparación del release, hacia `develop`, antes de abrir el PR a `main` (`docs/manual-scrum-master.md` §4, fase 3). Si el release se corre a otro día, se corrige la fecha en un PR a `develop` antes del paso 3.1.

## 2. Lista de verificación previa

### 2.1. En el repositorio (máquina local)

1. **Congelar `develop`.** Avisar en Discord que no se mergea nada a `develop` hasta terminar el release. Lo que entre después del paso 3.1 viaja en este release sin estar en sus notas.
2. **CHANGELOG cortado.** Debe imprimir solo el encabezado de `[Unreleased]`, sin entradas:
   ```bash
   git fetch origin --tags
   git show origin/develop:CHANGELOG.md | sed -n "/^## \[Unreleased\]/,/^## \[$VERSION\]/p"
   ```
3. **CI y despliegue de `develop` en verde sobre el último commit.** La imagen `:dev` que usa el ensayo del §2.2 sale de ese despliegue:
   ```bash
   timeout 30 gh run list --branch develop --limit 4 --json workflowName,headSha,conclusion
   git rev-parse origin/develop   # igual al headSha de "Continuous Integration (CI)" y de "CD Pipeline to VPS (Docker Hub)", los dos "success"
   curl -sS -o /dev/null -w '%{http_code}\n' https://api-dev.margenx.tech/api/health   # 200
   ```
4. **Recomendación de QA sin defectos graves abiertos** en el reporte de calidad del sprint (`docs/qa/reporte-calidad-sprint<N>.md`). Para v1.0.0, el reporte de la regresión final: `docs/qa/reporte-calidad-final.md` §8.
5. **`main` existe y no tiene conflictos con `develop`.** El 16/11/2026 `main` quedó borrada del remoto (el rol de administrador saltea el ruleset) y se recreó el 25/11 desde `v0.6.0` (`docs/politica-proteccion-main.md` §1.1). Sin `main`, el `merge-tree` falla con un error que se confunde con un conflicto:
   ```bash
   git ls-remote --exit-code --heads origin main >/dev/null && echo "main existe" || echo "ERROR: no existe main en el remoto"
   git merge-tree --write-tree origin/main origin/develop >/dev/null && echo "sin conflictos"
   ```
6. **Migraciones nuevas y qué hacen.** Listarlas y buscar sentencias que borren datos:
   ```bash
   git rev-parse -q --verify "refs/tags/v$ANTERIOR" >/dev/null || echo "ERROR: no existe la etiqueta v$ANTERIOR (revisar ANTERIOR)"
   git diff --name-only --diff-filter=A "v$ANTERIOR" origin/develop -- backend/prisma/migrations
   DIFF_MIGRACIONES="$(git diff "v$ANTERIOR" origin/develop -- backend/prisma/migrations)" \
     && { printf '%s\n' "$DIFF_MIGRACIONES" | grep -nE '^\+([^-].*)?\b(DROP|TRUNCATE)\b|^\+([^-].*)?\bDELETE[[:space:]]+FROM\b' || echo "sin DROP/DELETE/TRUNCATE"; } \
     || echo "ERROR: git diff falló; el resultado no vale"
   ```
   Cada `DROP` se justifica en el comentario de la issue. Antes, `grep ... || echo` imprimía "sin DROP/DELETE/TRUNCATE" también cuando `git diff` fallaba (por ejemplo, con un `ANTERIOR` sin etiqueta): ahora el error se ve (aplicación de v0.6.0). La búsqueda toma `DROP` y `TRUNCATE` en cualquier lugar de la línea, también en medio de la sentencia (`ALTER TABLE … DROP COLUMN`, que Prisma escribe en una sola línea), y `DELETE` solo como `DELETE FROM`. Así no la confunden las claves foráneas `ON DELETE CASCADE` de una tabla nueva, que con `.*(DROP|DELETE|TRUNCATE)` daban falsos positivos, ni los comentarios SQL.
   - **v0.6.0:** la única migración nueva era `20261030224224_case_insensitive_unique_names`: borra los índices únicos exactos de `Product` y `Supplier` y los reemplaza por índices únicos que no distinguen mayúsculas. No borra filas, pero falla si la base tiene nombres repetidos que solo difieren en mayúsculas (por eso el paso 3 del §2.2).
   - **v1.0.0:** cuatro migraciones, sin `DROP`, `DELETE` ni `TRUNCATE`: `20261111120000_unify_ingredient_unit_u` y `20261111180000_add_search_name_to_ingredient_and_product` normalizan datos con `UPDATE` (unidad `u` y texto de búsqueda); `20261122135422_add_sales_module_and_account_features` agrega las tablas del módulo de ventas; `20261127130811_add_unique_default_supplier_ingredient` deja una sola presentación predeterminada por insumo con `UPDATE` (desmarca las sobrantes, sin cambiar precios ni costos) y crea un índice único parcial.

### 2.2. En la VPS

El paso 1 se corre desde la máquina local. Los pasos 2 a 5 van en **una misma sesión SSH** (`ssh vps-donweb`), porque usan las variables de los anteriores: al entrar, volver a definir `VERSION` y `ANTERIOR`. Van **como root** (`su -`): `docker compose` lee `/opt/margenx-infra/.env`, que es de root con permisos `600`, y como `deploy` falla con `open /opt/margenx-infra/.env: permission denied`. Esa falla no frena la secuencia: el paso 5 seguiría sin migrar nada y las consultas mostrarían la base sin las migraciones nuevas. Si aparece ese mensaje, el ensayo no vale.

1. **Compose y variables al día.** El compose de la VPS es una copia de `infra/vps/docker-compose.prod.yml` (`infra/vps/README.md` §6). Desde la máquina local, sin imprimir valores:
   ```bash
   diff <(git show origin/develop:infra/vps/docker-compose.prod.yml) <(ssh vps-donweb cat /opt/margenx-infra/docker-compose.yml) && echo "compose igual"
   diff <(git show origin/develop:infra/vps/.env.example | grep -oE '^[A-Z0-9_]+=' | sort) \
        <(ssh vps-donweb "grep -oE '^[A-Z0-9_]+=' /opt/margenx-infra/.env | sort")
   ```
   El segundo `diff` compara solo los nombres (el patrón admite dígitos: sin ellos no ve `N8N_INVITATION_WEBHOOK_URL` ni `N8N_REPORT_PDF_WEBHOOK_URL`). El `.env` de la VPS es de root con permisos `600` y `deploy` no lo puede leer: si el `grep` remoto dice `Permission denied`, todas las líneas salen con `<` y la comparación no vale. En ese caso, en la VPS como root: `grep -oE '^[A-Z0-9_]+=' /opt/margenx-infra/.env | sort`, y se compara con la lista de la plantilla. Una línea con `<` es una variable que falta en la VPS: agregarla antes de seguir. Una con `>` es una variable de la VPS que no está en la plantilla: anotarla en la issue.

2. **Conservar la imagen anterior.** Etiqueta local con el ID de la imagen que corre hoy en producción:
   ```bash
   cd /opt/margenx-infra
   for svc in backend frontend; do
     img=$(docker inspect -f '{{.Image}}' "margenx_${svc}_prod")
     docker tag "$img" "margenx-${svc}:rollback-pre-v${VERSION}"
     echo "$svc $img"
   done
   docker image ls 'margenx-*'
   ```
   Anotar los dos IDs (`sha256:...`) en la issue: son los que la vuelta atrás tiene que dejar corriendo.

3. **Auditoría de nombres repetidos** (solo si el release trae la migración de índices únicos o una que agregue otro índice único). Seguir `docs/runbook-operacion.md` §8 contra `margenx_prod`. Resultado esperado: `(0 rows)`.

4. **Copia puntual de producción.** El backup diario de las 03:00 no la reemplaza: hace falta el estado exacto previo al merge.
   ```bash
   COPIA=/opt/margenx-infra/backups/manual/margenx_prod-$(date +%Y%m%d-%H%M%S)-pre-v${VERSION}.dump
   mkdir -p /opt/margenx-infra/backups/manual && chmod 700 /opt/margenx-infra/backups/manual
   ( umask 077; docker exec margenx_postgres_prod sh -c 'pg_dump -U "$POSTGRES_USER" -Fc margenx_prod' > "$COPIA" )
   ls -l "$COPIA"   # permisos -rw------- y tamaño mayor a cero
   docker exec -i margenx_postgres_prod pg_restore --list < "$COPIA" | grep -c 'TABLE DATA'   # mayor a cero
   ```

5. **Ensayo de las migraciones sobre una copia.** Restaura la copia en una base temporal y le aplica las migraciones con la imagen `:dev`, que es la de `develop` (paso 3 del §2.1). No toca `margenx_prod` ni `margenx_dev`.
   ```bash
   cd /opt/margenx-infra
   docker exec -i margenx_postgres_prod sh -c 'psql -U "$POSTGRES_USER" -d postgres -v ON_ERROR_STOP=1' <<'SQL'
   DROP DATABASE IF EXISTS margenx_release_test WITH (FORCE);
   CREATE DATABASE margenx_release_test;
   SQL

   # Restauración: anotar el tiempo "real", es el que usa la vuelta atrás (§5.2)
   time docker exec -i margenx_postgres_prod sh -c 'pg_restore -U "$POSTGRES_USER" -d margenx_release_test --no-owner' < "$COPIA"

   # v1.0.0: insumos con más de una presentación predeterminada en la copia, antes de migrar
   docker exec -i margenx_postgres_prod sh -c 'psql -U "$POSTGRES_USER" -d margenx_release_test -v ON_ERROR_STOP=1' <<'SQL'
   SELECT count(*) AS insumos_con_mas_de_una_predeterminada FROM (SELECT "ingredientId" FROM "SupplierIngredient" WHERE "isDefault" GROUP BY "ingredientId" HAVING count(*) > 1) t;
   SQL

   # Migraciones con la imagen de develop. DATABASE_URL se arma dentro del contenedor y no se imprime.
   # < /dev/null: `docker compose run` lee la entrada estándar; si estos pasos van por `ssh ... bash -s`,
   # sin la redirección consume el resto del script (aplicación de v0.6.0).
   time docker compose run --rm --no-deps -T --entrypoint sh backend-dev -c \
     'DATABASE_URL="${DATABASE_URL%/*}/margenx_release_test?schema=public" npx prisma migrate deploy' < /dev/null

   docker exec -i margenx_postgres_prod sh -c 'psql -U "$POSTGRES_USER" -d margenx_release_test -v ON_ERROR_STOP=1' <<'SQL'
   SELECT migration_name, finished_at FROM _prisma_migrations ORDER BY started_at DESC LIMIT 3;
   SELECT count(*) AS migraciones_sin_terminar FROM _prisma_migrations WHERE finished_at IS NULL AND rolled_back_at IS NULL;
   SELECT indexname FROM pg_indexes WHERE indexname LIKE '%lower_name_key' ORDER BY 1;
   SELECT indexname FROM pg_indexes WHERE indexname = 'SupplierIngredient_ingredientId_default_key';
   SELECT count(*) AS insumos_con_mas_de_una_predeterminada FROM (SELECT "ingredientId" FROM "SupplierIngredient" WHERE "isDefault" GROUP BY "ingredientId" HAVING count(*) > 1) t;
   SQL

   docker exec -i margenx_postgres_prod sh -c 'psql -U "$POSTGRES_USER" -d postgres -v ON_ERROR_STOP=1' <<'SQL'
   DROP DATABASE margenx_release_test WITH (FORCE);
   SQL
   ```
   Resultado esperado:
   - `pg_restore` termina sin líneas `error:`.
   - `prisma migrate deploy` termina con `All migrations have been successfully applied.` y lista las migraciones nuevas del paso 6 del §2.1.
   - La primera consulta muestra la última migración nueva con `finished_at` completo y la segunda da `0`.
   - En v0.6.0, la tercera lista `Ingredient_accountId_lower_name_key`, `Product_accountId_lower_name_key` y `Supplier_accountId_lower_name_key` (en v1.0.0 siguen los mismos).
   - En v1.0.0, la cuarta muestra `SupplierIngredient_ingredientId_default_key` y la quinta da `0`. El conteo de antes de migrar dice cuántos insumos tenían más de una presentación predeterminada: la migración deja en cada uno la que da el costo actual del insumo (o, si ninguna, la de menor id) y desmarca las demás, sin cambiar precios ni costos.

   Si algo falla, el release se detiene: se corrige en `develop` y se repite el §2 completo.

Dejar en la issue un comentario con: el nombre del archivo de la copia, su tamaño, la cantidad de `TABLE DATA`, los dos IDs de imagen, la salida de las consultas (también el conteo de antes de migrar) y los dos tiempos medidos.

## 3. Publicar

### 3.1. PR de `develop` a `main`

1. Armar la lista de issues del release. Las issues cerradas por los PR mergeados a `develop` después del release anterior:
   ```bash
   DESDE=$(git log -1 --format=%cI "v$ANTERIOR")
   timeout 60 gh pr list --base develop --state merged --search "merged:>$DESDE" --limit 200 \
     --json closingIssuesReferences --jq '[.[].closingIssuesReferences[].number] | unique | map("Refs #\(.)") | .[]'
   # PRs sin palabra de cierre: revisar a mano si corresponde sumar su issue
   timeout 60 gh pr list --base develop --state merged --search "merged:>$DESDE" --limit 200 \
     --json number,title,closingIssuesReferences --jq '.[] | select(.closingIssuesReferences | length == 0) | "#\(.number) \(.title)"'
   ```
2. Abrir el PR en `https://github.com/dgimenezdeveloper/margenx/compare/main...develop` con la plantilla del repositorio:
   - Título: `release: vX.Y.Z - Cierre Sprint N (<hito>)`.
   - "Resumen de Cambios": el resumen de la sección `[VERSION]` del CHANGELOG.
   - "Issue Vinculada": `Refs #N` por cada issue, una por línea, más la issue del release. Nunca `Closes` (`CONTRIBUTING.md` §3).
   - "Pasos para Validar": enlace a este runbook y al comentario con los resultados del §2.
3. Esperar el CI en verde y la aprobación de un compañero y de QA (`docs/politica-proteccion-main.md` §1).

### 3.2. Merge con merge commit

En el PR, abrir el menú del botón de merge, elegir **Create a merge commit** y confirmar. Si el botón dice "Squash and merge" o "Rebase and merge", cambiarlo antes de hacer clic.

Comprobar que `develop` no quedó desfasada (las dos salidas tienen que estar vacías):

```bash
git fetch origin
git diff --stat origin/main origin/develop
git log --oneline --no-merges origin/develop..origin/main
git log -1 --format='%H %P%n%s' origin/main   # dos padres y asunto "Merge pull request #<PR> from .../develop"
```

### 3.3. Despliegue

El merge dispara `deploy.yml`. Seguirlo hasta el final:

```bash
timeout 30 gh run list --branch main --workflow deploy.yml --limit 1 --json databaseId,headSha,status,conclusion
timeout 900 gh run watch <databaseId> --exit-status
```

`headSha` tiene que ser el merge commit del paso anterior. Si el workflow falla en las migraciones, producción sigue con la imagen anterior (el reinicio es el último paso): no hace falta vuelta atrás, pero sí revisar el log y la tabla `_prisma_migrations` (§4, paso 2) antes de reintentar.

### 3.4. Etiqueta y Release

Etiqueta anotada sobre el merge commit, igual que `v0.5.0` (SAD §7.4). No hay ruleset sobre etiquetas: el `push` de la etiqueta funciona.

```bash
git fetch origin --tags
MERGE=$(git rev-parse origin/main)
if [ "$(git rev-parse "$MERGE^2")" = "$(git rev-parse origin/develop)" ]; then echo "OK: el merge commit trae develop completo"; else echo "DETENERSE: develop cambió después del merge"; fi
git tag -a "v$VERSION" "$MERGE" -m "Release v$VERSION"
git push origin "v$VERSION"

NOTAS=$(mktemp)
awk -v v="$VERSION" '$0 ~ "^## \\[" v "\\]" {f=1; next} /^## \[/ {f=0} /^---$/ {next} f' CHANGELOG.md > "$NOTAS"
printf '\n**Comparación:** https://github.com/dgimenezdeveloper/margenx/compare/v%s...v%s\n' "$ANTERIOR" "$VERSION" >> "$NOTAS"
timeout 60 gh release create "v$VERSION" --verify-tag --title "MargenX Release v$VERSION - Sprint $SPRINT" --notes-file "$NOTAS"
git rev-parse "v$VERSION^{commit}"   # tiene que ser igual a $MERGE
```

El `awk` lee el `CHANGELOG.md` local: correrlo con `main` actualizada (`git switch main && git pull`).

## 4. Prueba rápida en producción

Con la cuenta Demo MargenX, nunca con la cuenta de un comercio (DoD §4).

1. **Salud y versión nueva servida:**
   ```bash
   curl -sS -o /dev/null -w '%{http_code}\n' https://api.margenx.tech/api/health   # 200
   curl -sS -o /dev/null -w '%{http_code} %{content_type}\n' https://margenx.tech/manifest.webmanifest   # 200 application/manifest+json (nuevo en v0.6.0)
   curl -sS -o /dev/null -w '%{http_code}\n' https://api.margenx.tech/api/docs/openapi.json   # 200 (nuevo en v1.0.0; la v0.6.0 no lo tiene)
   ```
2. **Migraciones aplicadas e imagen nueva** (en la VPS):
   ```bash
   docker exec -i margenx_postgres_prod sh -c 'psql -U "$POSTGRES_USER" -d margenx_prod' <<'SQL'
   SELECT migration_name, finished_at FROM _prisma_migrations ORDER BY started_at DESC LIMIT 1;
   SQL
   docker inspect -f '{{.Image}}' margenx_backend_prod margenx_frontend_prod   # distintos de los IDs del §2.2, paso 2
   ```
3. **Inicio de sesión y productos:** en `https://margenx.tech`, desde un celular o a 360 px, entrar con el administrador Demo: el listado de productos carga y muestra costos y márgenes. Entrar con el colaborador Demo: ve productos y precios de venta, sin costos ni márgenes. Las contraseñas están en Bitwarden.
4. **Ingesta de prueba:** los dos `curl` del webhook `supplier-prices` de `docs/runbook-operacion.md` §5: `401` sin secreto y, con el secreto y el mismo precio del seed, `"unchanged": 1`.
5. **Envío de una alerta:** el recorrido "Alerta de margen mínimo" de `docs/runbook-operacion.md` §5 (subir "Manteca (demo)" un 10 %, verificar el mail y que "Ajustar" abra `https://margenx.tech`). Al terminar, resembrar la Demo para dejarla como estaba: `infra/scripts/seed-remoto.sh prod demo --confirmar margenx_prod`, desde `main` y con las variables del §3 de ese runbook.

Si falla cualquiera de los pasos, aplicar el §5. La excepción es un fallo fuera de la versión publicada (por ejemplo, n8n o el reenvío de correo de Cloudflare): se trata como incidente aparte y se anota en la issue.

## 5. Vuelta atrás

Se aplica ante un fallo grave después del despliegue: `/api/health` distinto de 200, nadie puede iniciar sesión, los listados principales responden 5xx o hay datos dañados. Se decide en Discord y se anota la hora de inicio para medir el tiempo real.

### 5.1. Volver a la imagen anterior (no pierde datos)

En la VPS. `VERSION` es la versión que falló, la misma del §1: vuelve la imagen que el §2.2, paso 2, guardó como `rollback-pre-v$VERSION`, que es la que corría antes de esa versión. Con el número de la versión anterior volvería una imagen más vieja: `rollback-pre-v0.6.0` es la de antes de la v0.6.0.

```bash
cd /opt/margenx-infra
VERSION=1.0.0   # la del §1, no la anterior
for svc in backend frontend; do
  ref=$(docker inspect -f '{{.Config.Image}}' "margenx_${svc}_prod")   # <usuario>/margenx-<svc>:latest
  docker tag "margenx-${svc}:rollback-pre-v${VERSION}" "$ref"
done
time docker compose up -d --no-deps --force-recreate backend-prod frontend-prod
docker inspect -f '{{.Image}}' margenx_backend_prod margenx_frontend_prod   # iguales a los IDs del §2.2, paso 2
curl -sS -o /dev/null -w '%{http_code}\n' https://api.margenx.tech/api/health   # 200
```

No correr `docker compose pull` de `backend-prod` ni `frontend-prod` hasta publicar la corrección: Docker Hub sigue teniendo la versión con el fallo como `:latest`.

La base queda con las migraciones nuevas aplicadas, porque el backend no corre migraciones al arrancar (`backend/Dockerfile`). Si un release trae migraciones que la imagen anterior no soporta (por ejemplo, una columna renombrada), hay que aplicar también el §5.2.

- **v0.6.0:** compatible con la imagen anterior, porque la migración solo cambia índices. La diferencia visible es que un nombre repetido con otras mayúsculas puede responder con otro código de error.
- **v1.0.0:** la imagen anterior (v0.6.0) funciona con la base migrada salvo en un punto. El índice único de `20261127130811_add_unique_default_supplier_ingredient` rechaza el orden en que la v0.6.0 cambia la presentación predeterminada (marca la nueva antes de desmarcar la anterior): mientras dure la vuelta atrás, marcar otra presentación como predeterminada responde `409` "Ya existe un registro con esos datos únicos.". Si no hay datos dañados, alcanza con el §5.1 y avisar en Discord que no se cambie la presentación predeterminada hasta volver a publicar.
  - Lo demás funciona: la v0.6.0 ya usa la unidad `u`, las tablas de ventas solo se agregan y `searchName` admite nulos.
  - Lo que se cree durante la vuelta atrás queda con `searchName` vacío: se encuentra por nombre, pero sin ignorar las tildes. Al volver a publicar, se completa corriendo otra vez los dos `UPDATE … WHERE "searchName" IS NULL` de `20261111180000_add_search_name_to_ingredient_and_product`.

### 5.2. Restaurar la copia de la base (pierde lo escrito después de la copia)

Solo si hay datos dañados o si la imagen anterior no funciona con la base migrada. Primero el §5.1. Después, en la VPS. Usa el mismo `VERSION` del §5.1, así que la copia es la del §2.2, paso 4, de este release: antes de seguir, el `echo` tiene que mostrar ese archivo, con la fecha del release.

```bash
cd /opt/margenx-infra
COPIA=$(ls -t /opt/margenx-infra/backups/manual/margenx_prod-*-pre-v${VERSION}.dump | head -n 1)
echo "$COPIA"
docker compose stop backend-prod
docker exec -i margenx_postgres_prod sh -c 'psql -U "$POSTGRES_USER" -d postgres -v ON_ERROR_STOP=1' <<'SQL'
DROP DATABASE margenx_prod WITH (FORCE);
CREATE DATABASE margenx_prod;
SQL
time docker exec -i margenx_postgres_prod sh -c 'pg_restore -U "$POSTGRES_USER" -d margenx_prod --no-owner' < "$COPIA"
docker compose start backend-prod
curl -sS -o /dev/null -w '%{http_code}\n' https://api.margenx.tech/api/health   # 200
```

Después, repetir los pasos 3 y 4 del §4. Todo lo que los comercios cargaron entre la copia y la restauración se pierde (precios ingeridos, cambios de costo): avisarles y volver a mandar las listas de precios de ese período.

### 5.3. Tiempo estimado

| Paso | Estimación | Base |
|---|---|---|
| §5.1 imagen anterior y verificación | 5 minutos | Dos `docker tag` y un reinicio de dos contenedores, sin descargas. Reemplazar por el tiempo real si se ensaya en staging. |
| §5.2 restauración de la copia | 10 minutos | Detener, recrear la base, restaurar y arrancar. La restauración sola tardó 981 ms con un dump de 24 KB (`docs/runbook-backup.md` §3); reemplazar por el tiempo del ensayo del §2.2, paso 5. |
| Prueba rápida posterior (§4, pasos 3 y 4) | 10 minutos | Recorrido manual. |
| **Total con base** | **25 minutos** | |

Las estimaciones se corrigen con lo medido en cada release y se anotan en la issue.

### 5.4. Después de la vuelta atrás

- No mergear nada a `main` hasta tener la corrección: cualquier merge vuelve a desplegar.
- La corrección entra por `develop` y se publica como versión de parche (por ejemplo `v0.6.1`) con este mismo runbook.
- Editar la Release de GitHub para indicar que se volvió atrás y por qué. La etiqueta no se borra.

## 6. Aviso del lanzamiento

`deploy.yml` ya publica en Discord el resultado del despliegue. Además, con la prueba rápida en verde, publicar el aviso del lanzamiento en el canal del equipo:

```text
MargenX vX.Y.Z publicada en producción: https://margenx.tech
Novedades principales:
- <3 a 5 puntos del CHANGELOG, en lenguaje de usuario>
Cambios completos: https://github.com/dgimenezdeveloper/margenx/blob/vX.Y.Z/CHANGELOG.md
Release: https://github.com/dgimenezdeveloper/margenx/releases/tag/vX.Y.Z
Si ven algo raro, avisen en este canal.
```

## 7. Cierre

1. Comentario final en la issue del release con: enlace al PR, merge commit, enlace a la Release, resultado de cada paso del §4 y enlace al aviso.
2. Cerrar la issue a mano. El PR de preparación hacia `develop` usa `Refs` y no `Closes`, porque la rama por defecto es `develop` y la cerraría antes de publicar.
3. Avisar en Discord que `develop` se descongela.
4. Sincronizar la copia local:
   ```bash
   git switch develop && git pull
   git fetch --tags
   ```

## 8. Procedimiento mínimo (si hay atraso)

Si no alcanza el tiempo, se publica solo con: copia (§2.2, paso 4), conservar la imagen anterior (§2.2, paso 2), merge commit (§3.2), despliegue (§3.3), etiqueta (§3.4) y prueba rápida (§4). El aviso del §6 y el comentario de cierre se completan después, y se deja constancia en la issue de qué pasos se omitieron.
