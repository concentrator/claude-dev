#!/usr/bin/env bash
# dev-branch-guard.sh - PreToolUse hook (R-021, refined R-024/R-034/R-036/
# R-052/R-058).
# Refuses repo-mutating tool calls that would land on the trunk - the repo's
# default branch, resolved per is_trunk() below -
# so all work goes through a branch (git-workflow trunk rule). Reads the
# tool-call JSON on stdin; emits a PreToolUse "deny" decision when the
# write, commit, or push actually targets a trunk, for a force push in
# any spelling, and for a push sending a commit no remote-tracking ref
# holds that carries a Claude-Session trailer. Silent (allow) otherwise.
# Judges the real target, never the session cwd: a write is judged by the
# repo owning the (physically resolved) target path - tracked-side on a
# trunk denies from any cwd; gitignored, repo-less, or working-branch
# targets allow. A commit or push is judged by the repo it targets - the
# last literal `cd` or `git -C <path>` before it, else the cwd; a repo the
# same command creates (`git init`) and a compound `checkout -b && commit`
# are allowed. Fails open.
#
# It also refuses three moves that lose work, judged per command segment
# against the repo that segment targets: a `checkout`/`switch` into a
# repo's default branch while its tracked tree is dirty, and a
# `checkout -b|-B` or `switch -c|-C` creating a branch under that name;
# an irrecoverable discard - `git reset --hard/--merge/--keep` and
# `git stash drop/clear`, which no `stash pop` and no reflog bring back;
# and a whole-tree `checkout`/`restore` pathspec (`.`, `:/`, the repo's
# own top level), the named-path spellings passing
# (skills/dev/companions/seat-permissions.md § HEAD moves and whole-tree
# discards).
#
# This is a best-effort local tripwire against an accidental trunk mutation,
# not a boundary against a crafted evasion - the real gate is host branch
# protection + CI (git-workflow.md § Enforcement). It reads an arbitrary
# shell command by heuristic, so residual gaps (e.g. a quoted `-C "a b"`
# path) fail open toward that gate.
set -uo pipefail

input=$(cat)

deny() {
  # permissionDecisionReason must be JSON-encoded (handles quotes/newlines).
  local reason
  reason=$(printf '%s' "$1" | jq -Rs .)
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":%s}}\n' "$reason"
  exit 0
}

# is_trunk <repo> <branch> - the trunk is the repo's default branch:
# origin/HEAD, then init.defaultBranch, then the main/master literals
# when neither resolves.
is_trunk() {
  local def
  def=$(git -C "$1" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null)
  def=${def#origin/}
  [ -n "$def" ] || def=$(git -C "$1" config init.defaultBranch 2>/dev/null)
  if [ -n "$def" ]; then
    [ "$2" = "$def" ]
  else
    case "$2" in main | master) return 0 ;; *) return 1 ;; esac
  fi
}

tool=$(printf '%s' "$input" | jq -r '.tool_name // ""')
. "$(dirname -- "${BASH_SOURCE[0]}")/dev-hook-once.sh" 2>/dev/null \
  && global_hook_runs "${BASH_SOURCE[0]}" PreToolUse "$tool" && exit 0
