#!/usr/bin/env node
// Grants or revokes the Chat Media Cleaner admin custom claim. Run by the owner only, on a trusted
// computer:
//
//   gcloud auth application-default login     # once, as an owner of the Firebase project
//   cd tools/admin && npm install
//   node set-admin-claim.mjs --project <project-id> --email you@gmail.com            # grant
//   node set-admin-claim.mjs --project <project-id> --email you@gmail.com --revoke   # revoke
//
// The account must have signed in once with Google from the app's admin screen first (Settings, tap
// the version seven times). After a grant, tap "Check again" there: the app asks for a fresh token.
import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';

const args = process.argv.slice(2);
const value = (flag) => {
  const at = args.indexOf(flag);
  const next = at < 0 ? undefined : args[at + 1];
  return next && !next.startsWith('--') ? next : undefined;
};
const email = value('--email');
const projectId = value('--project') ?? process.env.GCLOUD_PROJECT;
const revoke = args.includes('--revoke');
if (!email || !projectId) {
  console.error('Usage: node set-admin-claim.mjs --project <project-id> --email you@gmail.com [--revoke]');
  process.exit(1);
}

// With FIREBASE_AUTH_EMULATOR_HOST set this talks to the local emulator and needs no credentials.
const onEmulator = Boolean(process.env.FIREBASE_AUTH_EMULATOR_HOST);
initializeApp(onEmulator ? { projectId } : { credential: applicationDefault(), projectId });
const auth = getAuth();
const user = await auth.getUserByEmail(email);
const claims = { ...(user.customClaims ?? {}) };
if (revoke) delete claims.admin;
else claims.admin = true;
await auth.setCustomUserClaims(user.uid, claims);
// A revoked admin loses access at once instead of when the current token runs out.
if (revoke) await auth.revokeRefreshTokens(user.uid);
console.log(`${revoke ? 'Revoked' : 'Granted'} admin for ${user.uid} in ${projectId}`);
