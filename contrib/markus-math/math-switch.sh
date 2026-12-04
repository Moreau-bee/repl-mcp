#!/usr/bin/env bash
# Mathe-Schalter: repl-mcp (stateful Python REPL) in OpenClaw an-/abschalten.
# Verwendung: math-switch.sh on | off | status
#
# Hintergrund:
#   - "on"     : aktiviert den Server + lädt MCP-Runtimes neu -> Tools im Kontext, Prozess läuft.
#   - "off"    : deaktiviert den Server + lädt neu -> Tools verschwinden aus dem Kontext, Prozess beendet.
#   - "status" : zeigt Konfiguration + ob der repl-mcp-Prozess läuft.
# Härtung: --mcp-scope none (kein Bridge/Outbound) + --python markus-math venv.
set -u

SERVER="math"
PYTHON="${HOME}/.local/share/markus-math/bin/python"

say() { printf '%s\n' "$*"; }

status() {
  say "== OpenClaw-MCP-Konfiguration =="
  openclaw mcp status 2>&1 | grep -v 'SECURITY WARNING'
  say ""
  say "== repl-mcp-Prozess =="
  if pgrep -f 'repl-mcp' >/dev/null 2>&1; then
    say "MCP-Server läuft."
  else
    say "MCP-Server gestoppt."
  fi
  say ""
  say "== markus-math Python =="
  if [ -x "$PYTHON" ]; then
    say "verfügbar: $PYTHON"
  else
    say "FEHLT: $PYTHON"
  fi
}

case "${1:-status}" in
  on)
    openclaw mcp configure "$SERVER" --enable 2>&1 | grep -v 'SECURITY WARNING'
    openclaw mcp reload 2>&1 | grep -v 'SECURITY WARNING'
    say "MATH AN: repl-mcp aktiviert (Tools ab nächster Runde im Kontext)."
    ;;
  off)
    openclaw mcp configure "$SERVER" --disable 2>&1 | grep -v 'SECURITY WARNING'
    openclaw mcp reload 2>&1 | grep -v 'SECURITY WARNING'
    say "MATH AUS: repl-mcp deaktiviert (Tools raus aus Kontext, Prozess beendet)."
    ;;
  status)
    status
    ;;
  *)
    say "Verwendung: math-switch.sh on | off | status" >&2
    exit 1
    ;;
esac
