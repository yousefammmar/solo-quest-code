import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import vm from 'node:vm';

/** The real script against the real emulators; only Google's globals are stand-ins. */
const script = readFileSync(new URL('./emails/Code.gs', import.meta.url), 'utf8');
const ME = /const OWNER = '(.+)'/.exec(script)[1], P = 'solo-quest-5b2820';
const HOSTS = { 'https://firestore.googleapis.com': 'http://127.0.0.1:8080', 'https://identitytoolkit.googleapis.com': 'http://127.0.0.1:9099/identitytoolkit.googleapis.com' };
const out = [], triggers = [], props = {};
let broken = null, quota = 100;
const g = vm.createContext({
  console: { log() {} },
  LockService: { getScriptLock: () => ({ tryLock: () => true, releaseLock() {} }) },
  MailApp: { getRemainingDailyQuota: () => quota, sendEmail: (m) => { if (broken === m.to) throw new Error('refused'); out.push(m); } },
  PropertiesService: { getScriptProperties: () => ({ getProperty: (k) => props[k] ?? null, setProperty: (k, v) => { props[k] = v; } }) },
  ScriptApp: {
    getOAuthToken: () => 'owner',
    getProjectTriggers: () => [...triggers],
    deleteTrigger: (t) => triggers.splice(triggers.indexOf(t), 1),
    newTrigger: (f) => ({ timeBased: () => ({ everyMinutes: (n) => ({ create: () => triggers.push({ f, n }) }) }) }),
  },
  UrlFetchApp: {
    fetch: (url, o) => {
      const h = Object.keys(HOSTS).find((x) => url.startsWith(x));
      const r = spawnSync('curl', ['-sg', '-w', '\n%{http_code}', '-X', o.method.toUpperCase(), '-H', `Authorization: ${o.headers.Authorization}`, '-H', 'Content-Type: application/json', ...(o.payload ? ['--data-binary', o.payload] : []), url.replace(h, HOSTS[h])], { encoding: 'utf8' }).stdout;
      const i = r.lastIndexOf('\n');
      return { getResponseCode: () => +r.slice(i + 1), getContentText: () => r.slice(0, i) };
    },
  },
});
vm.runInContext(script, g);

const owner = { Authorization: 'Bearer owner', 'Content-Type': 'application/json' };
const docs = `http://127.0.0.1:8080/v1/projects/${P}/databases/(default)/documents`;
async function call(url, method, body) {
  const r = await fetch(url, { method, headers: owner, body: body && JSON.stringify(body) });
  assert.ok(r.ok, `${method} ${url} ${r.status}`);
  return r.json();
}
const account = (localId, email, emailVerified = true) => call(`http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/projects/${P}/accounts`, 'POST', { localId, email, emailVerified });
const put = (uid, id, minutes, { kind = 'reminder', subject = id, lines = ['Starts now'], lang = 'en' } = {}) =>
  call(`${docs}/users/${uid}/mail/${encodeURIComponent(id)}`, 'PATCH', {
    fields: { at: { timestampValue: new Date(Date.now() + minutes * 60e3).toISOString() }, kind: { stringValue: kind }, subject: { stringValue: subject }, lines: { arrayValue: { values: lines.map((stringValue) => ({ stringValue })) } }, lang: { stringValue: lang } },
  });
const left = async (uid) => ((await call(`${docs}/users/${uid}/mail`, 'GET')).documents ?? []).map((d) => decodeURIComponent(d.name.split('/').pop())).sort();
const subjects = () => out.splice(0).map((m) => m.subject);

test('mail without a verified address is dropped, never sent', async () => {
  g.sendDue();
  await account('soon', 'soon@example.test', false);
  await put('soon', 'x', -1);
  await put('ghost', 'y', -1);
  g.sendDue();
  assert.deepEqual(subjects(), []);
  assert.deepEqual([await left('soon'), await left('ghost')], [[], []]);
});

test('due mail goes once, each to the account that wrote it', async () => {
  await account('me', ME);
  await account('other', 'other@example.test');
  await put('me', 'quest:a@once|0', -1);
  await put('me', 'later', 30);
  await put('me', 'stale', -180);
  await put('me', 'record:2026-12-28:1', -300, { kind: 'record' });
  await put('other', 'theirs', -2);
  g.sendDue();
  assert.deepEqual(out.splice(0).map((m) => [m.to, m.subject]), [[ME, 'record:2026-12-28:1'], ['other@example.test', 'theirs'], [ME, 'quest:a@once|0']]);
  assert.deepEqual(await left('me'), ['later']);
  assert.deepEqual(await left('other'), []);
  g.sendDue();
  assert.deepEqual(subjects(), []);
});

test('a failed email stays for the next run and does not stop the others', async () => {
  await put('other', 'refused', -2);
  await put('me', 'fine', -1);
  broken = 'other@example.test';
  assert.throws(() => g.sendDue());
  assert.deepEqual(subjects(), ['fine']);
  broken = null;
  g.sendDue();
  assert.deepEqual(subjects(), ['refused']);
});

test('ten a day each, except the owner; a new day starts again', async () => {
  await account('busy', 'busy@example.test');
  for (let i = 0; i < 12; i++) await Promise.all([put('busy', `b${i}`, -1), put('me', `m${i}`, -1)]);
  g.sendDue();
  const to = out.splice(0).map((m) => m.to);
  assert.equal(to.filter((x) => x === 'busy@example.test').length, 10);
  assert.equal(to.filter((x) => x === ME).length, 12);
  assert.deepEqual(await left('busy'), []);
  props.sent = props.sent.replace(/"day":"[^"]+"/, '"day":"2000-01-01"');
  await put('busy', 'tomorrow', -1);
  g.sendDue();
  assert.deepEqual(subjects(), ['tomorrow']);
});

test('when Gmail has none left, mail waits', async () => {
  await put('me', 'wait', -1);
  quota = 0;
  g.sendDue();
  assert.deepEqual([subjects(), await left('me')], [[], ['later', 'wait']]);
  quota = 100;
  g.sendDue();
  assert.deepEqual(subjects(), ['wait']);
});

test('text is escaped, Arabic reads right to left, a subject stays one line', async () => {
  await put('me', 'ar', -1, { subject: 'أ\r\nBcc: x', lines: ['<script>'], lang: 'ar' });
  g.sendDue();
  const [m] = out.splice(0);
  assert.ok(!m.htmlBody.includes('<script>') && m.htmlBody.includes('dir="rtl"') && !/[\r\n]/.test(m.subject));
});

test('start keeps exactly one schedule, stop removes it', () => {
  g.start();
  g.start();
  assert.deepEqual(triggers.map((t) => ({ ...t })), [{ f: 'sendDue', n: 5 }]);
  g.stop();
  assert.equal(triggers.length, 0);
});
