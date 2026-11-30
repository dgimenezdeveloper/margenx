#!/usr/bin/env bash
# ==============================================================================
# MargenX — Sembrar o resembrar staging o producción desde la máquina del operador
#
# Uso:
#   infra/scripts/seed-remoto.sh <dev|prod> <piloto|demo|todo|volumen|volumen-limpiar|ventas|ventas-apagar> --confirmar <base>
#
#   piloto  backend/prisma/seed.ts       (Panadería Central y Química GyJ)
#   demo    backend/prisma/seed-demo.ts  (Demo MargenX)
#   todo    los dos, en ese orden
#   volumen          backend/prisma/seed-volumen.ts: cientos de insumos y productos
#                    en la cuenta Demo para pruebas de carga y usabilidad (solo dev)
#   volumen-limpiar  borra lo que cargó "volumen" y deja la Demo como estaba (solo dev)
#   ventas           backend/prisma/seed-ventas-demo.ts: 21 días de ventas y turnos de caja
#                    y el módulo de ventas prendido (ADR-010) en las cuentas de
#                    SEED_VENTAS_CUENTAS (por defecto, solo la Demo); reinicia sus ventas.
#                    Requiere esas cuentas ya sembradas
#   ventas-apagar    apaga el módulo de ventas de esas cuentas sin borrar nada
#
# Variables:
#   SSH_HOST                  alias de ~/.ssh/config hacia la VPS (por defecto vps-donweb)
#   SEED_DEMO_ADMIN_AUTH_ID   user_id de Clerk del administrador Demo  } solo prod: obligatorias
#   SEED_DEMO_COLAB_AUTH_ID   user_id de Clerk del colaborador Demo    } para "demo" y "todo"; en dev se ignoran
#   SEED_VENTAS_CUENTAS       para "ventas" y "ventas-apagar": "demo" (por defecto), "todas", o una
#                             lista separada por comas de demo, panaderia y quimica
#   SEED_BACKUP_DIR           carpeta del respaldo previo en la VPS (por defecto /opt/margenx-infra/backups/manual);
#                             útil si el usuario de SSH no puede escribir ahí
#
# Qué hace (detalle en docs/runbook-operacion.md):
#   0. En prod exige estar en main y sin cambios sin commitear.
#   1. Compila los seeds de la rama actual en un directorio temporal local.
#   2. Compara las migraciones del repo con las aplicadas en la base destino.
#   3. pg_dump de la base destino en /opt/margenx-infra/backups/manual/.
#   4. Corre el seed en un contenedor temporal con la misma imagen que el
#      backend del entorno, en la red interna de Docker. El código compilado
#      entra por la entrada estándar: no se copia nada al contenedor en marcha
#      ni se instala nada en la VPS. DATABASE_URL se lee en la VPS y no sale de ahí.
# ==============================================================================
set -euo pipefail

usage() {
  echo "Uso: $0 <dev|prod> <piloto|demo|todo|volumen|volumen-limpiar|ventas|ventas-apagar> --confirmar <base>" >&2
  exit 2
}

[[ $# -eq 4 && "$3" == "--confirmar" ]] || usage
ENTORNO="$1"; QUE="$2"; CONFIRMAR="$4"

case "$ENTORNO" in
  dev)  DB="margenx_dev";  BACKEND="margenx_backend_dev" ;;
  prod) DB="margenx_prod"; BACKEND="margenx_backend_prod" ;;
  *) usage ;;
esac
case "$QUE" in
  piloto) SEEDS=(seed) ;;
  demo)   SEEDS=(seed-demo) ;;
  todo)   SEEDS=(seed seed-demo) ;;
  volumen|volumen-limpiar) SEEDS=(seed-volumen) ;;
  ventas|ventas-apagar) SEEDS=(seed-ventas-demo) ;;
  *) usage ;;
