#!/usr/bin/env bash
set -euo pipefail

run=(docker run --rm --platform "$2")
"${run[@]}" --mount "type=bind,src=$PWD/tests/bind-host.mjs,dst=/tmp/bind-host.mjs,readonly" \
  "$1" node /tmp/bind-host.mjs >&2
"${run[@]}" "$1" sh -c 'node --version && codex --version && claude --version' >&2
version=$("${run[@]}" "$1" node --input-type=commonjs -p 'require("./package.json").version')
if [[ "$version" != "${3:?expected package version}" ]]; then
  echo 'Package version differs from the pinned upstream source' >&2
  exit 1
fi
printf 'Verified Discordinator %s\n' "$version"
