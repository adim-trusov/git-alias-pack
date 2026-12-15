#!/usr/bin/env bash
# tests for bin/git-guard
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
GUARD="$ROOT/bin/git-guard"
fails=0

run_case() {
	name="$1"
	expected="$2"
	shift 2
	"$@" >/dev/null 2>&1
	status=$?
	if [ "$status" -eq "$expected" ]; then
		printf 'ok   %s\n' "$name"
	else
		printf 'FAIL %s (expected %s, got %s)\n' "$name" "$expected" "$status"
		fails=$((fails + 1))
	fi
}

[ -x "$GUARD" ] || chmod +x "$GUARD"

run_case "protected force is blocked" 1 env GIT_GUARD_ALLOW_FORCE=0 "$GUARD" --branch main --force
run_case "override lets it through" 0 env GIT_GUARD_ALLOW_FORCE=1 "$GUARD" --branch main --force
run_case "feature branch force is fine" 0 env GIT_GUARD_ALLOW_FORCE=0 "$GUARD" --branch feat/x --force
run_case "plain push to main is fine" 0 env GIT_GUARD_ALLOW_FORCE=0 "$GUARD" --branch main
run_case "custom protected list" 1 env GIT_GUARD_PROTECTED="trunk" GIT_GUARD_ALLOW_FORCE=0 "$GUARD" --branch trunk --force
run_case "list exits clean" 0 "$GUARD" --list
run_case "help exits clean" 0 "$GUARD" --help
run_case "unknown flag is usage error" 2 "$GUARD" --nope
run_case "missing branch value" 2 "$GUARD" --branch

if [ "$fails" -ne 0 ]; then
	printf '%s failing case(s)\n' "$fails"
	exit 1
fi

printf 'all guard cases passed\n'
