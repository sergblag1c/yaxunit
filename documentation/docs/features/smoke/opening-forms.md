# Testing form opening

## Capabilities

Smoke tests of form opening allow you to check that all the main forms of a solution open without throwing exceptions.

![Smoke test list](images/smoke-tests-list.png)

:::caution
Forms are opened in the same session. The testing manager and client are not used.
:::

### Test kinds

Several kinds of form opening tests are implemented

Metadata object forms:
* `New` - Opens the form of a **new** object.
* `NewGroup` - Opens the form of a **new group**.
* `Existing` - Opens the form of an **existing** object.
* `ExistingGroup` - Opens the form of an **existing group**.
* `Copied` - Opens the form of a **copied** object.
* `CopiedGroup` - Opens the form of a **copied group**.
* `List` - Opens the **list** form.
* `Choice` - Opens the **choice** form.
* `GroupChoice` - Opens the **group choice** form.
* `Main` - Opens the **main** form, for reports and data processors.
* `Settings` - Opens the **report settings** form.
* `Variants` - Opens the **variant choice** form.

Common forms:
* `Common` - Opens a common form

### Metadata objects

Most metadata objects are supported. Testing of common forms is also available.

| Name                    | New | NewGroup | Existing | ExistingGroup | Copied | CopiedGroup | List | Choice | GroupChoice | Main | Settings | Variants |
|-------------------------|-------|-------------|--------------|--------------------|---------------|---------------------|--------|-------|-------------|----------|-----------|----------|
| Catalogs                | ✓     | ✓           | ✓            | ✓                  | ✓             | ✓                   | ✓      | ✓     | ✓           |          |           |          |
| Documents               | ✓     |             | ✓            |                    | ✓             |                     | ✓      | ✓     |             |          |           |          |
| ChartsOfCharacteristicTypes | ✓ | ✓           | ✓            | ✓                  | ✓             | ✓                   | ✓      | ✓     | ✓           |          |           |          |
| ChartsOfAccounts        | ✓     |             | ✓            |                    | ✓             |                     | ✓      | ✓     |             |          |           |          |
| ChartsOfCalculationTypes| ✓     |             | ✓            |                    | ✓             |                     | ✓      | ✓     |             |          |           |          |
| ExchangePlans           | ✓     |             | ✓            |                    | ✓             |                     | ✓      | ✓     |             |          |           |          |
| BusinessProcesses       | ✓     |             | ✓            |                    | ✓             |                     | ✓      | ✓     |             |          |           |          |
| Tasks                   | ✓     |             | ✓            |                    | ✓             |                     | ✓      | ✓     |             |          |           |          |
| InformationRegisters    | ✓     |             | ✓            |                    | ✓             |                     | ✓      | ✓     |             |          |           |          |
| AccumulationRegisters   |       |             | ✓            |                    |               |                     | ✓      | ✓     |             |          |           |          |
| AccountingRegisters     |       |             | ✓            |                    |               |                     | ✓      | ✓     |             |          |           |          |
| CalculationRegisters    |       |             | ✓            |                    |               |                     | ✓      | ✓     |             |          |           |          |
| Enums                   |       |             |              |                    |               |                     | ✓      | ✓     |             |          |           |          |
| Reports                 |       |             |              |                    |               |                     |        |       |             | ✓        | ✓         | ✓        |
| DataProcessors          |       |             |              |                    |               |                     |        |       |             | ✓        |           |          |

### Considering rights

When building the test list the access rights of the current user are taken into account, which allows testing for different role models

| Test kind           | Required right        | Form used          |
|---------------------|-----------------------|--------------------|
| New               | InteractiveInsert        | ObjectForm         |
| NewGroup         | InteractiveInsert        | GroupForm          |
| Existing        | View                  | ObjectForm         |
| ExistingGroup  | View                  | GroupForm          |
| Copied       | Edit                  | ObjectForm         |
| CopiedGroup | Edit                  | GroupForm          |
| List              | View                  | ListForm           |
| Choice               | View                  | ChoiceForm         |
| GroupChoice         | View                  | GroupChoiceForm    |
| Main            | View                  | Form               |
| Settings           | View                  | SettingsForm       |
| Variants            | View                  | VariantForm        |
| Common               | View                  | CommonForm         |

### Considering configuration settings

Configuration settings are taken into account to determine the form to open

* Enterprise launch mode - only managed forms are available for the thin client
* The `UseOrdinaryFormInManagedApplication` configuration property
* The `UseManagedFormInOrdinaryApplication` configuration property
* For the ordinary application the ordinary form takes priority
* For the managed application the managed form takes priority

### Filtering

There are various settings for filtering/excluding tests/forms

* Filter by metadata collections (`Catalogs`, `Documents`, `Registers` and so on)
* Filter by form type - `OrdinaryForms`, `ManagedForms`
* Filter by metadata objects with the ability to use wildcard patterns (for example, `Delete_*`)
* Filter by test kinds

### Exception interception

