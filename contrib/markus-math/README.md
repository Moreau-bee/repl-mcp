# Markus-Math Deployment-Härtung

Diese Dateien dokumentieren die Härtung, mit der [Moreau-bee](https://github.com/Moreau-bee)
repl-mcp als stateful Mathe-Engine in OpenClaw betreibt.

## Grundsatz: off by default

Der MCP-Server ist standardmäßig **deaktiviert**. Nur wenn tatsächlich
symbolische/numerische Rechnungen anstehen, wird er mit dem Schalter aktiviert
und danach wieder abgeschaltet. Das hält den Kontext klein und den
Python-Prozess kurzlebig.

## Härtungsmaßnahmen

1. **`--mcp-scope none`** — deaktiviert die ausgehende MCP-Bridge
   (`REPL_MCP_NO_BRIDGE=1`-Pfad in `native/src/config.rs`). Der Server kann
   sich so nicht zu fremden MCP-Servern verbinden; er arbeitet nur als
   lokaler, eingehender Server.

2. **`--python ~/.local/share/markus-math/bin/python`** — bindet den Worker an
   ein dediziertes, gepflegtes venv (sympy, scipy, numpy, pandas, matplotlib)
   statt an irgendein System-Python.

3. **Build aus dem Quelltext** — sdist herunterladen, SHA256 gegen die
   publizierte Prüfsumme verifizieren, dann in einem Build-Container
   (Arch distrobox) kompilieren. Kein blindes Installieren fertiger Wheels.
   (SteamOS hat einen read-only Root ohne C-Header → nativer Build schlägt
   fehl; Build-Container ist Pflicht.)

## Dateien

- `math-switch.sh` — Schalter `on` / `off` / `status` für die OpenClaw-
  MCP-Registrierung (registriert, aber disabled by default).

## Konvention

Diese Härtung ist **Deployment-Konfiguration**, kein Quelltext-Patch. Sie wird
als versionierter Branch (`hardening/markus-math`) geführt und bei jedem
Upstream-Release neu auf `upstream/main` gebast. Der Worker-Quelltext
(`native_worker.py`) und der Rust-Kern bleiben unverändert.
