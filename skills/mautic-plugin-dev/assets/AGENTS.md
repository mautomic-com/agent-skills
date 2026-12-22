# AGENTS.md: <Plugin name> (<Name>Bundle)

Instructions for anyone changing this plugin, human or AI agent, in any editor or tool.
This file is the map: details live in `docs/`, checks in `harness/`, and CI runs the same checks.

## Golden rule

**Never modify Mautic itself.** Change only files in this repository. CI clones `mautic/mautic` (branch `7.x`),
so anything patched in a local Mautic is missing there.

## Where things are

| What | Where |
|---|---|
| Local setup, commands, releasing | `docs/development.md` |
| How the plugin is built | `docs/architecture.md` |
| What to build next | GitHub issues of this repository |
| Mautic core pitfalls | Mautic's own guide: `../../AGENTS.md` and `../../.agents/skills/mautic-dev/SKILL.md` |

Optional: the `mautic-plugin-dev` skill from mautomic-com/agent-skills adds general knowledge about Mautic plugins.
Nothing here depends on it.

## Commands

The plugin must sit at `<mautic>/plugins/<Name>Bundle`. The scripts find Mautic from there and use DDEV when it is
installed.

```bash
harness/check.sh            # everything CI runs
harness/test.sh [unit|functional|all] [FILTER]   # --fresh first after entity changes
harness/lint.sh [--fix]     # PHPStan + PHP CS Fixer, plugin only
harness/reset.sh            # reinstall Mautic with the plugin (and demo data), before browser checks
```

## Workflow for a change

1. Read the issue. Ask if anything is unclear.
2. Branch from an up-to-date `main`.
3. Build it with tests; follow Mautic's patterns (copy from the nearest class here or in core).
4. `harness/check.sh` until it passes.
5. UI change: `harness/reset.sh`, then check it in a browser, with any admin theme on and off.
6. PR with what changed, test results, browser checks, decisions; `CHANGELOG.md` for user-visible changes.
7. Report the work as done only when CI passes.

## Principles

<The few rules that matter most for this plugin, each enforced by a script or test where possible.>

## Known pitfalls

| Situation | What to do |
|---|---|
| <symptom> | <fix> |