esac
VOLUMEN_MODO="cargar"
[[ "$QUE" == "volumen-limpiar" ]] && VOLUMEN_MODO="limpiar"
VENTAS_MODO="cargar"
[[ "$QUE" == "ventas-apagar" ]] && VENTAS_MODO="apagar"
VENTAS_CUENTAS="${SEED_VENTAS_CUENTAS:-demo}"
if [[ ! "$VENTAS_CUENTAS" =~ ^(todas|(demo|panaderia|quimica)(,(demo|panaderia|quimica))*)$ ]]; then
  echo "SEED_VENTAS_CUENTAS debe ser \"todas\" o una lista de demo, panaderia y quimica separada por comas. No se hizo nada." >&2
  exit 1
fi
# El volumen es de prueba: nunca se carga en producción.
if [[ "$ENTORNO" == "prod" && "$QUE" == volumen* ]]; then
  echo "El seed de volumen es solo para dev. No se hizo nada." >&2
  exit 1
fi

if [[ "$CONFIRMAR" != "$DB" ]]; then
  echo "La base confirmada ($CONFIRMAR) no coincide con la del entorno $ENTORNO ($DB). No se hizo nada." >&2
  exit 1
fi

SSH_HOST="${SSH_HOST:-vps-donweb}"
POSTGRES="margenx_postgres_prod"
NETWORK="margenx_network"
BACKUP_DIR="${SEED_BACKUP_DIR:-/opt/margenx-infra/backups/manual}"
TARGET="postgres:5432/$DB"   # host:puerto/base que validan los seeds

ADMIN_ID="${SEED_DEMO_ADMIN_AUTH_ID:-}"
COLAB_ID="${SEED_DEMO_COLAB_AUTH_ID:-}"
# Los IDs de las variables son del Clerk de producción. Staging usa la instancia
# de desarrollo, cuyos IDs ya trae seed-demo.ts: pasarle los de producción deja
# a los usuarios Demo de staging sin acceso (401).
if [[ "$ENTORNO" == "dev" ]]; then
  if [[ -n "$ADMIN_ID" || -n "$COLAB_ID" ]]; then
    echo "Aviso: en dev se ignoran SEED_DEMO_ADMIN_AUTH_ID y SEED_DEMO_COLAB_AUTH_ID (se usan los IDs de desarrollo del seed)." >&2
  fi
  ADMIN_ID=""; COLAB_ID=""
fi
if [[ "$ENTORNO" == "prod" && ( "$QUE" == "demo" || "$QUE" == "todo" ) && ( -z "$ADMIN_ID" || -z "$COLAB_ID" ) ]]; then
  echo "En prod, la Demo necesita SEED_DEMO_ADMIN_AUTH_ID y SEED_DEMO_COLAB_AUTH_ID (user_id del Clerk de producción)." >&2
  exit 1
fi
for id in "$ADMIN_ID" "$COLAB_ID"; do
  if [[ -n "$id" && ! "$id" =~ ^user_[A-Za-z0-9]+$ ]]; then
    echo "user_id de Clerk inválido: $id" >&2
    exit 1
  fi
done

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
RAMA="$(git -C "$REPO_ROOT" branch --show-current)"
# En prod solo se siembra el código revisado: rama main y sin cambios locales.
if [[ "$ENTORNO" == "prod" ]]; then
  if [[ "$RAMA" != "main" ]]; then
    echo "En prod hay que sembrar desde main (rama actual: ${RAMA:-HEAD desacoplado}). No se hizo nada." >&2
    exit 1
  fi
  if [[ -n "$(git -C "$REPO_ROOT" status --porcelain)" ]]; then
    echo "Hay cambios sin commitear en el repositorio. En prod se siembra solo código commiteado. No se hizo nada." >&2
    exit 1
  fi
fi

BUILD_DIR="$(mktemp -d)"
trap 'rm -rf "$BUILD_DIR"' EXIT

echo "==> 1/4 Compilando los seeds de la rama $RAMA"
(cd "$REPO_ROOT/backend" && npx tsc -p tsconfig.seed.json --noEmit false --rootDir . --outDir "$BUILD_DIR")

