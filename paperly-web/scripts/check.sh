#!/bin/sh
set -eu
export CARGO_BUILD_JOBS=${CARGO_BUILD_JOBS:-2}
cargo fmt --all --check
cargo test --locked -p paperly-core
cargo clippy --locked -p paperly-core --all-targets -- -D warnings
cargo check --locked --target wasm32-unknown-unknown -p paperly-web
cargo clippy --locked --target wasm32-unknown-unknown -p paperly-web -p paperly-ui -- -D warnings
./scripts/release.sh
./scripts/browser.sh
