#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/../.." && pwd)
case "${1:-}" in
    cargo-audit)
        repository=https://github.com/RustSec/rustsec.git
        revision=865ea9d8f7b69e4262cc4ad236fa98e881d7f21f
        package=cargo-audit
        ;;
    cargo-fuzz)
        repository=https://github.com/rust-fuzz/cargo-fuzz.git
        revision=984c861c8dfea28055254c5f1d2659ab2cd63f76 # 0.13.2
        package=.
        ;;
    *)
        echo "Usage: $0 {cargo-audit|cargo-fuzz}" >&2
        exit 2
        ;;
esac

checkout=$(mktemp -d)
trap 'rm -r -- "$checkout"' EXIT
git init --quiet "$checkout"
git -C "$checkout" fetch --quiet --depth 1 "$repository" "$revision"
git -C "$checkout" checkout --quiet --detach "$revision"

if [[ "$1" == cargo-fuzz ]]; then
    cp "$root/.github/tools/cargo-fuzz.lock" "$checkout/Cargo.lock"
fi
cargo +stable install --locked --path "$checkout/$package"

if [[ "$1" == cargo-audit ]]; then
    mkdir -p "$root/target/security-audit"
    cp "$checkout/Cargo.lock" "$root/target/security-audit/cargo-audit.lock"
fi
