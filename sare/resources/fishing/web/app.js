// The panel while you fish, the card of a catch, the log and the buyer. The game's script
// decides everything; this only draws it.
const $ = id => document.getElementById(id);
const panel = $('panel'), card = $('catch'), win = $('window');
const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : null;
const ask = async (name, data = {}) => RES ? (await fetch(`https://${RES}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data) })).json() : window.demo?.(name, data);
const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
const pic = item => RES ? `https://cfx-nui-ox_inventory/web/images/${item}.png` : `/images/${item}.png`;
const kg = n => `${n.toFixed(1)} kg`;

let mode = null;
const VIEW = {
  ready: d => `<div class="bait"><img src="${pic(d.item)}" alt=""><b>${esc(d.bait)}</b><span>${d.count} left</span></div>
    <p class="keys"><kbd>E</kbd> Hold to cast <kbd>G</kbd> Other bait <kbd class="wide">Backspace</kbd> Put away</p>`,
  cast: () => `<h2>Cast</h2><div class="bar power"><i></i></div><p class="keys">Let go at the top</p>`,
  wait: () => `<h2>Waiting for a bite</h2><div class="float"><i></i></div><p class="keys"><kbd class="wide">Backspace</kbd> Reel in</p>`,
  bite: () => `<h2 class="now">Now! Press <kbd>E</kbd></h2>`,
  fight: () => `<h2></h2><div class="bar pull"><i></i></div><div class="line"><i></i></div><p class="keys"><kbd>E</kbd> Hold to reel in <span class="far"></span></p>`,
};
function show(d) {
  if (!d.mode) { mode = null; panel.className = ''; return; }
  if (d.mode !== mode || d.mode === 'ready') { mode = d.mode; panel.className = `on ${mode}`; panel.innerHTML = VIEW[mode](d); }
  if (mode === 'cast') panel.querySelector('i').style.transform = `scaleX(${d.power})`;
  if (mode === 'fight') {
    panel.classList.toggle('runs', d.runs);
    panel.classList.toggle('danger', d.pull > .6);
    panel.querySelector('h2').textContent = d.runs ? 'It runs! Let go' : d.pull < .08 ? 'Keep the line tight' : 'Reel it in';
    panel.querySelector('.pull i').style.transform = `scaleX(${d.pull})`;
    panel.querySelector('.line i').style.left = `${Math.min(100, d.far / d.most * 100)}%`;
    panel.querySelector('.far').textContent = `${Math.ceil(d.far)} m`;
  }
}

let gone;
function caught(d) {
  clearTimeout(gone);
  const tags = [d.record && 'Town record', d.first && 'First one', d.best && 'Your biggest'].filter(Boolean);
  card.innerHTML = `<img src="${pic(d.item)}" alt=""><div><h2>${esc(d.label)}</h2><p>${d.sorted ? `<b>${kg(d.kg)}</b>` : ''} Worth $${d.price}</p>${tags.map(t => `<span>${t}</span>`).join('')}</div>`;
  card.className = 'on';
  gone = setTimeout(() => { card.className = ''; }, 5500);
}

function close() { if (!win.className) return; win.className = ''; win.innerHTML = ''; ask('close'); }
addEventListener('keydown', e => { if (e.key === 'Escape') close(); });
function open(title, note, body) {
  win.className = 'on';
  win.innerHTML = `<section><header><div><h1>${title}</h1><p>${note}</p></div><button class="x" aria-label="Close">Esc</button></header>${body}</section>`;
  win.querySelector('.x').onclick = close;
}

function log(d) {
  const found = d.fish.filter(f => f.label).length;
  open(`${esc(d.name)}, ${esc(d.rank.toLowerCase())}`,
    `${d.count} fish landed, ${found} of ${d.fish.length} kinds. ${d.next ? `${d.next[1]} more to ${esc(d.next[0].toLowerCase())}.` : 'Nobody here knows the sea better.'} Today The Gilded Gull pays ${d.times === 2 ? 'double' : `${d.times} times as much`} for ${esc(d.special.toLowerCase())}.`,
    `<div class="fish">${d.fish.map(f => `<article class="${f.label ? '' : 'unknown'} ${f.special ? 'special' : ''}">
      <img src="${pic(f.item)}" alt=""><h3>${f.label ? esc(f.label) : 'Not caught yet'}</h3>
      <p>${esc(f.waters.join(', '))}${f.night ? '. At night' : ''}${f.deep ? '. Deep Sea Rod' : ''}</p>
      ${f.label ? `<p><b>${f.n}</b> caught${f.best ? `, best <b>${kg(f.best)}</b>` : ''}</p>` : ''}
      ${f.record ? `<p class="record">Record ${kg(f.record.kg)} by ${esc(f.record.name)}</p>` : ''}</article>`).join('')}</div>`);
}

function buyer(d) {
  open('The Gilded Gull', `Cash for fresh fish. Today ${esc(d.special.toLowerCase())} pays ${d.times === 2 ? 'double' : `${d.times} times as much`}.`,
    d.kinds.length ? `<ul class="sell">${d.kinds.map(k => `<li><img src="${pic(k.item)}" alt=""><b>${esc(k.label)}</b><span>${k.count}</span><button data-item="${k.item}">Sell for $${k.pay}</button></li>`).join('')}</ul><button class="all">Sell everything for $${d.total}</button>`
      : '<p class="none">You have no fish with you. The pier is a good place to start: bait and rods are sold in the round house at the end of it.</p>');
  win.querySelectorAll('.sell button, .all').forEach(b => {
    b.onclick = async () => {
      win.querySelectorAll('button').forEach(x => { x.disabled = true; });
      const next = await ask('sell', { item: b.dataset.item });
      if (!win.className) return;
      if (next) buyer(next); else close();
    };
  });
}

const DO = { panel: show, catch: d => caught(d.data), log: d => log(d.data), buyer: d => buyer(d.data) };
addEventListener('message', e => DO[e.data?.do]?.(e.data));
ask('ready');
