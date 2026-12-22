# Local Mautic for plugin work (DDEV)

## Layout

```
mautic/                         # mautic/mautic, branch 7.x; also the DDEV project
└── plugins/
    ├── FooBundle/              # a plugin repository (own .git)
    └── BarBundle/              # another one
```

Several plugins can share one Mautic. A convenience symlink pointing *to* a plugin from outside
(`~/code/foo -> mautic/plugins/FooBundle`) is fine; the other direction is not.

## First start

```bash
git clone --branch 7.x https://github.com/mautic/mautic.git mautic
git clone <plugin-repo> mautic/plugins/FooBundle
cd mautic
ddev start        # Mautic's .ddev config runs composer install and mautic:install on the first start
ddev exec php bin/console mautic:plugins:reload
```

Mautic's DDEV setup prints the default login (`admin` and a default password) when it installs.
Mailpit: `https://<project>.ddev.site:8026`. Selenium's browser (noVNC), if used: `https://<project>.ddev.site:7900`.

## Known DDEV problems

| Problem | Fix |
|---|---|
| `composer install` aborts on missing `ext-imap`; `php-imap` fails with `undefined symbol: smart_str_ferealloc` | The web image's PHP packages are older than the `php-imap` build. Copy `assets/ddev/Dockerfile.php-upgrade` to `.ddev/web-build/` and `ddev restart`. |
| A file written on the host isn't there yet when a command in the container reads it | Mutagen syncs with a delay. Write files from inside the container, or run code that is already committed. |
| A different PHP version | `.ddev/config.local.yaml` with `php_version: "8.4"` (untracked). |

Keep local additions in `.ddev/` (Dockerfiles, `config.local.yaml`, custom commands) untracked: they are not part of
Mautic. A custom host command (`.ddev/commands/host/reset`) that calls the plugin's `harness/reset.sh` is a handy
shortcut.

## Resetting data

`harness/reset.sh` from `assets/harness/` drops the database, runs `mautic:install`, re-enables the API and the local
mailer (install rewrites `config/local.php`), installs plugins and runs the plugin's `harness/seed.sh` if there is one.
Do it before browser checks so data from earlier work doesn't decide the result.

## Caches

| After | Run (Mautic root) |
|---|---|
| Entity, service, constructor or `#[Required]` changes | `rm -rf var/cache` |
| `Config/config.php` changes, new entities | `php bin/console mautic:plugins:reload` |
| An entity change, before functional tests | `rm -rf var/cache/test` (the test schema is cached as a SQL dump) |
| A CLI script that boots the prod kernel misbehaves after service changes | `rm -rf var/cache/prod` |

## Rebuilding everything

```bash
ddev delete -Oy && rm -f .ddev/mautic-preference config/local.php .env.local .env.test.local && ddev start
```

Newer Mautic: `git pull`, then `ddev exec composer install && ddev exec rm -rf var/cache`.
