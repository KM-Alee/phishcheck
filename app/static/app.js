const STORAGE_KEY = 'phishcheck_history_v1';
let currentMode = 'auto';
let metricsLoaded = false;

const el = (id) => document.getElementById(id);

function mk(tag, cls, text) {
  const node = document.createElement(tag);
  if (cls) node.className = cls;
  if (text !== undefined) node.textContent = text;
  return node;
}

document.querySelectorAll('.tab').forEach((btn) => {
  btn.addEventListener('click', () => {
    const target = btn.dataset.tab;
    document.querySelectorAll('.tab').forEach((t) => t.classList.toggle('active', t === btn));
    document.querySelectorAll('.panel').forEach((p) => p.classList.toggle('active', p.id === `tab-${target}`));
    if (target === 'benchmarks' && !metricsLoaded) loadMetrics();
  });
});

document.querySelectorAll('.mode-pill').forEach((pill) => {
  pill.addEventListener('click', () => {
    currentMode = pill.dataset.mode;
    document.querySelectorAll('.mode-pill').forEach((p) => p.classList.toggle('active', p === pill));
  });
});

document.querySelectorAll('.sample-btn').forEach((btn) => {
  btn.addEventListener('click', () => {
    el('url-input').value = btn.dataset.url;
    runScan(btn.dataset.url);
  });
});

el('scan-form').addEventListener('submit', (e) => {
  e.preventDefault();
  runScan(el('url-input').value);
});

el('clear-history').addEventListener('click', () => {
  localStorage.removeItem(STORAGE_KEY);
  renderHistory();
});

async function runScan(url) {
  const errBox = el('error-box');
  const btn = el('scan-btn');
  errBox.classList.add('hidden');
  if (!url.trim()) {
    errBox.textContent = 'enter a url to scan';
    errBox.classList.remove('hidden');
    return;
  }

  btn.disabled = true;
  btn.textContent = 'scanning...';

  try {
    const res = await fetch('/api/scan', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ url, mode: currentMode }),
    });
    const data = await res.json();
    if (!res.ok) {
      throw new Error(data.error || 'scan failed');
    }
    renderResult(data);
    saveHistory(data);
  } catch (err) {
    errBox.textContent = err.message || 'could not reach scanner backend';
    errBox.classList.remove('hidden');
  } finally {
    btn.disabled = false;
    btn.textContent = 'scan';
  }
}

function renderResult(d) {
  el('result-section').classList.remove('hidden');
  const card = el('verdict-card');
  card.className = `verdict-card ${d.verdict}`;

  const tagMap = {
    phishing: 'class 1 • threat',
    suspicious: 'class 0 • close to threshold',
    legit: 'class 0 • verified safe pattern',
  };
  el('verdict-tag').textContent = tagMap[d.verdict] || d.verdict;
  el('verdict-title').textContent = d.verdict_label;
  el('verdict-url').textContent = d.final_url !== d.url ? `${d.url}  ->  ${d.final_url}` : d.url;

  const pct = Math.round(d.probability * 1000) / 10;
  const thrPct = Math.round(d.threshold * 100);
  el('prob-value').textContent = `${pct.toFixed(1)}%`;
  el('meter-fill').style.width = `${Math.max(2, Math.min(100, pct))}%`;
  el('meter-thr').style.left = `calc(${thrPct}% - 1px)`;
  el('thr-label').textContent = `threshold ${thrPct}%`;

  el('meta-model').textContent = `${d.model_name} (${d.model_used})`;
  el('meta-features').textContent = `${d.feature_count} signals`;

  const statusChip = el('meta-status');
  if (d.http_status) {
    statusChip.textContent = `http ${d.http_status}`;
    statusChip.classList.remove('hidden');
  } else {
    statusChip.classList.add('hidden');
  }

  const noteChip = el('meta-note');
  if (d.note) {
    noteChip.textContent = d.note;
    noteChip.classList.remove('hidden');
  } else {
    noteChip.classList.add('hidden');
  }

  const list = el('signals-list');
  list.replaceChildren();
  d.signals.forEach((s) => {
    const cls = s.state || (s.value === 1 ? 'safe' : s.value === 0 ? 'warn' : 'risk');
    const item = mk('div', 'signal-item');
    const top = mk('div', 'signal-top');
    top.appendChild(mk('span', 'signal-label', s.label));
    top.appendChild(mk('span', `signal-badge ${cls}`, cls === 'safe' ? 'safe' : cls === 'warn' ? 'neutral' : 'risky'));
    item.appendChild(top);
    item.appendChild(mk('div', 'signal-detail', s.detail));
    const dir = s.impact >= 0 ? 'toward phishing' : 'toward legit';
    item.appendChild(mk('div', 'signal-impact', `impact ${s.impact >= 0 ? '+' : ''}${s.impact.toFixed(2)} (${dir})`));
    list.appendChild(item);
  });
}

function getHistory() {
  try {
    return JSON.parse(localStorage.getItem(STORAGE_KEY) || '[]');
  } catch {
    return [];
  }
}

