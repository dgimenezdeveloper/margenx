#!/usr/bin/env bash
# Vigilante del disparador IMAP de la ingesta de listas (#519).
#
# n8n 2.36.8 deja el disparador "Correo Entrante (IMAP)" activo pero muerto después de un corte de red:
# la reconexión forzada falla en closeBox y el log repite "No mailbox is currently selected".
# Este script, que corre cada 2 minutos con un timer de systemd, busca ese error en el log de n8n y,
# si lo encuentra, desactiva y vuelve a activar solo el workflow de ingesta con la API pública de n8n.
# Si la API falla, reinicia el contenedor como último recurso. Avisa por Discord en los dos casos.
#
# Configuración (archivo de root con permisos 600, fuera del repositorio):
#   /etc/margenx/n8n-watchdog.env  (plantilla: infra/vps/systemd/n8n-imap-watchdog.env.example)
# Uso manual: sudo bash /opt/margenx-infra/scripts/n8n-imap-watchdog.sh
set -uo pipefail

CONFIG="${WATCHDOG_CONFIG:-/etc/margenx/n8n-watchdog.env}"
if [ -r "$CONFIG" ]; then
  set -a
  # shellcheck disable=SC1090
  . "$CONFIG"
  set +a
fi

N8N_CONTAINER="${N8N_CONTAINER:-margenx_n8n_prod}"
N8N_API_URL="${N8N_API_URL:-http://127.0.0.1:5678}"
STATE_FILE="${WATCHDOG_STATE_FILE:-/var/lib/margenx/n8n-imap-watchdog.last}"
VENTANA_SEG=600   # cuánto log mirar hacia atrás
PAUSA_SEG=600     # tiempo mínimo entre dos recuperaciones
UMBRAL=2          # una línea suelta sale al apagar n8n; el cuelgue repite el error

if [ -z "${N8N_API_KEY:-}" ] || [ -z "${N8N_INGESTA_WORKFLOW_ID:-}" ]; then
  echo "n8n-imap-watchdog: faltan N8N_API_KEY o N8N_INGESTA_WORKFLOW_ID en $CONFIG" >&2
  exit 2
fi

ahora=$(date +%s)
ultima=0
if [ -r "$STATE_FILE" ]; then ultima=$(cat "$STATE_FILE" 2>/dev/null || echo 0); fi
case "$ultima" in ''|*[!0-9]*) ultima=0 ;; esac

# Solo cuentan las líneas posteriores a la última recuperación: las viejas siguen en el log.
desde=$((ahora - VENTANA_SEG))
if [ "$ultima" -gt "$desde" ]; then desde=$ultima; fi

errores=$(docker logs --since "$desde" "$N8N_CONTAINER" 2>&1 | grep -c "No mailbox is currently selected")
if [ "$errores" -lt "$UMBRAL" ]; then
  exit 0
fi

if [ $((ahora - ultima)) -lt "$PAUSA_SEG" ]; then
  echo "n8n-imap-watchdog: $errores errores, pero la última recuperación fue hace menos de $PAUSA_SEG s; se espera."
  exit 0
fi

# La clave va por la entrada estándar para que no aparezca en `ps`.
llamar_api() {
  printf 'X-N8N-API-KEY: %s\n' "$N8N_API_KEY" \
    | curl -s -o /dev/null -w '%{http_code}' --max-time 20 -X POST -H @- \
      "$N8N_API_URL/api/v1/workflows/$N8N_INGESTA_WORKFLOW_ID/$1"
}

avisar() {
  [ -n "${DISCORD_WEBHOOK_URL:-}" ] || return 0
  curl -s -o /dev/null --max-time 10 -X POST -H 'content-type: application/json' \
    -d "{\"content\":\"$1\"}" "$DISCORD_WEBHOOK_URL" || true
}

echo "$ahora" > "$STATE_FILE"
desactivar=$(llamar_api deactivate)
activar=$(llamar_api activate)

if [ "$desactivar" = "200" ] && [ "$activar" = "200" ]; then
  echo "n8n-imap-watchdog: disparador IMAP colgado ($errores errores); workflow de ingesta reactivado."
  avisar "⚠️ n8n: el disparador IMAP de la ingesta estaba colgado ($errores errores \\\"No mailbox is currently selected\\\"). Se reactivó el workflow de ingesta."
  exit 0
fi

echo "n8n-imap-watchdog: la API de n8n respondió $desactivar/$activar; se reinicia el contenedor $N8N_CONTAINER." >&2
docker restart "$N8N_CONTAINER" > /dev/null
avisar "🚨 n8n: el disparador IMAP de la ingesta estaba colgado y la API respondió $desactivar/$activar. Se reinició el contenedor de n8n; revisar la ingesta."
exit 1
