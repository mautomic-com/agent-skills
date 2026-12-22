# Mautic 7 plugin patterns

Copy from the nearest working code rather than from memory: a class next to the one you change, then core
(`app/bundles/LeadBundle`, `plugins/MauticFocusBundle`, `plugins/MauticTagManagerBundle`). Conventions change between
major versions. https://devdocs.mautic.org has the official plugin documentation.

## Skeleton

```
FooBundle/
├── FooBundle.php                    # extends Mautic\PluginBundle\Bundle\PluginBundleBase
├── Config/config.php                # name, version, routes (main/public/api), menu, categories, parameters
├── Config/services.php              # Symfony DI: autowire + autoconfigure, load the namespace
├── DependencyInjection/FooExtension.php   # loads Config/services.php (required once services.php exists)
├── Entity/                          # entities + repositories
├── Model/  Controller/  Controller/Api/  Form/Type/  EventListener/
├── Security/Permissions/FooPermissions.php
├── Resources/views/                 # Twig, referenced as @Foo/...
├── Translations/en_US/messages.ini  # also flashes.ini, validators.ini, javascript.ini (for Mautic.translate)
├── Migrations/                      # schema changes for existing installs only
└── Tests/Unit/  Tests/Functional/
```

`services.php` loads `MauticPlugin\FooBundle\` from `../` and excludes `MauticCoreExtension::DEFAULT_EXCLUDES`
(plus folders that hold no services, such as `Assets`). Files whose names aren't valid class names (scripts like
`seed-data.php`) are skipped by the loader.

## Entities

- Map in `public static function loadMetadata(ORM\ClassMetadata $metadata): void` with `ClassMetadataBuilder`,
  not ORM attributes. Prefix your tables (`foo_deals`); Mautic adds the instance prefix on top.
- `FormEntity` gives `isPublished`, created/modified by and dates, checkout locking. Setters call
  `$this->isChanged('field', $value)` so the audit log sees changes.
- `addIdColumns()` (id + name + description) or `addId()`; `addNamedField('closeDate', 'date', 'close_date', true)`;
  `createManyToOne('contact', Lead::class)->addJoinColumn('contact_id', 'id', true, false, 'SET NULL')->build()`.
  Avoid SQL reserved words as column names (`order` → `stage_order`).
- API serialisation in `loadApiMetadata(ApiMetadataDriver $metadata)`, validation in `loadValidatorMetadata()`.
- Repositories extend `CommonRepository` and implement `getTableAlias()`; `addStandardCatchAllWhereClause()` and
  `getStandardSearchCommands()` give list search for free.

## Models, controllers, forms

- Entity models extend `FormModel`: `getRepository()`, `getEntity()`, `createForm()`, `getPermissionBase()`
  (`foo:deals`), `getActionRouteBase()`, `dispatchEvent()`. Read-only query services need not.
- CRUD controllers extend `AbstractStandardFormController` and delegate to `indexStandard()`, `newStandard()`, …
- Mautic 7.3+ rejects `getModel('…')`, `getRepository()` on the entity manager and `$container->get()` in
  controllers and models (its PHPStan rules). Use a `#[Required] public function autowire<ShortClassName>(…)` method
  that sets typed properties; don't redeclare the parent constructor. Mautic's `mautic-dev` skill has the details.
- API controllers use constructor injection and set the model via `ModelFactory`; `entityNameMulti` must equal the
  API route's `name` in `config.php`.
- Detail pages: put `close` in the `preHeader` block and edit/delete in `actions`; `close` in the same include
  hides the rest.
- `UserListType` on an entity field needs `IdToEntityModelTransformer` and `multiple: false`.
- A NOT NULL relation the form may leave empty: default it in `getEntity()`, enforce it in `saveEntity()`.

## Integration points

Campaign actions/decisions, segment filters, form actions, reports, timeline entries, permissions, menu items: the
table in Mautic's `mautic-dev` skill lists the docs page and a core example for each.
Custom buttons on core lists: `CoreEvents::VIEW_INJECT_CUSTOM_BUTTONS`. Custom CSS/JS on admin pages:
`CoreEvents::VIEW_INJECT_CUSTOM_ASSETS` (see the asset pitfalls in SKILL.md).

## Templates and admin themes

Mautic 7's admin UI is driven by CSS custom properties (`app/bundles/CoreBundle/Assets/css/app/scss/_variables.scss`):
`--layer-01`, `--layer-02`, `--layer-hover-01`, `--border-subtle-01`, `--text-primary`, `--text-secondary`,
`--support-success`, `--support-error`, `--border-radius-md`, … Style plugin templates with these, with a fallback
(`background: var(--layer-01, #f4f4f4)`), and they follow dark mode and any admin theme. A theme should never need
CSS for another plugin, and a plugin should never assume a theme.

## Translations

Keys `foo.{entity}.{context}`. `Mautic.translate()` in JS reads `javascript.ini`, not `messages.ini`.
