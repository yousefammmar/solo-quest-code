/**
 * Solo Quest emails. Runs at script.google.com in the Google account the emails
 * come from. Each email goes only to the verified address of the account that
 * wrote it. Setup: docs/SETUP.md.
 *
 * Run `start` once to switch emails on, `stop` to switch them off.
 */
const PROJECT = 'solo-quest-5b2820';
/** Gets the "emails are on" message and has no daily cap. */
const OWNER = 'you20240781@std.psut.edu.jo';
/** Gmail allows 100 a day in total, so one person cannot use them all. */
const PER_PERSON = 10;
const MAX_AGE_HOURS = { reminder: 2, record: 72 };

function start() {
  sendDue();
  stop();
  // A free account may use 90 minutes a day; every minute could pass that.
  ScriptApp.newTrigger('sendDue').timeBased().everyMinutes(5).create();
  MailApp.sendEmail({ to: OWNER, name: 'Solo Quest', subject: 'Solo Quest emails are on', body: 'Choose what you want to receive in the app: Settings, Emails.' });
}

function stop() {
  for (const t of ScriptApp.getProjectTriggers()) ScriptApp.deleteTrigger(t);
}

/** Sends every email that is due, then deletes it. */
function sendDue() {
  const lock = LockService.getScriptLock();
  if (!lock.tryLock(0)) return; // the previous run is still sending
  try {
    const now = Date.now();
    // ponytail: 100 a run, oldest first; add pages if a run ever leaves some behind.
    const due = api('post', `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents:runQuery`, {
      structuredQuery: {
        from: [{ collectionId: 'mail', allDescendants: true }],
        where: { fieldFilter: { field: { fieldPath: 'at' }, op: 'LESS_THAN_OR_EQUAL', value: { timestampValue: new Date(now).toISOString() } } },
        orderBy: [{ field: { fieldPath: 'at' } }],
        limit: 100,
      },
    }).map((r) => r.document).filter(Boolean); // an empty result is one row without a document
    if (!due.length) return;

    const to = addresses([...new Set(due.map(owner))]);
    const store = PropertiesService.getScriptProperties(), today = new Date(now).toISOString().slice(0, 10);
    let sent = JSON.parse(store.getProperty('sent') || '{}'), left = MailApp.getRemainingDailyQuota(), error;
    if (sent.day !== today) sent = { day: today, by: {} };

    for (const d of due) {
      const f = d.fields, uid = owner(d), email = to[uid], n = sent.by[uid] || 0;
      const fresh = now - Date.parse(f.at.timestampValue) <= (MAX_AGE_HOURS[f.kind.stringValue] || 0) * 3600e3;
      if (email && fresh && (n < PER_PERSON || email === OWNER)) {
        if (left <= 0) continue; // stays for a later run, until it is too old
        try {
          MailApp.sendEmail({ to: email, name: 'Solo Quest', ...render(f.subject.stringValue, (f.lines.arrayValue.values || []).map((v) => v.stringValue), f.lang.stringValue) });
        } catch (e) {
          error = e; // one bad address must not stop the others
          continue;
        }
        left--;
        sent.by[uid] = n + 1;
        store.setProperty('sent', JSON.stringify(sent));
      }
      api('delete', `https://firestore.googleapis.com/v1/${d.name.split('/').map(encodeURIComponent).join('/')}`);
    }
    if (error) throw error; // shows the run as failed
  } finally {
    lock.releaseLock();
  }
}

/** projects/P/databases/D/documents/users/{uid}/mail/{id} */
const owner = (d) => d.name.split('/')[6];

/** Verified address of each account, by uid. Never read from the email itself. */
function addresses(uids) {
  const r = api('post', `https://identitytoolkit.googleapis.com/v1/projects/${PROJECT}/accounts:lookup`, { localId: uids });
  return Object.fromEntries((r.users || []).filter((u) => u.email && u.emailVerified && !u.disabled).map((u) => [u.localId, u.email]));
}

function render(subject, lines, lang) {
  const esc = (s) => String(s).replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
  const ar = lang === 'ar';
  return {
    subject: String(subject).replace(/[\r\n]+/g, ' '),
    body: lines.join('\n'),
    htmlBody:
      `<div lang="${ar ? 'ar' : 'en'}" dir="${ar ? 'rtl' : 'ltr'}" style="background:#eef3ff;padding:24px;font-family:Arial,sans-serif;color:#1c2140">` +
      '<div style="max-width:480px;margin:auto;background:#fff;border:2px solid #1c2140;border-radius:20px;padding:24px;text-align:start">' +
      `<h1 style="font-size:22px;margin:0 0 14px">${esc(subject)}</h1>` +
      lines.map((l) => `<p style="font-size:16px;line-height:1.5;margin:0 0 8px">${esc(l)}</p>`).join('') +
      '</div></div>',
  };
}

function api(method, url, body) {
  const r = UrlFetchApp.fetch(url, {
    method,
    contentType: 'application/json',
    ...(body && { payload: JSON.stringify(body) }),
    // Counts the call against Solo Quest instead of the script's hidden project.
    headers: { Authorization: `Bearer ${ScriptApp.getOAuthToken()}`, 'x-goog-user-project': PROJECT },
    muteHttpExceptions: true,
  });
  if (r.getResponseCode() >= 300) throw new Error(`${r.getResponseCode()} ${r.getContentText().slice(0, 500)}`);
  return JSON.parse(r.getContentText() || '{}');
}
