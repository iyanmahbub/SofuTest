'use strict';
const checks = [...document.querySelectorAll('[data-check]')];
const storageKey = 'sofutest-setup-checklist-v1';
function updateProgress() {
  document.getElementById('checklist-progress').textContent = `${checks.filter(c => c.checked).length} of ${checks.length} steps complete`;
}
try {
  const saved = JSON.parse(localStorage.getItem(storageKey) || '{}');
  checks.forEach(check => { check.checked = saved?.[check.dataset.check] === true; });
} catch { /* The checklist remains usable without local storage. */ }
checks.forEach(check => check.addEventListener('change', () => {
  updateProgress();
  try { localStorage.setItem(storageKey, JSON.stringify(Object.fromEntries(checks.map(c => [c.dataset.check, c.checked])))); } catch {}
}));
document.getElementById('reset-checklist').addEventListener('click', () => {
  checks.forEach(check => { check.checked = false; });
  try { localStorage.removeItem(storageKey); } catch {}
  updateProgress();
});
updateProgress();
const form = document.getElementById('handoff-form');
const openLink = document.getElementById('handoff-open');
const message = document.getElementById('handoff-message');
function clearLink() { openLink.hidden = true; openLink.removeAttribute('href'); message.textContent = ''; }
form.addEventListener('input', clearLink);
form.addEventListener('change', clearLink);
form.addEventListener('submit', event => {
  event.preventDefault(); clearLink();
  try {
    const url = new URL(document.getElementById('handoff-url').value.trim());
    if (url.protocol !== 'https:' || url.username || url.password || !url.hostname.includes('.')) throw new Error('Use a public HTTPS URL without a username or password.');
    const action = document.getElementById('handoff-type').value;
    if (!['install', 'source'].includes(action)) throw new Error('Choose an IPA or source link.');
    openLink.href = `sofutest://${action}?url=${encodeURIComponent(url.href)}`;
    openLink.hidden = false;
    message.textContent = `Ready to open ${url.hostname} in the installed app. Review this publisher before continuing.`;
  } catch (error) { message.textContent = error.message || 'Enter a valid HTTPS URL.'; }
});