function saveHistory(d) {
  const prev = getHistory().filter((h) => h.url !== d.url);
  prev.unshift({
    url: d.url,
    verdict: d.verdict,
    probability: d.probability,
    model_used: d.model_used,
  });
  localStorage.setItem(STORAGE_KEY, JSON.stringify(prev.slice(0, 8)));
  renderHistory();
}

function renderHistory() {
  const items = getHistory();
  const sec = el('history-section');
  const list = el('history-list');
  if (!items.length) {
    sec.classList.add('hidden');
    return;
  }
  sec.classList.remove('hidden');
  list.replaceChildren();
  items.forEach((h) => {
    const row = mk('div', 'history-row');
    row.appendChild(mk('span', 'history-url mono', h.url));
    const right = mk('span', 'history-right');
    right.appendChild(mk('span', 'mono', h.model_used));
    const cls = h.verdict === 'phishing' ? 'risk' : h.verdict === 'suspicious' ? 'warn' : 'safe';
    right.appendChild(mk('span', `signal-badge ${cls}`, `${(h.probability * 100).toFixed(0)}% ${h.verdict}`));
    row.appendChild(right);
    row.addEventListener('click', () => {
      el('url-input').value = h.url;
      runScan(h.url);
    });
    list.appendChild(row);
  });
}

async function loadMetrics() {
  const res = await fetch('/api/metrics');
  const m = await res.json();
  metricsLoaded = true;

  const ds = m.dataset_stats;
  const statsRow = el('stats-row');
  statsRow.replaceChildren();
  [
    [ds.rows.toLocaleString(), 'total uci rows'],
    [ds.unique_rows.toLocaleString(), 'unique rows (dedup)'],
    [ds.duplicates.toLocaleString(), 'duplicate rows found'],
    [ds.features, 'original features'],
  ].forEach(([val, lbl]) => {
    const tile = mk('div', 'stat-tile');
    tile.appendChild(mk('div', 'stat-val', String(val)));
    tile.appendChild(mk('div', 'stat-lbl', lbl));
    statsRow.appendChild(tile);
  });

  el('full-winner').textContent = `winner: ${m.full_30.winner}`;
  const fullBody = document.querySelector('#cv-full-table tbody');
  fullBody.replaceChildren();
  m.full_30.cv_table.forEach((r, idx) => {
    const tr = mk('tr', idx === 0 ? 'best-row' : '');
    tr.appendChild(mk('td', '', r.model));
    ['accuracy', 'precision', 'recall', 'f1', 'roc_auc'].forEach((k) => {
      tr.appendChild(mk('td', 'num', Number(r[k]).toFixed(4)));
    });
    fullBody.appendChild(tr);
  });

  const dedupBody = document.querySelector('#dedup-table tbody');
  dedupBody.replaceChildren();
  m.full_30.dedup_cv_table.forEach((r, idx) => {
    const tr = mk('tr', idx === 0 ? 'best-row' : '');
    tr.appendChild(mk('td', '', r.model));
    ['accuracy', 'f1', 'roc_auc'].forEach((k) => {
      tr.appendChild(mk('td', 'num', Number(r[k]).toFixed(4)));
    });
    dedupBody.appendChild(tr);
  });

  const subWrap = el('subset-cards');
  subWrap.replaceChildren();
  ['live_21', 'url_10'].forEach((key) => {
    const sm = m[key].metrics;
    const item = mk('div', 'subset-item');
    const title = mk('div', 'subset-title');
    title.appendChild(mk('span', 'mono', key));
    title.appendChild(mk('span', 'mono', `${sm.winner} @ thr ${sm.threshold}`));
    item.appendChild(title);
    const grid = mk('div', 'subset-grid');
    grid.appendChild(mk('span', '', `acc ${sm.accuracy.toFixed(3)}`));
    grid.appendChild(mk('span', '', `rec ${sm.recall.toFixed(3)}`));
    grid.appendChild(mk('span', '', `f1 ${sm.f1.toFixed(3)}`));
    grid.appendChild(mk('span', '', `prec ${sm.precision.toFixed(3)}`));
    grid.appendChild(mk('span', '', `auc ${sm.roc_auc.toFixed(3)}`));
    grid.appendChild(mk('span', '', `dedup ${sm.dedup_cv_accuracy.toFixed(3)}`));
    item.appendChild(grid);
    subWrap.appendChild(item);
  });

  const imps = Object.entries(m.full_30.top_importances);
  const maxImp = Math.max(...imps.map(([, v]) => v));
  const impWrap = el('imp-bars');
  impWrap.replaceChildren();
  imps.forEach(([name, val]) => {
    const row = mk('div', 'imp-row');
    row.appendChild(mk('span', 'mono', name));
    const track = mk('div', 'imp-track');
    const fill = mk('div', 'imp-fill');
    fill.style.width = `${(val / maxImp) * 100}%`;
    track.appendChild(fill);
    row.appendChild(track);
    row.appendChild(mk('span', 'mono', val.toFixed(4)));
    impWrap.appendChild(row);
  });
}

renderHistory();
