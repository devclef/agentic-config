# agentic-config

My deployment of [oompah](https://github.com/devclef/oompah): which agent
harness works which ticket, across my projects.

- `routing.json`: the harnesses, the default policy and the projects. The
  dispatcher on each Kiro Crew reads it from `main` on every tick, so a change
  here takes effect within a minute.
- Issue #1: the Crews' heartbeats. Don't delete its comments.

## Changing who does what

Edit `routing.json` and push. CI checks it; a file that fails the check is
ignored by the dispatchers, which keep using the last good one.

| I want to | Change |
|---|---|
| Use another harness for everything | `defaults.harness` |
| Use another harness for one role | `defaults.roles.<role>.harness` |
| Have another harness write specs | `defaults.roles.spec-author.harness` |
| Change how specs are approved | `defaults.roles.spec-author.review` and `.merge` |
| Change where failing tickets go | `defaults.escalation` and `defaults.fix_runs` |
| Change what happens when a harness is down | `defaults.fallback` |
| Change a harness's model | `harnesses.<name>.model`, then run `install-agents` on that Crew |
| Do any of this for one project only | the same keys under `projects.<repo>` |
| Do it for one ticket | a label on the issue: `harness:`, `reviewer:`, `approval:`, `escalate:`, `fallback:` |

In labels Kiro is called `k` (`harness:k`, `reviewer:k`, ...; `harnesses.kiro.label`).
The Kiro GitHub app starts its own session on any issue label with "kiro" in its
name, so a `harness:kiro` label puts two agents on the ticket.

To see what a ticket would do:

    python3 oompah_dispatch.py explain routing.json devclef/oxidize backend-dev harness:claude

The keys and labels are described in oompah's README.

## This repo is in the loop too

A ticket here labelled `agent:config` is worked by an agent like any other:
it may change `routing.json` and this README, nothing else
(`.github/agents.json`). Its pull requests wait for me to merge them
(`merge: human` under this repo in `routing.json`), because a merge here
changes what every Crew does within a minute.
