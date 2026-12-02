// Live development-only smoke test. Uses the Firebase CLI session in memory.
// Creates one disposable identity and deletes only its own fixture and identity.
import {readFile} from 'node:fs/promises';
import {createRequire} from 'node:module';
import {randomBytes, randomUUID} from 'node:crypto';
import assert from 'node:assert/strict';
import {initializeApp, deleteApp} from 'firebase/app';
import {getAuth, createUserWithEmailAndPassword, signOut} from 'firebase/auth';
import {getFirestore, doc, runTransaction, serverTimestamp, getDocFromServer, terminate} from 'firebase/firestore';
const settings = JSON.parse(await readFile(new URL('../config/firebase/web.dev.json',import.meta.url),'utf8'));
const project = settings.FIREBASE_PROJECT_ID;
assert.equal(project,'nova-universe-dev-20261111','Live smoke tests are restricted to the Nova development project.');
if (!process.env.FIREBASE_CLI_LIB) throw new Error('Set FIREBASE_CLI_LIB to the installed official Firebase CLI lib directory.');
const require=createRequire(import.meta.url), root=process.env.FIREBASE_CLI_LIB;
const cliAuth=require(root+'/auth'), {requireAuth}=require(root+'/requireAuth'), api=require(root+'/apiv2');
const account=cliAuth.getGlobalDefaultAccount(); if(!account) throw new Error('Sign in with Firebase CLI first.');
await requireAuth({project,...account});
const adminToken=await api.getAccessToken();
const admin=async (url,body,method='POST') => {
 const res=await fetch(url,{method,headers:{Authorization:'Bearer '+adminToken,'Content-Type':'application/json'}, ...(body===undefined?{}:{body:JSON.stringify(body)})});
 if(!res.ok && !(method==='DELETE' && res.status===404)) throw new Error('Admin fixture operation failed with HTTP '+res.status);
};
const app=initializeApp({apiKey:settings.FIREBASE_API_KEY,appId:settings.FIREBASE_APP_ID,projectId:project,authDomain:settings.FIREBASE_AUTH_DOMAIN},'nova-live-smoke-'+randomUUID());
const auth=getAuth(app), db=getFirestore(app);
let user, uid, failure;
try {
 const email='nova-connectivity-'+randomUUID()+'@example.test';
 const password=randomBytes(32).toString('base64url');
 user=(await createUserWithEmailAndPassword(auth,email,password)).user; uid=user.uid;
 await admin('https://identitytoolkit.googleapis.com/v1/projects/'+project+'/accounts:update',{localId:uid,emailVerified:true,returnSecureToken:true});
 await user.reload(); await user.getIdToken(true);
 assert.equal(user.emailVerified,true);
 console.log('PASS: live email/password registration and verified session');
 const ref=doc(db,'users/'+uid+'/backups/main');
 const payload=JSON.stringify({version:1,fixture:'Nova connection test'});
 await runTransaction(db,async tx=>{const current=await tx.get(ref);assert.equal(current.exists(),false);tx.set(ref,{schemaVersion:1,payload,revision:1,updatedAt:serverTimestamp()});});
 const saved=await getDocFromServer(ref); assert.equal(saved.data()?.payload,payload); assert.equal(saved.data()?.revision,1);
 console.log('PASS: authenticated Firestore transaction and server read');
 await assert.rejects(getDocFromServer(doc(db,'users/unrelated-fixture-owner/backups/main')),e=>e.code==='permission-denied');
 console.log('PASS: deployed rules deny cross-user access');
 await signOut(auth);
 await assert.rejects(getDocFromServer(ref),e=>e.code==='permission-denied');
 console.log('PASS: deployed rules deny signed-out access');
} catch(e) { failure=e; }
finally {
 if(uid) {
  try {
   await admin('https://firestore.googleapis.com/v1/projects/'+project+'/databases/(default)/documents/users/'+uid+'/backups/main',undefined,'DELETE');
   await admin('https://identitytoolkit.googleapis.com/v1/projects/'+project+'/accounts:delete',{localId:uid});
   console.log('PASS: disposable test backup and identity cleaned up');
  } catch(e) { console.error('Test-fixture cleanup incomplete for UID '+uid); failure ??= e; }
 }
 await terminate(db); await deleteApp(app);
}
if(failure) { console.error('Live smoke test failed: '+(failure.code ?? failure.message)); process.exitCode=1; }
