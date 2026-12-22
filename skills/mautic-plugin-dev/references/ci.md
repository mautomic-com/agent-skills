# CI for a plugin repository

`assets/ci.yml` is a GitHub Actions workflow that checks a plugin against a fresh Mautic `7.x`, the way Mautic's own
CI checks core. Set `PLUGIN` at the top to the bundle folder name.

| Job | What it does | Why it is built this way |
|---|---|---|
| Lint | Clones Mautic, checks the plugin out into `mautic/plugins/$PLUGIN`, `composer install`, builds the test container, PHPStan + PHP CS Fixer | A real directory, not a symlink: `phpstan.neon` includes `../../phpstan.neon` relative to itself. Mautic's `bin/phpstan` and `bin/php-cs-fixer`, not `vendor/bin`. |
| Unit tests | Same setup, `bin/phpunit` on `Tests/Unit` | Skipped automatically when the folder doesn't exist. |
| Functional tests | Same + a MySQL 8.4 service, `bin/phpunit -c app/phpunit.xml.dist` on `Tests/Functional` | Mautic's `.env.test` plus `DB_PORT` from the service; no `mautic:install`, the test framework builds the schema. `rm -rf var/cache` first. |
| Harness | `bash -n` on `harness/*.sh`, and the plugin's own structural checks if it has them | The same scripts developers run locally, so local and CI can't drift. |

Make all jobs required in the branch protection of `main`.

Keep CI and the local scripts calling the same commands. When a check exists only in CI, developers and agents find
out about it after pushing; when it exists only locally, it stops being enforced.
