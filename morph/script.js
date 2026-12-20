// morph: show new server HTML in a live element, touching only what changed.
//
// The live element is what the visitor sees; page scripts may have decorated
// it (added buttons, replaced text with links). Its shadow is a detached copy
// of the server HTML it was made from, node for node. A new render is compared
// with the shadow, never with the live element, so decorations are not taken
// for changes, and each difference is replayed on both.
const shadowOf = new WeakMap(), fromServer = new WeakSet();
const pair = (shadow, live) => {
  shadowOf.set(shadow, live);
  fromServer.add(live);
  const a = shadow.childNodes, b = live.childNodes;
  if (a.length == b.length) for (let i = 0; i < a.length; i++) if (a[i].nodeName == b[i].nodeName) pair(a[i], b[i]);
};
// The shadow of a live element, taken before any script decorates it.
const twin = live => {
  const shadow = document.createElement('div');
  shadow.innerHTML = live.innerHTML;
  pair(shadow, live);
  return shadow;
};
const copies = node => {
  const shadow = node.cloneNode(true), live = node.cloneNode(true);
  pair(shadow, live);
  return [shadow, live];
};
// Replace one node whole, keeping the focus and the value of a field with an id.
const swap = (old, live, node) => {
  const [shadow, fresh] = copies(node), active = document.activeElement, held = active && active.id && live.contains(active);
  old.replaceWith(shadow);
  live.replaceWith(fresh);
  if (held) {
    const field = document.getElementById(active.id);
    if (field) {
      field.value = active.value;
      field.focus();
    }
  }
};
const sameTag = (live, old, node) => {
  [...old.attributes].forEach(x => {
    if (!node.hasAttribute(x.name)) {
      old.removeAttribute(x.name);
      live.removeAttribute(x.name);
    }
  });
  [...node.attributes].forEach(x => {
    if (old.getAttribute(x.name) != x.value) {
      old.setAttribute(x.name, x.value);
      live.setAttribute(x.name, x.value);
    }
  });
  return children(live, old, [...node.childNodes]);
};
// False when the live element no longer mirrors its shadow closely enough to
// replay the change: the caller then replaces it whole.
const children = (live, shadow, nodes) => {
  const old = [...shadow.childNodes];
  let head = 0, tail = 0;
  while (head < old.length && head < nodes.length && old[head].isEqualNode(nodes[head])) head++;
  while (tail < old.length - head && tail < nodes.length - head && old[old.length - 1 - tail].isEqualNode(nodes[nodes.length - 1 - tail])) tail++;
  const gone = old.slice(head, old.length - tail), come = nodes.slice(head, nodes.length - tail);
  const shown = gone.map(x => shadowOf.get(x)), next = old[old.length - tail], before = next ? shadowOf.get(next) : null;
  const decorated = [...live.children].some(c => !fromServer.has(c));
  if (!gone.length && !come.length) return true;
  if (shown.some(x => !x || x.parentNode != live)) return false;
  if (gone.length == come.length && gone.every((x, k) => x.isEqualNode(come[k]) || x.nodeType == 1 && x.nodeName == come[k].nodeName)) {
    for (let k = 0; k < gone.length; k++) if (!gone[k].isEqualNode(come[k]) && !sameTag(shown[k], gone[k], come[k])) {
      if (decorated) return false;
      swap(gone[k], shown[k], come[k]);
    }
    return true;
  }
  if (next && (!before || before.parentNode != live) || decorated && (gone.length || next)) return false;
  gone.forEach((x, k) => {
    x.remove();
    shown[k].remove();
  });
  come.forEach(n => {
    const [s, v] = copies(n);
    shadow.insertBefore(s, next || null);
    live.insertBefore(v, before);
  });
  return true;
};
// Make `live` show `nodes` (the children of the new render), given its shadow.
const morph = (live, shadow, nodes) => {
  if (!children(live, shadow, nodes)) {
    const all = nodes.map(copies);
    shadow.replaceChildren(...all.map(x => x[0]));
    live.replaceChildren(...all.map(x => x[1]));
  }
};
