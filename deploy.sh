#!/usr/bin/env bash
set -euo pipefail

cat >&2 <<'MESSAGE'
ERROR: Legacy deployment is disabled.

This script previously published by force-pushing generated files to gh-pages.
That deployment method is intentionally retired.

Do not run this script and do not force-push to gh-pages.
The factory repository is for source code and validation only.
Each client repository must use a dedicated GitHub Actions Pages workflow
with an explicit client-identity check and an approved deployment step.
MESSAGE

exit 1
