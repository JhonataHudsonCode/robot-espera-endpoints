// Executado pela SeleniumLibrary no documento ativo. arguments[0] é a lista Robot.
const routes = [];
for (const spec of arguments[0]) {
  const match = typeof spec === 'string' &&
    /^([a-z]+) ([^\\\s?#]+)(?: ([1-5]\d\d|\*|ANY))?$/i.exec(spec.trim());
  if (!match || !/^(?:\/(?!\/)|https?:\/\/[^/])/i.test(match[2]))
    throw Error('Endpoint inválido. Use MÉTODO /caminho [status|ANY].');
  const method = match[1].toUpperCase();
  let url;
  try { url = new URL(match[2], document.baseURI); }
  catch { throw Error('Endpoint inválido.'); }
  if (url.username || url.password) throw Error('Endpoint inválido.');
  const origin = match[2].startsWith('/') ? null : url.origin;
  const path = url.pathname;
  if (routes.some(r => r.method === method && r.path === path &&
      (!origin || !r.origin || r.origin === origin)))
    throw Error('Endpoint repetido ou ambíguo.');
  const anyStatus = match[3] === '*' || String(match[3]).toUpperCase() === 'ANY';
  routes.push({method, path, origin, anyStatus, expected: anyStatus ? null : (Number(match[3]) || null),
    name: method + ' ' + (origin || '') + path, state: 'não iniciado'});
}

window.__rfEsperaApi?.encerrar();
const original = window.fetch;
const proto = XMLHttpRequest.prototype;
const open = proto.open, send = proto.send;
const pending = new WeakMap();
const listeners = new AbortController();
let active = Boolean(arguments[1]);
if (!active) {
  window.addEventListener('click', () => { active = true; },
    {capture:true, once:true, signal:listeners.signal});
}

function start(method, target) {
  if (!active) return;
  let url;
  try { url = new URL(target, document.baseURI); } catch { return; }
  const route = routes.find(r => r.method === String(method).toUpperCase() &&
    r.path === url.pathname && (!r.origin || r.origin === url.origin));
  if (!route || route.started) return;
  route.started = true;
  route.state = 'em andamento';
  return (status, reason, networkError) => {
    if (!active || route.done) return;
    route.done = true;
    if (route.anyStatus) {
      route.failed = Boolean(networkError);
      route.state = status ? 'HTTP ' + status : reason || 'concluído (sem status)';
    } else {
      route.failed = route.expected ? status !== route.expected : !(status >= 200 && status < 300);
      route.state = status ? 'HTTP ' + status : reason || 'sem status HTTP';
      if (route.failed) route.state += ' (esperado ' + (route.expected || '2xx') + ')';
    }
  };
}

function observedFetch(input, init) {
  const finish = start(init?.method ?? input?.method ?? 'GET', input?.url ?? input);
  if (!finish) return original.apply(this, arguments);
  const failure = err => finish(0, err?.name === 'AbortError' ? 'cancelado' : 'falha de rede', true);
  try {
    const request = original.apply(this, arguments);
    request.then(response => finish(response.status, 'concluído (sem status)', false), failure);
    return request;
  } catch (error) {
    failure(error);
    throw error;
  }
}

function observedOpen(method, target) {
  const result = open.apply(this, arguments);
  pending.set(this, [method, target]);
  return result;
}

function observedSend() {
  const info = pending.get(this);
  const finish = info && start(...info);
  if (!finish) return send.apply(this, arguments);
  const complete = event => {
    this.removeEventListener('load', complete);
    this.removeEventListener('error', complete);
    this.removeEventListener('abort', complete);
    this.removeEventListener('loadend', complete);
    const isErr = event?.type === 'abort' || event?.type === 'error';
    if (event?.type === 'abort') finish(0, 'cancelado', true);
    else if (event?.type === 'error') finish(0, 'falha de rede', true);
    else finish(this.status, this.status ? '' : 'concluído (sem status)', isErr);
  };
  this.addEventListener('load', complete, {signal:listeners.signal});
  this.addEventListener('error', complete, {signal:listeners.signal});
  this.addEventListener('abort', complete, {signal:listeners.signal});
  this.addEventListener('loadend', complete, {signal:listeners.signal});
  try { return send.apply(this, arguments); }
  catch (error) { finish(0, 'falha de rede', true); throw error; }
}

window.__rfEsperaApi = {
  ler() {
    const state = routes.some(r => r.failed) ? 'ERRO' :
      routes.every(r => r.done) ? 'OK' : 'AGUARDANDO';
    return state + ' | ' + routes.map(r => r.name + ' -> ' + r.state).join(' | ');
  },
  encerrar() {
    active = false;
    listeners.abort();
    if (window.fetch === observedFetch) window.fetch = original;
    if (proto.open === observedOpen) proto.open = open;
    if (proto.send === observedSend) proto.send = send;
    delete window.__rfEsperaApi;
  }
};
window.fetch = observedFetch;
proto.open = observedOpen;
proto.send = observedSend;
return routes.map(r => r.name).join(', ');
