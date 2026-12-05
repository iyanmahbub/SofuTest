document.querySelectorAll('.tab-btn').forEach((btn) => {
  btn.addEventListener('click', () => {
    document.querySelectorAll('.tab-btn').forEach((b) => b.classList.remove('active'));
    document.querySelectorAll('.panel').forEach((p) => p.classList.remove('active'));
    btn.classList.add('active');
    const target = document.getElementById(`panel-${btn.dataset.tab}`);
    if (target) target.classList.add('active');
  });
});

const copyBtn = document.getElementById('copy-cmd');
if (copyBtn) {
  copyBtn.addEventListener('click', async () => {
    await navigator.clipboard.writeText('curl -fsSL https://iyanmahbub.github.io/SofuTest/install.sh | sh');
    copyBtn.textContent = 'Copied';
    setTimeout(() => { copyBtn.textContent = 'Copy Command'; }, 1500);
  });
}

fetch('https://api.github.com/repos/iyanmahbub/SofuTest/releases/latest')
  .then((r) => r.json())
  .then((data) => {
    const badge = document.getElementById('release-badge');
    if (badge && data.tag_name) badge.textContent = data.tag_name;
    const ipa = (data.assets || []).find((a) => a.name && a.name.endsWith('.ipa'));
    const link = document.getElementById('ipa-download');
    if (link && ipa) link.href = ipa.browser_download_url;
  })
  .catch(() => {});

fetch('./cert-status.json')
  .then((r) => r.json())
  .then((data) => {
    const badge = document.getElementById('cert-badge');
    if (badge && data.status) badge.textContent = `Cert: ${data.status}`;
  })
  .catch(() => {
    const badge = document.getElementById('cert-badge');
    if (badge) badge.textContent = 'Cert: Ready';
  });
