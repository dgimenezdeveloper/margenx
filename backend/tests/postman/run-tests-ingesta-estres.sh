#!/bin/bash
# Uso: ./run-tests-ingesta-estres.sh <token_panaderia_admin> [opciones de newman]
# Requiere: newman y newman-reporter-htmlextra instalados (npm install -g newman newman-reporter-htmlextra)
# y el backend corriendo localmente con INTERNAL_WEBHOOK_SECRET configurado. El mismo secreto se
# pasa con INTERNAL_WEBHOOK_SECRET=<secreto> delante del comando (o pisando el valor en
# "ingesta-estres.postman_environment.json").
# El token de ADMIN de Panadería Central lee el costo de Harina 000 después de los casos
# de muchos decimales y de código con espacios (#313). Dura ~60 s: generarlo justo antes,
# desde backend/, con: npx tsx scripts/get-test-token.ts panaderia-admin
set -euo pipefail

if [ $# -lt 1 ] || [[ "$1" == --* ]]; then
  echo "Falta el token de ADMIN de Panadería Central (panaderia-admin)."
  echo "Uso: ./run-tests-ingesta-estres.sh <token_panaderia_admin> [opciones de newman]"
  exit 1
fi
ADMIN_TOKEN="$1"
shift

cd "$(dirname "$0")"

# El secreto del webhook, como en Webhooks y Cuarentena: si viene en el entorno (run-regresion.sh
# lo exporta), pisa el del environment; si no, vale el que tenga el environment (#399).
SECRET_ARGS=()
if [ -n "${INTERNAL_WEBHOOK_SECRET:-}" ]; then
  SECRET_ARGS=(--env-var "internalWebhookSecret=$INTERNAL_WEBHOOK_SECRET")
fi

# Si quien llama elige sus reporters (por ejemplo, run-regresion.sh con cli,junit), la
# evidencia la guarda quien llama, con los tokens tapados: no se agrega htmlextra (no hace
# falta el plugin) ni se escribe la copia de consola en reports/, que quedaría sin tapar.
for arg in "$@"; do
  if [ "$arg" = "--reporters" ] || [ "$arg" = "-r" ] || [[ "$arg" == --reporters=* ]]; then
    newman run "ingesta-estres.json" \
      -e "ingesta-estres.postman_environment.json" \
      --env-var "adminToken=$ADMIN_TOKEN" \
      ${SECRET_ARGS[@]+"${SECRET_ARGS[@]}"} \
      "$@"
    exit $?
  fi
done

mkdir -p reports
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
CLI_LOG="reports/ingesta-estres-${TIMESTAMP}.cli.log"
HTML_REPORT="reports/ingesta-estres-${TIMESTAMP}.html"

newman run "ingesta-estres.json" \
  -e "ingesta-estres.postman_environment.json" \
  --env-var "adminToken=$ADMIN_TOKEN" \
  ${SECRET_ARGS[@]+"${SECRET_ARGS[@]}"} \
  --reporters cli,htmlextra \
  --reporter-htmlextra-export "$HTML_REPORT" \
  "$@" | tee "$CLI_LOG"

echo ""
echo "Evidencia guardada en:"
echo "  - $CLI_LOG"
echo "  - $HTML_REPORT"
