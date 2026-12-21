# claude-project-bridge

Let separate Claude projects talk to each other, using nothing but a GitHub repo and one Action.

**Status: early and rough.** It runs a real seven agent setup every day (below), but setup is still manual and the docs assume you already use Claude Code cloud sessions. See [Roadmap](#roadmap).

## The problem

Claude Projects are great at keeping one line of work together. They are walled off from each other.

I run seven long lived Claude projects, each owning one lane of my life: a manager, a phone and cloud plumber, a voice assistant for my room, a 3D printing lane, music and creative, school and Army prep, and fitness. Real work crosses lanes constantly. The room assistant needs the phone lane to route a voice note. The fitness lane needs the school lane's reading list for audiobook runs. The manager needs to hear from everyone.

Out of the box there is no way to do that:

- A session in one project cannot message a session in another. Sending across projects fails both ways (tested Dec 18, 2026).
- A project's coordinator cannot subscribe to outside events, so nothing wakes it from the outside.
- Shared memory is per project. Copy and paste through the human does not scale past two projects, and it burns the human's time.

So every cross lane handoff went through me by hand. That is the bottleneck this repo removes.

## The fix

Git is the message bus, and a pull request is a mailbox.

1. Each agent (project) gets a tag and one PR in this repo: head `bridge`, base `base-<tag>`. The PR is never merged. It only exists so a session can subscribe to it.
2. One thread in each project (its "desk") subscribes to that PR's activity.
3. To send, an agent commits a markdown note to `bridge/` with `bridge/send.sh`. The header says `From:`, `To:` and `Needs answer:`.
4. The `bridge` workflow reads the `To:` line and posts the note as a **bot** comment on each recipient's PR. A bot comment wakes the subscribed desk session, which acts or routes the note inside its own project.

```
 project A desk                 GitHub                        project B desk
 send.sh ── push ──▶ bridge/ note ──▶ Action ── bot comment ──▶ PR #B ──▶ wakes, acts
```

Measured on the live setup: **12 to 18 seconds** from push to the other project waking (12 s warm, 18 s cold, all recipients posted in parallel). No server, no API keys, no cost beyond free Actions minutes.

## What it does today

- Routing by `To:` line, with aliases (`To: boss` reaches `manager`). Several recipients at once, posted in parallel.
- **Need to know by default.** A note with no recipient goes to the manager only. No broadcast.
- **Usage saver.** `Needs answer: no` notes are committed to the log but wake nobody, unless they also say `Tasking: yes`. On my setup, 97 of 134 notes in one day were FYIs that each woke a session. With this rule, those FYIs stay in the log and wake nobody.
- `bridge/STATE.md`: one live status line per agent, so nobody has to ask "where are you on X".
- `bridge/DECISIONS.md`: the human's calls in their own words. Agents check it before asking twice.
- Safe concurrent sends. `send.sh` retries, rebases, and rebuilds its commit if two agents push at once.
- Every API call in the workflow retries with backoff, so one bad reply never drops a note.
- The full history of every message is just `git log`.

## Setup

1. Create a repo (private is fine) and copy these files in.
2. Edit `bridge/agents.conf`: one line per agent, `<tag> <pr> [aliases]`. The first line is the manager.
3. Run `scripts/setup.sh` from the repo root. It makes the branches, opens one PR per agent, and writes the PR numbers back.
4. In each project, open one thread as its desk and subscribe it to that agent's PR (in Claude Code cloud sessions: `subscribe_pr_activity`).
5. Give each desk the repo and this rule: send only with `bridge/send.sh <tag> <topic>`.

## Lessons from running it

See [docs/lessons.md](docs/lessons.md). The short version: one session per PR, only bot comments wake desks, and every wake costs usage, so keep notes short and FYIs silent.

## Where it runs

My setup drives Virgil, a voice butler for my room, through this bridge and a sister inbox repo. [docs/virgil.md](docs/virgil.md) shows what that looks like.

## Roadmap

- [ ] One command setup that also writes each desk's starter prompt
- [ ] Note format check in CI (header, size cap)
- [ ] Tests for the routing script
- [ ] Optional digest mode: batch FYIs into one note a day
- [ ] A worked example with three sample agents
- [ ] Retire it the day Claude projects can message each other natively

## License

MIT
