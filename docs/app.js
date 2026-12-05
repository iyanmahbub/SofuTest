'use strict';
const $ = (selector) => document.querySelector(selector);
const tabs = [...document.querySelectorAll('.tab-btn')];
function selectTab(name, focus = false) {
  if (!tabs.some(tab => tab.dataset.tab === name)) return;
  try { localStorage.setItem('sofutest-last-method', name); } catch {}
  tabs.forEach((tab) => {
    const active = tab.dataset.tab === name;
    tab.classList.toggle('active', active);
    tab.setAttribute('aria-selected', String(active));
    tab.tabIndex = active ? 0 : -1;
    const panel = document.getElementById(tab.getAttribute('aria-controls'));
    if (panel) { panel.hidden = !active; panel.classList.toggle('active', active); }
    if (active && focus) tab.focus();
  });
}
tabs.forEach((tab, index) => {
  tab.addEventListener('click', () => selectTab(tab.dataset.tab));
  tab.addEventListener('keydown', (event) => {
    let next;
    if (['ArrowRight', 'ArrowDown'].includes(event.key)) next = (index + 1) % tabs.length;
    if (['ArrowLeft', 'ArrowUp'].includes(event.key)) next = (index + tabs.length - 1) % tabs.length;
    if (event.key === 'Home') next = 0;
    if (event.key === 'End') next = tabs.length - 1;
    if (next !== undefined) { event.preventDefault(); selectTab(tabs[next].dataset.tab, true); }
  });
});
function handleHash() { const name = location.hash.replace('#panel-', ''); if (tabs.some(t => t.dataset.tab === name)) selectTab(name); }
window.addEventListener('hashchange', handleHash); handleHash();
document.querySelectorAll('[data-install]').forEach(link => link.addEventListener('click', () => selectTab(link.dataset.install)));
const themes = ['auto', 'light', 'dark'];
let theme = 'auto';
try { const saved = localStorage.getItem('sofutest-theme'); if (themes.includes(saved)) theme = saved; } catch { /* Storage may be unavailable in private mode. */ }
function applyTheme() {
  if (theme === 'auto') delete document.documentElement.dataset.theme; else document.documentElement.dataset.theme = theme;
  const toggle = $('#theme-toggle'); if (toggle) toggle.textContent = `Theme: ${theme[0].toUpperCase()}${theme.slice(1)}`;
}
applyTheme();
$('#theme-toggle')?.addEventListener('click', () => { theme = themes[(themes.indexOf(theme) + 1) % themes.length]; applyTheme(); try { localStorage.setItem('sofutest-theme', theme); } catch {} });
let category = 'all';
function filterTools() {
  const query = ($('#tool-search')?.value || '').trim().toLowerCase(); let count = 0;
  document.querySelectorAll('.tool-card').forEach(card => { const show = (category === 'all' || card.dataset.category === category) && card.textContent.toLowerCase().includes(query); card.hidden = !show; if (show) count++; });
  if ($('#empty-state')) $('#empty-state').hidden = count !== 0;
  if ($('#search-results')) $('#search-results').textContent = `${count} tools found`;
}
document.querySelectorAll('.filter').forEach(button => button.addEventListener('click', () => {
  category = button.dataset.filter;
  document.querySelectorAll('.filter').forEach(item => { item.classList.toggle('active', item === button); item.setAttribute('aria-pressed', String(item === button)); }); filterTools();
}));
$('#tool-search')?.addEventListener('input', filterTools);
let toastTimer;
function notify(message) { const toast = $('#toast'); if (!toast) return; toast.textContent = message; toast.hidden = false; clearTimeout(toastTimer); toastTimer = setTimeout(() => { toast.hidden = true; }, 4500); }
document.querySelectorAll('[data-copy]').forEach(button => button.addEventListener('click', async () => {
  const code = document.getElementById(button.dataset.copy);
  if (!code) return;
  try {
    if (!navigator.clipboard) throw new Error('Clipboard unavailable');
    await navigator.clipboard.writeText(code.textContent);
    notify('Command copied. Review scripts before running them.');
  } catch {
    const selection = window.getSelection();
    if (selection) { const range = document.createRange(); range.selectNodeContents(code); selection.removeAllRanges(); selection.addRange(range); }
    notify('Select and copy the highlighted command manually.');
  }
}));
async function getJSON(url) { const response = await fetch(url, { signal: AbortSignal.timeout(12000), cache: 'no-cache' }); if (!response.ok) throw new Error(`HTTP ${response.status}`); return response.json(); }
function safeAssetURL(value) { try { const url = new URL(value); return url.protocol === 'https:' && url.hostname === 'github.com' && url.pathname.startsWith('/iyanmahbub/SofuTest/releases/download/'); } catch { return false; } }
async function loadRelease() {
  try {
    const release = await getJSON('https://api.github.com/repos/iyanmahbub/SofuTest/releases/latest');
    if (!release.tag_name) throw new Error('No release');
    if ($('#release-badge')) $('#release-badge').textContent = release.tag_name;
    const assets = Array.isArray(release.assets) ? release.assets : [];
    const ipa = assets.find(asset => /\.ipa$/i.test(asset.name) && !/signed/i.test(asset.name)) || assets.find(asset => /\.ipa$/i.test(asset.name));
    if (ipa && safeAssetURL(ipa.browser_download_url) && $('#ipa-download')) { $('#ipa-download').href = ipa.browser_download_url; $('#ipa-download').textContent = 'Download latest IPA ↗'; }
    // The manifest names this exact asset; do not enable OTA for an arbitrary IPA.
    const signed = assets.find(asset => asset.name === 'SofuTest-Signed.ipa' && safeAssetURL(asset.browser_download_url));
    if ($('#ota-status')) $('#ota-status').textContent = signed ? 'Signed release asset found. Certificate validity is not verified by this website.' : 'No matching signed build in the latest release. Please use Download IPA.';
    if (signed && $('#ota-install')) { const manifest = new URL('./manifest.plist', location.href); $('#ota-install').href = `itms-services://?action=download-manifest&url=${encodeURIComponent(manifest.href)}`; $('#ota-install').removeAttribute('aria-disabled'); }
  } catch {
    if ($('#release-badge')) $('#release-badge').textContent = 'Check releases ↗';
    if ($('#ota-status')) $('#ota-status').textContent = 'Could not verify signed build availability. Check GitHub Releases or use Download IPA.';
  }
}
async function loadCertificate() {
  try {
    const data = await getJSON('./cert-status.json');
    // A feed report is not a live OCSP or device trust check.
    if ($('#cert-badge')) { $('#cert-badge').textContent = 'Not independently verified'; $('#cert-badge').title = `Feed report: ${String(data.status || 'Unknown')}. Reported: ${String(data.updatedAt || 'Unknown')}. Not a live trust check.`; }
  } catch { if ($('#cert-badge')) $('#cert-badge').textContent = 'Status unavailable'; }
}
loadRelease(); loadCertificate();

