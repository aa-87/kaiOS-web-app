/* Desktop enhancement. Phone downloads use ordinary HTML links. */
(function () {
  'use strict';
  var form = document.getElementById('upload');
  if (!form) return;
  var picker = document.getElementById('pick'), output = document.getElementById('progress');
  var button = form.getElementsByTagName('button')[0], busy = false;
  form.addEventListener('submit', function (event) {
    event.preventDefault();
    if (busy || !picker.files || !picker.files.length) return;
    var files = [], index = 0, failures = 0, errors = [], i;
    for (i = 0; i < picker.files.length; i++) files.push(picker.files[i]);
    busy = true; button.disabled = true; picker.disabled = true;
    function next() {
      if (index === files.length) {
        busy = false; button.disabled = false; picker.disabled = false;
        output.textContent = (files.length - failures) + ' uploaded; ' + failures + ' failed.';
        if (!failures) { output.textContent += ' Updating your library…'; window.setTimeout(function () { window.location.href = '/desktop'; }, 700); }
        else { output.textContent += ' ' + errors.join(' | ') + ' Refresh to see successful uploads.'; }
        return;
      }
      var file = files[index++], xhr;
      var bytes = encodeURIComponent(file.name).replace(/%[0-9A-F]{2}/g, 'x').length;
      if (bytes > 255 || /^[. ]| $|[\x00-\x1f\x7f$\/\\]/.test(file.name) || !file.size || file.size > 100000000) {
        failures++; errors.push(file.name + ': invalid name or size (100 MB maximum)'); window.setTimeout(next, 0); return;
      }
      xhr = new XMLHttpRequest();
      xhr.open('POST', '/upload?name=' + encodeURIComponent(file.name), true);
      xhr.setRequestHeader('Content-Type', 'application/octet-stream');
      xhr.setRequestHeader('X-Kai-Csrf', document.getElementById('csrf').value);
      xhr.timeout = 900000;
      if (xhr.upload) xhr.upload.onprogress = function (e) {
        if (e.lengthComputable) output.textContent = index + '/' + files.length + ' — ' + Math.floor(e.loaded * 100 / e.total) + '%';
      };
      xhr.onload = function () { if (xhr.status !== 201) { failures++; errors.push(file.name + ': ' + xhr.status + ' ' + xhr.responseText.slice(0, 140)); } next(); };
      xhr.onerror = xhr.ontimeout = xhr.onabort = function () { failures++; errors.push(file.name + ': connection interrupted'); next(); };
      output.textContent = 'Uploading ' + index + '/' + files.length;
      xhr.send(file);
    }
    next();
  });
}());
