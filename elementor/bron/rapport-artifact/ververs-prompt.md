Ververs de sollicitatiecijfers op de rapportpagina van Electro Zwijsen. Dit is een geplande, onbewaakte taak: stel geen vragen, doe alleen wat hieronder staat, en stop bij een fout die hieronder niet als herhaalbaar staat.

Pagina: https://claude.ai/artifact/J3EzNE5Qcd8C4ghmuvqP93 (slug `89fb7740-98a6-4bdd-9b7c-3e02d1edf33a`)
Map: ~/Sites/zwijsen-landing/elementor/bron/rapport-artifact

HARDE REGEL: je schrijft ALLEEN naar collectie `maanden` en naar document `rapport/stand`. Collectie `meta` (Meta-cijfers van Jana) lees, wijzig of verwijder je NOOIT, ook niet met een batch. Je publiceert de pagina niet opnieuw.

Tools: de databasetools heten `mcp__claude-artifacts__db_list`, `db_get` en `db_write` (laad ze zo nodig met ToolSearch, `select:mcp__claude-artifacts__db_list,mcp__claude-artifacts__db_get,mcp__claude-artifacts__db_write`). Bestaat in je sessie nog een tool `ArtifactData`, dan mag je die gebruiken met dezelfde stappen. `db_write` kent geen `file_path`: je zet de JSON-inhoud van het bestand letterlijk in `data`, exact zoals ze in het bestand staat.

1. De bestanden staan al klaar in `uit/` (ververs.py is net gedraaid door het plannerscript). Lees `uit/stand.json` en alle bestanden in `uit/maanden/`.
2. `db_list` op collectie `maanden` (limit 1000) en `db_get` op `rapport/stand`. Noteer de `version` van elk bestaand document.
3. Bepaal de writes:
   - per bestand `uit/maanden/<maand>.json`: `set` op `maanden/<maand>` met `ifVersion` als dat document al bestaat. SLA DIT OVER als de rijen in de database al gelijk zijn aan die in het bestand (zelfde aantal rijen en per rij dezelfde waarden; de volgorde van de velden binnen een rij telt niet);
   - `delete` (met `ifVersion`) voor elk document in `maanden` waarvoor geen bestand meer bestaat;
   - altijd `set` op `rapport/stand` met de inhoud van `uit/stand.json`, met `ifVersion` als het bestaat.
   Stuur ze in één `db_write` (maximaal 50 ops; zijn het er meer, splits in delen van 50 met `rapport/stand` in de laatste). Geef een `idempotencyKey` mee: `zwijsen-rapport-` + de waarde van `bijgewerkt` uit stand.json met alleen cijfers (bv. `zwijsen-rapport-202612070726`), en gebruik bij een nieuwe poging dezelfde sleutel.
4. Herhaalbare fouten — probeer in totaal hoogstens drie keer, daarna stop je:
   - Een netwerkfout (zoals `ECONNRESET`) bij lezen: lees opnieuw.
   - Een netwerkfout bij `db_write`: lees eerst `rapport/stand` opnieuw. Is de versie hoger dan wat je noteerde en staat `bijgewerkt` op de nieuwe waarde, dan is de write gelukt: ga naar stap 5. Anders stuur je dezelfde write opnieuw.
   - Een weigering die zegt dat je dezelfde aanroep opnieuw moet sturen (bv. omdat gasten van buiten de organisatie de pagina kunnen openen): stuur exact dezelfde aanroep nog eens.
   - Een weigering door een gewijzigde versie: lees opnieuw (stap 2) en bouw de write opnieuw op.
5. Als laatste regel: `KLAAR <aantal> rijen` of `FOUT <reden>`.
