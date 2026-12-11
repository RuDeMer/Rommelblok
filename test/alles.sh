#!/bin/bash
# alle tests achter elkaar; stopt niet bij een fout, maar telt ze
# RB_UIT: map voor de testpagina en de beelden (standaard een tijdelijke map)
# RB_VORIGE: pad naar de vorige rommelblok.html (voor de test met een oude wereld)
cd "$(dirname "$0")/.."
RB_VORIGE="${RB_VORIGE:-$PWD/test/referentie/rommelblok-ronde3.html}"
node site/maak-pagina.js || exit 1
# de spelserver heeft één pakket nodig (ws)
[ -d server/node_modules/ws ] || (cd server && npm ci --no-audit --no-fund >/dev/null) || exit 1
fout=0
# de volledige uitvoer van elke test staat in $RB_UIT/logs/ (genummerd), zodat je een fout achteraf kunt nalezen
LOGS="${RB_UIT:-${TMPDIR:-/tmp}/rommelblok-uit}/logs"; mkdir -p "$LOGS"; nr=0
loop() { nr=$((nr+1)); local log="$LOGS/$(printf %02d $nr).log"; echo "=== $1"; shift; "$@" > "$log" 2>&1; local code=$?; tail -${N:-3} "$log"; [ $code -eq 0 ] || { echo "!!! MISLUKT (volledige uitvoer: $log)"; fout=$((fout+1)); }; }
N=10 loop "zelfde zaadje, zelfde wereld (blok voor blok gelijk aan de site; alleen wat bewust veranderde mag anders)" node test/zelfde_wereld.js
N=6 loop "pagina: veiligheidsbeleid en gedeelde blokken zoals op de site" node test/pagina.js
N=4 loop "geen verwijzingen naar Limburg" node test/geen_limburg.js
N=2 loop "de plek achter het beginscherm klopt nog met de wereldmaker" node test/menu_plek.js
N=3 loop "de knop Samen spelen: uit zonder spelserver, aan met --samen" node test/samen_knop.js
N=4 loop "spelserver: samen in een wereld, samen bouwen, valsspelen, de eigenaar en grenzen" node --disable-warning=ExperimentalWarning server/test/alles.js
N=3 loop "browser: samen spelen zonder spelserver (een nette melding, en alleen spelen werkt gewoon)" node test/samen_zonder.js
N=3 loop "browser: samen spelen met twee spelers" node test/samen.js
N=3 loop "browser: samen spelen met drie spelers (één op een telefoon)" node test/samen.js 3
N=2 loop "browser: bewoners uit een oudere wereld krijgen eenmalig hun nieuwe naam" node test/namen_omzetten.js
N=8 loop "browser: je poppetje kijkt helemaal omhoog, omlaag en opzij, het lijf draait later mee, en het knippert" node test/poppetje_kijk.js
N=2 loop "browser: je poppetje en de drie camera's (computer)" node test/poppetje.js
N=2 loop "browser: je poppetje en de drie camera's (telefoon, 360 punten breed)" node test/poppetje.js telefoon
N=12 loop "dieren en griezels: vaste kuddetjes, hekken, water, randen, vallen, pijn, buit" node test/wezens.js
N=2 loop "browser: dieren en griezels (computer)" node test/dieren.js
N=2 loop "browser: dieren en griezels (telefoon, 360 punten breed)" node test/dieren.js telefoon
N=3 loop "browser: de kop zit vooraan (dieren, griezels, bewoners, je poppetje; vier richtingen, zwemmen, zweven, volgen)" node test/kop_voor.js
N=3 loop "steenkool: vaker dicht onder de grond en aan de lucht, alleen in nieuwe stukken" node test/kolen.js
N=4 loop "browser: honger bij rennen en springen (minder dan vroeger), wandelen kost niets" node test/honger.js
N=3 loop "bladeren van bomen: allemaal met het merkje van de natuur, en allemaal vast aan een stam" node test/bladeren.js
N=6 loop "bladeren vergaan na het hakken van de stam (verspreid, met wat eruit valt); wat een speler neerzet blijft" node test/bladeren_vergaan.js
N=4 loop "dieren bewegen: over een tapijtje in een lage gang, langzaam door een spinnenweb, op een waterlelie" node test/wezens_beweging.js
N=16 loop "browser: geen geflikker (bladeren alleen van voren, brokjes nooit in een blok), een rustig kader in het donker, spooklicht" node test/flikker.js
N=16 loop "browser: vechten (raakdoos uit het model, wachttijd, onkwetsbaar, omvallen en een wolkje, hooguit twee spookjes)" node test/vechten.js
N=12 loop "browser: springen alleen vanaf de grond (elk tempo), klimop, spinnenweb, tapijt in een lage gang, waterlelie" node test/beweging.js
N=30 loop "browser: commando's (alleen als toegestaan, elk commando, logboek telt daarna niet) en het weer (omslaan, regen, binnen, sneeuw)" node test/commando_weer.js
N=4 loop "blokwaarden: ruimte voor 1024 soorten zonder iets om te zetten" node test/standen.js
N=3 loop "zaadje: zelfde wereld" node test/gen1.js
N=7 loop "landschap: land en zee, oceanen, rivieren, begin op land" node test/landschap.js
N=5 loop "oude wereld: oud landschap blijft, zachte overgang" node test/oudland.js
N=2 loop "naden en licht (zaadje 777)" node test/naden.js 777
N=2 loop "naden en licht (zaadje 4242)" node test/naden.js 4242
N=13 loop "water" node test/water3.js
N=7 loop "water op een trap: zijkanten, aansluitende hoeken, geen vlakken tussen water" node test/water_vorm.js
N=4 loop "browser: water is van alle kanten te zien (de zijkant door een ruit, en een trap van onderen)" node test/water_zijkant.js
N=3 loop "stromend water neemt dieren en griezels mee (wie zweeft niet)" node test/stroming.js
N=4 loop "browser: scherp van dichtbij op de stand Hoog (geen anisotrope filtering van de grafische kaart)" node test/scherpte.js
N=14 loop "bouwwerken: hoe vaak, vast, zonder naden" node test/bouwwerken.js
N=12 loop "dorpjes: hoe vaak, vast, zonder naden, deuren en bedden bereikbaar" node test/dorpen.js
N=1 loop "ruilen: elke ruil eerlijk (iets duurder dan wat je krijgt)" node test/ruilen.js
N=3 loop "recepten" node test/recepten.js
N=2 loop "rails: recht, bocht, helling, aansluiten" node test/spoor.js
N=1 loop "vertaling" node test/vertaling.js
N=1 loop "lint: geen namen die nergens bestaan" node test/lint.js
N=2 loop "geluid" node test/geluid.js
N=8 loop "geluid: de opnames (CC0, apart bestand): bronnen, ontsleutelen, geen stilte vooraf, even hard als de rest, dieren en spookjes, en de pagina haalt ze op" node test/opnames.js
N=1 loop "voetstappen per ondergrond" node test/stappen.js
N=2 loop "duurtest" node test/duur.js
N=3 loop "browser: hakken en bouwen" node test/doen.js
N=2 loop "browser: lopen, vallen, flauwvallen, rugzak" node test/overleef.js
N=2 loop "browser: wandelen en rennen gaan geleidelijk over" node test/rennen.js
N=2 loop "browser: zwemmen, adem, emmer" node test/zwem.js
N=4 loop "browser: rugzak en maken" node test/rugzakui.js
N=4 loop "browser: rugzak: uitleg, verdelen, Shift-klik, Q, kiezen en tikken" node test/rugzak2.js
N=2 loop "browser: bouwmenu (computer en telefoon)" node test/bouwmenu.js
N=2 loop "browser: alle schermen in beeld (computer en telefoon)" node test/interface.js
N=4 loop "browser: oven en kist" node test/oven.js
N=3 loop "browser: gereedschap en alle blokken" node test/palet.js
N=4 loop "browser: telefoon (aanraken)" node test/telefoon.js
N=2 loop "browser: landbouw, eten en smidse" node test/landbouw.js
N=2 loop "browser: oude kisten" node test/buit.js
N=4 loop "browser: rails en karretjes (leggen, afbreken, rijden, stuwspoor, instappen, bewaren)" node test/karretje.js
N=10 loop "browser: bewoners (dagritme, slapen, deuren, ruilen, bewaren)" node test/bewoners.js
N=2 loop "browser: kaart, kompas en logboek" node test/kaart2.js
N=2 loop "browser: kaart en logboek op een telefoon" node test/kaart2.js telefoon
N=2 loop "browser: grote kaart met 22.500 verkende stukken" node test/kaartmeting.js
N=3 loop "browser: acties (opnieuw uitvoeren geeft dezelfde wereld)" node test/acties.js
N=2 loop "browser: een wereld van de vorige versie (ronde 3, ook als export)" node test/oudewereld.js "$RB_VORIGE"
N=2 loop "browser: een wereld van ronde 2 (versie 2 van de wereldmaker, ook als export)" node test/oudewereld.js test/referentie/rommelblok-ronde2.html
N=3 loop "browser: een wereld van ronde 1 (ook als export)" node test/oudewereld.js test/referentie/rommelblok-ronde1.html
N=2 loop "browser: kleine kaart op een telefoon (geen knoppen eronder)" node test/minikaart_beeld.js
N=40 loop "browser: bewaren, opnieuw laden, exporteren, importeren" node test/bewaar.js
echo "=== klaar: $fout mislukt"
exit $fout
