#!/usr/bin/env bash
# Prueba n8n-imap-watchdog.sh sin Docker ni n8n reales: `docker`, `curl` y `date` falsos registran
# cómo los llamaron. También controla las reglas del compose de producción que pide #519.
# Uso: bash infra/vps/scripts/n8n-imap-watchdog.test.sh
set -uo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT="$DIR/n8n-imap-watchdog.sh"
COMPOSE="$DIR/../docker-compose.prod.yml"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

CLAVE='clave-de-prueba-que-no-se-imprime'
mkdir -p "$WORK/bin"

# docker logs devuelve el contenido de $LOGS_FILE; docker restart queda registrado.
cat > "$WORK/bin/docker" <<'FAKE'
#!/usr/bin/env bash
printf 'docker %s\n' "$*" >> "$CALLS"
if [ "$1" = "logs" ]; then cat "$LOGS_FILE"; fi
exit 0
FAKE
# curl registra método y URL (nunca las cabeceras) y responde el código de $CURL_STATUS.
cat > "$WORK/bin/curl" <<'FAKE'
#!/usr/bin/env bash
url=""; metodo="GET"; prev=""
for a in "$@"; do
  case "$prev" in -X) metodo="$a" ;; esac
  case "$a" in http*) url="$a" ;; esac
  prev="$a"
done
printf 'curl %s %s\n' "$metodo" "$url" >> "$CALLS"
case "$url" in
  *discord*) exit 0 ;;
  *) printf '%s' "${CURL_STATUS:-200}" ;;
esac
FAKE
# date +%s devuelve $AHORA para que la pausa entre recuperaciones sea determinista.
cat > "$WORK/bin/date" <<'FAKE'
#!/usr/bin/env bash
if [ "${1:-}" = "+%s" ]; then echo "$AHORA"; else /bin/date "$@"; fi
FAKE
chmod +x "$WORK/bin/"*

FALLAS=0
check() {
  if [ "$2" = "$3" ]; then echo "ok - $1"; else echo "FALLA - $1: esperaba [$3], obtuvo [$2]"; FALLAS=1; fi
}

# Corre el vigilante. $1 = líneas del log de n8n, $2 = código HTTP de la API, $3 = ahora (epoch).
correr() {
  printf '%b' "$1" > "$WORK/logs.txt"
  : > "$WORK/calls.log"
  PATH="$WORK/bin:$PATH" CALLS="$WORK/calls.log" LOGS_FILE="$WORK/logs.txt" \
    CURL_STATUS="$2" AHORA="$3" \
    N8N_API_KEY="$CLAVE" N8N_INGESTA_WORKFLOW_ID="wfIngesta123" \
    N8N_CONTAINER="margenx_n8n_prod" N8N_API_URL="http://127.0.0.1:5678" \
    DISCORD_WEBHOOK_URL="https://discord.example.test/api/webhooks/1/x" \
    WATCHDOG_STATE_FILE="$WORK/ultima-recuperacion" WATCHDOG_CONFIG=/nonexistent \
    bash "$SCRIPT" > "$WORK/salida.log" 2>&1
  echo $? > "$WORK/codigo"
}

COLGADO='Error: No mailbox is currently selected\nError: No mailbox is currently selected\nError: No mailbox is currently selected\n'
SANO='Activated workflow "MargenX - Ingesta de Listas de Precios"\nEmail Read Imap: Connected closed unexpectedly\n'
APAGADO='There was a problem calling "closeFunction"\nError: No mailbox is currently selected\n'

# 1 Sin cuelgue: no toca nada.
correr "$SANO" 200 1000000
check "sin cuelgue no llama a la API de n8n" "$(grep -c 'curl' "$WORK/calls.log")" "0"
check "sin cuelgue no reinicia n8n" "$(grep -c 'docker restart' "$WORK/calls.log")" "0"
check "sin cuelgue termina en 0" "$(cat "$WORK/codigo")" "0"

# 2 Una sola línea (la del apagado de n8n) no es un cuelgue.
correr "$APAGADO" 200 1000000
check "una línea suelta del apagado no dispara la recuperación" "$(grep -c 'curl' "$WORK/calls.log")" "0"