case "$tool" in
  Write | Edit | NotebookEdit)
    # A file mutation is judged by the repo that OWNS the target path -
    # the session cwd is irrelevant (R-036). Resolve the target
    # physically (symlinks and dots; nearest existing ancestor +
    # not-yet-existing tail), find the owning repo from that ancestor,
    # and deny only what can land on a trunk: the owner's HEAD is a
    # trunk and the path is tracked-side there (check-ignore exit 1).
    # Ignored paths, a working-branch owner, no owner, and errors all
    # allow (fail open).
    path=$(printf '%s' "$input" | jq -r '.tool_input.file_path // .tool_input.notebook_path // ""')
    if [ -n "$path" ]; then
      case "$path" in /*) ;; *) path=$PWD/$path ;; esac
      # Physical target: walk to the nearest existing ancestor, resolve it
      # (pwd -P), keep the not-yet-existing tail. A ./.. component left in
      # the tail is folded lexically - nonexistent components cannot be
      # symlinks - and the walk re-runs on the folded path, so
      # `ghost/../repo/file` is judged by where it really lands.
      pass=0
      while :; do
        p=$path tail=
        while [ ! -d "$p" ] && [ "$p" != / ]; do
          tail=/$(basename -- "$p")$tail
          p=$(dirname -- "$p")
        done
        anc=$(cd "$p" 2>/dev/null && pwd -P)
        [ -n "$anc" ] || exit 0                     # unresolvable → fail open
        [ "$anc" = / ] && anc=
        target=$anc$tail
        [ -n "$target" ] || target=/
        case "${tail}/" in
          */../*|*/./*)
            folded= rest=$target/
            while [ -n "$rest" ]; do
              comp=${rest%%/*}; rest=${rest#*/}
              case "$comp" in ''|'.') ;; '..') folded=${folded%/*} ;; *) folded=$folded/$comp ;; esac
            done
            path=${folded:-/}
            pass=$((pass+1)); [ "$pass" -lt 3 ] || exit 0
            continue ;;
        esac
        break
      done
      # Follow a final-component symlink (bounded) - the write lands at
      # its destination, not at the link's name.
      hops=0
      while [ -L "$target" ] && [ "$hops" -lt 8 ]; do
        link=$(readlink -- "$target") || break
        case "$link" in /*) t=$link ;; *) t=${target%/*}/$link ;; esac
        d=$(cd "$(dirname -- "$t")" 2>/dev/null && pwd -P) || d=
        [ -n "$d" ] || break
        target=$d/$(basename -- "$t")
        hops=$((hops+1))
      done
      # Owning repo of the target; an owner with an unborn HEAD (fresh
      # `git init`, no commits) climbs to the enclosing repo - an
      # accidental nested init must not disable the guard for
      # outer-tracked files.
      jdir=$(dirname -- "$target")
      [ -d "$jdir" ] || jdir=${anc:-/}
      while :; do
        top=$(git -C "$jdir" rev-parse --show-toplevel 2>/dev/null)
        [ -n "$top" ] || exit 0                     # no owning repo → allow
        top=$(cd "$top" 2>/dev/null && pwd -P)
        [ -n "$top" ] || exit 0
        branch=$(git -C "$top" rev-parse --abbrev-ref HEAD 2>/dev/null) && break
        [ "$top" != / ] || exit 0
        jdir=$(dirname -- "$top")                   # unborn → climb
      done
      is_trunk "$top" "$branch" || exit 0           # owner on a working branch → allow
      git -C "$top" check-ignore -q -- "$target" 2>/dev/null
      [ $? -eq 1 ] || exit 0                        # ignored or error → allow
      deny "branch-guard: refusing $tool into '$top' on '$branch', its default branch. Cut a working branch there first - git switch -c <prefix>/<slug> (prefixes: git-workflow.md § Trunk)."
    fi
    # No path in the call: keep the conservative cwd-repo judgment.
    branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null) || exit 0
    [ -n "$branch" ] || exit 0
    is_trunk . "$branch" || exit 0
    deny "branch-guard: refusing $tool on '$branch', the default branch. Cut a working branch first - git switch -c <prefix>/<slug> (prefixes: git-workflow.md § Trunk)." ;;
  Bash)
    cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // ""')
    # Global-option skipper (-c key=val, -C path, --flag) shared by the
    # commit detector and the branch-create exemption. Quote characters
    # end the match, so a quoted value cannot smuggle tokens into either
    # pattern.
    opt="([[:space:]]+-[^[:space:]\"']+([[:space:]]+[^[:space:]\"'-][^[:space:]\"']*)?)*"

    # Judge the repo a git call targets: the later of the last `git -C
    # <path>` and the last command-head `cd <path>` in the text before it
    # (both via a greedy prefix), else the cwd. A cd target with expansion
    # characters cannot be read from the call text - rc 1, caller fails
    # open.
    Crx="^(.*)git[[:space:]]+-C[[:space:]]+([^[:space:]]+)"
    cdrx="^(.*)(^|[;&|])[[:space:]]*cd[[:space:]]+([^;&|[:space:]]+)"
    resolve_target() {
      local before="$1" cpos=-1 dpos=-1 cval= dval=
      if [[ "$before" =~ $Crx ]]; then cpos=${#BASH_REMATCH[1]} cval="${BASH_REMATCH[2]}"; fi
      if [[ "$before" =~ $cdrx ]]; then dpos=${#BASH_REMATCH[1]} dval="${BASH_REMATCH[3]}"; fi
      if (( dpos > cpos )); then
        case "$dval" in *[\$\`\"\']*) return 1 ;; esac
        printf '%s' "$dval"
      elif (( cpos >= 0 )); then
        printf '%s' "$cval"
      else
        printf '.'
      fi
    }

    # Push rules (R-058). Every push in the text is judged from its own
    # command segment - command-head anchored, so echo text never triggers -
    # covering the spellings the settings deny pair misses. The scan walks
    # pushes last-to-first: judge the last one, truncate to its prefix,
    # repeat.
    Prx="^(.*)(^|[;&|])[[:space:]]*git${opt}[[:space:]]+push([[:space:]]|\$)"
    pscan="${cmd//$'\n'/;}"
    while [[ "$pscan" =~ $Prx ]]; do
      phead="${BASH_REMATCH[0]}"
      pseg="${pscan:${#phead}}"
      pseg="${pseg%%[;&|]*}"
      # One token walk: force spellings deny outright; the first bare
      # token is the remote, later ones are refspecs.
      seen_remote=0 refspecs=()
      set -f
      for tok in $pseg; do
        case "$tok" in
          -f | --force | --force-with-lease | --force-with-lease=*)
            deny "branch-guard: refusing 'git push' carrying '$tok' - a force push in any spelling is denied (git-workflow § Enforcement)." ;;
          +*)
            deny "branch-guard: refusing 'git push' carrying the forced refspec '$tok' - a force push in any spelling is denied (git-workflow § Enforcement)." ;;
          -*) ;;
          *) if (( seen_remote )); then refspecs+=("$tok"); else seen_remote=1; fi ;;
        esac
      done
      set +f
      # A push targeting the default branch: any refspec whose destination
      # is the target repo's trunk; a push with no refspec, or a HEAD
      # destination, is judged by that repo's HEAD. The prefix ends at this
      # push's own command word, so an earlier "push" substring in the text
      # cannot corrupt the -C/cd resolution.
      pbefore="${phead%push*}"
      pdir=$(resolve_target "$pbefore") || exit 0
      if (( ${#refspecs[@]} )); then
        for rs in "${refspecs[@]}"; do
          dest="${rs##*:}"; dest="${dest#refs/heads/}"
          if [ "$dest" = HEAD ]; then
            dest=$(git -C "$pdir" rev-parse --abbrev-ref HEAD 2>/dev/null)
            [ -n "$dest" ] || continue
          fi
          is_trunk "$pdir" "$dest" \
            && deny "branch-guard: refusing 'git push' - refspec '$rs' targets the default branch; deliver via an MR/PR (git-workflow § Enforcement)."
        done
      else
        pbr=$(git -C "$pdir" rev-parse --abbrev-ref HEAD 2>/dev/null)
        [ -n "$pbr" ] && is_trunk "$pdir" "$pbr" \
          && deny "branch-guard: refusing a bare 'git push' on '$pbr' - it targets the default branch; deliver via an MR/PR (git-workflow § Enforcement)."
      fi
      # A session trailer on an outgoing commit - one on no remote-tracking
      # ref - reachable from what the push sends: each refspec's source,
      # else HEAD. A deletion (empty source) sends none; an unresolvable
      # source passes.
      srcs=() sent=(HEAD)
      (( ${#refspecs[@]} )) && sent=("${refspecs[@]}")
      for rs in "${sent[@]}"; do
        src="${rs%%:*}"
        [ -n "$src" ] && git -C "$pdir" rev-parse -q --verify "$src^{commit}" >/dev/null 2>&1 \
          && srcs+=("$src")
      done
      if (( ${#srcs[@]} )); then
        tcommit=$(git -C "$pdir" log --format='%h ("%s")%x1f%(trailers:key=Claude-Session,valueonly,separator=%x20)' \
          "${srcs[@]}" --not --remotes -- 2>/dev/null | awk -F '\037' '$2 != "" { print $1; exit }')
        [ -n "$tcommit" ] \
          && deny "branch-guard: refusing 'git push' - outgoing commit $tcommit carries a Claude-Session trailer, and a commit carries no trailer (dev-instructions.md § Writing); drop it from the unpushed commit, then push."
      fi
      pscan="$pbefore"
    done

    # tree_wide <dir> <segment token>... - print the pathspec naming the
    # whole tree of the repo at <dir>, rc 0; rc 1 when none does. Options
    # are skipped, and a tree-ish a `--` separator marks off is dropped.
    # Two stages per remaining word: the literal forms, matched as text, so
    # `.` is refused whatever directory the segment runs from; then a
    # physical comparison against the repo's top level. Anything
    # unreadable - no repo, a pathspec that is not a directory, a word
    # carrying an expansion - passes.
    tree_wide() {
      local dir="$1" top= p rp sep=0 after=0
      shift
      for p in "$@"; do [ "$p" = -- ] && sep=1; done
      for p in "$@"; do
        [ "$p" = -- ] && { after=1; continue; }
        (( sep )) && (( ! after )) && continue    # tree-ish/options before --
        case "$p" in
          -*) continue ;;
          . | ./ | :/ | :/.) printf '%s' "$p"; return 0 ;;
          *[\$\`\"\'\*\?\[]*) continue ;;
        esac
        if [ -z "$top" ]; then
          top=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || return 1
          [ -n "$top" ] || return 1
          top=$(cd "$top" 2>/dev/null && pwd -P) || return 1
        fi
        rp=$(cd "$dir" 2>/dev/null && cd "$p" 2>/dev/null && pwd -P) || continue
        [ "$rp" = "$top" ] && { printf '%s' "$p"; return 0; }
      done
      return 1
    }

    # HEAD moves and whole-tree discards (R080-T007). Same last-to-first
    # segment walk as the push scan, command-head anchored so text inside
    # an `echo` never triggers; the three branches judge a segment
    # independently and every unresolvable repo or target passes.
    Hrx="^(.*)(^|[;&|])[[:space:]]*git${opt}[[:space:]]+(checkout|switch|restore|reset|stash)([[:space:]]|\$)"
    hscan="${cmd//$'\n'/;}"
    while [[ "$hscan" =~ $Hrx ]]; do
      hhead="${BASH_REMATCH[0]}" hpre="${BASH_REMATCH[1]}" hverb="${BASH_REMATCH[5]}"
      hseg="${hscan:${#hhead}}"; hseg="${hseg%%[;&|]*}"
      hbefore="${hhead%"$hverb"*}"
      hscan="$hpre"
      # The reason lines' <cmd>: the slice the predicate judged - this
      # segment's command-head `git` to the segment's end, trimmed.
      hcmd="${hhead:${#hpre}}$hseg"; hcmd="${hcmd#[;&|]}"
      hcmd="${hcmd#"${hcmd%%[![:space:]]*}"}"; hcmd="${hcmd%"${hcmd##*[![:space:]]}"}"
      set -f; hargs=($hseg); set +f
      (( ${#hargs[@]} )) || continue
      # 1) An irrecoverable discard - a token read over the segment, so it
      # needs no repo and runs ahead of anything that resolves a path.
      if [ "$hverb" = reset ] || [ "$hverb" = stash ]; then
        for tok in "${hargs[@]}"; do
          case "$hverb:$tok" in
            reset:--hard | reset:--merge | reset:--keep | stash:drop | stash:clear)
              deny "branch-guard: refusing '$hcmd' - it discards work no 'git stash pop' and no reflog bring back; commit first, or take a spelling that keeps it: 'git reset' without '--hard', 'git stash push' (seat-permissions § HEAD moves and whole-tree discards)." ;;
          esac
          [ "$hverb" = stash ] && break     # only the word after `stash` is its subcommand
        done
        continue
      fi
      hdir=$(resolve_target "$hbefore") || continue
      # 2) An entry into the default branch, or a branch created under its
      # name. The create test runs first: a `-b|-B|-c|-C` segment is judged
      # by its new name alone, never by the tree.
      if [ "$hverb" != restore ]; then
        hnew= hdst= hsep=0 hwant=0
        for tok in "${hargs[@]}"; do
          if (( hwant )); then hnew="$tok"; break; fi
          case "$tok" in
            --) hsep=1; break ;;
            -b | -B | -c | -C) hwant=1 ;;
            -*) ;;
            *) [ -n "$hdst" ] || hdst="$tok" ;;
          esac
        done
        htop=$(git -C "$hdir" rev-parse --show-toplevel 2>/dev/null)
        [ -n "$htop" ] && htop=$(cd "$htop" 2>/dev/null && pwd -P)
        if [ -n "$htop" ] && [ -n "$hnew" ]; then
          is_trunk "$htop" "$hnew" \
            && deny "branch-guard: refusing '$hcmd' - it creates a branch named as the default branch of '$htop'; a working branch is named '<prefix>/<slug>' (git-workflow § Trunk)."
        elif [ -n "$htop" ] && [ -n "$hdst" ] && (( hsep == 0 )) && is_trunk "$htop" "$hdst" \
          && [ -n "$(git -C "$hdir" status --porcelain --untracked-files=no 2>/dev/null)" ]; then
          deny "branch-guard: refusing '$hcmd' - it enters the default branch of '$htop' with uncommitted work; commit or discard first - work reaches the trunk through a working branch and an MR/PR, never carried onto it (git-workflow § Trunk)."
        fi
      fi
      # 3) A whole-tree path restore. `switch` takes no pathspec.
      if [ "$hverb" != switch ] && hbad=$(tree_wide "$hdir" "${hargs[@]}"); then
        deny "branch-guard: refusing '$hcmd' - it discards every uncommitted change under '$hbad'; name the paths to restore, and leave the whole-tree revert to the runner's halt (run.md § Question resolution)."
      fi
    done

    # Only guard commands that actually commit. The boundary after
    # `commit` leaves plumbing (git commit-tree / commit-graph) alone.
    crx="(^|[^[:alnum:]-])git${opt}[[:space:]]+commit([[:space:]]|\$)"
    [[ "$cmd" =~ $crx ]] || exit 0

    # Everything up to the first `commit` - a branch created/switched here
    # first means the commit lands off the trunk.
    before="${cmd%%commit*}"
    before="${before//$'\n'/;}"   # newlines separate commands too, like ;&|

    # A repo this same command creates is not project work: a command-head
    # `git init` before the commit allows (R-052). It is the only signal
    # readable from the call text when the fixture path is a runtime
    # variable.
    irx="(^|[;&|]+)[[:space:]]*git${opt}[[:space:]]+init([[:space:];&|]|\$)"
    [[ "$before" =~ $irx ]] && exit 0

    # Judge the repo the commit targets (resolve_target above).
    dir=$(resolve_target "$before") || exit 0

    # Treat `checkout -b` / `switch -c` as a branch-create only when it is
    # an actual command head (start, or after a shell separator), names a
    # non-trunk branch, and happened in the SAME repo the commit targets -
    # a branch created elsewhere does not cover this commit. The checkout's
    # own repo comes from its `-C`, else the last cd before it, else the
    # cwd; a cd target only expansion could resolve forfeits the exemption
    # rather than guessing.
    xrx="^(.*)(^|[;&|]+)[[:space:]]*git${opt}[[:space:]]+(checkout|switch)([[:space:]]+-[^[:space:]]+)*[[:space:]]+(-b|-c)[[:space:]]+([^[:space:]]+)"
    if [[ "$before" =~ $xrx ]]; then
      xpre="${BASH_REMATCH[1]}"
      xseg="${BASH_REMATCH[0]:${#xpre}}"
      xbr="${BASH_REMATCH[8]}"
      codir=
      if [[ "$xseg" =~ -C[[:space:]]+([^[:space:]]+) ]]; then
        codir="${BASH_REMATCH[1]}"
      elif [[ "$xpre" =~ $cdrx ]]; then
        case "${BASH_REMATCH[3]}" in *[\$\`\"\']*) ;; *) codir="${BASH_REMATCH[3]}" ;; esac
      else
        codir="."
      fi
      if [ -n "$codir" ]; then
        cotop=$(git -C "$codir" rev-parse --show-toplevel 2>/dev/null)
        citop=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)
        [ -n "$cotop" ] && [ "$cotop" = "$citop" ] && ! is_trunk "$cotop" "$xbr" && exit 0
      fi
    fi

    branch=$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null) || exit 0
    is_trunk "$dir" "$branch" && deny "branch-guard: refusing 'git commit' on '$branch', the default branch. Cut a working branch first - git switch -c <prefix>/<slug> (prefixes: git-workflow.md § Trunk)." ;;
esac

exit 0
