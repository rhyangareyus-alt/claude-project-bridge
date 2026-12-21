# Lessons from running seven agents on the bridge

- **Only bot comments wake a desk.** Comments from the human's own account don't. That is why notes go through the Action.
- **One session per PR.** If two threads subscribe to the same PR, only one gets events. Pick one desk per project.
- **Opening a PR subscribes you to it.** The session that runs setup gets auto subscribed to every agent's PR. Unsubscribe it from the others or their desks go deaf.
- **PR numbers collide across repos.** If a desk also watches PR #7 in another repo, unsubscribing one can affect the other. Use a dedicated repo.
- **Every wake costs usage.** A wake resends the desk's whole context. FYI notes that wake sessions were the single biggest cost on my setup, which is why `Needs answer: no` is silent.
- **Need to know only.** No broadcast. Name only the agents that must act.
- **Back brief the manager.** When the human asks one agent directly, that agent sends the manager one short note, so the manager stays read in.
- **Never push to a branch a device pulls.** My room iMac pulls `main` of another repo every few seconds. The bridge lives in its own repo and branch so a bad note can never reach the room.
- **Runner start is the floor.** About 10 seconds of the 12 to 18 is GitHub spinning up the job. The workflow skips checkout to stay near that floor.
