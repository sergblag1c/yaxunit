# Testing catalog writing

## Capabilities

Smoke tests of catalog writing allow you to check that catalog items and groups of hierarchical catalogs are written without throwing exceptions. For the test the first item from the database is taken, ordered as: `ORDER BY MetadataObject.Ref DESC`

:::caution
Catalog items and groups are written in the same session. The testing manager and client are not used.
:::

### Test kinds

Two kinds of catalog writing tests are implemented:

* `Items` - Writes a catalog item
* `Groups` - Writes a catalog group


### Considering rights

When building the test list the access rights of the current user are taken into account, which allows testing for different role models. When a test is added, the presence of the `Update` right on the metadata object is checked.


### Filtering

Settings for filtering/excluding tests:

* Filter by test kinds (`Items`/`Groups`). There is no deep configuration at the level of items and groups. They can only be enabled or disabled
* Filter by metadata objects with the ability to use wildcard patterns (for example, `Delete_*`)


### Exception interception

When running on 1C:Enterprise version 8.3.17.1091 or later, exceptions are automatically intercepted and handled using the [error display mechanism](https://wonderland.v8.1c.ru/blog/razvitie-mekhanizma-otobrazheniya-oshibok/).

## Settings

The settings have a tree structure:

```plain
└─ SmokeTests                                                     // Level 0
  └─ CatalogWriting                                            // Level 1
     └─ [Test kind] Items, Groups                               // Level 2
     └─ [Exceptions] metadata object name                          // Level 2

```

Basic setting for the catalog writing test:

```json
{
   "SmokeTests": {
       "Use": true,
       "CatalogWriting": {
           "Use": true,
           "Items": true,
           "Groups": true,
           "Exceptions": [
               "MetadataObjectIdentifiers",
               "ExtensionObjectIdentifiers",
               "PredefinedReportVariants",
               "delete*",
               "Delete*"
           ]
       }
   }
}
```

There is no deep configuration at the level of items and groups: you cannot specify which metadata objects should be excluded from writing items and which from writing groups. Only the general exception-level setting exists. Items or groups can only be enabled or disabled.


### Configuring catalog writing tests

| Parameter name   | Type             | Default value | Description                                                                     |
|------------------|------------------|---------------|---------------------------------------------------------------------------------|
| `Use`   | `boolean`        | `true`        | Use of catalog writing tests                                                    |
| `Items`       | `boolean`        | `true`        | Use of catalog item writing tests.                                              |
| `Groups`         | `boolean`        | `true`        | Use of catalog group writing tests.                                             |
| `Exceptions`     | `Array\|String`  | `Null`        | Names of excluded objects; wildcard patterns are allowed                        |
