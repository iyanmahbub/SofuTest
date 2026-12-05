'use strict';
const P = window.SofuPortal;
const $ = selector => document.querySelector(selector);
const tabs = [...document.querySelectorAll('.tab-btn')];
const methodNames = { direct: 'Direct Install', terminal: 'Zero-PC Terminal', pc: 'Computer Install', dns: 'Anti-Revoke DNS' };
let toastTimer;
function notify(message) { const toast = $('#toast'); if (!toast) return; toast.textContent = message; toast.hidden = false; clearTimeout(toastTimer); toastTimer = setTimeout(() => { toast.hidden = true; }, 5000); }
function selectTab(name, focus = false, remember = true) {
  if (['ashell', 'ish'].includes(name)) name = 'terminal';
  if (!Object.hasOwn(methodNames, name)) return;
  tabs.forEach(tab => {
    const active = tab.dataset.tab === name; const panel = document.getElementById(tab.getAttribute('aria-controls'));
    tab.classList.toggle('active', active); tab.setAttribute('aria-selected', String(active)); tab.tabIndex = active ? 0 : -1;
    if (panel) { panel.hidden = !active; panel.classList.toggle('active', active); }
    if (active && focus) tab.focus();
  });
  if (remember) try { localStorage.setItem('sofutest-last-method', name); } catch {}
}
tabs.forEach((tab, index) => {
  tab.addEventListener('click', () => selectTab(tab.dataset.tab));
  tab.addEventListener('keydown', event => {
    let next;
    if (['ArrowRight', 'ArrowDown'].includes(event.key)) next = (index + 1) % tabs.length;
    if (['ArrowLeft', 'ArrowUp'].includes(event.key)) next = (index + tabs.length - 1) % tabs.length;
    if (event.key === 'Home') next = 0; if (event.key === 'End') next = tabs.length - 1;
    if (next !== undefined) { event.preventDefault(); selectTab(tabs[next].dataset.tab, true); }
  });
});
function fromHash() { if (location.hash.startsWith('#panel-')) selectTab(location.hash.slice(7)); }
window.addEventListener('hashchange', fromHash); fromHash();
document.querySelectorAll('[data-install]').forEach(link => link.addEventListener('click', () => selectTab(link.dataset.install)));
document.querySelectorAll('[data-setup]').forEach(button => button.addEventListener('click', () => {
  selectTab(button.dataset.setup, true);
  $('#setup-feedback').textContent = button.dataset.setup === 'pc' ? 'Computer Install: download the IPA, then sign using your trusted desktop tool.' : 'Direct Install requires a matching signed build and a fresh certificate report. If unavailable, you still need a separate signing setup.';
}));
try {
  let saved = localStorage.getItem('sofutest-last-method'); if (['ashell', 'ish'].includes(saved)) saved = 'terminal';
  if (Object.hasOwn(methodNames, saved)) {
    $('#setup-resume').hidden = false; $('#resume-description').textContent = `Last selected: ${methodNames[saved]}`;
    $('#resume-setup').addEventListener('click', () => selectTab(saved, true));
  }
} catch {}
const themes = ['auto', 'light', 'dark']; let theme = 'auto';
try { const saved = localStorage.getItem('sofutest-theme'); if (themes.includes(saved)) theme = saved; } catch {}
function applyTheme() { if (theme === 'auto') delete document.documentElement.dataset.theme; else document.documentElement.dataset.theme = theme; $('#theme-toggle').textContent = `Theme: ${theme[0].toUpperCase()}${theme.slice(1)}`; }
applyTheme(); $('#theme-toggle').addEventListener('click', () => { theme = themes[(themes.indexOf(theme) + 1) % themes.length]; applyTheme(); try { localStorage.setItem('sofutest-theme', theme); } catch {} });
document.querySelectorAll('[data-copy]').forEach(button => button.addEventListener('click', async () => {
  const code = document.getElementById(button.dataset.copy); if (!code) return;
  const copied = await P.copy(code.textContent);
  if (!copied) { const selection = window.getSelection(); if (selection) { const range = document.createRange(); range.selectNodeContents(code); selection.removeAllRanges(); selection.addRange(range); } }
  notify(copied ? 'Command copied. Review scripts before running them.' : 'Select and copy the highlighted command manually.');
}));
let statusBusy = false;
async function loadStatus() {
  if (statusBusy) return; statusBusy = true; $('#refresh-status').disabled = true;
  $('#ipa-download').href = 'https://github.com/iyanmahbub/SofuTest/releases/latest'; $('#ipa-download').textContent = 'View latest release';
  $('#ota-install').removeAttribute('href'); $('#ota-install').setAttribute('aria-disabled', 'true');
  const [releaseResult, feedResult, manifestResult] = await Promise.allSettled([
    P.request('https://api.github.com/repos/iyanmahbub/SofuTest/releases/latest'), P.request('./cert-status.json'), P.request('./manifest.plist', 'text')
  ]);
  const feed = feedResult.status === 'fulfilled' ? feedResult.value : null;
  const health = P.health(feed); const name = typeof feed?.certificate === 'string' ? feed.certificate : 'Not published';
  $('#certificate-name').textContent = name; $('#cert-badge').textContent = health.label; $('#cert-detail').textContent = health.detail;
  document.querySelectorAll('[data-cert-name]').forEach(node => { node.textContent = name; });
  document.querySelectorAll('[data-cert-health]').forEach(node => { node.textContent = health.label; });
  if (releaseResult.status === 'fulfilled' && releaseResult.value?.tag_name) {
    const release = releaseResult.value; $('#release-badge').textContent = release.tag_name;
    const assets = Array.isArray(release.assets) ? release.assets : [];
    const candidates = assets.filter(asset => typeof asset.name === 'string' && /\.ipa$/i.test(asset.name) && P.releaseAsset(asset.browser_download_url));
    const ipa = candidates.find(asset => !/(?:^|[-_])signed(?:[._-]|$)/i.test(asset.name)) || candidates[0];
    if (ipa) { $('#ipa-download').href = ipa.browser_download_url; $('#ipa-download').textContent = `Download IPA · ${release.tag_name}`; }
    else { $('#ipa-download').href = 'https://github.com/iyanmahbub/SofuTest/releases/latest'; $('#ipa-download').textContent = 'View release · no IPA asset found'; }
    try {
      if (manifestResult.status !== 'fulfilled') throw new Error('The install manifest could not be loaded.');
      const reason = P.otaReadiness(release, P.manifestMetadata(manifestResult.value), feed);
      $('#ota-status').textContent = reason || 'Matching signed asset, manifest metadata and a fresh publisher OCSP report are available. Device eligibility and trust still apply.';
      if (!reason) { $('#ota-install').href = `itms-services://?action=download-manifest&url=${encodeURIComponent(new URL('./manifest.plist', location.href).href)}`; $('#ota-install').removeAttribute('aria-disabled'); }
    } catch (error) { $('#ota-status').textContent = `${error.message} Use the release download instead.`; }
  } else {
    const code = releaseResult.status === 'rejected' ? releaseResult.reason?.status : null;
    $('#release-badge').textContent = code === 404 ? 'No published release yet' : code === 403 || code === 429 ? 'GitHub rate limit · try later' : 'Release check unavailable';
    $('#ota-status').textContent = 'Could not confirm a current signed release. Check GitHub Releases or try again later.';
  }
  statusBusy = false; $('#refresh-status').disabled = false;
}
$('#refresh-status').addEventListener('click', loadStatus); loadStatus();
const checks = [...document.querySelectorAll('[data-walkthrough]')]; const checklistKey = 'sofutest-web-walkthrough-v1';
function saveChecks(persist = true) { $('#walkthrough-progress').textContent = `${checks.filter(check => check.checked).length} of ${checks.length} steps complete`; if (persist) try { localStorage.setItem(checklistKey, JSON.stringify(Object.fromEntries(checks.map(check => [check.dataset.walkthrough, check.checked])))); } catch {} }
try { const saved = JSON.parse(localStorage.getItem(checklistKey) || '{}'); checks.forEach(check => { check.checked = saved?.[check.dataset.walkthrough] === true; }); } catch {}
checks.forEach(check => check.addEventListener('change', () => saveChecks()));
$('#reset-walkthrough').addEventListener('click', () => { checks.forEach(check => { check.checked = false; }); saveChecks(); }); saveChecks(false);
let directoryEntries = []; let directoryBusy = false; let directoryWarnings = '';
function cell(text) { const td = document.createElement('td'); td.textContent = text; return td; }
function renderDirectory() {
  const query = $('#directory-search').value.trim().toLowerCase(); const filter = $('#directory-filter').value;
  const matches = directoryEntries.filter(entry => (filter === 'all' || filter === entry.type) && `${entry.name} ${entry.url} ${entry.publisher}`.toLowerCase().includes(query));
  const body = $('#directory-body'); body.replaceChildren();
  matches.forEach(entry => {
    const row = document.createElement('tr'); row.append(cell(entry.name), cell(entry.type === 'source' ? 'Repository' : 'App'));
    const publisher = cell(entry.publisher); const small = document.createElement('small'); small.textContent = entry.url; publisher.append(document.createElement('br'), small); row.append(publisher);
    const actions = document.createElement('td'); const copy = document.createElement('button'); copy.className = 'copy-button'; copy.textContent = 'Copy URL'; copy.setAttribute('aria-label', `Copy URL for ${entry.name}`);
    copy.addEventListener('click', async () => { if (await P.copy(entry.url)) notify('URL copied.'); else { small.tabIndex = -1; small.focus(); notify('Clipboard unavailable. Select the visible URL to copy it.'); } }); actions.append(copy);
    if (entry.source) { const link = document.createElement('a'); link.href = `sofutest://source?url=${encodeURIComponent(entry.source)}`; link.textContent = 'Add Source'; link.className = 'get-link'; link.setAttribute('aria-label', `Add source for ${entry.name}`); actions.append(link); }
    if (entry.type === 'app') { const link = document.createElement('a'); link.href = `./open.html?url=${encodeURIComponent(entry.url)}`; link.textContent = 'Open IPA link'; actions.append(link); }
    row.append(actions); body.append(row);
  });
  $('#directory-status').textContent = `${matches.length} of ${directoryEntries.length} entries. ${directoryWarnings}${!matches.length && directoryEntries.length ? ' Try another search.' : ''}`;
}
async function loadDirectory() {
  if (directoryBusy) return; directoryBusy = true; $('#reload-directory').disabled = true; $('#directory-status').textContent = 'Loading directory…';
  const results = await Promise.allSettled([P.request('./repos.json'), P.request('./app-repo.json')]); directoryEntries = []; const warnings = [];
  if (results[0].status === 'fulfilled' && Array.isArray(results[0].value)) {
    const seen = new Set();
    results[0].value.forEach(value => {
      const raw = typeof value === 'string' ? value : value?.url || value?.sourceURL; const url = P.httpsURL(raw);
      if (!url || seen.has(url.href)) return; seen.add(url.href);
      directoryEntries.push({ name: typeof value?.name === 'string' ? value.name : url.hostname, type: 'source', url: url.href, source: url.href, publisher: url.hostname });
    });
  } else warnings.push('Repository JSON unavailable or malformed.');
  if (results[1].status === 'fulfilled' && Array.isArray(results[1].value?.apps)) {
    const repo = results[1].value; const source = P.httpsURL(repo.sourceURL)?.href;
    repo.apps.forEach(app => {
      const url = P.httpsURL(app.downloadURL || app.versions?.[0]?.downloadURL); if (!url) return;
      directoryEntries.push({ name: String(app.name || 'Unnamed app'), type: 'app', url: url.href, source, publisher: String(app.developerName || repo.name || url.hostname) });
    });
  } else warnings.push('App JSON unavailable or malformed.');
  directoryWarnings = warnings.join(' '); renderDirectory(); directoryBusy = false; $('#reload-directory').disabled = false;
}
$('#directory-search').addEventListener('input', renderDirectory); $('#directory-filter').addEventListener('change', renderDirectory); $('#reload-directory').addEventListener('click', loadDirectory); loadDirectory();
$('#help-search').addEventListener('input', () => {
  const query = $('#help-search').value.trim().toLowerCase(); let count = 0;
  document.querySelectorAll('#help details').forEach(answer => { const visible = !query || answer.textContent.toLowerCase().includes(query); answer.hidden = !visible; if (visible) count++; answer.open = !!query && visible; });
  $('#help-results').textContent = query ? `${count} matching answers${count ? '' : '. Try another term or report an issue below.'}` : '';
});
const previewChoices = [...document.querySelectorAll('[data-preview]')]; const previewDevices = [...document.querySelectorAll('.preview-device')]; const tourButton = $('#walkthrough-play');
let tourTimer; let previewIndex = 0;
const captions = ['1 / 3 · Keep apps organized in the library.', '2 / 3 · Review signing options in the native app.', '3 / 3 · Follow your setup route. This illustration does not install anything.'];
function showPreview(index) { previewIndex = index; previewChoices.forEach((button, i) => { button.classList.toggle('active', i === index); button.setAttribute('aria-pressed', String(i === index)); }); previewDevices.forEach((device, i) => { device.hidden = i !== index; }); $('#walkthrough-caption').textContent = captions[index]; }
function stopTour() { clearInterval(tourTimer); tourTimer = null; tourButton.textContent = 'Play walkthrough'; tourButton.setAttribute('aria-pressed', 'false'); }
previewChoices.forEach((button, index) => button.addEventListener('click', () => { stopTour(); showPreview(index); }));
tourButton.addEventListener('click', () => { if (tourTimer) { stopTour(); return; } if (previewIndex === previewDevices.length - 1) showPreview(0); tourButton.textContent = 'Pause walkthrough'; tourButton.setAttribute('aria-pressed', 'true'); tourTimer = setInterval(() => { if (previewIndex >= previewDevices.length - 1) stopTour(); else showPreview(previewIndex + 1); }, 4500); });
document.addEventListener('visibilitychange', () => { if (document.hidden) stopTour(); });
window.matchMedia('(prefers-reduced-motion: reduce)').addEventListener('change', stopTour); showPreview(0);
