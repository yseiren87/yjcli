#!/usr/bin/env bash
# Publish yjcli to PyPI: checks -> unit tests + e2e -> build + PyPI dry-run -> publish.
#
#   ./release.sh
#
# It asks nothing and never changes the version, commits, tags or pushes: raise the
# version (uv version <x.y.z> --no-sync) and commit first; tag and push afterwards
# (CLAUDE.md, "Commits, pushes and versions"). If the publish fails, run it again.
#
# The token is read from .env.release (git-ignored) or the environment:
#   UV_PUBLISH_TOKEN=pypi-...        required for the PyPI dry-run and publish
set -euo pipefail

cd "$(dirname "$0")"
PACKAGE="yjcli"
BRANCH="main"

if [ -t 1 ] || [ -t 2 ]; then
  BOLD=$'\033[1m'; RESET=$'\033[0m'
  RED=$'\033[31m'; GREEN=$'\033[32m'; CYAN=$'\033[36m'
else
  BOLD=""; RESET=""; RED=""; GREEN=""; CYAN=""
fi

info() { printf '  %s\n' "$*"; }
ok()   { printf '  %s✔ %s%s\n' "$GREEN" "$*" "$RESET"; }
fail() { printf '\n  %s✘ %s%s\n\n' "$RED" "$*" "$RESET" >&2; exit 1; }
step() { printf '\n%s━━━ Step %s/4 · %s ━━━%s\n' "$CYAN$BOLD" "$1" "$2" "$RESET"; }

published_version() {
  curl -fsS --max-time 10 "https://pypi.org/pypi/${PACKAGE}/json" \
    | python3 -c 'import json,sys; print(json.load(sys.stdin)["info"]["version"])'
}

on_pypi() {
  curl -fs --max-time 10 -o /dev/null "https://pypi.org/pypi/${PACKAGE}/$1/json"
}

newer() {  # newer <a> <b>: true when version a > version b
  python3 -c 'import sys
k = lambda v: [int(x) for x in v.split("+")[0].split(".")]
sys.exit(0 if k(sys.argv[1]) > k(sys.argv[2]) else 1)' "$1" "$2"
}

case "${1:-}" in
  "") ;;
  -h|--help) sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
  *) echo "unknown option: $1 (see --help)"; exit 2 ;;
esac

printf '\n%s  yjcli release%s\n' "$BOLD" "$RESET"

step 1 "Checks"
for cmd in uv git curl python3; do
  command -v "$cmd" >/dev/null || fail "missing command: $cmd"
done
if [ -f .env.release ]; then
  set -a
  # shellcheck disable=SC1091
  . ./.env.release
  set +a
fi
[ -n "${UV_PUBLISH_TOKEN:-}" ] || fail "UV_PUBLISH_TOKEN is not set (put it in .env.release or export it)."
branch="$(git branch --show-current)"
[ "$branch" = "$BRANCH" ] || fail "Releases are cut from '$BRANCH' (current: '$branch')."
git fetch -q origin "$BRANCH"
behind="$(git rev-list --count "HEAD..origin/$BRANCH")"
[ "$behind" -eq 0 ] || fail "Local $BRANCH is $behind commit(s) behind origin/$BRANCH. Pull first."
[ -z "$(git status --porcelain)" ] || fail "Working tree is not clean: commit the work and the version first."
VERSION="$(uv version --short 2>/dev/null)"
published="$(published_version)" || fail "Could not read the latest version from PyPI."
newer "$VERSION" "$published" || fail "$VERSION is not newer than PyPI's $published: raise the version (uv version <x.y.z> --no-sync)."
on_pypi "$VERSION" && fail "$VERSION is already on PyPI."
ok "$PACKAGE $VERSION (PyPI: $published), commit $(git rev-parse --short HEAD)"

step 2 "Tests"
uv run -q python -m unittest discover -s tests || fail "Unit tests failed."
scripts/e2e.sh || fail "E2E scenarios failed (see sandbox/)."
ok "All tests passed."

step 3 "Build + PyPI dry-run"
rm -rf dist
uv build -q --out-dir dist
for f in dist/*; do info "$(basename "$f")"; done
uv publish --dry-run dist/* >/dev/null
ok "PyPI dry-run passed (nothing uploaded)."

step 4 "Publish to PyPI"
uv publish dist/* || fail "uv publish failed: run ./release.sh again."
ok "Published ${PACKAGE} ${VERSION} to PyPI."
info "https://pypi.org/project/${PACKAGE}/${VERSION}/"
info "Next: tag the commit (Release-<YYYYMMDD>-<NNN>) and push it when asked."
