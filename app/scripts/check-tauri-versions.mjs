// Fails when a Tauri npm package and its Rust crate are on different
// major/minor releases. `cargo-tauri build` refuses to build in that state,
// and CI does not run a Tauri build, so a dependency bump on one side only
// would otherwise go unnoticed until the next release build.
//
// Same pairing as the Tauri CLI check: `@tauri-apps/api` <-> `tauri`,
// `@tauri-apps/plugin-<name>` <-> `tauri-plugin-<name>`.
//
// Reads the two lock files only: no install, no compile.
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const read = (relative) =>
  readFileSync(fileURLToPath(new URL(relative, import.meta.url)), 'utf8');

const npmPackages = JSON.parse(read('../package-lock.json')).packages;

const crates = new Map();
for (const block of read('../../Cargo.lock').split('[[package]]')) {
  const name = block.match(/^name = "(.+)"$/m)?.[1];
  const version = block.match(/^version = "(.+)"$/m)?.[1];
  if (name && version) crates.set(name, version);
}

const majorMinor = (version) => version.split('.').slice(0, 2).join('.');

const prefix = 'node_modules/@tauri-apps/';
const mismatches = [];
let checked = 0;

for (const [path, { version }] of Object.entries(npmPackages)) {
  if (!path.startsWith(prefix)) continue;
  const name = path.slice(prefix.length);
  const crate =
    name === 'api' ? 'tauri' : name.startsWith('plugin-') ? `tauri-${name}` : null;
  if (!crate) continue; // @tauri-apps/cli and its platform binaries have no crate to match

  const crateVersion = crates.get(crate);
  if (!crateVersion) {
    mismatches.push(`${crate} (not in Cargo.lock) : @tauri-apps/${name} (v${version})`);
    continue;
  }
  checked += 1;
  if (majorMinor(crateVersion) !== majorMinor(version)) {
    mismatches.push(`${crate} (v${crateVersion}) : @tauri-apps/${name} (v${version})`);
  }
}

if (checked === 0 && mismatches.length === 0) {
  console.error('No Tauri package found in app/package-lock.json: the check is broken.');
  process.exit(1);
}

if (mismatches.length > 0) {
  console.error(
    'Tauri npm packages and Rust crates must be on the same major/minor releases:\n' +
      mismatches.join('\n') +
      '\nUpdate the lagging side (Cargo.lock or app/package-lock.json) in the same change.'
  );
  process.exit(1);
}

console.log(`Tauri npm packages and Rust crates match (${checked} pairs checked).`);