echo "==> 2/4 Comparando migraciones del repo con $DB"
LOCAL_MIGRATIONS="$(cd "$REPO_ROOT/backend/prisma/migrations" && find . -mindepth 1 -maxdepth 1 -type d | sed 's|^\./||' | sort)"
REMOTE_MIGRATIONS="$(ssh "$SSH_HOST" "docker exec $POSTGRES sh -c 'psql -U \"\$POSTGRES_USER\" -d $DB -At -c \"SELECT migration_name FROM _prisma_migrations WHERE finished_at IS NOT NULL AND rolled_back_at IS NULL ORDER BY 1\"'")"
if [[ "$LOCAL_MIGRATIONS" != "$REMOTE_MIGRATIONS" ]]; then
  echo "Las migraciones de la rama no coinciden con las de $DB. Diferencias (< repo, > base):" >&2
  diff <(echo "$LOCAL_MIGRATIONS") <(echo "$REMOTE_MIGRATIONS") >&2 || true
  echo "Sembrá desde la rama desplegada en ese entorno (develop para dev, main para prod)." >&2
  exit 1
fi

echo "==> 3/4 Respaldo previo de $DB"
STAMP="$(date +%Y%m%d-%H%M%S)"
ssh "$SSH_HOST" bash -s -- "$DB" "$POSTGRES" "$BACKUP_DIR" "$STAMP" <<'REMOTE'
set -euo pipefail
DB="$1"; POSTGRES="$2"; BACKUP_DIR="$3"; STAMP="$4"
FILE="$BACKUP_DIR/$DB-$STAMP-pre-seed.dump"
mkdir -p "$BACKUP_DIR" && chmod 700 "$BACKUP_DIR"
docker exec "$POSTGRES" sh -c "pg_dump -U \"\$POSTGRES_USER\" -Fc $DB" > "$FILE"
chmod 600 "$FILE"
ENTRIES="$(docker exec -i "$POSTGRES" pg_restore --list < "$FILE" | grep -c 'TABLE DATA' || true)"
if [[ "$ENTRIES" -lt 1 ]]; then
  echo "El respaldo $FILE no tiene datos de tablas. No se siembra." >&2
  exit 1
fi
echo "Respaldo: $FILE ($(du -h "$FILE" | cut -f1), $ENTRIES tablas con datos)"
REMOTE

for SEED in "${SEEDS[@]}"; do
  echo "==> 4/4 Ejecutando $SEED.ts sobre $DB"
  # Todos los valores interpolados están validados arriba (entorno, seed y user_id).
  REMOTE_CMD="set -eu; IMAGE=\$(docker inspect -f '{{.Image}}' $BACKEND);"
  REMOTE_CMD+=" DATABASE_URL=\$(docker exec $BACKEND printenv DATABASE_URL); export DATABASE_URL;"
  REMOTE_CMD+=" docker run --rm -i --network $NETWORK -e DATABASE_URL -e NODE_PATH=/app/node_modules"
  REMOTE_CMD+=" -e SEED_CONFIRM_TARGET=$TARGET -e SEED_DEMO_CONFIRM=$TARGET -e SEED_VOLUMEN_CONFIRM=$TARGET -e SEED_VOLUMEN_MODO=$VOLUMEN_MODO -e SEED_VENTAS_MODO=$VENTAS_MODO -e SEED_VENTAS_CUENTAS=$VENTAS_CUENTAS -e ALLOW_PRODUCTION_SEED=true"
  REMOTE_CMD+=" -e SEED_DEMO_ADMIN_AUTH_ID=$ADMIN_ID -e SEED_DEMO_COLAB_AUTH_ID=$COLAB_ID"
  REMOTE_CMD+=" --entrypoint sh \"\$IMAGE\" -c 'mkdir -p /tmp/seed && tar xz -C /tmp/seed && node /tmp/seed/prisma/$SEED.js'"
  # El código compilado viaja por la entrada estándar; el comando, como argumento de sh.
  tar -C "$BUILD_DIR" -cz . | ssh "$SSH_HOST" "sh -c $(printf '%q' "$REMOTE_CMD")"
done

echo "Listo. Para volver atrás: docs/runbook-operacion.md, sección Restaurar."
