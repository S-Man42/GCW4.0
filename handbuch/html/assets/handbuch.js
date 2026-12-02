/* GC Wizard Handbuch: Theme-Schalter, Code auf-/einklappen, Kopieren, Bild groß, mobiles Menü. */
(function () {
  'use strict';
  var KEY = 'gcw-handbuch-theme';
  var root = document.documentElement;

  function stored() {
    try { return localStorage.getItem(KEY) === 'light' ? 'light' : 'dark'; }  // dark is the default
    catch (e) { return 'dark'; }
  }
  function apply(choice) {
    root.setAttribute('data-theme', choice === 'light' ? 'light' : 'dark');
    var buttons = document.querySelectorAll('[data-theme-choice]');
    for (var i = 0; i < buttons.length; i++) {
      buttons[i].setAttribute('aria-pressed', String(buttons[i].getAttribute('data-theme-choice') === choice));
    }
  }
  apply(stored());
  document.addEventListener('click', function (ev) {
    var b = ev.target.closest && ev.target.closest('[data-theme-choice]');
    if (!b) { return; }
    var choice = b.getAttribute('data-theme-choice');
    try {
      localStorage.setItem(KEY, choice === 'light' ? 'light' : 'dark');
    } catch (e) { /* storage blocked: choice only applies to this page */ }
    apply(choice);
  });

  function setAll(open) {
    var all = document.querySelectorAll('details.code');
    for (var i = 0; i < all.length; i++) { all[i].open = open; }
  }
  var o = document.getElementById('code-open'), c = document.getElementById('code-close');
  if (o) { o.addEventListener('click', function () { setAll(true); }); }
  if (c) { c.addEventListener('click', function () { setAll(false); }); }

  document.addEventListener('click', function (ev) {
    var b = ev.target.closest && ev.target.closest('.code-copy');
    if (!b) { return; }
    var code = b.parentNode.querySelector('code');
    if (!code || !navigator.clipboard) { return; }
    navigator.clipboard.writeText(code.textContent).then(function () {
      b.textContent = 'Kopiert';
      setTimeout(function () { b.textContent = 'Kopieren'; }, 1500);
    });
  });

  // Anker in eingeklapptem Code gibt es nicht; Links auf Überschriften funktionieren ohne Zutun.

  var box = document.getElementById('lightbox');
  if (box && typeof box.showModal === 'function') {
    document.addEventListener('click', function (ev) {
      var a = ev.target.closest && ev.target.closest('a.zoom');
      if (!a) { return; }
      ev.preventDefault();
      var img = a.querySelector('img');
      var root = document.documentElement, t = root.getAttribute('data-theme');
      var dark = t === 'dark' || (!t && window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches);
      box.querySelector('img').src = (dark && a.getAttribute('data-dark')) || a.getAttribute('href');
      box.querySelector('img').alt = img ? img.alt : '';
      box.querySelector('p').textContent = a.getAttribute('data-caption') || '';
      box.showModal();
    });
    box.addEventListener('click', function (ev) { if (ev.target === box || ev.target.tagName === 'IMG') { box.close(); } });
    var cl = document.getElementById('lightbox-close');
    if (cl) { cl.addEventListener('click', function () { box.close(); }); }
  }

  var menu = document.getElementById('menu-btn');
  if (menu) {
    menu.addEventListener('click', function () {
      var open = document.body.classList.toggle('menu-open');
      menu.setAttribute('aria-expanded', String(open));
    });
    document.getElementById('sidebar').addEventListener('click', function (ev) {
      if (ev.target.tagName === 'A') { document.body.classList.remove('menu-open'); menu.setAttribute('aria-expanded', 'false'); }
    });
  }
  document.addEventListener('keydown', function (ev) {
    if (ev.key === 'Escape' && document.body.classList.contains('menu-open')) {
      document.body.classList.remove('menu-open');
      if (menu) { menu.setAttribute('aria-expanded', 'false'); }
    }
  });
})();
