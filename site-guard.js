const currentAccessHash = localStorage.getItem('chiefPiAccess');
const allowedAccessHashes = window.CHIEF_PI_ACCESS_KEY_HASHES || [];
if (!currentAccessHash || !allowedAccessHashes.includes(currentAccessHash)) {
  window.location.replace('/login.html');
}
