#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../rust-core"
cargo test
cargo build --release
printf '\nNative summary executable available at %s/target/release/race-feed-core\n' "$PWD"
