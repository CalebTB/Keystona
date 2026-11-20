// Local preview shim for the Keystona motion boards.
// The boards were authored on a claude.ai design canvas, whose runtime replaces this file.
// This shim is enough to open any board in a browser: it fills {{holes}}, <sc-if>, <sc-for>,
// moves <helmet> styles into <head>, and lets the CSS animations play.
// Not used by the app. Reference only.
(function () {
  class DCLogic { constructor() { this.props = {}; this.state = {}; } setState(p) { this.state = Object.assign({}, this.state, p); } }
  window.DCLogic = DCLogic;
  const get = (scope, path) => {
    path = path.trim();
    if (path === 'true') return true;
    if (path === 'false') return false;
    if (/^-?\d+(\.\d+)?$/.test(path)) return Number(path);
    return path.split('.').reduce((o, k) => (o == null ? undefined : o[k]), scope);
  };
  const sub = (str, scope) => str.replace(/\{\{([^}]+)\}\}/g, (m, p) => { const v = get(scope, p); return v == null || typeof v === 'function' ? '' : v; });
  function walk(node, scope) {
    for (const ch of Array.from(node.childNodes)) {
      if (ch.nodeType === 3) { ch.textContent = sub(ch.textContent, scope); continue; }
      if (ch.nodeType !== 1) continue;
      const tag = ch.tagName.toLowerCase();
      if (tag === 'sc-if') { const v = get(scope, ch.getAttribute('value').replace(/[{}]/g, '')); if (!v) { ch.remove(); continue; } walk(ch, scope); ch.replaceWith(...ch.childNodes); continue; }
      if (tag === 'sc-for') {
        const list = get(scope, ch.getAttribute('list').replace(/[{}]/g, '')) || []; const as = ch.getAttribute('as'); const out = [];
        list.forEach((it, i) => { const c = ch.cloneNode(true); walk(c, Object.assign({}, scope, { [as]: it, $index: i })); out.push(...c.childNodes); });
        ch.replaceWith(...out); continue;
      }
      for (const a of Array.from(ch.attributes)) { if (/^on[A-Z]/.test(a.name)) { ch.removeAttribute(a.name); continue; } a.value = sub(a.value, scope); }
      walk(ch, scope);
    }
  }
  function render() {
    const s = document.querySelector('script[data-dc-script]'); const x = document.querySelector('x-dc');
    if (!s || !x) return;
    let props = {};
    try { const d = JSON.parse(s.getAttribute('data-props') || '{}'); for (const k in d) if (d[k] && 'default' in d[k]) props[k] = d[k].default; } catch (e) {}
    const C = new Function('DCLogic', s.textContent + '; return Component;')(DCLogic);
    const c = new C(); c.props = props; c.state = c.state || {};
    const vals = c.renderVals();
    const h = x.querySelector('helmet'); if (h) { document.head.append(...h.childNodes); h.remove(); }
    walk(x, vals);
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', render); else render();
})();