// Keep installation recommendations explicit: never imply an unsigned file installs itself.
document.querySelectorAll('[data-setup]').forEach(button => button.addEventListener('click', () => {
  const method = button.dataset.setup;
  document.querySelectorAll('[data-setup]').forEach(choice => {
    choice.classList.toggle('selected', choice === button);
    choice.setAttribute('aria-pressed', String(choice === button));
  });
  selectTab(method);
  const feedback = $('#setup-feedback');
  if (feedback) feedback.textContent = method === 'pc'
    ? 'Recommended: download the IPA, then follow your computer’s sideloading tool instructions below.'
    : 'Direct install depends on an available signed build. If unavailable, a-Shell only downloads the IPA; it does not bypass signing.';
  const panel = $(`#panel-${method}`);
  panel?.focus({ preventScroll: true });
  $('#install-instructions')?.scrollIntoView({ behavior: matchMedia('(prefers-reduced-motion: reduce)').matches ? 'instant' : 'smooth', block: 'start' });
}));

// Remember the method only, never a private download URL or signing credential.
const methodNames = { pc: 'Desktop Install', direct: 'Direct Install', ashell: 'a-Shell Download', ish: 'iSH Download' };
try {
  const lastMethod = localStorage.getItem('sofutest-last-method');
  if (Object.hasOwn(methodNames, lastMethod) && document.getElementById('setup-resume')) {
    document.getElementById('setup-resume').hidden = false;
    document.getElementById('resume-description').textContent = `Last selected: ${methodNames[lastMethod]}. Continue the instructions or choose another method above.`;
    document.getElementById('resume-setup').addEventListener('click', () => {
      selectTab(lastMethod, true);
      document.getElementById('install-instructions').scrollIntoView({ block: 'start' });
    });
  }
} catch { /* Setup still works when browser storage is disabled. */ }
const helpSearch = document.getElementById('help-search');
helpSearch?.addEventListener('input', () => {
  const query = helpSearch.value.trim().toLowerCase();
  const answers = [...document.querySelectorAll('#help details')];
  let matches = 0;
  answers.forEach(answer => {
    const visible = !query || answer.textContent.toLowerCase().includes(query);
    answer.hidden = !visible;
    if (visible) matches++;
    if (query) answer.open = visible;
    else answer.open = false;
  });
  document.getElementById('help-results').textContent = query
    ? (matches ? `${matches} matching answers` : 'No matching answer. Try “install” or report an issue using the support link below.')
    : '';
});

