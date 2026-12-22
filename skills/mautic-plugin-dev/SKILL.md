---
name: mautic-plugin-dev
description: Build, test, check in CI and release a Mautic 7 plugin kept in its own repository and installed at plugins/<Name>Bundle in a Mautic checkout. Use when creating a new Mautic plugin or its harness, setting up a local DDEV Mautic for plugin work, running a plugin's PHPUnit, PHPStan or CS checks, writing its GitHub Actions CI, releasing it, or debugging a plugin that installs but does nothing.
---

# Mautic plugin development

For plugins that live in their own repository and treat Mautic as infrastructure.

Read in this order, and let the earlier one win when they disagree:

1. The plugin's own `AGENTS.md`: its commands, rules and known pitfalls.
2. Mautic's own guide in the Mautic checkout: `AGENTS.md` and `.agents/skills/mautic-dev/SKILL.md`
   (Mautic 7.x ships both). They cover core pitfalls: PHPStan rules and `#[Required]` autowiring, migrations,
   the test container, functional test gotchas, extension points. This skill does not repeat them.
3. This skill: what is specific to developing a plugin outside core.

## Ground rules

- **Never modify Mautic.** CI clones `mautic/mautic` (branch `7.x`), so a local core patch or config the plugin
  relies on is missing there. Everything the plugin needs is in its own repository.
- **The plugin sits physically at `<mautic>/plugins/<Name>Bundle`** with its own `.git`. Not a symlink to a folder
  outside the Mautic project: DDEV's container only sees the project directory.
- **Mautic autoloads `MauticPlugin\<Name>Bundle` from that folder.** Edits in a git worktree elsewhere are not what
  tests and PHPStan run against; bring the branch into `plugins/<Name>Bundle` to check it.
- **The repository works without this skill.** `AGENTS.md` (with a one-line `CLAUDE.md` pointing to it), scripts in
  `harness/`, docs in `docs/`, CI in `.github/workflows/`. Secrets and machine paths go in environment variables or
  untracked files, never in commits.

## Checks

Run from the Mautic root (prefix with `ddev exec` under DDEV). The scripts in `assets/harness/` wrap these.

| Check | Command |
|---|---|
| Unit tests | `php bin/phpunit plugins/<Name>Bundle/Tests/Unit/` |
| Functional tests | `php bin/phpunit -c app/phpunit.xml.dist plugins/<Name>Bundle/Tests/Functional/` |
| PHPStan | `php -d memory_limit=1G bin/phpstan analyse -c plugins/<Name>Bundle/phpstan.neon plugins/<Name>Bundle` |
| Coding standards | `bin/php-cs-fixer fix plugins/<Name>Bundle --dry-run --diff --config=.php-cs-fixer.php` |

- PHPStan needs the compiled test container. Build it with
  `APP_ENV=test APP_DEBUG=1 php bin/console cache:warmup --env=test`; "AppKernelTestDebugContainer.xml does not
  exist" means it is missing.
- The plugin's `phpstan.neon` includes `../../phpstan.neon` and sets `reportUnmatchedIgnoredErrors: false`: Mautic's
  baseline lists errors from all of core, which can't match when only the plugin is analysed. Copy
  `assets/phpstan.neon`.
- Mautic's CS config treats a comment right after `declare(strict_types=1);` as a file header and deletes it.
  Put file-level comments further down.

## Silent failures in plugins

The plugin installs, routes exist, and nothing happens. Check these first:

| Symptom | Cause |
|---|---|
| No services, subscribers never fire, controller "not found" | `Config/services.php` exists but no `DependencyInjection/<Name>Extension.php` loads it. Once a plugin has `services.php`, core stops autowiring it. Check with `bin/console debug:container \| grep <Name>`. |
| CSS/JS shows up on every page although nothing injects it | Mautic bundles every plugin's `Assets/css/*.css` and `Assets/js/*.js` into its own media files. Keep files you inject yourself in another folder (e.g. `Assets/theme/`). |
| A cache-busting `?v=` on an injected asset disappears | `AssetsHelper::getUrl()` (used by `addStylesheet`/`addScript`) rewrites query strings. Use `CustomAssetsEvent::addCustomDeclaration()` with your own tag. |
| A schema change never reaches existing installs | Plugin migrations run on `mautic:plugins:reload` only when `version` in `Config/config.php` went up, and Mautic reads that from the compiled container: clear the cache first. |
| A Twig expression with `~` and `??` prints something odd | `~` binds weaker than `??`: write `a ?: b ?: ('Contact #' ~ id)` with the parentheses. |

More patterns (entity mapping, models, controllers, permissions, API, templates that follow admin themes) are in
[references/plugin-patterns.md](references/plugin-patterns.md).

## Local environment

Setting up Mautic in DDEV for plugin work, resetting data, and the usual DDEV problems:
[references/local-setup.md](references/local-setup.md).

## New plugin or new harness

Copy from `assets/` and adapt, then commit them into the plugin repository:

| Asset | Becomes |
|---|---|
| `assets/AGENTS.md` | `AGENTS.md` (fill in the placeholders), plus a `CLAUDE.md` that says "Read and follow all instructions in `./AGENTS.md`." |
| `assets/harness/*` | `harness/`: `test.sh`, `lint.sh`, `reset.sh`, `check.sh`, sharing `lib.sh`. The plugin name is detected from its `*Bundle.php`. A `harness/seed.sh`, if present, loads demo data after `reset.sh`. |
| `assets/ci.yml` | `.github/workflows/ci.yml` (set `PLUGIN` at the top) |
| `assets/phpstan.neon` | `phpstan.neon` |

CI details and why each step is there: [references/ci.md](references/ci.md).

## Checking UI changes

Automated tests don't show whether a screen works. Reset the data, then go through the change in a browser:
[references/browser-checks.md](references/browser-checks.md).

## Releasing

- `composer.json`: `"type": "mautic-plugin"`, `"extra": {"install-directory-name": "<Name>Bundle"}`,
  `require` `mautic/core-lib` with the lowest Mautic version the code needs, no `minimum-stability`.
- Bump `version` in `Config/config.php` (shown in the plugin list, and what triggers plugin migrations).
- Tag on `main`, create a GitHub release; Packagist picks up tags once the package is registered.
- `.gitattributes` with `export-ignore` for `harness/`, `.github/`, `AGENTS.md`, `CLAUDE.md` keeps them out of
  installed copies.
- Test the tag as a user would: fresh Mautic, tag checked out, `mautic:plugins:reload`, smoke test.
