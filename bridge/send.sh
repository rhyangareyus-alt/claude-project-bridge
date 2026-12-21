#!/usr/bin/env bash
# Send one bridge note: writes it (and an optional STATE line), commits, pushes with retry.
# The bridge workflow then posts it as a bot comment on the PR of every agent named on its To: line.
# Usage, from the repo root on branch bridge:
#   bridge/send.sh <your-tag> <topic-slug> < note.md
#   STATE="<one line>" bridge/send.sh builder done <<'N'
#   From: builder
#   To: manager
#   Needs answer: no
#
#   Shipped the parser fix.
#   N
set -euo pipefail
from="${1:?your tag}"; topic="${2:?topic slug}"
cd "$(git rev-parse --show-toplevel)"
grep -qE "^${from}[[:space:]]" bridge/agents.conf || { echo "unknown tag $from, see bridge/agents.conf" >&2; exit 2; }
f="bridge/$(date -u +%Y-%m-%d-%H%M)-${from}-${topic}.md"
[ -e "$f" ] && f="bridge/$(date -u +%Y-%m-%d-%H%M%S)-${from}-${topic}.md"
note=$(cat)
set_state() {
  [ -n "${STATE:-}" ] || return 0
  python3 -I - "$from" "$STATE" <<'P'
import sys,re
who,line=sys.argv[1],sys.argv[2].replace("\n"," ")
p="bridge/STATE.md"; t=open(p).read()
t,n=re.subn(rf"(?m)^{re.escape(who)}:.*$", lambda m: f"{who}: {line}", t)
if not n: t=t.rstrip("\n")+f"\n{who}: {line}\n"
open(p,"w").write(t)
P
}
make_commit() {
  printf '%s\n' "$note" > "$f"
  set_state
  git add "$f" bridge/STATE.md
  git commit -qm "Bridge: $from $topic"
}
make_commit
for i in 1 2 3 4 5; do
  if git push -q origin HEAD:bridge 2>/dev/null; then
    ours=$(git rev-parse HEAD); git fetch -q origin bridge
    if git merge-base --is-ancestor "$ours" origin/bridge; then echo "pushed $f at $(date -u +%H:%M:%SZ)"; exit 0; fi
  fi
  # Rejected because another agent pushed first. Rebase. On conflict (usually STATE.md),
  # drop our commit, catch up, and rebuild it from the saved note and STATE line.
  git fetch -q origin bridge
  if ! git rebase -q origin/bridge 2>/dev/null; then
    git rebase --abort 2>/dev/null || true
    git reset -q --keep HEAD~1
    git rebase -q origin/bridge || { git rebase --abort 2>/dev/null; echo "local commits conflict with remote, fix by hand" >&2; exit 1; }
    make_commit
  fi
  sleep "$i"
done
echo "push failed" >&2; exit 1
