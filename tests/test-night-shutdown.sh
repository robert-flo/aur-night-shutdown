#!/usr/bin/env bash
# Apagado nocturno: ventana 23:45–05:00 y unidades systemd bajo /usr/bin.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPT="$REPO_ROOT/rf-night-shutdown"

PASS_COUNT=0
FAIL_COUNT=0
pass() { PASS_COUNT=$((PASS_COUNT + 1)); printf '  [PASS] %s\n' "$1"; }
fail() { FAIL_COUNT=$((FAIL_COUNT + 1)); printf '  [FAIL] %s\n' "$1" >&2; }
check() { local d="$1"; shift; if "$@"; then pass "$d"; else fail "$d"; fi; }

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

POWEROFF_LOG="$WORK/poweroff.log"
NOTIFY_LOG="$WORK/notify.log"

run_night() {
  : > "$POWEROFF_LOG"
  : > "$NOTIFY_LOG"
  RF_NIGHT_SHUTDOWN_NOW="$1" \
    RF_NIGHT_SHUTDOWN_POWEROFF="$WORK/poweroff.sh" \
    RF_NIGHT_SHUTDOWN_NOTIFY_LOG="$NOTIFY_LOG" \
    bash "$SCRIPT" "$2"
}

cat > "$WORK/poweroff.sh" << EOF
#!/usr/bin/env bash
printf 'poweroff\n' >> "$POWEROFF_LOG"
EOF
chmod +x "$WORK/poweroff.sh" "$SCRIPT"

check "el script existe y es ejecutable" test -x "$SCRIPT"
# shellcheck disable=SC2016
check "el script no hardcodea /home/<user>" bash -c '! grep -Fq "/home/" "$1"' _ "$SCRIPT"
check "timer de apagado a las 23:45" grep -Fqx 'OnCalendar=*-*-* 23:45:00' "$REPO_ROOT/systemd/rf-night-shutdown.timer"
check "aviso a las 23:30" grep -Fqx 'OnCalendar=*-*-* 23:30:00' "$REPO_ROOT/systemd/rf-night-warn15.timer"
check "aviso a las 23:40" grep -Fqx 'OnCalendar=*-*-* 23:40:00' "$REPO_ROOT/systemd/rf-night-warn5.timer"
check "los timers no son persistentes" grep -qx 'Persistent=false' "$REPO_ROOT/systemd/rf-night-shutdown.timer"
check "el servicio invoca /usr/bin/rf-night-shutdown enforce" grep -qx 'ExecStart=/usr/bin/rf-night-shutdown enforce' "$REPO_ROOT/systemd/rf-night-shutdown.service"

run_night 23:44 enforce
check "23:44 NO apaga" test ! -s "$POWEROFF_LOG"

run_night 23:45 enforce
check "23:45 SI apaga" test -s "$POWEROFF_LOG"

run_night 02:30 enforce
check "02:30 SI apaga" test -s "$POWEROFF_LOG"

run_night 05:00 enforce
check "05:00 NO apaga" test ! -s "$POWEROFF_LOG"

printf '\n%d passed, %d failed\n' "$PASS_COUNT" "$FAIL_COUNT"
((FAIL_COUNT == 0))
