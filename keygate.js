const keyInput = document.querySelector('#accessKey');
const keyForm = document.querySelector('#keyForm');
const keyStatus = document.querySelector('#keyStatus');
const verifyButton = document.querySelector('#verifyKey');
const keyShape = /^[A-Z0-9]{4}(?:-[A-Z0-9]{4}){3}-[A-Z0-9]{2}$/;
const keyHashes = window.CHIEF_PI_ACCESS_KEY_HASHES || [];

function reportKey(message, kind = 'error') {
  keyStatus.textContent = message;
  keyStatus.className = `auth-status ${kind}`;
  keyStatus.hidden = false;
}

async function sha256(value) {
  const bytes = new TextEncoder().encode(value);
  const digest = await crypto.subtle.digest('SHA-256', bytes);
  return Array.from(new Uint8Array(digest), (byte) => byte.toString(16).padStart(2, '0')).join('');
}

document.querySelector('#getKey').href = window.CHIEF_PI_GET_KEY_URL || 'https://t.me/ChiefPiSupport';

if (keyHashes.includes(localStorage.getItem('chiefPiAccess'))) window.location.replace('index.html');

keyForm.addEventListener('submit', async (event) => {
  event.preventDefault();
  verifyButton.disabled = true;
  keyStatus.hidden = true;
  const key = keyInput.value.trim().toUpperCase();

  if (!keyShape.test(key)) {
    reportKey('Key is not valid. Check the 4-4-4-4-2 format and try again.');
    verifyButton.disabled = false;
    return;
  }
  if (!keyHashes.length) {
    reportKey('Key access is not set up yet. Please contact support.', 'info');
    verifyButton.disabled = false;
    return;
  }

  try {
    const submittedHash = await sha256(key);
    if (!keyHashes.includes(submittedHash)) {
      reportKey('Key is not valid. Please check it and try again.');
      keyInput.select();
      return;
    }
    localStorage.setItem('chiefPiAccess', submittedHash);
    window.location.replace('index.html');
  } catch {
    reportKey('Key checking needs a secure HTTPS connection. Open the website address and try again.');
  } finally {
    verifyButton.disabled = false;
  }
});
