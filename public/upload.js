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
    var files = [], index = 0, failures = 0, i;
    for (i = 0; i < picker.files.length; i++) files.push(picker.files[i]);
    busy = true; button.disabled = true; picker.disabled = true;
    function next() {
      if (index === files.length) {
        busy = false; button.disabled = false; picker.disabled = false;
        output.textContent = (files.length - failures) + ' uploaded; ' + failures + ' failed.';
        if (!failures) { output.textContent += ' Updating your library…'; window.setTimeout(function () { window.location.href = '/desktop'; }, 700); }
        else { output.textContent += ' Refresh to see successful uploads.'; }
        return;
      }
      var file = files[index++], xhr;
      if (!/^[A-Za-z0-9][A-Za-z0-9 ._()-]{0,99}$/.test(file.name) || / $/.test(file.name) || !file.size || file.size > 10485760) {
        failures++; window.setTimeout(next, 0); return;
      }
      xhr = new XMLHttpRequest();
      xhr.open('POST', '/upload?name=' + encodeURIComponent(file.name), true);
      xhr.setRequestHeader('Content-Type', 'application/octet-stream');
      xhr.setRequestHeader('X-Kai-Csrf', document.getElementById('csrf').value);
      xhr.timeout = 120000;
      if (xhr.upload) xhr.upload.onprogress = function (e) {
        if (e.lengthComputable) output.textContent = index + '/' + files.length + ' — ' + Math.floor(e.loaded * 100 / e.total) + '%';
      };
      xhr.onload = function () { if (xhr.status !== 201) failures++; next(); };
      xhr.onerror = xhr.ontimeout = xhr.onabort = function () { failures++; next(); };
      output.textContent = 'Uploading ' + index + '/' + files.length;
      xhr.send(file);
    }
    next();
  });
}());
