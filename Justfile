default:
    @just --list

dev:
    cd app && cargo-tauri dev

# Builds the .deb and .rpm bundles (the supported distribution artifacts).
build:
    cd app && cargo-tauri build --bundles deb,rpm

build-bin:
    cd app && cargo-tauri build --no-bundle

# Full quality gate (fmt-check + lint + Rust tests + E2E) — single source of truth, run before every commit.
ci: fmt-check lint test e2e

# Format in place (Rust lib + Tauri backend).
fmt:
    cargo fmt -- --config tab_spaces=2
    cargo fmt --manifest-path app/src-tauri/Cargo.toml -- --config tab_spaces=2

# Verify formatting without modifying — fails if anything is unformatted.
fmt-check:
    cargo fmt --check -- --config tab_spaces=2
    cargo fmt --manifest-path app/src-tauri/Cargo.toml --check -- --config tab_spaces=2

# Static lint (clippy). No warning tolerated.
lint:
    cargo clippy --workspace --all-targets -- -D warnings

# Fast Rust unit tests.
test:
    cargo test --workspace

# + slow GPG integration tests (real gpg, ~30 s).
test-all:
    cargo test --workspace -- --ignored

# Playwright E2E (VITE_MOCK=true, no Tauri binary needed).
e2e:
    cd app && npm run test:e2e

# Tauri npm packages and Rust crates on the same major/minor (cargo-tauri build refuses otherwise).
check-tauri-versions:
    node app/scripts/check-tauri-versions.mjs

# npmDeps hash of packages/pgpilot/default.nix matches app/package-lock.json (nix build fails otherwise).
check-npm-deps-hash:
    #!/usr/bin/env bash
    set -uo pipefail
    # Fixed-output derivation: when its output is already in the store or in a
    # binary cache, Nix reuses it without fetching, so a stale hash passes a
    # plain build. The first build makes the output available, --rebuild then
    # fetches again from app/package-lock.json and compares.
    if nix build .#default.npmDeps --no-link && nix build .#default.npmDeps --no-link --rebuild; then
      echo "npmDeps hash matches app/package-lock.json"
      exit 0
    fi
    msg="npmDeps hash in packages/pgpilot/default.nix does not match app/package-lock.json: nix build is broken. Fix: run 'just update-nix-hash' (or 'nix run nixpkgs#prefetch-npm-deps -- app/package-lock.json' and paste the result into the hash) and commit packages/pgpilot/default.nix."
    if [ -n "${GITHUB_ACTIONS:-}" ]; then
      echo "::error file=packages/pgpilot/default.nix,title=Stale npmDeps hash::${msg}"
    else
      echo "error: ${msg}" >&2
    fi
    exit 1

# CVE scan (non-blocking in CI: known CVEs ignored).
audit:
    cargo audit

screenshots:
    cd app && VITE_MOCK=true node scripts/screenshots.mjs

docs-dev:
    cd docs && npm run dev

docs-build:
    cd docs && npm run build

# Recompute npmDepsHash and update packages/pgpilot/default.nix
update-nix-hash:
    #!/usr/bin/env bash
    set -euo pipefail
    hash=$(nix run nixpkgs#prefetch-npm-deps -- app/package-lock.json)
    sed -i 's|hash = "sha256-[^"]*"|hash = "'"${hash}"'"|' packages/pgpilot/default.nix
    echo "npmDepsHash updated: ${hash}"

# Bump version everywhere and update Nix hash — usage: just release 0.8.8
release VERSION:
    #!/usr/bin/env bash
    set -euo pipefail
    v="{{VERSION}}"
    sed -i "s/^version = \"[0-9.]*\"/version = \"${v}\"/" Cargo.toml
    sed -i "s/^version = \"[0-9.]*\"/version = \"${v}\"/" app/src-tauri/Cargo.toml
    sed -i "s/\"version\": \"[0-9.]*\"/\"version\": \"${v}\"/" app/package.json
    sed -i "s/\"version\": \"[0-9.]*\"/\"version\": \"${v}\"/" app/src-tauri/tauri.conf.json
    sed -i "s/version = \"[0-9.]*\";/version = \"${v}\";/" packages/pgpilot/default.nix
    sed -i "1,15s/\"version\": \"[0-9.]*\"/\"version\": \"${v}\"/" app/package-lock.json
    just update-nix-hash
    echo "Done — review changes then: git add -A && git commit -m 'chore(release): v${v}' && git tag v${v} && git push && git push --tags"
