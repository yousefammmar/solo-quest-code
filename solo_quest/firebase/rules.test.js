import { readFileSync } from 'node:fs';
import { after, before, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, serverTimestamp, setDoc } from 'firebase/firestore';

let env;
before(async () => (env = await initializeTestEnvironment({ projectId: 'demo-solo-quest', firestore: { rules: readFileSync('firestore.rules', 'utf8') } })));
after(() => env.cleanup());
const at = (who, path) => doc((who ? env.authenticatedContext(who) : env.unauthenticatedContext()).firestore(), path);
const good = () => ({ json: '[]', at: serverTimestamp() });

test('the owner can write, read and delete', async () => {
  const d = at('a', 'users/a/backup/quests_0');
  await assertSucceeds(setDoc(d, good()));
  await assertSucceeds(getDoc(d));
  await assertSucceeds(deleteDoc(d));
});
test('nobody else can', async () => {
  for (const who of ['b', null]) {
    const d = at(who, 'users/a/backup/quests_0');
    await assertFails(setDoc(d, good()));
    await assertFails(getDoc(d));
    await assertFails(deleteDoc(d));
  }
});
test('extra fields, wrong types and other paths are refused', async () => {
  await assertFails(setDoc(at('a', 'users/a/backup/x'), { ...good(), extra: 1 }));
  await assertFails(setDoc(at('a', 'users/a/backup/x'), { json: 1, at: serverTimestamp() }));
  await assertFails(setDoc(at('a', 'users/a'), good()));
  await assertFails(setDoc(at('a', 'other/x'), good()));
});

const mail = (over = {}) => ({ at: new Date(Date.now() + 3600e3), kind: 'reminder', subject: 'Read', lines: ['Now'], lang: 'en', ...over });
test('mail: only the owner, only the known shape', async () => {
  const d = at('a', 'users/a/mail/1');
  await assertSucceeds(setDoc(d, mail()));
  await assertSucceeds(setDoc(d, mail({ kind: 'record', lang: 'ar' })));
  await assertSucceeds(deleteDoc(d));
  await assertFails(setDoc(at('b', 'users/a/mail/1'), mail()));
  await assertFails(getDoc(at('b', 'users/a/mail/1')));
  await assertFails(setDoc(d, mail({ to: 'someone@example.test' })));
  await assertFails(setDoc(d, mail({ tries: 0 })));
  await assertFails(setDoc(d, mail({ at: new Date(Date.now() + 40 * 864e5) })));
  await assertFails(setDoc(d, mail({ at: new Date(Date.now() - 864e5) })));
  await assertFails(setDoc(d, mail({ kind: 'other' })));
  await assertFails(setDoc(d, mail({ subject: 'x'.repeat(301) })));
  await assertFails(setDoc(d, mail({ lines: Array(61).fill('x') })));
  await assertFails(setDoc(d, mail({ lines: ['x'.repeat(12001)] })));
  const { lang, ...missing } = mail();
  await assertFails(setDoc(d, missing));
});
test('the daily counter is closed to everyone', async () => {
  await assertFails(getDoc(at('a', 'mailQuota/a')));
  await assertFails(setDoc(at('a', 'mailQuota/a'), { day: 'x', count: 0 }));
});
