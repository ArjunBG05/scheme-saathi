// Generates supabase/03_seed.sql from data/schemes.json.
// Usage (optional, the generated file is already included):  node tools/make_seed.mjs
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const data = JSON.parse(readFileSync(path.join(root, 'data/schemes.json'), 'utf8'));

const q = (v) => (v === null || v === undefined ? 'null' : `'${String(v).replaceAll("'", "''")}'`);
const out = [];
out.push('-- STEP 3 of 4: the scheme data (generated from data/schemes.json). Paste into Supabase -> SQL Editor -> Run.');
out.push('-- Safe to run again: it replaces all scheme data.');
out.push(`-- Data compiled from official sources on ${data.last_verified}. Always re-check rules before relying on them.`);
out.push('');
out.push('begin;');
out.push('delete from schemes;  -- rules, documents and notes are removed with it (on delete cascade)');
out.push('');
for (const s of data.schemes) {
  out.push(`insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values (${[s.id, s.name, s.level, s.category, s.benefit, s.apply_url, s.source_url, s.verified_note].map(q).join(', ')}, ${q(data.last_verified)});`);
  for (const r of s.rules) out.push(`insert into rules (scheme_id, grp, field, op, value) values (${q(s.id)}, ${r.grp || 0}, ${q(r.field)}, ${q(r.op)}, ${q(r.value)});`);
  for (const d of s.documents || []) out.push(`insert into documents (scheme_id, doc) values (${q(s.id)}, ${q(d)});`);
  for (const n of s.notes || []) out.push(`insert into notes (scheme_id, note) values (${q(s.id)}, ${q(n)});`);
  out.push('');
}
out.push('commit;');
writeFileSync(path.join(root, 'supabase/03_seed.sql'), out.join('\n') + '\n');
console.log(`Wrote supabase/03_seed.sql with ${data.schemes.length} schemes`);
