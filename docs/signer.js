'use strict';
const form = document.getElementById('signer-form');
const mode = document.getElementById('signing-mode');
const output = document.getElementById('file-review');
const share = document.getElementById('share-ipa');
function resetReview() { output.hidden = true; output.textContent = ''; share.hidden = true; }
function updateMode() {
  const personal = mode.value === 'personal';
  document.getElementById('personal-certificate').hidden = !personal;
  document.getElementById('personal-certificate').disabled = !personal;
  document.getElementById('public-certificate').hidden = personal;
  document.getElementById('p12-file').required = personal;
  document.getElementById('prov-file').required = personal;
  resetReview();
}
mode.addEventListener('change', updateMode); form.addEventListener('input', resetReview);
form.addEventListener('reset', () => { setTimeout(updateMode, 0); });
let reviewGeneration = 0;
form.addEventListener('change', () => { reviewGeneration++; });
form.addEventListener('reset', () => { reviewGeneration++; });
form.addEventListener('submit', async event => {
  event.preventDefault(); resetReview(); const generation = ++reviewGeneration;
  const ipa = document.getElementById('ipa-file').files[0]; if (!ipa) return;
  const lines = [];
  try {
    if (!/\.ipa$/i.test(ipa.name)) throw new Error('Choose an .ipa file.');
    const bytes = new Uint8Array(await ipa.slice(0, 4).arrayBuffer());
    if (bytes.join(',') !== '80,75,3,4') throw new Error('The IPA does not start with the expected ZIP header.');
    lines.push(`IPA: ${ipa.name} (${(ipa.size / 1048576).toFixed(1)} MB)`, 'ZIP header found. Payload structure, signatures and entitlements have not been verified.');
    if (mode.value === 'personal') {
      const p12 = document.getElementById('p12-file').files[0]; const profile = document.getElementById('prov-file').files[0];
      if (!p12 || !profile || !/\.p12$/i.test(p12.name) || !/\.mobileprovision$/i.test(profile.name)) throw new Error('Select a .p12 and a .mobileprovision file.');
      if (profile.size > 5 * 1024 * 1024 || p12.size > 5 * 1024 * 1024) throw new Error('Signing files are limited to 5 MB each for this local review.');
      lines.push(`Certificate: ${p12.name} (not decrypted or verified)`, `Profile: ${profile.name}`);
      const raw = new TextDecoder().decode(await profile.arrayBuffer()); const start = raw.indexOf('<?xml'); const end = raw.indexOf('</plist>', start);
      if (start < 0 || end < start) throw new Error('No XML provisioning metadata found. Review this profile in the native app.');
      const document = new DOMParser().parseFromString(raw.slice(start, end + 8), 'application/xml');
      if (document.querySelector('parsererror')) throw new Error('Profile XML could not be read.');
      for (const key of document.querySelectorAll('key')) {
        if (['Name', 'ExpirationDate', 'TeamName'].includes(key.textContent)) lines.push(`${key.textContent}: ${key.nextElementSibling?.textContent || 'Unknown'}`);
      }
      lines.push('The certificate/profile match, trust chain, device eligibility and revocation status are NOT verified.');
    }
    lines.push('No signed output was created. Continue in the native app.');
    if (generation === reviewGeneration) share.hidden = !(navigator.canShare && navigator.canShare({ files: [ipa] }));
  } catch (error) { lines.push(error.message); }
  if (generation !== reviewGeneration) return;
  output.textContent = lines.join('\n'); output.hidden = false;
});
share.addEventListener('click', async () => {
  const ipa = document.getElementById('ipa-file').files[0]; if (!ipa) return;
  try { await navigator.share({ files: [ipa], title: 'IPA for native signing' }); }
  catch (error) { if (error.name !== 'AbortError') { output.hidden = false; output.textContent = 'This browser could not share the IPA. Import it from Files in the native app.'; } }
});
window.SofuPortal.request('./cert-status.json').then(data => {
  const health = window.SofuPortal.health(data);
  document.getElementById('public-cert-status').textContent = `${data.certificate || 'No published certificate'} · ${health.label}. ${health.detail}`;
}).catch(() => { document.getElementById('public-cert-status').textContent = 'Certificate report unavailable. No validity claim can be made.'; });
updateMode();
