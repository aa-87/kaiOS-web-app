/* Owner dashboard only. No code is sent in a URL or polling response. */
(function () {
  'use strict';
  var status = document.getElementById('pair-status');
  if (!status) return;
  var area = document.getElementById('pair-code-area'), code = document.getElementById('pair-code');
  var idle = document.getElementById('pair-idle'), time = document.getElementById('pair-time');
  var count = document.getElementById('pair-count'), url = document.getElementById('phone-url');
  var seconds = Number(time.getAttribute('data-seconds')) || 0, state = status.getAttribute('data-state');
  var pending = false, stopped = false;
  url.textContent = window.location.protocol + '//' + window.location.host + '/phone';
  function render() {
    status.textContent = state === 'waiting' && seconds > 0 ? 'WAITING FOR PHONE' : state === 'connected' ? 'PHONE PAIRED' : state === 'busy' ? 'CHECKING' : 'READY TO PAIR';
    if (state !== 'waiting' || seconds <= 0) {
      area.hidden = true; idle.hidden = false;
      if (state !== 'busy') code.textContent = '';
    }
    var min = Math.floor(seconds / 60), sec = seconds % 60;
    time.textContent = 'Expires in ' + min + ':' + (sec < 10 ? '0' : '') + sec;
  }
  function poll() {
    if (pending || stopped) return;
    pending = true;
    var xhr = new XMLHttpRequest();
    xhr.open('GET', '/pair-state', true);
    xhr.timeout = 5000;
    xhr.onload = function () {
      pending = false;
      if (xhr.status === 401) { stopped = true; status.textContent = 'SIGN IN AGAIN'; return; }
      if (xhr.status !== 200) return;
      var m = /^(waiting|connected|idle|busy)\|(\d+)\|(\d+)$/.exec(xhr.responseText.trim());
      if (!m || m[1] === 'busy') return;
      state = m[1]; seconds = Math.min(300, Number(m[2]));
      count.textContent = m[3] + ' paired phone session' + (m[3] === '1' ? '' : 's');
      render();
    };
    xhr.onerror = xhr.ontimeout = xhr.onabort = function () { pending = false; };
    xhr.send();
  }
  render();
  window.setInterval(function () { if (seconds > 0) { seconds--; render(); } }, 1000);
  window.setInterval(poll, 3000);
  poll();
}());