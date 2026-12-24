#!/usr/bin/env bash
# Tests hooks/dev-branch-guard.sh session-trailer push rule: a push whose
# outgoing commits - reachable from a refspec's source, else HEAD, and on
# no remote-tracking ref - carry a Claude-Session trailer is denied, the
# reason naming the commit and dev-instructions.md § Writing; a trailer
# already on a remote-tracking ref, a clean branch and a deletion pass.
# Companion of dev-push-guard.test.sh; helpers and fixtures mirror it.
# Run: bash scripts/test/dev-trailer-guard.test.sh
set -uo pipefail
# Never inherit a git environment - see scripts/test/isolation.test.sh.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
# Host git config must not leak into fixtures (the guard resolves
# init.defaultBranch; NOSYSTEM for Apple git's vendor config).
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
HOOK="$(git rev-parse --show-toplevel)/hooks/dev-branch-guard.sh"
EMPTY_HOME=$(mktemp -d); export HOME="$EMPTY_HOME"
fail=0
pass() { echo "ok - $1"; }
die()  { echo "not ok - $1"; fail=1; }

# Run the hook on a command from the current cwd; echo deny/allow.
run() {
  jq -nc --arg c "$1" '{tool_name:"Bash",tool_input:{command:$c}}' | bash "$HOOK" 2>/dev/null \
    | grep -q '"permissionDecision":"deny"' && echo deny || echo allow
}
reason() {
  jq -nc --arg c "$1" '{tool_name:"Bash",tool_input:{command:$c}}' | bash "$HOOK" 2>/dev/null \
    | jq -r '.hookSpecificOutput.permissionDecisionReason // ""'
}

# A repo on `main` with a working branch carrying a trailer commit.
T=$(mktemp -d); trap 'rm -rf "$T" "$EMPTY_HOME"' EXIT
git -c init.defaultBranch=main -C "$T" init -q
git -C "$T" config user.email t@e >/dev/null; git -C "$T" config user.name t >/dev/null
git -C "$T" commit -q --allow-empty -m init
git -C "$T" update-ref refs/remotes/origin/main HEAD
git -C "$T" switch -q -c feat/clean
git -C "$T" commit -q --allow-empty -m "clean work"
git -C "$T" switch -q -c feat/x
git -C "$T" commit -q --allow-empty -m "tagged work" -m "Claude-Session: https://example.test/s/1"
git -C "$T" commit -q --allow-empty -m "later work"
tagged=$(git -C "$T" rev-parse --short HEAD~1)
cd "$T"

[ "$(run "git push -u origin feat/x")" = deny ] \
  && pass "refspec sending a trailer commit denied" || die "trailer commit pushed by refspec"

r=$(reason "git push -u origin feat/x")
case "$r" in
  *"$tagged (\"tagged work\")"*"dev-instructions.md § Writing"*) pass "reason names the commit and the rule" ;;
  *) die "reason lacks the commit or the rule: $r" ;;
esac

[ "$(run "git push")" = deny ] && pass "bare push judged by HEAD" || die "bare push sent a trailer commit"

[ "$(run "git push origin HEAD:feat/y")" = deny ] \
  && pass "src:dst judged by its source" || die "HEAD:feat/y sent a trailer commit"

[ "$(run "git push -u origin feat/clean")" = allow ] \
  && pass "clean branch push allowed" || die "clean branch push denied"

[ "$(run "git push origin :feat/x")" = allow ] \
  && pass "deletion push allowed" || die "deletion push denied"

# Once a remote-tracking ref holds the trailer commit it is no longer
# outgoing; the later commit alone is.
git update-ref refs/remotes/origin/feat/x HEAD~1
[ "$(run "git push origin feat/x")" = allow ] \
  && pass "trailer already on a remote-tracking ref allowed" || die "pushed trailer commit still judged outgoing"

(( fail == 0 )) && echo "dev-trailer-guard.test: OK"
exit $fail
