#!/usr/bin/env bash
# Verify the exact tree or revision Git supplies to the hook.
set -euo pipefail

repo=$(git rev-parse --show-toplevel)
scratch=$(mktemp -d "${TMPDIR:-/tmp}/agentic-verify.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT

run_check() {
  printf 'Running:'
  printf ' %s' "$@"
  printf '\n'
  if "$@"; then
    printf 'PASS\n'
  else
    local status=$?
    printf 'FAIL (%s)\n' "$status" >&2
    return "$status"
  fi
}

verify() (
  local revision="$1" mode="$2" checkout="$scratch/$1"
  # Hooks can inherit the source repository and index through Git's environment.
  for name in $(git rev-parse --local-env-vars); do
    unset "$name"
  done
  printf 'Verifying %s %s\n' "$mode" "$revision"
  git clone -q --shared --no-checkout -- "$repo" "$checkout"
  cd "$checkout"
  if [[ "$mode" == "outgoing commit" ]]; then
    git checkout -q --detach "$revision"
  else
    git read-tree "$revision"
    git checkout-index --all
  fi
  # Pytest discovery must include all unit and integration tests.
  run_check uv run pytest -q
  if [[ "$mode" == "staged tree" ]]; then
    run_check uv run ruff check
    run_check uv run ruff format --check
    run_check uv run pyright
  fi
)

case "${1:-}" in
  staged)
    tree=$(git write-tree)
    verify "$tree" 'staged tree' </dev/null
    if [[ "$(git write-tree)" != "$tree" ]]; then
      printf 'The staged tree changed during verification. Run the checks again.\n' >&2
      exit 1
    fi
    ;;
  outgoing)
    while read -r local_ref local_oid remote_ref remote_oid; do
      [[ -n "$local_oid" && -n "$remote_ref" && -n "$remote_oid" ]] || exit 1
      if [[ "$local_ref" == "(delete)" ]]; then
        continue
      fi
      revision=$(git rev-parse --verify "$local_oid^{commit}")
      if [[ ! -d "$scratch/$revision" ]]; then
        verify "$revision" 'outgoing commit' </dev/null
      fi
    done
    ;;
  revision)
    revision=$(git rev-parse --verify "${2:?Provide the revision to verify}^{commit}")
    verify "$revision" 'outgoing commit' </dev/null
    ;;
  *)
    printf 'Usage: %s staged|outgoing|revision <commit>\n' "$0" >&2
    exit 2
    ;;
esac
