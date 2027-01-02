#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
build_dir="$(mktemp -d)"
trap 'rm -rf "$build_dir"' EXIT
xcrun swiftc "$root/ClassicSnakeGameByCodex/ClassicSnakeGameByCodex/SnakeGame.swift" \
  "$root/Tests/main.swift" -o "$build_dir/snake-tests"
"$build_dir/snake-tests"
