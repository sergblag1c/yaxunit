# Smoke tests

YAxUnit implements support for smoke tests.

:::info This development uses ideas and results from the following projects
* [yaxunit-smoke](https://github.com/alexandr-yang/yaxunit-smoke) by [@alexandr-yang](https://github.com/alexandr-yang)
* [add](https://github.com/vanessa-opensource/add/tree)
:::

:::warning Draft implementation
The smoke test implementation may change.
:::

Capabilities:

* [Testing form opening](opening-forms.md)
* [Document posting](write-documents.md)
* [Rights verification](verification-roles.md)
* [Catalog writing](write-catalogs.md)

## Reports

### Allure reports

Smoke tests fully support generating reports in Allure format. Every smoke test is displayed as a separate test with a unique name, which provides:

- Detailed analysis of each test result
- The ability to filter and group by various criteria
- Preservation of the grouping structure by application types
- Integration with CI/CD systems

When an Allure report is generated for a module with smoke tests (for example, `SmokeFormOpening`), each of the 1754 tests is displayed individually rather than as one group test.

### JUnit reports

Generating reports in JUnit format is also supported, for integration with EDT and other development tools.

## Running

To run smoke tests you need to:

1. Add the `smoke.cfe` extension
2. Create a settings file
3. Start 1C:Enterprise and open the "Unit tests" data processor
4. Load the settings and reload the tests.
5. Run the tests.

## Settings file

Settings for running/loading smoke tests

```json title="Smoke tests.json"
{
   "filter": {
       "extensions": ["smoke"] // Loading tests from the smoke test extension
   },
   "showReport": true,
   // Smoke test settings
   "SmokeTests": {
       "Use": true, // Enabling smoke tests
       "FormOpening": true, // Use of form opening tests
       "DocumentPosting": {
           "Use": true, // Use of document posting tests
           "Exceptions": [
               "Delete*"
           ]
       },
       "RightsCheck": {
           "Use": true, // Use of rights verification tests
           "InteractiveDeletion": true,
           "InteractiveDeletionOfMarkedObjects": true,
           "NonAdminRead": true
       },
       "CatalogWriting": {
           "Use": true, // Use of catalog writing tests
           "Items": true, // check writing of catalog items
           "Groups": true, // check writing of hierarchical catalog groups
       }
   }
}
```

| Parameter name         | Type              | Default value | Description                                                              |
|------------------------|-------------------|---------------|---------------------------------------------------------------------------|
| `Use`         | `boolean`         | `false`       | Use of smoke tests                                                       |
| `FormOpening`         | `Object\|boolean` | `false`       | [Configuring form opening tests](opening-forms.md#settings)              |
| `DocumentPosting` | `Object\|boolean` | `false`       | [Configuring document posting tests](write-documents.md#settings)        |
| `RightsCheck`         | `Object\|boolean` | `true`        | [Configuring rights verification tests](verification-roles.md#settings)  |
| `CatalogWriting`   | `Object\|boolean` | `true`        | [Configuring catalog writing](write-catalogs.md#settings)                |
