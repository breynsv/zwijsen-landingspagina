# Rapportpagina "Sollicitaties Electro Zwijsen" (claude.ai)

Pagina: https://claude.ai/artifact/J3EzNE5Qcd8C4ghmuvqP93 (eigenaar Sven, gedeeld met Jana).
Bron van de pagina: `sollicitaties.html` (bevat geen data). Data staat in de opslag van de pagina:

- `rapport/stand` — `{bijgewerkt, aantal, maanden[]}`
- `maanden/<JJJJ-MM>` — `{rijen: [...]}`, dezelfde kolommen als het WP-rapport "Sollicitaties",
  woonplaats ingekort tot postcode + gemeente. Geen naam, e-mail, telefoon, IP.

Toegang: lezen = iedereen met wie de pagina gedeeld is; schrijven = alleen de eigenaar.

## Bijwerken — automatisch elke dag om 07:00 (sinds 2 nov 2026)

LaunchAgent `be.site-specialist.zwijsen-rapport` (bron: `be.site-specialist.zwijsen-rapport.plist`
hier, geïnstalleerd in ~/Library/LaunchAgents) draait `ververs-dagelijks.sh`: export via SSH, daarna
een `claude --bg`-sessie met `ververs-prompt.md` die ALLEEN `maanden/*` en `rapport/stand` schrijft —
nooit `meta`. Log: ~/Library/Logs/zwijsen-rapport.log. Sliep de Mac om 07:00, dan draait hij bij
ontwaken; stond hij uit, dan valt die dag weg. Getest 2 nov 2026 via `launchctl kickstart`.
Nu draaien: `launchctl kickstart gui/$(id -u)/be.site-specialist.zwijsen-rapport`.
Weghalen: `launchctl bootout gui/$(id -u)/be.site-specialist.zwijsen-rapport`.

Na een gelukte run (`KLAAR`) sluit `~/.claude/tools/bin/bg-afwachten` de sessie; bij `FOUT`, een vraag of een time-out blijft
ze open staan en toont de Werkbank de taak als mislukt (Geplande taken). Het gesprek blijft bewaard: `claude --resume`.

## Bijwerken met de hand (dezelfde stappen)

Moet vanuit een Claude Code-sessie met de databasetools van claude-artifacts
(`mcp__claude-artifacts__db_list/db_get/db_write`; vroeger heette dat ArtifactData): een interactieve
of `--bg`-sessie. Een headless `claude -p` heeft die tools niet (getest 2 nov 2026).

1. `python3 ververs.py` — haalt de rijen via `ssh zwijsen-combell`, schrijft `uit/stand.json` en
   `uit/maanden/*.json`. `uit/` staat in .gitignore: deze repo is publiek.
2. `db_list` op collectie `maanden` en `db_get` op `rapport/stand` → versies noteren.
3. Eén `db_write`: per gewijzigde maand `set` op `maanden/<maand>` met de inhoud letterlijk in
   `data` (`db_write` kent geen `file_path`; `ifVersion` als het document al bestaat), `delete` voor
   maanden die niet meer in `uit/` staan, en `set` op `rapport/stand` (met `ifVersion`).

Valkuilen (7 dec 2026): van 3 tot 6 dec schreef de dagtaak niets (logs van die sessies waren al
opgeruimd, oorzaak dus niet bewezen). Op 7 dec gezien: de toegelaten tool `ArtifactData` bestond
niet meer, en omdat er gasten van buiten de organisatie op de pagina zitten (Jana), weigert
Auto mode de eerste write en moet dezelfde aanroep opnieuw. Daarnaast geeft de server soms
`ECONNRESET`. De prompt laat daarom tot drie pogingen toe en slaat ongewijzigde maanden over.

## Meta-cijfers (sinds 2 nov 2026, versie 4)

Jana's Claude haalt Meta-cijfers op met háár Facebook-connector (Sven heeft geen toegang tot het
Zwijsen-advertentieaccount) en schrijft ze in collectie `meta`, doc `<van>_<tot>`. Vorm en werkwijze
staan zichtbaar op de pagina, sectie "Voor Claude". Regels: `meta` schrijfbaar vanaf Editor (admin),
alles anders alleen eigenaar. Gecontroleerd met as_level: admin mag `meta` schrijven en `maanden`
niet; interact mag niets. Jana moet dus als **Editor** per e-mail uitgenodigd zijn, en de pagina
mag NIET ook via een openbare link gedeeld worden (dan verliest een externe Editor zijn schrijfrecht).
Lukt het haar Claude niet om in de database te schrijven, dan geeft hij een JSON-blok dat zij plakt
bij "Meta-cijfers plakken".
