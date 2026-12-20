// trace: record what a visitor does on a site, and post it in batches.
//
// trace(options) starts recording: a page opened (view), the seconds it stayed
// in front of an active visitor (stay), a click on a link or button (click), a
// form sent (send) and, when options.key names it, a keyboard shortcut (key).
// Nothing typed into a field is ever read.
const trace = (options = {}) => {
  const queue = [], anonymous = trace.anonymous;
  const page = options.page || (() => anonymous(location.pathname));
  const click = options.click || (b => b.dataset.trace || b.title || (b.tagName == 'A' ? 'link ' + anonymous(new URL(b.href, location).pathname) : b.textContent));
  const send = options.send || (form => 'send ' + anonymous(new URL(form.action, location).pathname));
  const event = (kind, what, ms, where) => queue.push({k: kind, p: where || page(), w: String(what || '').trim().slice(0, 60), ms: ms || 0, v: innerWidth});
  const flush = () => {
    if (queue.length) fetch(options.url || '/trace', {method: 'POST', keepalive: true, headers: {'content-type': 'application/json'}, body: JSON.stringify(queue.splice(0))}).catch(() => {});
  };
  let current = page(), seen = 0, active = Date.now();
  const stay = () => {
    if (seen) event('stay', '', seen, current);
    seen = 0;
  };
  event('view');
  setInterval(() => {
    const now = page();
    if (now != current) {
      stay();
      current = now;
      event('view');
    }
    if (!document.hidden && Date.now() - active < 60000) seen += 1000;
  }, 1000);
  setInterval(() => {
    stay();
    flush();
  }, 15000);
  document.addEventListener('visibilitychange', () => {
    if (document.hidden) {
      stay();
      flush();
    }
  });
  ['pointerdown', 'keydown', 'scroll'].forEach(x => addEventListener(x, () => {
    active = Date.now();
  }, {capture: true, passive: true}));
  document.addEventListener('click', e => {
    const b = e.target.closest('a,button,summary');
    if (b && !(b.type == 'submit' && b.form)) event('click', click(b));
  }, true);
  document.addEventListener('submit', e => event('send', send(e.target, e.submitter)), true);
  document.addEventListener('keydown', e => {
    if (!options.key || /TEXTAREA|INPUT|SELECT/.test(e.target.tagName) || e.target.isContentEditable || e.metaKey || e.ctrlKey || e.altKey) return;
    const what = options.key(e);
    if (what) event('key', what);
  }, true);
};
// A path with its numbers replaced by N, so /orders/42 and /orders/7 count as one page.
trace.anonymous = text => text.replace(/\d+/g, d => d == '0' ? d : 'N');
