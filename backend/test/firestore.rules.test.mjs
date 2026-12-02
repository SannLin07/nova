import {readFile} from 'node:fs/promises';
import {before, after, beforeEach, test} from 'node:test';
import {initializeTestEnvironment, assertSucceeds, assertFails} from '@firebase/rules-unit-testing';
import {doc, getDoc, setDoc, updateDoc, serverTimestamp} from 'firebase/firestore';
let env;
before(async () => { env = await initializeTestEnvironment({projectId:'demo-nova', firestore:{host:'127.0.0.1',port:8080,rules:await readFile(new URL('../../firestore.rules', import.meta.url), 'utf8')}}); });
after(async () => { await env?.cleanup(); });
beforeEach(async () => { await env.clearFirestore(); });
const own = (uid='alice', verified=true) => env.authenticatedContext(uid, {email_verified:verified}).firestore();
const record = (revision=1) => ({schemaVersion:1,payload:'{"version":1}',revision,updatedAt:serverTimestamp()});
test('verified owner can create, read and advance a backup revision', async () => {
 const ref=doc(own(),'users/alice/backups/main'); await assertSucceeds(setDoc(ref,record())); await assertSucceeds(getDoc(ref)); await assertSucceeds(setDoc(ref,record(2)));
});
test('signed-out access is denied', async () => {
 const ref=doc(env.unauthenticatedContext().firestore(),'users/alice/backups/main'); await assertFails(getDoc(ref)); await assertFails(setDoc(ref,record()));
});
test('cross-user reads and writes are denied', async () => {
 await setDoc(doc(own(),'users/alice/backups/main'),record()); const ref=doc(own('bob'),'users/alice/backups/main'); await assertFails(getDoc(ref)); await assertFails(setDoc(ref,record(2)));
});
test('unverified identities cannot access cloud data', async () => {
 const ref=doc(own('alice',false),'users/alice/backups/main'); await assertFails(getDoc(ref)); await assertFails(setDoc(ref,record()));
});
test('extra fields and client timestamps are rejected', async () => {
 const ref=doc(own(),'users/alice/backups/main'); await assertFails(setDoc(ref,{...record(),totalXp:9999})); await assertFails(setDoc(ref,{...record(),updatedAt:new Date(0)}));
});
test('stale revisions and incomplete documents are rejected', async () => {
 const ref=doc(own(),'users/alice/backups/main'); await setDoc(ref,record()); await assertFails(setDoc(ref,record())); await assertFails(setDoc(ref,record(3))); await assertFails(updateDoc(ref,{payload:'changed'}));
});
test('payload bounds and schema version are enforced', async () => {
 const ref=doc(own(),'users/alice/backups/main'); await assertFails(setDoc(ref,{...record(),schemaVersion:2})); await assertFails(setDoc(ref,{...record(),payload:'x'.repeat(450001)}));
});
test('client cannot write trusted XP, rewards or unlock ownership', async () => {
 for (const path of ['progress/summary','rewards/fake','achievements/fake','character/main']) { await assertFails(setDoc(doc(own(),'users/alice/'+path),{totalXp:99999,unlockedItems:['all']})); }
});
