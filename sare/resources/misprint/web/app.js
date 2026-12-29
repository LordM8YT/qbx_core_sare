// The windows: the counter, the studio, Dave's computer, the buyer, a poster held up.
const stage = document.getElementById('stage'), stamp = document.getElementById('stamp'), held = document.getElementById('held');
const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : null;
const ask = async (name, data = {}) => RES ? (await fetch(`https://${RES}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data) })).json() : window.demo?.(name, data);
let tidy = null, open = false, sent = false;

function close(tell = true) {
  if (tidy) tidy();
  tidy = null; stage.innerHTML = ''; stage.className = ''; document.activeElement?.blur();
  if (open && tell) ask('close');
  open = false;
}
/** A window. `kind`: shop (paper) or back (dark). */
function panel(kind, title, hint, extra = '') {
  if (tidy) tidy();
  tidy = null; open = true; stage.className = `open ${kind}`; stage.innerHTML = '';
  const p = h(`<section class="panel ${extra}"><header><h1>${title}</h1><button class="x" aria-label="Close">Esc</button></header>${hint ? `<p class="hint">${hint}</p>` : ''}<main></main></section>`);
  p.querySelector('.x').onclick = () => close();
  stage.append(p);
  return p.querySelector('main');
}
addEventListener('keydown', e => { if (e.key === 'Escape' && open) close(); });

function play({ game, data, back }) {
  if (game === 'brief') return studio({ brief: data.brief, start: performance.now() });
  const g = GAMES[game], box = panel(back ? 'back' : 'shop', data.note && game === 'register' ? 'Line up the plates' : g.title, g.hint, `game-${game}`);
  sent = false;
  tidy = g.play(box, data, answer => { if (sent) return; sent = true; const t = tidy; tidy = null; if (t) t(); open = false; ask('answer', answer).then(() => close(false)); }) || null;
}

const STEP = { design: 'Draw', paper: 'Paper', copier: 'Copy', printer: 'Print', cutter: 'Cut', pickup: 'Wrap' };
const steps = (list, at) => `<ol class="steps">${list.map((s, i) => `<li class="${at ? (i + 1 < at ? 'was' : i + 1 === at ? 'on' : '') : ''}">${STEP[s]}</li>`).join('')}</ol>`;

let desk = null;
function counter(data, tab = 'orders') {
  desk = data;
  const box = panel('shop', 'Misprint', '', 'counter');
  const next = data.next ? `${data.next[1]} more to ${data.next[0].toLowerCase()}` : 'Nobody prints better';
  box.append(h(`<nav><button data-t="orders">Orders</button><button data-t="studio">Your posters</button><span>${esc(data.name)}, ${data.rank.toLowerCase()}<small>${data.done} orders done. ${next}</small></span></nav>`));
  box.querySelectorAll('nav button').forEach(b => { b.classList.toggle('on', b.dataset.t === tab); b.onclick = () => counter(desk, b.dataset.t); });
  if (tab === 'studio') return drawings(box, data);
  if (data.order) {
    const o = data.order, card = h(`<div class="now"><h2>${esc(o.label)}</h2>${o.brief ? `<blockquote>${esc(o.brief)}</blockquote>` : ''}${steps(o.steps, o.step)}<p>${o.steps[o.step - 1] === 'design' ? 'Draw it here at the counter first.' : 'Follow the yellow arrow to the next machine.'}</p><div class="buttons">${o.steps[o.step - 1] === 'design' ? '<button class="go">Draw the poster</button>' : ''}<button class="quiet">Give up the order</button></div></div>`);
    card.querySelector('.go')?.addEventListener('click', () => { ask('design'); });
    const q = card.querySelector('.quiet');
    q.onclick = () => { if (q.dataset.sure) ask('drop').then(() => close()); else { q.dataset.sure = 1; q.textContent = o.own ? 'Sure? The money is spent' : 'Sure? There is no pay for it'; } };
    box.append(card);
    return;
  }
  const list = h('<div class="board"></div>');
  data.board.forEach((o, i) => {
    const c = h(`<article class="${o.brief ? 'brief' : ''}"><h2>${esc(o.label)}</h2><p>${o.brief ? esc(o.brief) : `${o.copies} copies`}</p>${steps(o.steps)}<footer><b>$${o.pay}</b><button>Take it</button></footer></article>`);
    c.querySelector('button').onclick = () => ask('take', { choice: i + 1 }).then(ok => { if (!ok) close(); });
    list.append(c);
  });
  box.append(list, h(`<p class="foot">Work without mistakes gets ${Math.round(data.tip * 100)}% extra. Sloppy work gets less.</p>`));
}

function drawings(box, data) {
  const wall = h('<div class="wall"></div>');
  data.saved.forEach((d, i) => { const b = h(`<button>${poster(d)}</button>`); b.onclick = () => studio({ design: d, slot: i + 1 }); wall.append(b); });
  if (data.saved.length < 6) { const b = h('<button class="new"><span>Draw a new one</span></button>'); b.onclick = () => studio({ slot: data.saved.length + 1 }); wall.append(b); }
  box.append(wall, h(`<p class="foot">Copies cost $${data.price} each. You print and cut them yourself, and then they are yours to hang, show or give away.</p>`));
}

/** The drawing table, for an order with a brief or for the player's own. */
function studio({ brief, design, slot }) {
  const d = { title: brief ? '' : 'Your title', line: '', motif: 'eye', inks: 'riso', layout: 'top', ...design };
  const box = panel('shop', 'The drawing table', '', 'studio');
  box.append(h(`<div class="row"><div class="easel"></div><div class="controls">${brief ? `<blockquote>${esc(brief)}</blockquote>` : ''}
    <label>Title<input class="t" maxlength="24" value="${esc(d.title)}"></label><label>Small text<input class="l" maxlength="40" value="${esc(d.line)}"></label>
    <div class="pick motifs"></div><div class="pick inks"></div><div class="pick lay"></div><div class="buttons"></div></div></div>`));
  const draw = () => {
    box.querySelector('.easel').innerHTML = poster(d);
    box.querySelectorAll('[data-k]').forEach(b => b.classList.toggle('on', d[b.dataset.k] === b.dataset.v));
    box.querySelectorAll('.motifs button').forEach(b => { b.innerHTML = poster({ motif: b.dataset.v, inks: d.inks }, undefined, true); });
  };
  const pick = (where, k, v, inside, name) => { const b = h(`<button data-k="${k}" data-v="${v}" title="${name}">${inside}</button>`); b.onclick = () => { d[k] = v; draw(); }; box.querySelector(where).append(b); };
  for (const m in MOTIFS) pick('.motifs', 'motif', m, '', MOTIFS[m].name);
  for (const i in INKS) pick('.inks', 'inks', i, `<i style="background:linear-gradient(90deg,${INKS[i].paper} 34%,${INKS[i].a} 34% 67%,${INKS[i].b} 67%)"></i>${INKS[i].name}`, INKS[i].name);
  pick('.lay', 'layout', 'top', 'Title on top', 'Title on top'); pick('.lay', 'layout', 'bottom', 'Title below', 'Title below');
  box.querySelector('.t').oninput = e => { d.title = e.target.value; draw(); };
  box.querySelector('.l').oninput = e => { d.line = e.target.value; draw(); };
  const buttons = box.querySelector('.buttons'), add = (text, cls, f) => { const b = h(`<button class="${cls}">${text}</button>`); b.onclick = () => f(b); buttons.append(b); };
  const named = () => { if (d.title.trim()) return true; box.querySelector('.t').focus(); return false; };
  if (brief) {
    sent = false;
    add('This is the one', 'go', () => { if (sent || !named()) return; sent = true; open = false; ask('answer', { design: d }).then(() => close(false)); });
  } else {
    let copies = Math.min(4, desk.most);
    const n = h(`<div class="count"><button>-</button><b></b><button>+</button></div>`), show = () => { n.querySelector('b').textContent = `${copies} for $${copies * desk.price}`; };
    n.firstChild.onclick = () => { copies = Math.max(1, copies - 1); show(); }; n.lastChild.onclick = () => { copies = Math.min(desk.most, copies + 1); show(); }; show();
    buttons.append(n);
    const save = () => ask('save', { slot, design: d }).then(list => { if (list) desk.saved = list; return list; });
    add('Save and print', 'go', async () => { if (named() && await save() && await ask('print', { design: d, copies })) close(); });
    add('Save', '', async () => { if (named() && await save()) counter(desk, 'studio'); });
    if (design) add('Throw away', 'quiet', () => ask('save', { slot }).then(list => { if (list) desk.saved = list; counter(desk, 'studio'); }));
  }
  draw();
}

function computer(data) {
  const box = panel('back', 'dave@backroom', '', 'terminal'), s = data.stock, r = data.room, i = data.run;
  const press = { empty: 'cold and empty', inked: 'inked, no plates', plated: 'ready to run', ready: `${r.sheets} piles to pick up` }[r.press], line = { empty: 'empty', wet: `${r.hanging} piles drying`, dry: `${r.hanging} piles dry` }[r.line];
  box.append(h(`<div class="grid"><section><h2>Supplies</h2><p>Paper and ink for one full press. You fetch the crate yourself, within ${data.minutes} minutes.</p><button class="go a" ${i || data.cash < data.price ? 'disabled' : ''}>Order for $${data.price}</button></section>
    <section><h2>Buyers</h2><p>${data.wait ? `Nobody answers. Try again in ${data.wait} min.` : `They take up to ${data.most} notes at a time. Better notes, better price.`}</p><button class="go b" ${i || data.wait || !data.notes.some(n => n.count) ? 'disabled' : ''}>Find a buyer</button></section>
    <section><h2>On you</h2><table>${[['Paper', s.note_paper], ['Ink', s.note_ink], ['New sheets', s.note_sheets], ['Wet sheets', s.note_sheets_aged], ['Dry sheets', s.note_sheets_dry], ['Loose piles', s.note_loose]].map(([a, b]) => `<tr class="${b ? '' : 'none'}"><td>${a}</td><td>${b}</td></tr>`).join('')}</table></section>
    <section><h2>Fake $100 notes</h2><table>${data.notes.map(n => `<tr class="${n.count ? '' : 'none'}"><td>${n.name}</td><td>${n.count}</td><td>$${n.price} each</td></tr>`).join('')}</table><p>Press: ${press}<br>Line: ${line}</p></section></div>`));
  box.append(h(`<p class="foot mono">${i ? `&gt; ${i.kind === 'sale' ? 'buyer' : 'crate'} at ${esc(i.label)}, ${i.left} min left` : '&gt; ink, plates, run, wash, dry, cut, sort. in that order. - d'}</p>`));
  box.querySelector('.a').onclick = () => ask('supplies').then(ok => { if (ok) close(); });
  box.querySelector('.b').onclick = () => ask('buyer').then(ok => { if (ok) close(); });
}

function deal(data) {
  const box = panel('back', 'The buyer', '', 'deal');
  box.append(h(`<div class="talk"><blockquote></blockquote><p class="mono"></p><div class="buttons"><button class="go">Shake on it</button><button class="more">Ask for more</button></div></div>`));
  const show = d => { box.querySelector('blockquote').textContent = d.words; box.querySelector('p').textContent = `${d.count} notes for $${d.offer}`; };
  show(data);
  box.querySelector('.go').onclick = () => ask('sell').then(() => close());
  box.querySelector('.more').onclick = () => ask('more').then(d => { if (!d || d.gone) close(); else show(d); });
}

/** A poster in the hand (with what can be done with it), or on a wall. */
function sheetOf({ design, buttons }) {
  const box = panel('shop', '', '', 'holding');
  box.append(h(`<div class="easel">${poster(design)}</div>`), h('<div class="buttons"></div>'));
  buttons.forEach(([name, text]) => { const b = h(`<button class="${name === 'down' ? 'quiet' : 'go'}">${text}</button>`); b.onclick = () => ask('poster', { action: name }).then(() => close()); box.querySelector('.buttons').append(b); });
}

let shownFor, stampFor;
const does = {
  play, counter: m => counter(m.data), computer: m => computer(m.data), deal: m => deal(m.data), poster: sheetOf, close: () => close(false),
  shown({ design }) { held.innerHTML = poster(design); held.className = 'on'; clearTimeout(shownFor); shownFor = setTimeout(() => { held.className = ''; }, 7000); },
  result({ score, text, back }) {
    const word = score >= 90 ? 'Perfect' : score >= 70 ? 'Good' : score >= 50 ? 'It will do' : 'Misprint';
    stamp.innerHTML = `<b>${word}</b>${text ? `<span>${esc(text)}</span>` : ''}`; stamp.className = `on ${back ? 'back' : ''} ${score < 50 ? 'poor' : ''}`;
    clearTimeout(stampFor); stampFor = setTimeout(() => { stamp.className = ''; }, 2400);
  },
};
addEventListener('message', e => { const f = e.data && does[e.data.do]; if (f) f(e.data); });
for (const f of ['Display', 'Text', 'Mono']) document.fonts.load(`16px ${f}`);
ask('ready');
