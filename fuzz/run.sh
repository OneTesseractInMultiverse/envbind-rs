#!/usr/bin/env bash
set -euo pipefail

# Usage: bash fuzz/run.sh [seconds-per-target] [seed]
seconds="${1:-20}"
seed="${2:-20260924}"
if [[ $# -gt 2 || ! "$seconds" =~ ^[1-9][0-9]{0,3}$ ]] || (( seconds > 3600 )); then
  echo 'Expected 1..3600 seconds per target and an optional numeric seed.' >&2
  exit 2
fi
if [[ ! "$seed" =~ ^[1-9][0-9]{0,8}$ ]]; then
  echo 'Expected a seed between 1 and 999999999.' >&2
  exit 2
fi

unset CDPATH
repo_root="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd "$repo_root"
toolchain="${FUZZ_TOOLCHAIN:-nightly-2026-09-24}"
targets=(json base64 list url scalars)
base="${FUZZ_OUTPUT_DIR:-$repo_root/fuzz/results}"
[[ "$base" = /* ]] || base="$repo_root/$base"

reject_output() {
  echo "Choose a dedicated FUZZ_OUTPUT_DIR outside the seed corpus, with no writable corpus symlinks." >&2
  exit 2
}

# Inspect the nearest existing parent before mkdir can change a seed directory.
parent="$base"
while [[ ! -d "$parent" ]]; do
  # Creating a missing component before /.. can change the destination.
  [[ "$parent" =~ /\.\./*$ ]] && reject_output
  parent="$(dirname -- "$parent")"
done
parent="$(cd -P -- "$parent" && pwd -P)"
while [[ -n "$parent" ]]; do
  [[ "$parent" -ef "$repo_root/fuzz/corpus" ]] && reject_output
  parent="${parent%/*}"
done

mkdir -p -- "$base"
base="$(cd -P -- "$base" && pwd -P)"
if [[ "$base" -ef "$repo_root" || "$base" -ef "$repo_root/fuzz" || -e "$base/Cargo.toml" ]]; then
  reject_output
fi
[[ ! -L "$base/corpus" ]] || reject_output
for target in "${targets[@]}"; do
  [[ ! -L "$base/corpus/$target" ]] || reject_output
done

# Reuse discovered inputs, but never overwrite a previous run's evidence.
output="$(mktemp -d "$base/run.XXXXXXXX")"
printf 'Fuzz evidence: %s\n' "$output"

rustc "+$toolchain" --version --verbose > "$output/toolchain.txt"
cargo "+$toolchain" fuzz --version > "$output/cargo-fuzz.txt"
git rev-parse HEAD > "$output/source-commit.txt"
git diff --binary HEAD -- .gitattributes Cargo.toml src tests/support fuzz > "$output/source.patch"
printf 'seconds_per_target=%s\nseed=%s\nmax_len=4096\ntimeout=5\nrss_limit_mb=1024\nmalloc_limit_mb=16\n' \
  "$seconds" "$seed" > "$output/budget.txt"
cp fuzz/Cargo.lock "$output/Cargo.lock"

# cargo-fuzz has no --locked flag. Fetch against the committed lock first,
# build/run offline, and reject any lock drift before fuzzing or success.
cargo "+$toolchain" fetch --manifest-path fuzz/Cargo.toml --locked
CARGO_NET_OFFLINE=true cargo "+$toolchain" fuzz build 2>&1 | tee "$output/build.log"
cmp fuzz/Cargo.lock "$output/Cargo.lock"

for target in "${targets[@]}"; do
  mkdir -p "$base/corpus/$target" "$output/artifacts/$target"
  CARGO_NET_OFFLINE=true cargo "+$toolchain" fuzz run "$target" \
    "$base/corpus/$target" "$repo_root/fuzz/corpus/$target" -- \
    "-max_total_time=$seconds" "-seed=$seed" -max_len=4096 -timeout=5 \
    -rss_limit_mb=1024 -malloc_limit_mb=16 \
    "-artifact_prefix=$output/artifacts/$target/" -print_final_stats=1 \
    2>&1 | tee "$output/$target.log"
  cmp fuzz/Cargo.lock "$output/Cargo.lock"
done
