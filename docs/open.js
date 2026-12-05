'use strict';
const params = new URLSearchParams(location.search);
const raw = params.get('url');
const status = document.getElementById('relay-status');
const button = document.getElementById('open-btn');
const target = raw && window.SofuPortal.httpsURL(raw);
if (raw && target) {
  const deepLink = `sofutest://install?url=${encodeURIComponent(target.href)}`;
  button.href = deepLink;
  status.textContent = 'Requesting SofuTest. If it does not open, tap the button below.';
  const label = document.getElementById('relay-target'); label.hidden = false; label.textContent = target.href;
  // Never interpolate or navigate to the supplied URL directly. Only a validated,
  // encoded argument is handed to the app's fixed install action.
  location.href = deepLink;
} else if (raw) {
  status.textContent = 'Invalid link. Use an HTTPS URL without a username or password.';
  button.removeAttribute('href'); button.setAttribute('aria-disabled', 'true');
} else { status.textContent = 'No IPA link supplied. Open SofuTest manually or return to the install guide.'; }
