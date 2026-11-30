<?php
/** Admin dashboard: live player table (auto-refresh every 3s). */
declare(strict_types=1);

require_once __DIR__ . '/_session.php';

$admin = require_admin_page();
$csrf  = csrf_token();
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="csrf-token" content="<?= htmlspecialchars($csrf, ENT_QUOTES) ?>">
<title>Yalla Coda Admin</title>
<style>
  :root {
    --bg:#0d1117; --panel:#161b22; --panel2:#1c232c; --line:#2a313c; --text:#e6edf3; --muted:#8b949e;
    --accent:#14b8a6; --accent-ink:#04201d; --coin:#fbbf24; --gem:#a78bfa; --danger:#f87171; --ok:#34d399;
  }
  * { box-sizing:border-box; }
  body { margin:0; background:var(--bg); color:var(--text); font:14px/1.45 system-ui,-apple-system,"Segoe UI",Roboto,sans-serif; }
  header { position:sticky; top:0; z-index:5; display:flex; align-items:center; gap:14px; flex-wrap:wrap;
           padding:12px 20px; background:rgba(13,17,23,.92); backdrop-filter:blur(6px); border-bottom:1px solid var(--line); }
  .logo { width:34px; height:34px; border-radius:9px; display:grid; place-items:center; font-weight:800; color:#fff;
          background:linear-gradient(135deg,#14b8a6,#6366f1); }
  .title { font-weight:700; font-size:16px; } .muted { color:var(--muted); }
  .live { display:flex; align-items:center; gap:6px; font-size:12px; color:var(--muted); }
  .dot { width:8px; height:8px; border-radius:50%; background:var(--ok); box-shadow:0 0 0 0 rgba(52,211,153,.6); animation:pulse 2s infinite; }
  .dot.off { background:var(--danger); animation:none; }
  @keyframes pulse { 0%{box-shadow:0 0 0 0 rgba(52,211,153,.6)} 70%{box-shadow:0 0 0 7px rgba(52,211,153,0)} 100%{box-shadow:0 0 0 0 rgba(52,211,153,0)} }
  .spacer { flex:1; }
  a.btn, button { font:inherit; cursor:pointer; border:1px solid var(--line); background:var(--panel2); color:var(--text);
                  border-radius:7px; padding:5px 9px; white-space:nowrap; text-decoration:none; }
  button:hover, a.btn:hover { border-color:#3d4654; background:#232b35; }
  button:disabled { opacity:.5; cursor:wait; }
  button.coin { color:var(--coin); } button.gem { color:var(--gem); }
  button.max { font-weight:700; }
  button.primary { background:var(--accent); color:var(--accent-ink); border-color:var(--accent); font-weight:600; }
  button.danger { color:var(--danger); border-color:#5b2a2a; }
  button.okay { color:var(--ok); border-color:#1f4d3d; }
  input, select { font:inherit; background:var(--bg); color:var(--text); border:1px solid var(--line); border-radius:7px; padding:5px 8px; }
  input:focus, select:focus { outline:none; border-color:var(--accent); }
  input.dirty { border-color:var(--coin); }
  input.num { width:120px; text-align:right; font-variant-numeric:tabular-nums; }
  input.lvl { width:70px; text-align:right; }
  #search { width:260px; max-width:100%; padding:7px 10px; }
  main { padding:18px 20px 40px; display:grid; grid-template-columns:minmax(0,1fr) 300px; gap:18px; }
  @media (max-width:1200px) { main { grid-template-columns:minmax(0,1fr); } }
  .stats { display:grid; grid-template-columns:repeat(5,minmax(0,1fr)); gap:10px; margin-bottom:14px; }
  @media (max-width:760px) { .stats { grid-template-columns:repeat(2,minmax(0,1fr)); } }
  .stat { background:var(--panel); border:1px solid var(--line); border-radius:10px; padding:10px 12px; }
  .stat .v { font-size:20px; font-weight:700; font-variant-numeric:tabular-nums; }
  .stat .k { font-size:12px; color:var(--muted); }
  .card { background:var(--panel); border:1px solid var(--line); border-radius:12px; overflow:hidden; }
  .scroll { overflow-x:auto; }
  table { width:100%; border-collapse:collapse; min-width:1080px; }
  th { text-align:left; font-size:12px; font-weight:600; color:var(--muted); text-transform:uppercase; letter-spacing:.04em;
       padding:10px 12px; border-bottom:1px solid var(--line); background:var(--panel2); }
  td { padding:10px 12px; border-bottom:1px solid var(--line); vertical-align:middle; }
  tr:last-child td { border-bottom:0; }
  tr.banned td { background:rgba(248,113,113,.05); }
  tr.new td { animation:flash 2.5s ease-out; }
  @keyframes flash { from { background:rgba(20,184,166,.25); } to { background:transparent; } }
  .player { display:flex; align-items:center; gap:10px; }
  .avatar { font-size:22px; background:var(--bg); border:1px solid var(--line); border-radius:8px; padding:0 2px; height:36px; }
  .uname { font-weight:600; display:flex; align-items:center; gap:4px; }
  .uname button { padding:0 5px; font-size:12px; border:0; background:none; color:var(--muted); }
  .sub { font-size:12px; color:var(--muted); }
  .ctrl { display:flex; gap:5px; align-items:center; flex-wrap:wrap; }
  .ctrl + .ctrl { margin-top:5px; }
  .val { font-variant-numeric:tabular-nums; font-weight:600; }
  .val.coin { color:var(--coin); } .val.gem { color:var(--gem); }
  .badge { display:inline-block; font-size:11px; font-weight:700; padding:2px 8px; border-radius:999px; text-transform:uppercase; }
  .badge.active { background:rgba(52,211,153,.12); color:var(--ok); }
  .badge.banned { background:rgba(248,113,113,.14); color:var(--danger); }
  .empty { padding:40px; text-align:center; color:var(--muted); }
  .log h2 { font-size:13px; margin:0; padding:12px 14px; border-bottom:1px solid var(--line); color:var(--muted); text-transform:uppercase; letter-spacing:.04em; }
  .log ul { list-style:none; margin:0; padding:0; max-height:70vh; overflow:auto; }
  .log li { padding:9px 14px; border-bottom:1px solid var(--line); font-size:13px; }
  .log li .when { font-size:11px; color:var(--muted); }
  #toasts { position:fixed; right:16px; bottom:16px; display:flex; flex-direction:column; gap:8px; z-index:20; }
  .toast { background:var(--panel2); border:1px solid var(--line); border-left:3px solid var(--ok); padding:10px 14px;
           border-radius:8px; max-width:340px; box-shadow:0 6px 24px rgba(0,0,0,.4); }
  .toast.err { border-left-color:var(--danger); }
</style>
</head>
<body>
<header>
  <div class="logo">YC</div>
  <div>
    <div class="title">Yalla Coda Admin</div>
    <div class="live"><span class="dot" id="liveDot"></span><span id="liveText">connecting…</span></div>
  </div>
  <div class="spacer"></div>
  <input id="search" type="search" placeholder="Search username, email or #id" autocomplete="off">
  <span class="muted">Signed in as <b><?= htmlspecialchars($admin, ENT_QUOTES) ?></b></span>
  <a class="btn" href="logout.php">Log out</a>
</header>

<main>
  <section>
    <div class="stats">
      <div class="stat"><div class="v" id="sTotal">–</div><div class="k">Players</div></div>
      <div class="stat"><div class="v" id="sBanned">–</div><div class="k">Banned</div></div>
      <div class="stat"><div class="v" id="sCoins" style="color:var(--coin)">–</div><div class="k">Coins in circulation</div></div>
      <div class="stat"><div class="v" id="sGems" style="color:var(--gem)">–</div><div class="k">Gems in circulation</div></div>
      <div class="stat"><div class="v" id="sGames">–</div><div class="k">Games played</div></div>
    </div>
    <div class="card scroll">
      <table>
        <thead>
          <tr>
            <th>Player</th>
            <th>Coins</th>
            <th>Gems</th>
            <th>Level / XP</th>
            <th>Wins</th>
            <th>Status</th>
          </tr>
        </thead>
        <tbody id="rows"></tbody>
      </table>
      <div class="empty" id="empty" hidden>No players yet — register one in the app and it will appear here.</div>
    </div>
  </section>

  <aside class="card log">
    <h2>Recent admin activity</h2>
    <ul id="log"></ul>
  </aside>
</main>

<div id="toasts"></div>

<script>
(() => {
  'use strict';

  const REFRESH_MS = 3000;
  const MAX = 999999999;
  const CSRF = document.querySelector('meta[name="csrf-token"]').content;
  // Coda Crew characters (drawn in the app); emoji + name here.
  const AVATARS = { fox:'🦊', owl:'🦉', cat:'🐱', panda:'🐼', lion:'🦁', frog:'🐸', robot:'🤖', alien:'👽' };
  const CREW = { fox:'Zippy', owl:'Prof. Hoot', cat:'Mochi', panda:'Bamboo', lion:'Sol', frog:'Hopper', robot:'Bolt', alien:'Zorp' };

  const $rows = document.getElementById('rows');
  const $empty = document.getElementById('empty');
  const $search = document.getElementById('search');
  const rowsById = new Map();      // id -> { tr, refs }
  let firstLoad = true;
  let inFlight = false;

  const fmt = n => Number(n).toLocaleString('en-US');
  const parseNum = s => Number(String(s).replace(/[,\s_]/g, ''));

  // ---------------------------------------------------------------- network
  async function api(url, body) {
    const opts = body
      ? { method:'POST', headers:{ 'Content-Type':'application/json', 'X-CSRF-Token':CSRF }, body:JSON.stringify(body) }
      : { headers:{ 'Accept':'application/json' } };
    opts.credentials = 'same-origin';
    const res = await fetch(url, opts);
    let data;
    try { data = await res.json(); } catch { throw new Error('Bad server response (' + res.status + ')'); }
    if (res.status === 401) { location.href = 'index.php'; throw new Error(data.error); }
    if (!res.ok || !data.ok) throw new Error(data.error || ('HTTP ' + res.status));
    return data;
  }

  function toast(msg, isErr) {
    const el = document.createElement('div');
    el.className = 'toast' + (isErr ? ' err' : '');
    el.textContent = msg;
    document.getElementById('toasts').appendChild(el);
    setTimeout(() => el.remove(), isErr ? 5000 : 2500);
  }

  // ---------------------------------------------------------------- dom helpers
  function h(tag, attrs = {}, ...kids) {
    const el = document.createElement(tag);
    for (const [k, v] of Object.entries(attrs)) {
      if (k === 'class') el.className = v;
      else if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
      else el.setAttribute(k, v);
    }
    for (const kid of kids) el.append(kid);
    return el;
  }

  /** Editable input that the auto-refresh must not overwrite while in use. */
  function editable(cls, onCommit) {
    const input = h('input', { class: cls, inputmode: 'numeric', autocomplete: 'off' });
    input.addEventListener('input', () => { input.dataset.dirty = '1'; input.classList.add('dirty'); });
    input.addEventListener('keydown', e => {
      if (e.key === 'Enter') onCommit();
      if (e.key === 'Escape') { clearDirty(input); input.value = input.dataset.server || ''; input.blur(); }
    });
    return input;
  }
  function clearDirty(input) { delete input.dataset.dirty; input.classList.remove('dirty'); }

  /** Only write a server value into an input if the admin isn't editing it. */
  function syncInput(input, value, force) {
    input.dataset.server = String(value);
    if (force) clearDirty(input);
    if (!force && (document.activeElement === input || input.dataset.dirty)) return;
    input.value = String(value);
  }

  // ---------------------------------------------------------------- actions
  async function run(btns, fn) {
    btns.forEach(b => b.disabled = true);
    try { await fn(); }
    catch (e) { toast(e.message, true); }
    finally { btns.forEach(b => b.disabled = false); }
  }

  async function setField(id, field, value, refs, label) {
    const data = await api('update_user.php', { id, field, value });
    updateRow(data.user, field);
    toast(`${data.user.username}: ${label || field} → ${typeof value === 'number' ? fmt(value) : value}`);
    loadLog();
  }

  async function grant(id, currency, amount) {
    const data = await api('grant.php', { id, currency, amount });
    updateRow(data.user, currency);
    toast(`${data.user.username}: ${data.added >= 0 ? '+' : ''}${fmt(data.added)} ${currency}`);
    loadLog();
  }

  // ---------------------------------------------------------------- rows
  function currencyCell(u, cur, grants, refs) {
    const valueEl = h('span', { class: 'val ' + (cur === 'coins' ? 'coin' : 'gem') });
    const input = editable('num', () => setBtn.click());
    const setBtn = h('button', { class: 'primary', title: 'Set exact value' }, 'Set');
    setBtn.onclick = () => {
      const v = parseNum(input.value);
      if (!Number.isInteger(v) || v < 0 || v > MAX) { toast(`Enter 0 – ${fmt(MAX)}`, true); return; }
      run([setBtn], () => setField(refs.id, cur, v, refs));
    };
    const buttons = grants.map(([label, amt]) => {
      const b = h('button', { class: cur === 'coins' ? 'coin' : 'gem' }, label);
      b.onclick = () => run([b], () => grant(refs.id, cur, amt));
      return b;
    });
    const maxBtn = h('button', { class: 'max ' + (cur === 'coins' ? 'coin' : 'gem'), title: 'Set to ' + fmt(MAX) }, 'MAX');
    maxBtn.onclick = () => run([maxBtn], () => setField(refs.id, cur, MAX, refs));

    refs[cur] = { valueEl, input };
    return h('td', {},
      h('div', { class: 'ctrl' }, valueEl),
      h('div', { class: 'ctrl' }, input, setBtn),
      h('div', { class: 'ctrl' }, ...buttons, maxBtn));
  }

  function buildRow(u) {
    const refs = { id: u.id };

    // Player cell: avatar picker, username (renamable), id + email.
    const avatarSel = h('select', { class: 'avatar', title: 'Change avatar' });
    for (const [key, emoji] of Object.entries(AVATARS)) avatarSel.append(h('option', { value: key, title: CREW[key] }, emoji));
    avatarSel.title = 'Character';
    avatarSel.onchange = () => run([], () => setField(u.id, 'avatar', avatarSel.value, refs));
    const nameEl = h('span');
    const renameBtn = h('button', { title: 'Rename' }, '✎');
    renameBtn.onclick = () => {
      const nv = prompt('New username (3-20 letters, numbers, _):', refs.username);
      if (nv && nv !== refs.username) run([renameBtn], () => setField(u.id, 'username', nv.trim(), refs));
    };
    const subEl = h('div', { class: 'sub' });
    refs.avatarSel = avatarSel; refs.nameEl = nameEl; refs.subEl = subEl;

    // Level cell.
    const lvlInput = editable('lvl', () => lvlBtn.click());
    const lvlBtn = h('button', { class: 'primary' }, 'Set');
    lvlBtn.onclick = () => {
      const v = parseNum(lvlInput.value);
      if (!Number.isInteger(v) || v < 1 || v > 9999) { toast('Level must be 1 – 9999', true); return; }
      run([lvlBtn], () => setField(u.id, 'level', v, refs));
    };
    const xpEl = h('div', { class: 'sub' });
    refs.level = { input: lvlInput }; refs.xpEl = xpEl;

    // Stats + status.
    const winsEl = h('div', { class: 'val' });
    const rateEl = h('div', { class: 'sub' });
    const badge = h('span', { class: 'badge' });
    const banBtn = h('button');
    banBtn.onclick = () => {
      const banning = refs.status !== 'banned';
      if (banning && !confirm(`Ban ${refs.username}? They will be locked out of the game.`)) return;
      run([banBtn], () => setField(u.id, 'status', banning ? 'banned' : 'active', refs));
    };
    refs.winsEl = winsEl; refs.rateEl = rateEl; refs.badge = badge; refs.banBtn = banBtn;

    const tr = h('tr', {},
      h('td', {}, h('div', { class: 'player' }, avatarSel,
        h('div', {}, h('div', { class: 'uname' }, nameEl, renameBtn), subEl))),
      currencyCell(u, 'coins', [['+10k', 10000], ['+1M', 1000000]], refs),
      currencyCell(u, 'gems', [['+500', 500], ['+100k', 100000]], refs),
      h('td', {}, h('div', { class: 'ctrl' }, h('span', { class: 'muted' }, 'Lv'), lvlInput, lvlBtn), xpEl),
      h('td', {}, winsEl, rateEl),
      h('td', {}, h('div', { class: 'ctrl' }, badge), h('div', { class: 'ctrl' }, banBtn)),
    );
    return { tr, refs };
  }

  /** Update an existing row in place. `forceField` = field we just saved. */
  function updateRow(u, forceField) {
    const row = rowsById.get(u.id);
    if (!row) return;
    const r = row.refs;
    r.username = u.username; r.status = u.status;

    r.nameEl.textContent = u.username;
    r.subEl.textContent = `#${u.id} · ${CREW[u.avatar] || u.avatar}` + (u.email ? ` · ${u.email}` : '');
    if (document.activeElement !== r.avatarSel) r.avatarSel.value = u.avatar in AVATARS ? u.avatar : 'fox';

    for (const cur of ['coins', 'gems']) {
      r[cur].valueEl.textContent = fmt(u[cur]);
      syncInput(r[cur].input, u[cur], forceField === cur);
    }
    syncInput(r.level.input, u.level, forceField === 'level');
    r.xpEl.textContent = `${fmt(u.xp)} xp · next Lv at ${fmt(u.xp_next_level)}`;

    r.winsEl.textContent = `${fmt(u.games_won)} / ${fmt(u.games_played)}`;
    r.rateEl.textContent = u.games_played ? `${Math.round(100 * u.games_won / u.games_played)}% win rate` : 'no games yet';

    r.badge.className = 'badge ' + u.status;
    r.badge.textContent = u.status;
    r.banBtn.textContent = u.status === 'banned' ? 'Unban' : 'Ban';
    r.banBtn.className = u.status === 'banned' ? 'okay' : 'danger';
    row.tr.classList.toggle('banned', u.status === 'banned');
  }

  function render(users) {
    const seen = new Set();
    users.forEach((u, index) => {
      seen.add(u.id);
      let row = rowsById.get(u.id);
      if (!row) {
        row = buildRow(u);
        rowsById.set(u.id, row);
        if (!firstLoad) {
          row.tr.classList.add('new');
          toast(`New player: ${u.username}`);
        }
      }
      // Keep DOM order = server order (newest first) without rebuilding rows.
      const at = $rows.children[index];
      if (at !== row.tr) $rows.insertBefore(row.tr, at || null);
      updateRow(u);
    });
    // Remove rows that dropped out (e.g. filtered by search) unless being edited.
    for (const [id, row] of rowsById) {
      if (!seen.has(id) && !row.tr.contains(document.activeElement)) {
        row.tr.remove();
        rowsById.delete(id);
      }
    }
    $empty.hidden = users.length > 0;
    if ($search.value && users.length === 0) $empty.textContent = 'No players match your search.';
    else $empty.textContent = 'No players yet — register one in the app and it will appear here.';
  }

  // ---------------------------------------------------------------- polling
  async function refresh() {
    if (inFlight) return;
    inFlight = true;
    try {
      const data = await api('users.php?q=' + encodeURIComponent($search.value.trim()));
      render(data.users);
      document.getElementById('sTotal').textContent = fmt(data.stats.total);
      document.getElementById('sBanned').textContent = fmt(data.stats.banned);
      document.getElementById('sCoins').textContent = fmt(data.stats.coins);
      document.getElementById('sGems').textContent = fmt(data.stats.gems);
      document.getElementById('sGames').textContent = fmt(data.stats.games);
      document.getElementById('liveDot').classList.remove('off');
      document.getElementById('liveText').textContent = 'Live · updated ' + data.server_time;
      firstLoad = false;
    } catch (e) {
      document.getElementById('liveDot').classList.add('off');
      document.getElementById('liveText').textContent = 'Offline: ' + e.message;
    } finally {
      inFlight = false;
    }
  }

  async function loadLog() {
    try {
      const data = await api('log.php?limit=40');
      const ul = document.getElementById('log');
      ul.replaceChildren(...data.entries.map(e => h('li', {},
        h('div', {}, h('b', {}, e.username || (e.user_id ? '#' + e.user_id : e.admin_user)), ' · ', e.details || e.action),
        h('div', { class: 'when' }, `${e.created_at} · by ${e.admin_user}`))));
      if (!data.entries.length) ul.append(h('li', { class: 'muted' }, 'Nothing yet.'));
    } catch { /* non-critical */ }
  }

  let searchTimer;
  $search.addEventListener('input', () => {
    clearTimeout(searchTimer);
    searchTimer = setTimeout(() => { firstLoad = true; refresh(); }, 250);
  });

  refresh();
  loadLog();
  setInterval(refresh, REFRESH_MS);
  setInterval(loadLog, REFRESH_MS * 5);
})();
</script>
</body>
</html>
