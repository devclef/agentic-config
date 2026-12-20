#!/usr/bin/env bash
# One entry point for "is this change OK?": the Crew Task Runner runs it after
# every agent step (taskrunner.test_command), and agents' work must pass it.
# The CI workflow runs the same script. Owner-only: agents must not edit it.
set -euo pipefail
cd "$(dirname "$0")/.."
export PYTHONDONTWRITEBYTECODE=1

step() { echo; echo "==> $*"; }
pin() { python3 -c 'import json,sys; print(json.load(open("routing.json"))["oompah"].get(sys.argv[1], sys.argv[2]))' "$1" "${2:-}"; }

# The check is the dispatcher's own, from the release this file names: the
# same file the Crews will run.
step "fetch the dispatcher release routing.json names"
repo="$(pin repo devclef/oompah)"; version="$(pin version)"; want="$(pin sha256)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL --retry 3 -o "$tmp/oompah_dispatch.py" \
  "https://raw.githubusercontent.com/$repo/$version/oompah_dispatch.py"

step "its SHA-256 is the one routing.json names"
got="$(sha256sum "$tmp/oompah_dispatch.py" | cut -d' ' -f1)"
if [[ "$got" != "$want" ]]; then
  echo "oompah $version has SHA-256 $got, but routing.json says $want"
  exit 1
fi

step "routing.json is valid for $version"
python3 "$tmp/oompah_dispatch.py" check routing.json

echo
echo "All checks passed."