When running on 1C:Enterprise version 8.3.17.1091 or later, exceptions are automatically intercepted and handled using the [error display mechanism](https://wonderland.v8.1c.ru/blog/razvitie-mekhanizma-otobrazheniya-oshibok/).

## Settings

The settings have a tree structure:

```plain
└─ SmokeTests                                                     // Level 0
  └─ FormOpening                                                  // Level 1
     └─ [Metadata type name] Catalogs, Documents and so on         // Level 2
        └─ [Metadata object name] Products, Order, Inventory       // Level 3

```

At each level of the form opening test settings (starting from level 1) you can set parameters
that propagate to the lower levels, while at the lower level they can be overridden.
Except for the `Use` setting, which immediately stops the branch analysis, and `Exceptions` - which are appended.

For example, you need to disable ordinary form tests except for the products catalog, then the setting will look like this:

```json
{
   "SmokeTests": {
       "Use": true,
       "FormOpening": {
           "Use": true,
           "OrdinaryForms": false, // Disabling ordinary form tests
           "Catalogs": {
               "Products": {
                   "OrdinaryForms": true // Enabling ordinary form tests for the Products catalog
               }
           },
           "CommonForms": false // Disabling common form tests
       }
   }
}
```

Another feature of the settings - to disable/enable a setting you do not have to create an object with the `Use` attribute, you can assign a boolean value directly.

For example:

```json
{
   "SmokeTests": {
       "Use": true,
       "FormOpening": {
           "Use": true,
           "Catalogs": false, // Disabling catalog verification
           "Documents": {
               "Order": false // Disabling verification of the Order document
           }
       }
   }
}
```

### Configuring form opening tests

| Parameter name           | Type              | Default value | Description                                                                                        |
|--------------------------|-------------------|---------------|----------------------------------------------------------------------------------------------------|
| `Use`           | `boolean`         | `false`       | Use of form opening tests                                                                          |
| `Exceptions`             | `Array\|String`   | `Null`        | Names of excluded objects; wildcard patterns are allowed                                           |
| `OrdinaryForms`           | `boolean`         | `true`        | Use of ordinary forms                                                                              |
| `ManagedForms`       | `boolean`         | `true`        | Use of managed forms                                                                               |
| `<Metadata type name>`   | `Object\|boolean` | `true`        | [Test configuration](#configuring-metadata-collection-tests) for a metadata object collection       |
| `<Test kind name>`       | `boolean`         | `true`        | Allows globally enabling and disabling [test kinds](#test-kinds).                                  |

### Configuring metadata collection tests

| Parameter name             | Type              | Default value | Description                                                                                       |
|----------------------------|-------------------|---------------|---------------------------------------------------------------------------------------------------|
| `Use`             | `boolean`         | `true`        | Use of tests for the specified metadata collection                                                |
| `Exceptions`               | `Array\|String`   | `Null`        | Names of excluded objects; wildcard patterns are allowed                                          |
| `OrdinaryForms`             | `boolean`         | `true`        | Use of ordinary forms                                                                             |
| `ManagedForms`         | `boolean`         | `true`        | Use of managed forms                                                                              |
| `<Metadata object name>`   | `Object\|boolean` | `true`        | [Test configuration](#configuring-metadata-object-tests) for a specific metadata object            |
| `<Test kind name>`         | `boolean`         | `true`        | Allows enabling and disabling [test kinds](#test-kinds) for the metadata collection               |

### Configuring metadata object tests

| Parameter name           | Type      | Default value | Description                                                              |
|--------------------------|-----------|---------------|---------------------------------------------------------------------------|
| `Use`           | `boolean` | `true`        | Use of tests for the metadata object                                     |
| `OrdinaryForms`           | `boolean` | `true`        | Use of ordinary forms                                                    |
| `ManagedForms`       | `boolean` | `true`        | Use of managed forms                                                     |
| `<Specific form name>`   | `boolean` | `true`        | Disabling the use of a specific form                                     |
| `<Test kind name>`       | `boolean` | `true`        | Allows enabling and disabling [test kinds](#test-kinds) for the current object |

## Examples

Basic setting

```json title="BasicSettings.json"
{
   "filter": {
       "extensions": ["smoke"] // Filter by the extension with smoke tests
   },
   "SmokeTests": {
       "Use": true, // Enabling smoke tests
       "FormOpening": {
           "Exceptions": "YAx*", // Excluding YAxUnit objects
           "Use": true // Enabling form opening smoke tests
       }
   }
}
```

Exception setting variants

```json title="Exceptions.json"
{
 "filter": {
   "extensions": ["smoke"] // Filter by the extension with smoke tests
 },
 "SmokeTests": {
     "Use": true, // Enabling smoke tests
     "OrdinaryForms": false,
     "FormOpening": {
         "Use": true, // Enabling form opening smoke tests
         "Exceptions": [
           "YAx*", // Excluding YAxUnit objects
           "Delete_*" // Excluding objects whose name starts with "Delete_"
         ],
         "Copied": false, // Disabling tests of opening a copied item
         "Enums": false, // Disabling tests of opening the enum form
         "Documents": { // Settings for documents
             "Copied": true, // Enabling tests of opening a copied document
             "Order": { // Settings for the Order document
                 "Use": true // Enabling tests for the Order document
             }
         }
     }
 }
}
```
