// Everything that is printed: posters in two inks on coloured paper, and the notes.
// The two inks lie on top of each other as in a real press, so they can be moved apart.
const INKS = {
  riso: { name: 'Riso', paper: '#f5f0e3', a: '#ff4f8b', b: '#0b7fc4' },
  traffic: { name: 'Traffic', paper: '#f3e7cf', a: '#f2542d', b: '#0d7d84' },
  lemon: { name: 'Lemon', paper: '#ffd83d', a: '#f0386b', b: '#22222a' },
  mint: { name: 'Mint', paper: '#e2f1e4', a: '#f59ab5', b: '#1c7a50' },
  kiosk: { name: 'Kiosk', paper: '#f8d5da', a: '#e23a2e', b: '#23387a' },
};
const range = (n, f) => Array.from({ length: n }, (_, i) => f(i)).join('');
const ray = (i, n, r1, r2, w) => {
  const a = (i / n) * Math.PI * 2, p = (r, d) => `${150 + Math.cos(a + d) * r},${215 + Math.sin(a + d) * r}`;
  return `<path d="M${p(r1, -w)}L${p(r2, -w)}L${p(r2, w)}L${p(r1, w)}Z"/>`;
};
// Each picture: what the first ink prints, and what the second does. The sheet is 300 x 420.
const MOTIFS = {
  sun: { name: 'Sun',
    a: `<circle cx="150" cy="215" r="66"/>` + range(18, i => ray(i, 18, 84, i % 2 ? 128 : 190, .07)),
    b: `<path d="M0 312q38-26 75 0t75 0t75 0t75 0V420H0Z"/><circle cx="172" cy="215" r="66" opacity=".55"/>` },
  cat: { name: 'Cat',
    a: `<circle cx="150" cy="220" r="128"/>`,
    b: `<path d="M72 330V150l44 38q34-13 68 0l44-38v180q-78 44-156 0Z"/><g fill="var(--paper)"><ellipse cx="118" cy="240" rx="19" ry="23"/><ellipse cx="182" cy="240" rx="19" ry="23"/><path d="M138 276h24l-12 14Z"/></g><ellipse cx="120" cy="240" rx="6" ry="20"/><ellipse cx="180" cy="240" rx="6" ry="20"/><g stroke="var(--paper)" stroke-width="3"><path d="M100 288l-54-10M100 298l-54 8M200 288l54-10M200 298l54 8"/></g>` },
  cassette: { name: 'Cassette',
    a: `<rect x="38" y="142" width="224" height="152" rx="14"/><path d="M0 330h300v14H0zM0 354h300v8H0zM0 372h300v4H0z"/>`,
    b: `<path fill-rule="evenodd" d="M52 128h224a12 12 0 0 1 12 12v130a12 12 0 0 1-12 12H52a12 12 0 0 1-12-12V140a12 12 0 0 1 12-12ZM62 148v62h204v-62ZM98 224a18 18 0 1 0 36 0a18 18 0 1 0-36 0M194 224a18 18 0 1 0 36 0a18 18 0 1 0-36 0M106 282l10-22h96l10 22Z"/><path d="M76 164h176v5H76zM76 178h176v5H76zM76 192h120v5H76z"/>` },
  wave: { name: 'Wave',
    a: `<circle cx="196" cy="150" r="62"/><path d="M0 372q75-34 150 0t150 0v48H0Z"/>`,
    b: `<path d="M0 420V300C40 180 130 120 214 168c40 24 40 74 4 84c-24 6-40-14-28-30c-44-4-52 60 0 84c40 18 80 14 110 0v114Z"/><g fill="none" stroke="var(--paper)" stroke-width="5"><path d="M24 390C44 270 100 200 160 196M70 400C80 310 110 250 148 236M124 408C122 360 130 320 150 296"/></g>` },
  flower: { name: 'Flower',
    a: range(8, i => `<ellipse cx="150" cy="120" rx="30" ry="58" transform="rotate(${i * 45} 150 190)"/>`),
    b: `<circle cx="150" cy="190" r="34"/><path d="M144 224h12v196h-12z"/><path d="M150 372C90 372 62 340 54 300c52 0 88 22 96 72ZM150 342c60 0 88-28 96-66c-52 0-88 22-96 66Z"/>` + range(8, i => `<path d="M148 156h4v-68h-4z" transform="rotate(${i * 45} 150 190)"/>`) },
  car: { name: 'Car',
    a: `<circle cx="150" cy="190" r="104"/><path d="M0 306h300v10H0zM20 326h260v6H20zM60 342h180v4H60z"/>`,
    b: `<path fill-rule="evenodd" d="M20 286v-36q2-22 30-26l40-8l34-34q8-8 22-8h56q14 0 22 8l32 36l22 6q12 4 12 18v44h-26a30 30 0 0 0-60 0H108a30 30 0 0 0-60 0ZM112 216h48v-30h-14q-6 0-10 4ZM172 216h58l-22-26q-4-4-10-4h-26Z"/><circle cx="78" cy="288" r="21"/><circle cx="234" cy="288" r="21"/>` },
  palm: { name: 'Palm',
    a: `<circle cx="186" cy="196" r="92"/><path d="M0 350h300v70H0z"/>`,
    b: `<path d="M118 420c6-90 4-160 18-232l16 4c-10 70-8 140-2 228Z"/>` + [-168, -140, -100, -52, -14, 14].map(a => `<path d="M0 0C30-26 84-26 118 14C80 0 40 2 0 12Z" transform="translate(144 190) rotate(${a})"/>`).join('') },
  eye: { name: 'Eye',
    a: `<path d="M10 215Q150 70 290 215Q150 360 10 215Z"/>` + range(7, i => `<path d="M146 60h8v52h-8z" transform="rotate(${(i - 3) * 20} 150 260)"/>`),
    b: `<path fill-rule="evenodd" d="M88 215a62 62 0 1 0 124 0a62 62 0 1 0-124 0M118 215a32 32 0 1 0 64 0a32 32 0 1 0-64 0M168 180a14 14 0 1 0 28 0a14 14 0 1 0-28 0"/><path d="M20 336h260v12H20z"/><circle cx="150" cy="215" r="18"/>` },
};
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`);

/** The title on one line or two, as large as fits. */
function title(text, y, colour) {
  const words = text.toUpperCase().split(' ');
  let lines = [words.join(' ')];
  if (lines[0].length > 11 && words.length > 1) {
    let best = 99;
    for (let i = 1; i < words.length; i++) {
      const two = [words.slice(0, i).join(' '), words.slice(i).join(' ')], long = Math.max(two[0].length, two[1].length);
      if (long < best) { best = long; lines = two; }
    }
  }
  const size = Math.min(58, 262 / (Math.max(...lines.map(l => l.length), 1) * .69));
  return { height: lines.length * size * .92, svg: lines.map((l, i) => `<text x="18" y="${y + size * .76 + i * size * .92}" font-size="${size}" fill="${colour}">${esc(l)}</text>`).join('') };
}

/** A poster. `at` moves the two inks away from where they should be. */
function poster(design, at = [[0, 0], [0, 0]], bare = false) {
  const ink = INKS[design.inks] || INKS.riso, motif = MOTIFS[design.motif] || MOTIFS.sun;
  const down = design.layout === 'bottom', words = !bare && design.title;
  const head = words ? title(design.title, 20, ink.b) : { svg: '', height: 0 };
  const lineSize = Math.min(15, 264 / (Math.max(1, (design.line || '').length) * .56));
  const drawn = words ? `translate(${150 * .14} ${down ? 0 : 62}) scale(.86)` : '';
  const shift = i => `transform="translate(${at[i][0]} ${at[i][1]})"`;
  const text = words ? `<g transform="translate(0 ${down ? 376 - head.height : 0})">${head.svg}</g>` + (design.line ? `<text class="line" x="18" y="${402}" font-size="${lineSize}" fill="${ink.b}">${esc(design.line)}</text>` : '') : '';
  return `<svg class="poster" viewBox="0 0 300 420" style="--paper:${ink.paper};background:${ink.paper}"><g ${shift(0)} fill="${ink.a}" class="ink"><g transform="${drawn}">${motif.a}</g></g><g ${shift(1)} fill="${ink.b}" class="ink"><g transform="${drawn}">${motif.b}</g>${text}</g></svg>`;
}

/** A Meridian hundred. It belongs to no country, and says so. */
function note(o = {}) {
  const { serial = 'MP000000', fault, at = [[0, 0], [0, 0]], uv = false } = o;
  const slip = fault === 'slip' ? 'translate(9 -6)' : '', other = fault === 'serial' ? serial.slice(0, 5) + ((+serial[5] + 4) % 10) + serial.slice(6) : serial;
  const rose = (x, y, r) => range(9, i => `<ellipse cx="${x}" cy="${y}" rx="${r}" ry="${r * .36}" transform="rotate(${i * 20} ${x} ${y})"/>`);
  return `<svg class="note${uv ? ' uv' : ''}" viewBox="0 0 300 128"><rect width="300" height="128" fill="${uv ? '#8f87c9' : '#e7ead6'}"/>
  <g transform="translate(${at[0]})"><g fill="none" stroke="#7fae86" stroke-width=".8">${rose(58, 64, 46)}${rose(242, 64, 46)}</g><rect x="6" y="6" width="288" height="116" fill="none" stroke="#7fae86" stroke-width="3"/></g>
  <g transform="translate(${at[1]}) ${slip}" fill="#1f5134"><rect x="12" y="12" width="276" height="104" fill="none" stroke="#1f5134" stroke-width="1.2"/>
  <ellipse cx="150" cy="66" rx="34" ry="42" fill="#cfd9bd" stroke="#1f5134" stroke-width="2"/>${fault === 'face' ? '' : `<path d="M150 36c13 0 19 10 18 22c-1 10-5 15-8 18v8c12 4 20 8 22 18q-32 14-64 0c2-10 10-14 22-18v-8c-4-4-8-10-8-18c-1-12 5-22 18-22Z"/><path d="M131 48q19-26 38 0l5-3q-24-34-48 0Z"/>`}
  <g font-size="24"><text x="20" y="36">100</text><text x="280" y="112" text-anchor="end">${fault === 'number' ? '10' : '100'}</text></g>
  <g class="mono" font-size="9.5"><text x="280" y="27" text-anchor="end">${serial}</text><text x="20" y="110">${other}</text></g>
  <text x="150" y="21" font-size="7.5" text-anchor="middle">BANK OF PORT MERIDIAN</text><text x="150" y="119" font-size="0"></text></g>
  ${uv && fault !== 'strip' ? `<path d="M206 0h7v128h-7z" fill="#d7ff4a" class="strip"/>` : ''}</svg>`;
}
/** Four notes on a sheet that has not been cut. */
const sheet = (at) => `<div class="sheet">${range(8, () => note({ at }))}</div>`;
if (typeof module !== 'undefined') module.exports = { INKS, MOTIFS, poster, note };
