// De plek achter het beginscherm (MENU_PLEK in client/src/spel/p5_wereld.js) is vooraf uitgerekend. Klopt hij nog met de wereldmaker?
// Verandert de wereldmaker, reken hem dan opnieuw uit: node --input-type=module -e "import { maakWereld, zaadVan } from './shared/index.js'; console.log(maakWereld(zaadVan('rommelhoekje')).startPlek())"
const fs = require('fs'), path = require('path');
(async () => {
  const { maakWereld, zaadVan } = await import(path.join(__dirname, '..', 'shared', 'index.js'));
  const echt = maakWereld(zaadVan('rommelhoekje')).startPlek();
  const bron = fs.readFileSync(path.join(__dirname, '..', 'client', 'src', 'spel', 'p5_wereld.js'), 'utf8');
  const m = bron.match(/const MENU_PLEK = \{ x: (-?[\d.]+), y: (-?[\d.]+), z: (-?[\d.]+) \};/);
  if (!m) { console.log('menu_plek: MENU_PLEK niet gevonden'); process.exit(1); }
  const [x, y, z] = m.slice(1).map(Number);
  const goed = Math.abs(x - echt.x) < 1e-9 && Math.abs(y - echt.y) < 1e-9 && Math.abs(z - echt.z) < 1e-9;
  console.log('menu_plek:', goed ? 'klopt' : 'KLOPT NIET, wordt ' + JSON.stringify(echt));
  process.exit(goed ? 0 : 1);
})();
