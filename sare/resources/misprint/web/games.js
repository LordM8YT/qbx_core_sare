// The work, one small game for each machine. A game draws itself in `box` and calls
// `done(answer)`; the server decides what the answer is worth. It may return a
// function that stops its clocks.
const h = (html) => { const t = document.createElement('template'); t.innerHTML = html.trim(); return t.content.firstElementChild; };
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));

/** Runs `step(seconds)` every frame until it is stopped. */
function clock(step) {
  let last = performance.now(), on = true;
  const tick = now => { if (!on) return; step(Math.min(.1, (now - last) / 1000)); last = now; requestAnimationFrame(tick); };
  requestAnimationFrame(tick);
  return () => { on = false; };
}
/** Keys for as long as a game is open. */
function keys(down, up) {
  const d = e => down(e.key.length === 1 ? e.key.toLowerCase() : e.key, e), u = e => up && up(e.key.length === 1 ? e.key.toLowerCase() : e.key);
  addEventListener('keydown', d); addEventListener('keyup', u);
  return () => { removeEventListener('keydown', d); removeEventListener('keyup', u); };
}

const GAMES = {
  paper: { title: 'The paper shelf', hint: 'Find the pack that matches the ticket. The labels are easy to mix up.', play(box, data, done) {
    const tint = { White: '#fbfaf5', Cream: '#f2e4c0', Yellow: '#ffd83d', Pink: '#f7b6c4' };
    box.append(h(`<div class="row"><div class="ticket"><small>Order ticket</small><b>${esc(data.label)}</b><dl><dt>Size</dt><dd>${data.ticket[0]}</dd><dt>Weight</dt><dd>${data.ticket[1]}</dd><dt>Colour</dt><dd>${data.ticket[2]}</dd></dl></div><div class="packs"></div></div>`));
    data.packs.forEach((p, i) => {
      const b = h(`<button class="pack s${p[0]}" style="--tint:${tint[p[2]]}"><i></i><span><b>${p[0]}</b>${p[1]}<br>${p[2]}</span></button>`);
      b.onclick = () => done({ pack: i + 1 });
      box.querySelector('.packs').append(b);
    });
  } },

  copier: { title: 'The copier', hint: 'Type how many copies the ticket says, and set the glass so the copy reads as clearly as it can.', play(box, data, done) {
    let copies = '', dark = data.dark > 50 ? 5 : 95;
    const words = 'The quick brown fox signed here, here and here, and nobody read what it said. ';
    box.append(h(`<div class="row"><div class="glass"><div class="copy"><h3>${esc(data.label)}</h3><p>${words.repeat(5)}</p></div></div>
      <div class="controls"><div class="ticket small"><small>Order ticket</small><b>${data.copies} copies</b></div><output class="lcd mono">0</output><div class="pad"></div>
      <label>Exposure<input type="range" min="0" max="100" value="${dark}"></label><button class="go">Start copying</button></div></div>`));
    const copy = box.querySelector('.copy'), lcd = box.querySelector('.lcd'), draw = () => {
      const off = dark - data.dark;
      copy.style.setProperty('--ink', `rgba(25,25,28,${clamp(1 + Math.min(0, off) / 42, .04, 1)})`);
      copy.style.background = `rgb(${[250, 249, 244].map(v => clamp(v - Math.max(0, off) * 3.4, 26, 255))})`;
      copy.style.filter = `blur(${Math.min(2.2, Math.abs(off) / 26)}px)`;
      lcd.textContent = copies || '0';
    };
    const press = k => { if (k === 'C') copies = ''; else if (k === '<') copies = copies.slice(0, -1); else if (copies.length < 4) copies = String(+(copies + k)); draw(); };
    for (const k of ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'C', '0', '<']) { const b = h(`<button>${k === '<' ? '&#9003;' : k}</button>`); b.onclick = () => press(k); box.querySelector('.pad').append(b); }
    box.querySelector('input').oninput = e => { dark = +e.target.value; draw(); };
    const go = () => { if (+copies) done({ copies: +copies, dark }); };
    box.querySelector('.go').onclick = go;
    draw();
    return keys(k => { if (/^\d$/.test(k)) press(k); else if (k === 'Backspace') press('<'); else if (k === 'Enter') go(); });
  } },

  register: { title: 'Line up the colours', hint: 'Every ink prints on its own. Drag each one, or use the arrow keys, until the crosses meet and the picture is sharp.', play(box, data, done) {
    const at = data.at.map(p => [...p]); let on = 0, from = null;
    const names = data.note ? ['Pattern plate', 'Portrait plate'] : [INKS[data.art.inks].name + ' ink 1', INKS[data.art.inks].name + ' ink 2'];
    const cols = data.note ? ['#7fae86', '#1f5134'] : [INKS[data.art.inks].a, INKS[data.art.inks].b];
    box.append(h(`<div class="row"><div class="press ${data.note ? 'wide' : ''}"><div class="art"></div>${['tl', 'tr', 'bl', 'br'].map(c => `<svg class="mark ${c}" viewBox="-40 -40 80 80"></svg>`).join('')}</div>
      <div class="controls"><div class="inks"></div><p class="tip">Arrow keys move a little, with Shift a lot. Tab changes ink.</p><button class="go">Print</button></div></div>`));
    const cross = (c, x, y) => `<g transform="translate(${x} ${y})" stroke="${c}" fill="none" stroke-width="1.6"><circle r="8"/><path d="M-14 0h28M0-14v28"/></g>`;
    const draw = () => {
      box.querySelector('.art').innerHTML = data.note ? note({ at, serial: 'MP000100' }) : poster(data.art, at);
      box.querySelectorAll('.mark').forEach(m => { m.innerHTML = cross('#1b1b1f', 0, 0) + at.map((p, i) => cross(cols[i], p[0], p[1])).join(''); });
      box.querySelectorAll('.inks button').forEach((b, i) => b.classList.toggle('on', i === on));
    };
    names.forEach((n, i) => { const b = h(`<button style="--c:${cols[i]}"><i></i>${esc(n)}</button>`); b.onclick = () => { on = i; draw(); }; box.querySelector('.inks').append(b); });
    const press = box.querySelector('.press');
    press.onpointerdown = e => { from = [e.clientX, e.clientY, ...at[on]]; press.setPointerCapture(e.pointerId); };
    press.onpointermove = e => {
      if (!from) return;
      const scale = 300 / box.querySelector('.art svg').getBoundingClientRect().width;
      at[on] = [clamp(from[2] + (e.clientX - from[0]) * scale, -60, 60), clamp(from[3] + (e.clientY - from[1]) * scale, -60, 60)]; draw();
    };
    press.onpointerup = () => { from = null; };
    box.querySelector('.go').onclick = () => done({ at });
    draw();
    return keys((k, e) => {
      const m = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[k], n = e.shiftKey ? 6 : 1;
      if (m) { at[on] = [clamp(at[on][0] + m[0] * n, -60, 60), clamp(at[on][1] + m[1] * n, -60, 60)]; draw(); e.preventDefault(); }
      if (k === 'Tab') { on = (on + 1) % at.length; draw(); e.preventDefault(); }
      if (k === 'Enter') done({ at });
    });
  } },

  cut: { title: 'The knife', hint: 'Hold the mouse button at the top of a line and pull the knife down along it. Let go too early and you start that cut again.', play(box, data, done) {
    const W = 640, H = 430, off = [], X = data.note ? [40, 226, 414, 600] : [29, 320, 611];
    const pic = data.note ? `<div class="under notes">${range(12, () => note({}))}</div>` : `<div class="under flyers">${range(2, () => poster(data.art))}</div>`;
    box.append(h(`<div class="mat">${pic}<svg viewBox="0 0 ${W} ${H}"></svg></div>`));
    const svg = box.querySelector('.mat > svg'); let i = 0, path = null;
    const line = X.slice(0, data.lines).map(x => { const a = (Math.random() - .5) * (data.note ? 26 : 14); return y => x + a * (y / H - .5) + Math.sin(y / 70 + a) * 3.5; });
    const d = f => 'M' + Array.from({ length: 44 }, (_, k) => `${f(k * 10).toFixed(1)} ${k * 10}`).join('L');
    const cuts = [];
    const draw = () => {
      svg.innerHTML = line.map((f, k) => `<path d="${d(f)}" class="guide ${k === i ? 'on' : k < i ? 'was' : ''}"/>`).join('') + [...cuts, path].filter(p => p && p.length > 1).map(p => `<path class="slit" d="M${p.map(q => q.map(v => v.toFixed(1)).join(' ')).join('L')}"/>`).join('') +
        (i < line.length && !path ? `<g transform="translate(${line[i](0)} 14)" class="grip"><circle r="13"/><path d="M-5-2L0 5L5-2"/></g>` : '');
    };
    const spot = e => { const r = svg.getBoundingClientRect(); return [(e.clientX - r.left) / r.width * W, (e.clientY - r.top) / r.height * H]; };
    svg.onpointerdown = e => { const p = spot(e); if (i < line.length && p[1] < 60 && Math.abs(p[0] - line[i](p[1])) < 40) { path = [[p[0], p[1]]]; svg.setPointerCapture(e.pointerId); draw(); } };
    svg.onpointermove = e => {
      if (!path) return;
      const p = spot(e), q = path[path.length - 1];
      if (p[1] <= q[1]) return;
      for (let y = q[1] + 4; y < p[1]; y += 4) path.push([q[0] + (p[0] - q[0]) * (y - q[1]) / (p[1] - q[1]), y]);
      path.push([p[0], Math.min(p[1], H)]);
      if (p[1] >= H - 14) {
        off.push(path.reduce((s, c) => s + Math.min(30, Math.abs(c[0] - line[i](c[1]))), 0) / path.length);
        cuts.push(path); path = null; i++;
        if (i === line.length) setTimeout(() => done({ off }), 500);
      }
      draw();
    };
    svg.onpointerup = () => { path = null; draw(); };
    draw();
  } },

  wrap: { title: 'Pick-up', hint: 'Tie the string: press E or click when the mark is in the pink, three times.', play(box, data, done) {
    let x = 0, dir = 1, tied = 0, points = 0, zone = .62;
    box.append(h(`<div class="parcel"><div class="box"><i></i><i></i><b>${esc(data.label)}</b></div><div class="bar"><span></span><i></i></div></div>`));
    const bar = box.querySelector('.bar'), mark = bar.querySelector('i'), pink = bar.querySelector('span'), put = () => { pink.style.left = `${zone * 100 - 7}%`; };
    put();
    const stop = clock(dt => { x += dir * dt * (.75 + tied * .2); if (x > 1 || x < 0) { dir *= -1; x = clamp(x, 0, 1); } mark.style.left = `${x * 100}%`; });
    const tie = () => {
      if (tied > 2) return;
      points += clamp(100 - Math.max(0, Math.abs(x - zone) - .07) * 380, 20, 100); tied++;
      box.querySelector('.box').dataset.tied = tied; zone = .2 + Math.random() * .6; put();
      if (tied === 3) { stop(); setTimeout(() => done({ knots: points / 3 }), 400); }
    };
    box.querySelector('.parcel').onpointerdown = tie;
    const off = keys((k, e) => { if ((k === 'e' || k === ' ') && !e.repeat) tie(); });
    return () => { stop(); off(); };
  } },

  crate: { title: 'The crate', hint: 'Hold the mouse button to push the crowbar. Let go inside the light part: too far and the nail screams.', play(box, data, done) {
    let out = 0, force = 0, held = false, slips = 0, need = .7;
    box.append(h(`<div class="cratebox"><div class="crate">${range(data.nails, () => '<i></i>')}<b>PRINT SUPPLIES<br>THIS SIDE UP</b></div><div class="force"><span></span><i></i></div><button class="go">Hold to push</button></div>`));
    const zone = box.querySelector('.force span'), bar = box.querySelector('.force i'), put = () => { need = .45 + Math.random() * .4; zone.style.left = `${need * 100 - 8}%`; };
    put();
    const stop = clock(dt => { force = held ? Math.min(1, force + dt * (.55 + out * .09)) : Math.max(0, force - dt * 3); bar.style.width = `${force * 100}%`; });
    const go = box.querySelector('.go');
    const down = () => { if (out < data.nails) held = true; }, up = () => {
      if (!held) return; held = false;
      if (Math.abs(force - need) <= .08) { box.querySelectorAll('.crate i')[out].className = 'out'; out++; put(); if (out === data.nails) { box.querySelector('.crate').classList.add('open'); setTimeout(() => done({ slips }), 600); } }
      else if (force > .15) { if (force > need) { slips++; box.querySelector('.crate').animate([{ transform: 'translateX(-5px)' }, { transform: 'translateX(5px)' }, { transform: 'none' }], 160); } }
      force = 0;
    };
    go.onpointerdown = down; addEventListener('pointerup', up);
    return () => { stop(); removeEventListener('pointerup', up); };
  } },

  ink: { title: 'Mix the green', hint: 'Dave keeps a scrap of the real thing. Match it, and look closely at the seam.', play(box, data, done) {
    const mix = [10, 10, 5];
    // The same sum as `mixed` in server/crime.lua.
    const colour = ([c, y, k]) => { c /= 100; y /= 100; k /= 100; return `rgb(${(1 - c) * (1 - k) * 255},${(1 - .18 * c - .05 * y) * (1 - k) * 255},${(1 - y) * (1 - .25 * c) * (1 - k) * 255})`; };
    box.append(h(`<div class="row"><div class="swatch"><div class="mine"><span>Your ink</span></div><div class="real" style="background:${colour(data.target)}"><span>The scrap</span></div></div><div class="controls tins"></div></div>`));
    const draw = () => { box.querySelector('.mine').style.background = colour(mix); };
    ['Cyan', 'Yellow', 'Black'].forEach((n, i) => { const l = h(`<label class="tin ${n.toLowerCase()}">${n}<input type="range" min="0" max="100" value="${mix[i]}"></label>`); l.querySelector('input').oninput = e => { mix[i] = +e.target.value; draw(); }; box.querySelector('.tins').append(l); });
    const b = h('<button class="go">Pour it in the press</button>'); b.onclick = () => done({ mix }); box.querySelector('.tins').append(b);
    draw();
  } },

  press: { title: 'Run the press', hint: 'Keep both needles in the green: W and S for pressure, the arrow keys for ink. When a sheet jams, pull it out.', play(box, data, done) {
    const v = [.5, .5], drift = [0, 0], push = [0, 0]; let time = 0, good = 0, run = 0, jam = 0, turn = 0, over = false; const jams = [...data.jams];
    box.append(h(`<div class="machine"><div class="feed"><div class="belt"></div><div class="roller"></div><div class="roller two"></div><button class="stuck" hidden>${note({})}<span>Pull!</span></button></div>
      <div class="gauges">${['Pressure', 'Ink'].map((n, i) => `<div class="gauge"><svg viewBox="-60 -60 120 74"><path class="arc" d="M-50 0A50 50 0 0 1 50 0"/><path class="ok" d="M${-50 * Math.sin(.36)} ${-50 * Math.cos(.36)}A50 50 0 0 1 ${50 * Math.sin(.36)} ${-50 * Math.cos(.36)}"/><path class="needle" d="M-2 0L0-46L2 0Z"/><circle r="5"/></svg><b>${n}</b><span><button data-i="${i}" data-d="-1">${i ? '&#8595;' : 'S'}</button><button data-i="${i}" data-d="1">${i ? '&#8593;' : 'W'}</button></span></div>`).join('')}</div>
      <div class="meter"><i></i></div><p class="mono count"></p></div>`));
    const needles = box.querySelectorAll('.needle'), belt = box.querySelector('.belt'), stuck = box.querySelector('.stuck');
    belt.innerHTML = range(6, () => note({}));
    box.querySelectorAll('.gauge button').forEach(b => { b.onpointerdown = () => { push[b.dataset.i] = +b.dataset.d; }; b.onpointerup = b.onpointerleave = () => { push[b.dataset.i] = 0; }; });
    stuck.onclick = () => { if (--jam <= 0) { jam = 0; stuck.hidden = true; } else stuck.style.setProperty('--pull', 3 - jam); };
    const stop = clock(dt => {
      if (over) return;
      time += dt;
      if (jams.length && time > jams[0]) { jams.shift(); jam = 3; stuck.hidden = false; stuck.style.setProperty('--pull', 0); }
      let fine = !jam;
      for (const i of [0, 1]) {
        turn -= dt; if (turn < 0) { turn = .5 + Math.random() * .5; drift[Math.random() < .5 ? 0 : 1] = (Math.random() - .5) * .62; }
        v[i] = clamp(v[i] + (drift[i] + push[i] * .62) * dt, 0, 1);
        needles[i].setAttribute('transform', `rotate(${(v[i] - .5) * 180})`);
        if (Math.abs(v[i] - .5) > .13) fine = false;
      }
      if (fine) good += dt;
      if (!jam) run += dt;
      box.querySelector('.machine').classList.toggle('bad', !fine); box.querySelector('.machine').classList.toggle('halt', jam > 0);
      belt.style.transform = `translateX(${-(run * 160) % 170}px)`;
      box.querySelector('.meter i').style.width = `${Math.min(1, time / data.seconds) * 100}%`;
      box.querySelector('.count').textContent = `${Math.floor(time / data.seconds * data.sheets * 250)} / ${data.sheets * 250} sheets`;
      if (time >= data.seconds + .3) { over = true; done({ good: good / time }); }
    });
    const map = { w: [0, 1], s: [0, -1], ArrowUp: [1, 1], ArrowDown: [1, -1] };
    const off = keys(k => { if (map[k]) push[map[k][0]] = map[k][1]; }, k => { if (map[k]) push[map[k][0]] = 0; });
    return () => { stop(); off(); };
  } },

  wash: { title: 'The washing machine', hint: 'New money looks new. Stop the machine when the notes are as worn as the one on the right.', play(box, data, done) {
    let wear = 0, on = false, time = 0, over = false;
    const worn = n => `--w:${n / 100}`;
    box.append(h(`<div class="washer"><div class="drum"><div class="tumble"><div class="worn">${note({ serial: 'MP104233' })}</div></div></div><div class="real"><small>A real one</small><div class="worn" style="${worn(data.at)}">${note({ serial: 'MP771020' })}</div></div><button class="go">Start</button></div>`));
    const mine = box.querySelector('.tumble .worn'), tumble = box.querySelector('.tumble'), go = box.querySelector('.go');
    const stop = clock(dt => {
      if (!on || over) return;
      time += dt; wear += dt * data.speed * (8 + 5 * Math.sin(time * 1.7));
      mine.style.setProperty('--w', wear / 100); tumble.style.transform = `rotate(${Math.sin(time * 3) * 16}deg) translateY(${Math.abs(Math.sin(time * 3)) * -14}px)`;
      if (wear >= 118) { over = true; done({ wear }); }
    });
    const act = () => { if (!on) { on = true; go.textContent = 'Stop'; go.classList.add('hot'); } else if (!over && time > 1) { over = true; done({ wear }); } };
    go.onclick = act;
    const off = keys((k, e) => { if ((k === 'e' || k === ' ') && !e.repeat) { e.preventDefault(); act(); } });
    return () => { stop(); off(); };
  } },

  sort: { title: 'Under the lamp', hint: 'Burn the bad ones. A good note has a glowing strip, a face, two equal numbers, 100 in both corners, and a print that sits straight.', play(box, data, done) {
    const bad = new Set();
    box.append(h('<div class="lamp"><div class="spread"></div><button class="go">Bundle the rest</button></div>'));
    data.notes.forEach((n, i) => {
      const b = h(`<button>${note({ ...n, uv: true })}</button>`);
      b.onclick = () => { bad.has(i + 1) ? bad.delete(i + 1) : bad.add(i + 1); b.classList.toggle('burn'); box.querySelector('.go').textContent = bad.size ? `Burn ${bad.size} and bundle the rest` : 'Bundle the rest'; };
      box.querySelector('.spread').append(b);
    });
    box.querySelector('.go').onclick = () => done({ bad: [...bad] });
  } },
};
