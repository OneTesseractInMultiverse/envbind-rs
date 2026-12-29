#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname -- "${BASH_SOURCE[0]}")/../.."
# Exercise the consumer's resolver without inheriting the matrix's fallback.
unset CARGO_RESOLVER_INCOMPATIBLE_RUST_VERSIONS
export CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-$PWD/target}"
mkdir -p target
consumer=$(mktemp -d target/msrv-consumer.XXXXXXXX)
trap 'rm -r -- "$consumer"' EXIT

cat > "$consumer/Cargo.toml" <<'TOML'
[package]
name = "envbind-msrv-consumer"
version = "0.0.0"
edition = "2021"
rust-version = "1.85"
publish = false

[workspace]
resolver = "3"

[dependencies]
envbind = { path = "../.." }
TOML

mkdir "$consumer/src"
cat > "$consumer/src/main.rs" <<'RS'
use envbind::{Binder, MapEnvironment, StringVar};

fn main() -> Result<(), envbind::BindError> {
    let binder = Binder::new(MapEnvironment::from_pairs([("MODE", "test")]));
    assert_eq!(binder.bind(&StringVar::new("MODE"))?, "test");
    Ok(())
}
RS

cargo +1.85.0 generate-lockfile --manifest-path "$consumer/Cargo.toml"
cargo +1.85.0 run --manifest-path "$consumer/Cargo.toml" --locked
