// Reset and seed the test accounts on the Supabase project in .env.
//
//   node seed.mjs --reset --seed        wipe EVERY account and file, then seed all personas
//   node seed.mjs --seed                seed only (fails if an email already exists)
//   node seed.mjs --reset               wipe only
//   node seed.mjs --seed --only=dates   seed one persona (matches the email's local part)
//   node seed.mjs --dry-run             print the plan, touch nothing
//
// --reset deletes ALL auth users on the project, not just seeded ones. The
// project is pre-launch and holds test data only; do not run it once real
// users exist.

import { adminClient, loadEnv, resetAll } from "./lib/core.mjs";
import { loadReference, seedAccount } from "./lib/home.mjs";
import { personas } from "./personas.mjs";

const args = new Set(process.argv.slice(2));
const only = process.argv.find((a) => a.startsWith("--only="))?.slice(7);
const log = (m) => console.log(m);

const list = personas().filter((p) => !only || p.email.split("@")[0] === only);
if (args.has("--dry-run") || (!args.has("--reset") && !args.has("--seed"))) {
  for (const p of list) console.log(`${p.email.padEnd(32)} ${p.label}`);
  console.log("\nNothing changed. Pass --reset and/or --seed.");
  process.exit(0);
}

loadEnv();
const db = adminClient();
const started = Date.now();

if (args.has("--reset")) {
  const n = await resetAll(db, log);
  log(`reset: deleted ${n} accounts\n`);
}
if (args.has("--seed")) {
  const ref = await loadReference(db);
  for (const p of list) {
    await seedAccount(db, ref, { email: p.email, password: process.env.SEED_PASSWORD, spec: p.spec, log });
  }
}
log(`\ndone in ${Math.round((Date.now() - started) / 1000)} s`);