# 3 Colgado: desactiva y activa solo la ingesta, en ese orden, y avisa por Discord.
rm -f "$WORK/ultima-recuperacion"
correr "$COLGADO" 200 1000000
check "desactiva el workflow de ingesta" "$(grep "^curl POST http://127" "$WORK/calls.log" | sed -n 1p)" "curl POST http://127.0.0.1:5678/api/v1/workflows/wfIngesta123/deactivate"
check "y después lo activa" "$(grep "^curl POST http://127" "$WORK/calls.log" | sed -n 2p)" "curl POST http://127.0.0.1:5678/api/v1/workflows/wfIngesta123/activate"
check "avisa por Discord" "$(grep -c 'curl POST https://discord.example.test' "$WORK/calls.log")" "1"
check "no reinicia n8n si la API responde" "$(grep -c 'docker restart' "$WORK/calls.log")" "0"
check "guarda la hora de la recuperación" "$(cat "$WORK/ultima-recuperacion")" "1000000"
check "lee los logs desde hace 10 minutos" "$(grep -c 'docker logs --since 999400 margenx_n8n_prod' "$WORK/calls.log")" "1"

# 4 Siguiente corrida: solo mira los logs desde la última recuperación (las líneas viejas no cuentan dos veces).
correr "$COLGADO" 200 1000120
check "después de recuperar, lee los logs desde la recuperación" "$(grep -c 'docker logs --since 1000000 margenx_n8n_prod' "$WORK/calls.log")" "1"
check "dentro de la pausa no vuelve a recuperar" "$(grep -c '/deactivate' "$WORK/calls.log")" "0"

# 5 Pasada la pausa (10 min) y todavía colgado: recupera de nuevo.
correr "$COLGADO" 200 1000700
check "pasada la pausa recupera de nuevo" "$(grep -c '/deactivate' "$WORK/calls.log")" "1"

# 6 La API falla: reinicia el contenedor como último recurso y termina con error.
rm -f "$WORK/ultima-recuperacion"
correr "$COLGADO" 401 2000000
check "si la API falla, reinicia el contenedor de n8n" "$(grep -c 'docker restart margenx_n8n_prod' "$WORK/calls.log")" "1"
check "si la API falla, igual avisa por Discord" "$(grep -c 'discord.example.test' "$WORK/calls.log")" "1"

# 7 Nunca imprime la clave de la API.
check "no imprime la clave" "$(grep -c "$CLAVE" "$WORK/salida.log")" "0"

# 8 Sin configuración: falla sin tocar nada.
: > "$WORK/calls.log"
PATH="$WORK/bin:$PATH" CALLS="$WORK/calls.log" LOGS_FILE="$WORK/logs.txt" \
  WATCHDOG_CONFIG=/nonexistent bash -c "unset N8N_API_KEY N8N_INGESTA_WORKFLOW_ID; bash '$SCRIPT'" > "$WORK/salida.log" 2>&1
check "sin clave ni ID termina con error" "$?" "2"
check "sin configuración no llama a nada" "$(wc -l < "$WORK/calls.log" | tr -d ' ')" "0"

# 9 Compose de producción: imagen fija, DNS propio y proxy de Nginx declarado.
bloque_n8n=$(awk '/^  n8n:$/{f=1;print;next} f&&/^  [a-z]/{f=0} f' "$COMPOSE")
check "la imagen de n8n tiene versión fija" "$(printf '%s\n' "$bloque_n8n" | grep -c 'image: docker.n8n.io/n8nio/n8n:2.36.8$')" "1"
check "n8n usa DNS propio" "$(printf '%s\n' "$bloque_n8n" | grep -cE '^ +- (1\.1\.1\.1|8\.8\.8\.8)$')" "2"
check "n8n sabe que está detrás de Nginx" "$(printf '%s\n' "$bloque_n8n" | grep -c 'N8N_PROXY_HOPS=1')" "1"

exit "$FALLAS"
