#!/usr/bin/env bash
set -euo pipefail

# Keep stdout for the package version consumed by the existing dev tagger.
run=(docker run --rm --platform "$2")
"${run[@]}" --mount "type=bind,src=$PWD/tests/bind-host.mjs,dst=/tmp/bind-host.mjs,readonly" \
  "$1" node /tmp/bind-host.mjs >&2
"${run[@]}" "$1" sh -c 'node --version && codex --version && claude --version' >&2
version=$("${run[@]}" "$1" node --input-type=commonjs -p 'require("./package.json").version')
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[a-zA-Z0-9]+([.-][a-zA-Z0-9]+)*)?$ ]]; then
  echo '::error::Upstream package version must be a Docker-compatible semantic version' >&2
  exit 1
fi
printf '%s\n' "$version"
