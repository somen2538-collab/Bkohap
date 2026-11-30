document.querySelector('#signOut').addEventListener('click', () => {
  localStorage.removeItem('chiefPiAccess');
  window.location.replace('/login.html');
});