const preview = document.querySelector('.glass-showcase');
const motionButton = document.getElementById('preview-motion');
if (preview && motionButton) {
  const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');
  let manualPause = false;
  function syncPreviewMotion() {
    const paused = manualPause || reducedMotion.matches;
    preview.classList.toggle('preview-paused', paused);
    motionButton.textContent = paused ? 'Play animation' : 'Pause animation';
    motionButton.setAttribute('aria-pressed', String(paused));
    motionButton.hidden = reducedMotion.matches;
  }
  motionButton.addEventListener('click', () => { manualPause = !manualPause; syncPreviewMotion(); });
  reducedMotion.addEventListener('change', syncPreviewMotion);
  syncPreviewMotion();
}

// User-controlled illustrated tour: no autoplay or simulated device operation.
const previewChoices = [...document.querySelectorAll('[data-preview]')];
const previewDevices = [...document.querySelectorAll('.preview-device')];
const tourButton = document.getElementById('walkthrough-play');
let tourTimer;
let previewIndex = 0;
const tourCaptions = [
  '1 / 3 · Keep your apps organized in the library.',
  '2 / 3 · Review your certificate and signing options in the native app.',
  '3 / 3 · Follow a clear setup path. This illustration does not install anything.'
];
function showPreview(index) {
  previewIndex = index;
  previewChoices.forEach((button, i) => {
    button.classList.toggle('active', i === index);
    button.setAttribute('aria-pressed', String(i === index));
  });
  previewDevices.forEach((device, i) => { device.hidden = i !== index; });
  const caption = document.getElementById('walkthrough-caption');
  if (caption) caption.textContent = tourCaptions[index];
}
function stopTour() {
  clearInterval(tourTimer); tourTimer = undefined;
  if (tourButton) { tourButton.textContent = 'Play walkthrough'; tourButton.setAttribute('aria-pressed', 'false'); }
}
previewChoices.forEach((button, index) => button.addEventListener('click', () => { stopTour(); showPreview(index); }));
tourButton?.addEventListener('click', () => {
  if (tourTimer) { stopTour(); return; }
  if (previewIndex === previewDevices.length - 1) showPreview(0);
  tourButton.textContent = 'Pause walkthrough'; tourButton.setAttribute('aria-pressed', 'true');
  tourTimer = setInterval(() => {
    if (previewIndex >= previewDevices.length - 1) { stopTour(); return; }
    showPreview(previewIndex + 1);
  }, 4500);
});
document.addEventListener('visibilitychange', () => { if (document.hidden) stopTour(); });
if (previewChoices.length) showPreview(0);
