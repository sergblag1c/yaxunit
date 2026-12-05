# Testing document posting

## Capabilities

Smoke tests of document posting allow you to check that documents are reposted without throwing exceptions. For the test the last posted document from the database is taken, ordered as: `ORDER BY Documents.Date DESC`.

If no suitable document is found, the test is marked as skipped.

:::caution
Documents are reposted in the same session. The testing manager and client are not used.
:::

### Test kinds

One kind of document posting test is implemented:

* `Posting` - reposts the last existing posted document

### Considering rights

When building the test list the access rights of the current user are taken into account, which allows testing for different role models. When a test is added, the presence of the `Posting` right on the metadata object is checked.

Documents whose metadata forbids posting are not added to the test list.

### Filtering

Settings for filtering/excluding tests:

* Filter by metadata objects with the ability to use wildcard patterns (for example, `Delete_*`)


### Exception interception

When running on 1C:Enterprise version 8.3.17.1091 or later, exceptions are automatically intercepted and handled using the [error display mechanism](https://wonderland.v8.1c.ru/blog/razvitie-mekhanizma-otobrazheniya-oshibok/).

## Settings

The settings have a tree structure:

```plain
└─ SmokeTests                                                     // Level 0
  └─ DocumentPosting                                          // Level 1
     └─ [Exceptions] metadata object name                          // Level 2

```

Basic setting for the document posting test:

```json
{
   "SmokeTests": {
       "Use": true,
       "DocumentPosting": {
           "Use": true,
           "Exceptions": [
               "Delete*"
           ]
       }
   }
}
```


### Configuring document posting tests

| Parameter name   | Type             | Default value | Description                                                                     |
|------------------|------------------|---------------|---------------------------------------------------------------------------------|
| `Use`   | `boolean`        | `false`       | Use of document posting tests                                                   |
| `Exceptions`     | `Array\|String`  | `Null`        | Names of excluded objects; wildcard patterns are allowed                        |
