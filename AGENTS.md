# AGENTS.md: Mautomic agent skills

This repository holds skills for AI coding agents, in the open Agent Skills format. Instructions for changing them,
for humans and agents alike.

## Layout

```
skills/<name>/
├── SKILL.md          # frontmatter (name, description) + the instructions; keep it under ~200 lines
├── references/       # longer material SKILL.md links to, read only when needed
├── scripts/          # executable helpers (none yet)
└── assets/           # templates and files to copy into other repositories
install.sh            # links skills/* into personal skill folders of installed tools
.claude-plugin/       # manifest so Claude Code can install the repository as a plugin
```

## Rules for a skill

- **Tool-neutral.** No instructions tied to one editor, agent or browser tool. Describe what to achieve; any tool
  should be able to follow it.
- **`name`** is lowercase with hyphens and equals the folder name. **`description`** says what the skill does and
  when to use it, in concrete words an agent can match a task against (it is all the agent sees before loading).
- **General knowledge only.** Anything specific to one plugin belongs in that plugin's repository (`AGENTS.md`,
  `docs/`, `harness/`). A plugin must work without these skills.
- **Don't repeat Mautic's own guide** (`AGENTS.md` and `.agents/skills/mautic-dev/` in Mautic): point to it.
- **Facts, checked.** Every pitfall comes from something that actually happened, with the symptom first and the fix
  after. Remove advice when Mautic changes and it stops being true.
- **Templates in `assets/` must work as copied.** When you change one, try it in a real plugin before merging.
- No secrets, personal paths or local passwords.

## Checks

CI (`.github/workflows/ci.yml`) validates frontmatter, JSON manifests and shell syntax. Run the same locally:

```bash
./check.sh
```

## Versioning

Bump `version` in `.claude-plugin/plugin.json` when a skill changes in a way users should pick up, and note it in
`CHANGELOG.md`.
