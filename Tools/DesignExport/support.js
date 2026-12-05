// Minimal stand-in for the canvas runtime: renders each board once, in its starting state.
class DCLogic { constructor(){ this.state = {}; } setState(){} }
window.DCLogic = DCLogic;
document.addEventListener('DOMContentLoaded', () => {
  const fs=document.createElement('style'); fs.textContent="@font-face{font-family:'Literata';font-weight:400;font-style:normal;src:url('file://FONTS_DIR/literata-latin-400-normal.woff2') format('woff2')}@font-face{font-family:'Literata';font-weight:400;font-style:italic;src:url('file://FONTS_DIR/literata-latin-400-italic.woff2') format('woff2')}@font-face{font-family:'Literata';font-weight:600;font-style:normal;src:url('file://FONTS_DIR/literata-latin-600-normal.woff2') format('woff2')}@font-face{font-family:'Literata';font-weight:600;font-style:italic;src:url('file://FONTS_DIR/literata-latin-600-italic.woff2') format('woff2')}@font-face{font-family:'Bricolage Grotesque';font-weight:400;src:url('file://FONTS_DIR/bricolage-grotesque-latin-400-normal.woff2') format('woff2')}@font-face{font-family:'Bricolage Grotesque';font-weight:600;src:url('file://FONTS_DIR/bricolage-grotesque-latin-600-normal.woff2') format('woff2')}@font-face{font-family:'Bricolage Grotesque';font-weight:800;src:url('file://FONTS_DIR/bricolage-grotesque-latin-800-normal.woff2') format('woff2')}"; document.head.appendChild(fs);
  const host = document.querySelector('x-dc'); if (!host) return;
  const helmet = host.querySelector('helmet');
  if (helmet) { [...helmet.children].forEach((c) => document.head.appendChild(c)); helmet.remove(); }
  const script = document.querySelector('script[data-dc-script]');
  let vals = {};
  if (script) {
    const Comp = new Function('DCLogic', script.textContent + '\n;return Component;')(DCLogic);
    const c = new Comp(); c.props = {}; vals = c.renderVals() || {};
  }
  const get = (scope, expr) => { try { return new Function('s', 'with(s){return (' + expr + ');}')(scope); } catch (e) { return ''; } };
  const sub = (str, scope) => str.replace(/\{\{\s*([^}]+?)\s*\}\}/g, (_, e) => { const v = get(scope, e); return (v === undefined || v === null || typeof v === 'function') ? '' : String(v); });
  const walk = (node, scope) => {
    for (const child of [...node.childNodes]) {
      if (child.nodeType === 3) { child.textContent = sub(child.textContent, scope); continue; }
      if (child.nodeType !== 1) continue;
      const tag = child.tagName.toLowerCase();
      if (tag === 'sc-for') {
        const m = /\{\{\s*([^}]+?)\s*\}\}/.exec(child.getAttribute('list') || ''); const list = m ? get(scope, m[1]) : [];
        const as = child.getAttribute('as') || 'item'; const frag = document.createDocumentFragment();
        (Array.isArray(list) ? list : []).forEach((item, i) => {
          const wrap = document.createElement('div'); wrap.innerHTML = child.innerHTML;
          walk(wrap, Object.assign(Object.create(scope), { [as]: item, index: i }));
          while (wrap.firstChild) frag.appendChild(wrap.firstChild);
        });
        child.replaceWith(frag); continue;
      }
      if (tag === 'sc-if') {
        const m = /\{\{\s*([^}]+?)\s*\}\}/.exec(child.getAttribute('value') || ''); const ok = m ? get(scope, m[1]) : false;
        if (!ok) { child.remove(); continue; }
        walk(child, scope); const frag = document.createDocumentFragment(); while (child.firstChild) frag.appendChild(child.firstChild); child.replaceWith(frag); continue;
      }
      for (const a of [...child.attributes]) {
        if (/^on/i.test(a.name)) { child.removeAttribute(a.name); continue; }
        if (a.value.includes('{{')) child.setAttribute(a.name, sub(a.value, scope));
      }
      walk(child, scope);
    }
  };
  walk(host, Object.assign(Object.create(null), vals));
  document.fonts.ready.then(() => document.body.setAttribute('data-ready', '1'));
});
