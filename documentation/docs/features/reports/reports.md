---
sidebar_position: 9
tags: [Reports, Allure, JUnit, CTRF]
---

# Test reports

An important stage of testing is generating a convenient and informative report. YAxUnit provides the ability to work with various kinds of reports.

* Report in JUnit format - used when developing tests in EDT, allows you to quickly see the test result right in the IDE, navigate the error stack and compare the actual and expected values.
* Report in Allure format - most often used in CI, has rich functionality: filtering, various groupings, history and statistics.
* Report in CTRF format - a universal machine-readable JSON format for CI/CD.
* Report in 1C:Enterprise mode - convenient if you do not use (or cannot use) EDT for some reason.

![reports](images/reports.png)

You can specify the required format in the [launch parameters](../../getting-started/run/configuration), or in the [settings form](../../yaxunit-ui#configuration-settings-interface).
By default the `JUnit` format is used. Generating several reports at once is also supported via the `reports` parameter (see the launch configuration).

## `JUnit` format

A widespread test report format. Used for integration with the [EDT test runner plugin](https://github.com/bia-technologies/edt-test-runner). Unlike Allure it allows storing and comparing the expected and actual values. Suitable for the process of developing/debugging tests.

## `Allure` format

More often used in CI as a more universal and convenient way of organizing test reports. Allows adding various metadata that will be displayed in the report, has various grouping methods, run history and much more.

### Smoke test support

YAxUnit ensures correct display of smoke tests in Allure reports. Every smoke test is displayed as a separate test with a unique name, which allows you to:

- See all individual smoke tests in the report
- Filter and group tests by various criteria
- Analyze the result of each test separately
- Preserve grouping by application types and metadata collections

For example, for the `SmokeFormOpening` module with 1754 smoke tests, each test will be displayed separately in the Allure report rather than as one group test.

### Grouping by test suites

![Grouping by test suites](images/allure-report-suites.png)

### Grouping by functionality

![Grouping by functionality](images/allure-report-behaviors.png)

## `CTRF` format

[CTRF](https://ctrf.io) (Common Test Report Format) is an open standard of JSON test reports, uniform across frameworks. Suitable for CI/CD.

The CTRF specification describes the report structure; see [ctrf.io](https://ctrf.io) for the full set of fields. YAxUnit generates the report according to specification 0.2.0 (strict core).

The format is enabled by the `reportFormat: "ctrf"` parameter or by an item of the `reports` array:

```json
{
   "reportFormat": "ctrf",
   "reportPath": "ctrf-report.json"
}
```

or

```json
{
   "reports": [
       { "format": "ctrf", "path": "ctrf-report.json" }
   ]
}
```

### Status mapping

YAxUnit test execution statuses are converted into CTRF statuses:

| YAxUnit status | CTRF status | `rawStatus`   |
|----------------|-------------|---------------|
| `Success`      | `passed`    | -             |
| `Error`       | `failed`    | -             |
| `Broken`       | `failed`    | `Broken`      |
| `Skipped`     | `skipped`   | -             |
| `NotImplemented` | `failed`    | `NotImplemented`|
| `Pending`     | `skipped`   | `Pending`    |
| `Running`   | `other`     | `Running`  |

For statuses with an ambiguous mapping (`Broken`, `NotImplemented`, `Pending`, `Running`) the test record additionally gets `rawStatus` - the original YAxUnit status. For failed tests `message` and `trace` are filled from the first error.

### Module and suite errors

If a module or a suite finished with errors (for example, when loading tests), a synthetic record with the `failed` status is added to `results.tests` so that run errors are not lost in the report:

* for a suite: `name` = `"<Presentation> [<Mode>]"`, `suite` = `[module name]`;
* for a module: `name` = module name, the `suite` property is omitted (an empty array is forbidden by the schema).

### Limitations

* Generating a report in CTRF format is not supported in the web client - the generator throws the exception `Generating a report in CTRF format is not supported in the web client`. This exception breaks the report generation chain before the final handler is called: the other reports from `reports` do manage to be generated, but the run ends on a timeout without a return code. Therefore do not use the `ctrf` format when running tests in the web client.
* The report conforms to the CTRF 0.2.0 specification; upgrading to newer specification versions is done as needed.
