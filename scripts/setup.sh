#!/usr/bin/env bash
# One time setup: makes the bridge branch, one base-<tag> branch per agent, and one PR per agent
# (head bridge, base base-<tag>). Writes each PR number back into bridge/agents.conf.
# Needs: gh logged in with push rights, run from the repo root on main.
# The PRs are mailboxes. Never merge them.
set -euo pipefail
repo=$(gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null || gh api repos/:owner/:repo --jq .full_name)
git checkout -q main
root=$(git rev-parse HEAD)
git push -q origin main
git checkout -q -B bridge
tags=$(grep -vE '^\s*(#|$)' bridge/agents.conf | awk '{print $1}')
for t in $tags; do
  git push -q origin "$root:refs/heads/base-$t"
done
# The PRs need a diff, so the bridge branch carries one commit the bases don't have.
git commit -q --allow-empty -m "Open the bridge"
git push -q -u origin bridge
for t in $tags; do
  n=$(gh api "repos/$repo/pulls" -f head=bridge -f base="base-$t" -f title="Bridge desk: $t" \
      -f body="Mailbox for agent \`$t\`. The session that runs this agent's desk subscribes to this PR. Never merge." --jq .number)
  sed -i -E "s/^($t[[:space:]]+)[0-9]+/\1$n/" bridge/agents.conf
  echo "$t -> PR #$n"
done
git add bridge/agents.conf
git commit -qm "Bridge: PR numbers"
git push -q origin bridge
echo "Done. In each agent's desk session, subscribe to its PR."
