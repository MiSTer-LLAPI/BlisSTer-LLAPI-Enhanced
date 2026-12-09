(function () {
  'use strict';
  function init() {
    var root = document.getElementById('controller-lab-guide');
    if (!root || root.dataset.ready === 'yes') return;
    var select = root.querySelector('#cl-language');
    var label = root.querySelector('label[for="cl-language"]');
    var status = root.querySelector('.cl-status');
    var panels = Array.prototype.slice.call(root.querySelectorAll('.cl-language-panel'));
    if (!select || !panels.length) return;
    var supported = panels.map(function (p) { return p.dataset.language; });
    var preferred = 'en';
    try { preferred = localStorage.getItem('um-tutorial-language') || 'en'; } catch (e) {}
    function normalize(value) {
      if (value === 'jp') value = 'ja';
      return supported.indexOf(value) !== -1 ? value : 'en';
    }
    function fromURL() {
      try {
        var q = new URL(window.location.href).searchParams.get('guide_lang');
        if (q) return normalize(q);
      } catch (e) {}
      var match = window.location.hash.match(/^#cl-(en|pt|es|fr|de|it|ja)-/);
      return match ? match[1] : normalize(preferred);
    }
    function show(language, save) {
      language = normalize(language);
      var current = null;
      panels.forEach(function (panel) {
        var active = panel.dataset.language === language;
        panel.hidden = !active;
        panel.open = active;
        if (active) current = panel;
      });
      select.value = language;
      root.setAttribute('lang', language === 'pt' ? 'pt-PT' : language);
      label.textContent = current.dataset.languageLabel;
      status.textContent = current.dataset.languageName;
      preferred = language;
      if (save) {
        try { localStorage.setItem('um-tutorial-language', language); } catch (e) {}
        try {
          var url = new URL(window.location.href);
          url.searchParams.set('guide_lang', language);
          url.hash = url.hash.replace(/^#cl-(en|pt|es|fr|de|it|ja)-/, '#cl-' + language + '-');
          history.replaceState(null, '', url.href);
        } catch (e) {}
      }
      if (document.documentElement.dataset.clStandalone === 'yes') {
        document.documentElement.lang = language === 'pt' ? 'pt-PT' : language;
        document.title = current.dataset.pageTitle;
        var heading = document.getElementById('cl-document-title');
        if (heading) heading.textContent = current.dataset.pageTitle;
      }
    }
    root.dataset.ready = 'yes';
    root.classList.add('cl-ready');
    select.disabled = false;
    show(fromURL(), false);
    select.addEventListener('change', function () { show(select.value, true); });
    window.addEventListener('popstate', function () { show(fromURL(), false); });
    window.addEventListener('hashchange', function () { show(fromURL(), false); });
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init, {once:true});
  else init();
})();
