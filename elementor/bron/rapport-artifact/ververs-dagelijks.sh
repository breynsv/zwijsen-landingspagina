#!/bin/bash
# Dagelijks (07:00, via launchd be.site-specialist.zwijsen-rapport): haalt de snelsollicitaties van
# zwijsen.be en laat een Claude-achtergrondsessie ze op de rapportpagina zetten.
# Alleen collectie "maanden" en doc "rapport/stand" worden geschreven; "meta" (Jana's Meta-cijfers)
# nooit — zie ververs-prompt.md. Een headless `claude -p` kan dit niet (geen ArtifactData), daarom --bg.
set -uo pipefail
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"
DIR="$HOME/Sites/zwijsen-landing/elementor/bron/rapport-artifact"
echo "== $(date '+%F %T')"

# Wacht op de sessie en sluit ze na een gelukte run (laatste regel KLAAR), samen met oudere afgeronde sessies.
# Bij FOUT, een vraag of een time-out blijft ze open staan en eindigt dit script met een foutcode, die de
# Werkbank toont bij Geplande taken.
AFWACHTEN="$HOME/.claude/tools/bin/bg-afwachten"

cd "$DIR" && python3 ververs.py || { echo "FOUT: export van zwijsen.be mislukt"; exit 1; }

# Eerst in de eigen map; is die (nog) niet vertrouwd door Claude Code, dan in een map die het wel is.
for cwd in "$HOME/Sites/zwijsen-landing" "$HOME/Sites/BETANGOCRM/betangocrm-laravel"; do
  uit=$(cd "$cwd" && claude --bg --name "zwijsen-ververs-$(date +%Y%m%d)" \
        --allowedTools "mcp__claude-artifacts__db_list" "mcp__claude-artifacts__db_get" \
                       "mcp__claude-artifacts__db_write" "ArtifactData" "ToolSearch" "Read" "Bash(ls:*)" \
        -- "$(cat "$DIR/ververs-prompt.md")" 2>&1)
  echo "$uit" | tail -3
  echo "$uit" | grep -q "not trusted" && continue
  [ -x "$AFWACHTEN" ] || { echo "LET OP: $AFWACHTEN ontbreekt; de sessie blijft open staan"; exit 0; }
  echo "$uit" | "$AFWACHTEN" --ruim-ook "zwijsen-ververs"
  exit $?
done
echo "FOUT: geen vertrouwde map om de sessie te starten"; exit 1
