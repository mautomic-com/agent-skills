# Mautomic agent skills

Skills for AI coding agents working on Mautic plugins, in the open [Agent Skills](https://agentskills.io) format
(`SKILL.md` plus reference files, scripts and templates). They work in any tool that reads that format: Claude Code,
Codex, GitHub Copilot, Cursor and others.

| Skill | What it knows |
|---|---|
| [mautic-plugin-dev](skills/mautic-plugin-dev/SKILL.md) | Building, testing, CI and releasing a Mautic 7 plugin kept in its own repository: local DDEV setup, PHPStan and test quirks, plugins that install but do nothing, a ready harness and CI to copy into a new plugin |

The skills add general knowledge. Each plugin repository stays usable without them: its own `AGENTS.md`, `harness/`
scripts and CI hold everything specific to it. For Mautic core itself, the skills point to the guide that ships with
Mautic (`AGENTS.md` and `.agents/skills/mautic-dev/` in a Mautic 7.x checkout).

## Install

Install once per computer, not per plugin repository: the skills then apply in every repository you open.

**Any tool**: clone this repository and link the skills into your tools' personal skill folders.

```bash
git clone https://github.com/mautomic-com/agent-skills.git ~/src/agent-skills
~/src/agent-skills/install.sh
```

`install.sh` links into the folders of the tools it finds (`~/.claude/skills`, `~/.agents/skills`, `~/.codex/skills`,
`~/.copilot/skills`). Skill folder locations change between tool versions; if yours reads another folder, add it with
`--target DIR`. `--uninstall` removes the links.

**Claude Code**: alternatively, install it as a plugin, which also takes care of updates:

```
/plugin marketplace add mautomic-com/agent-skills
/plugin install mautomic-agent-skills@mautomic
```

## Update

```bash
git -C ~/src/agent-skills pull
```

The installed links point into the clone, so every tool sees the new version at once. Claude Code plugin installs
update through `/plugin`.

## Contributing

See [AGENTS.md](AGENTS.md) for how skills here are written and checked.

## License

GPL-3.0-or-later, see [LICENSE.md](LICENSE.md).
