if ('serviceWorker' in navigator) {
  navigator.serviceWorker.register('/sw.js').then(async registration => {
    const label = document.getElementById('offline');
    await navigator.serviceWorker.ready;
    label.textContent = 'App shell cached. Test a restart offline.';
    function update() {
      if (registration.waiting) label.textContent = 'Update available. Save, back up and close all Paperly windows to update.';
    }
    update();
    registration.addEventListener('updatefound', () =>
      registration.installing?.addEventListener('statechange', update));
  }).catch(() => document.getElementById('offline').textContent = 'Offline setup failed');
}
