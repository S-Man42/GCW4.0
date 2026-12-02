/* Ergänzungen zum UI-Handbuch-Skript (ADR-0035).
   Der Kopierknopf sitzt im Codekopf; das UI-Skript erwartet ihn im Codekörper.
   Hier wird deshalb nur für Buttons innerhalb eines code-Blocks kopiert. */
(function () {
  'use strict';
  document.addEventListener('click', function (ev) {
    var b = ev.target.closest && ev.target.closest('details.code .code-copy');
    if (!b || !navigator.clipboard) { return; }
    var block = b.closest('details.code');
    var code = block && block.querySelector('code');
    if (!code) { return; }
    navigator.clipboard.writeText(code.textContent).then(function () {
      var old = b.textContent;
      b.textContent = 'Kopiert';
      setTimeout(function () { b.textContent = old; }, 1500);
    });
  });
})();
