#!/usr/bin/env bash
# One entry point for "is this change OK?": the Crew Task Runner runs it after
# every agent step (taskrunner.test_command), and agents' work must pass it.
# The CI workflow runs the same script. Owner-only: agents must not edit it.
set -euo pipefail
cd "$(dirname "$0")/.."
export PYTHONDONTWRITEBYTECODE=1

step() { echo; echo "==> $*"; }

# The check is the dispatcher's own: the copy on oompah's main, the one the
# Crews install from.
step "fetch the dispatcher's routing check"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL --retry 3 -o "$tmp/oompah_dispatch.py" \
  https://raw.githubusercontent.com/devclef/oompah/main/oompah_dispatch.py

step "routing.json is valid"
python3 "$tmp/oompah_dispatch.py" check routing.json

echo
echo "All checks passed."
