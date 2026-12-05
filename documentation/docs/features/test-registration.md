---
tags: [Getting started]
sidebar_position: 0
---

# Test method registration

## Introduction

For test scenarios (methods) to be discovered and executed correctly by the testing engine, the developer must register them. Registration tells the engine which tests exist in the module, how to run them, with which parameters and in which contexts.

Registration is performed inside the predefined export procedure `ExecutableScenarios`, which must be present in every test module. This procedure lists all the tests available in the module.

:::warning
The `ExecutableScenarios` procedure should not create test data or initialize the environment — it is intended solely for registering tests.
:::

```bsl title="Registering tests"
// Export procedure for registering tests
Procedure ExecutableScenarios() Export
   // Registering tests through the registrar module
   YAxTests
       // Group of mathematical methods
       .AddTestSuite("Mathematical methods") // Creating a test suite
           .AddTest("Addition") // Registering a test: the export procedure name matches the test name
           .AddTest("Subtraction", "Difference of numbers") // A display name can be specified
           .AddTest("Subtraction", , , "Server") // The test runs only in the server context
           .AddClientTest("MultiplicationOnClient") // The test runs only on the client
           .AddServerTest("DivisionOnServer", "Division on the server") // The test runs only on the server
       // Group of string methods
       .AddTestSuite("String methods")
           .AddTest("TestStrFind") // Substring search test
           .AddTest("TestStrSplit"); // String split test
EndProcedure

// Example of a test procedure
Procedure Addition() Export
   // Addition test
EndProcedure
```

The `ExecutableScenarios` procedure lists all the tests available in this module.  
This procedure is called by the engine for each test module when tests are loaded, long before the tests themselves are executed.

Registration and configuration of tests is performed through the methods of the [`YAxTests`](/api/YAxTests) module, which allows you to:

* Register tests with the ability to choose execution contexts:
 * [`AddTest`](/api/YAxTests#addtest) - The test runs in all contexts of the test module
 * [`AddClientTest`](/api/YAxTests#addclienttest) - The test runs on the client
 * [`AddServerTest`](/api/YAxTests#addservertest) - The test runs on the server
* [`AddTestSuite`](/api/YAxTests#addtestsuite) allows tests to be grouped into suites
* Configure test execution parameters
 * [Data deletion](test-data/test-data-deletion); before using it, read the [documentation](test-data/test-data-deletion)
   * Execution [`InTransaction`](/api/YAxTests#intransaction) - The test runs in a transaction
   * Test data deletion ([`TestDataDeletion`](/api/YAxTests#testdatadeletion)) - Data created by the test will be deleted (if it is created using the engine API - [`YAxUnit.TestData()`](/api/YAxUnit#testdata)) regardless of the transaction
 * [`WithParameters`](/api/YAxTests#withparameters) - The test method will be called with the specified parameters
* Configuration of [event](events.md) handlers
 * [`Before`](/api/YAxTests#before) - Specifies which method will be executed before the test
 * [`After`](/api/YAxTests#after) - Specifies which method will be executed after the test

## Main test registration methods

### AddTestSuite

Creates and registers a new test suite to which subsequent tests will be added.

```bsl
YAxTests.AddTestSuite(Name, TagsAsString = "")
```

| Parameter    | Type   | Required | Description              | Default |
|--------------|--------|----------|--------------------------|---------|
| Name         | String | ✓        | Test suite name          | —       |
| TagsAsString | String |          | Comma-separated tags     | `""`    |

**Examples:**

```bsl
// Simple suite
YAxTests
   .AddTestSuite("Documents");

// Suite with tags
YAxTests
   .AddTestSuite("Posting", "Critical,Documents");

// Grouping with a handler
YAxTests
   .AddTestSuite("Posting")
       .Tag("Documents")
       .Before("Preparation")
       .AddTest("DocumentPosting")
       .AddTest("PostingCancellation");
```

### AddTest

Registers a test executed in all contexts where the module is available.

```bsl
YAxTests.AddTest(TestMethodName, TestPresentation = "", TagsAsString = "", Contexts = Undefined)
```

| Parameter        | Type   | Required | Description                                                                                                                       | Default    |
|------------------|--------|----------|-----------------------------------------------------------------------------------------------------------------------------------|------------|
| TestMethodName   | String | ✓        | Name of the export method                                                                                                         | —          |
| TestPresentation | String |          | Display name                                                                                                                      | `""`       |
| TagsAsString     | String |          | Comma-separated tags                                                                                                              | `""`       |
| Contexts         | String |          | Execution contexts (for example, "Server"). Available contexts: `ClientOrdinaryApplication`, `ClientManagedApplication`, `Server` | `Undefined`|

**Examples:**

```bsl
// Regular test
YAxTests
   .AddTest("Addition");

// With a presentation and tags
YAxTests
   .AddTest("Subtraction", "Subtraction check", "Math,Critical");

// Server only
YAxTests
   .AddTest("Posting", , , "Server");

// With handlers and parameters
YAxTests
   .AddTest("ParametersCheck")
   .Before("Preparation")
   .After("Cleanup")
   .WithParameters(10, "abc");
```

### AddClientTest

Registers a test executed only on the client (`ClientOrdinaryApplication` or `ClientManagedApplication`).

```bsl
YAxTests.AddClientTest(TestMethodName, TestPresentation = "", Tags = "")
```

| Parameter        | Type   | Required | Description             | Default |
|------------------|--------|----------|-------------------------|---------|
| TestMethodName   | String | ✓        | Name of the export method | —     |
| TestPresentation | String |          | Display name            | `""`    |
| Tags             | String |          | Comma-separated tags    | `""`    |

**Examples:**

```bsl
// Simple client test
YAxTests
   .AddClientTest("FormCheck");

// With parameters
YAxTests
   .AddClientTest("FormCheck", "Products. Item form check", "Products,ObjectForms")
   .WithParameters("Catalog.Products.Form.ItemForm");

// With a handler
YAxTests
   .AddClientTest("FormCheck")
   .Before("ClientPreparation");
```

### AddServerTest

Registers a test executed only on the server.

```bsl
YAxTests.AddServerTest(TestMethodName, TestPresentation = "", TagsAsString = "")
```

| Parameter        | Type   | Required | Description             | Default |
|------------------|--------|----------|-------------------------|---------|
| TestMethodName   | String | ✓        | Name of the export method | —     |
| TestPresentation | String |          | Display name            | `""`    |
| TagsAsString     | String |          | Comma-separated tags    | `""`    |

**Examples:**

```bsl
// Simple server test
YAxTests
   .AddServerTest("DocumentPosting");

// With parameters
YAxTests
   .AddServerTest("DocumentPosting", "Cash receipt posting", "CashReceipt,Posting")
   .WithParameters("CashReceipt");

// With a handler
YAxTests
   .AddServerTest("DocumentPosting")
   .After("ServerCleanup");
```

## Parameterized tests

### WithParameters

Allows a test with parameters to be registered (up to 10 parameters).

```bsl
YAxTests.AddTest("Name").WithParameters(1, 2)
```

| Parameter           | Type                                       | Description                               |
|---------------------|--------------------------------------------|-------------------------------------------|
| Parameter1..Parameter10 | Arbitrary. Must be serializable        | Parameters with which the test is called  |

**Examples:**

```bsl
// One parameter
YAxTests
   .AddTest("ParameterCheck")
   .WithParameters(10);

// Several parameters
YAxTests
   .AddTest("ParametersCheck")
   .WithParameters(10, "abc", True);

// Several tests
YAxTests
   .AddTest("ParametersCheck")
   .WithParameters(10, "abc", True)
   .WithParameters(10, "abc", False);
```

:::tip
For each parameter set you can set its own [settings](#test-configuration-methods).

```bsl
YAxTests
   .AddTest("FormOpening")
       // Settings for all test variants
       .Tag("Products")
       .TestDataDeletion(True)
   .WithParameters("Catalog.Products", "ItemForm")
       // Settings for the item form
       .Presentation("Products. Item form opening check")
       .Tag("ItemForm")
   .WithParameters("Catalog.Products", "FolderForm")
       // Settings for the folder form
       .Presentation("Products. Folder form opening check")
       .Tag("FolderForm")
   .WithParameters("Catalog.Products", "ListForm")
       // Settings for the list form
       .Presentation("Products. List form opening check")
       .Tag("ListForm")
       .TestDataDeletion(False)
;
```

The same applies to the methods below
:::

### WithClientParameters

Allows a test with parameters executed on the client to be registered.

```bsl
YAxTests.AddTest("Name").WithClientParameters("a", "b")
```

| Parameter           | Type                                       | Description                               |
|---------------------|--------------------------------------------|-------------------------------------------|
| Parameter1..Parameter10 | Arbitrary. Must be serializable        | Parameters with which the test is called  |

**Examples:**

```bsl
// One parameter
YAxTests
   .AddTest("FormCheck")
   .WithClientParameters("Parameter1");

// Several parameters
YAxTests
   .AddTest("FormCheck")
   .WithClientParameters("Parameter1", 123, True);

// Registration in different contexts
YAxTests
   .AddTest("ParametersCheck")
   .WithClientParameters("Parameter1", 123, True)
   .WithServerParameters("Parameter1", 123, False)
;
```

### WithServerParameters

Allows a test with parameters executed on the server to be registered.

```bsl
YAxTests.AddTest("Name").WithServerParameters("x", "y")
```

| Parameter           | Type                                       | Description                               |
|---------------------|--------------------------------------------|-------------------------------------------|
| Parameter1..Parameter10 | Arbitrary. Must be serializable        | Parameters with which the test is called  |

**Examples:**

```bsl
// One parameter
YAxTests
   .AddTest("DocumentPosting")
   .WithServerParameters("Document1");

// Several parameters
YAxTests
   .AddTest("DocumentPosting")
   .WithServerParameters("Document1", 2024, False);

// Registration in different contexts
YAxTests
   .AddTest("ParametersCheck")
   .WithClientParameters("Parameter1", 123, True)
   .WithServerParameters("Parameter1", 123, False)
;
```

## Test configuration methods

### Tag

Adds a tag to a test, suite or module.

```bsl
YAxTests.Tag("Critical")
```

| Parameter | Type   | Required | Description |
|-----------|--------|----------|-------------|
| TagName   | String | ✓        | Tag name    |

**Examples:**

```bsl
// Add a tag to the module (all module tests)
YAxTests
   .Tag("Critical")
   .AddTest("ErrorCheck");

// Add several tags to a suite
YAxTests
   .AddTestSuite("Posting")
       .Tag("Documents")
       .Tag("Critical");
```

In the test launch form the module is not displayed as a separate row, so module tags are shown in the "Tags" column of each of its suites.

### InTransaction

Specifies that the test must be executed in a transaction.
Applies only when the use of a transaction is available (Server, Thick client (managed application), Thick client (ordinary application)).

```bsl
YAxTests.InTransaction(True)
```

| Parameter     | Type    | Required | Description                   | Default |
|---------------|---------|----------|-------------------------------|---------|
| InTransaction | Boolean |          | Execute the test in a transaction | `True`  |

**Examples:**

```bsl
// Test in a transaction
YAxTests
   .AddTest("Addition")
   .InTransaction();

// All tests in a transaction by default
YAxTests
   .InTransaction()
   .AddTest("Addition")
   .AddTest("Subtraction")
   .AddTest("Division").InTransaction(False) // And this test without a transaction
;

// Explicitly disable the transaction
YAxTests
   .AddTest("Addition")
   .InTransaction(False);
```

### TestDataDeletion

Enables automatic deletion of test data after the test is executed; the mechanism is available on the client and on the server.

```bsl
YAxTests.TestDataDeletion(True)
```

| Parameter          | Type    | Required | Description                              | Default |
|--------------------|---------|----------|------------------------------------------|---------|
| DeleteTestData     | Boolean |          | Enable automatic data deletion           | `True`  |

**Examples:**

```bsl
// Enable deletion
YAxTests
   .AddTest("DocumentCreation")
   .TestDataDeletion();

// Disable deletion
YAxTests
   .AddTest("DocumentCreation")
   .TestDataDeletion(False);

// For all module tests
YAxTests
   .TestDataDeletion()
   .AddTest("DocumentCreation");
```

### Before

Specifies a handler that will be executed before a test, a suite or all tests/suites of the module.

```bsl
YAxTests.Before("Preparation")
```

| Parameter | Type   | Required | Description                          |
|-----------|--------|----------|--------------------------------------|
| MethodName| String | ✓        | Name of the handler method to run before |

**Examples:**

```bsl
// Before a test
YAxTests
   .AddTest("Check")
   .Before("Preparation");

// Before a suite
YAxTests
   .AddTestSuite("Posting")
   .Before("SuitePreparation");

// Before all tests (suites) of the module
YAxTests
   .Before("DataPreparation")
   .AddTestSuite("Posting")
       .AddTest("Check")
       .AddTest("Posting");
```

### After

Specifies a handler that will be executed after a test, a suite or all tests/suites of the module.

```bsl
YAxTests.After("Cleanup")
```

| Parameter | Type   | Required | Description                             |
|-----------|--------|----------|-----------------------------------------|
| MethodName| String | ✓        | Name of the handler method to run after |

**Examples:**

```bsl
// After a test
YAxTests
   .AddTest("Check")
   .After("Cleanup");

// After a suite
YAxTests
   .AddTestSuite("Posting")
   .After("SuiteCleanup");

// After all tests (suites) of the module
YAxTests
   .After("DataCleanup")
   .AddTestSuite("Posting")
       .AddTest("Check")
       .AddTest("Posting");
```

### Presentation

Sets the display name of a test or suite.

```bsl
YAxTests.Presentation("Creation check", True)
```

| Parameter   | Type    | Required | Description                                                                            | Default |
|-------------|---------|----------|----------------------------------------------------------------------------------------|---------|
| Name        | String  | ✓        | Display name                                                                           | —       |
| UseName     | Boolean |          | Whether the object (test/suite) name must be used when forming the presentation.         | `False` |

**Examples:**

```bsl
// For a test
YAxTests
   .AddTest("Check")
   .Presentation("Creation check") // Presentation: "Creation check"
   .AddTest("Posting")
   .Presentation("Cash receipt document check", True) // Presentation: "Posting. Cash receipt document check"
;

// For a suite
YAxTests
   .AddTestSuite("Posting")
   .Presentation("Document posting");
```

### DependsOn

Allows [dependencies](dependencies) of tests to be specified (for example, files, XDTO factories, etc.).

```bsl
YAxTests.DependsOn().ProjectFiles("fixtures/data.json").XDTOFactory("fixtures/schemas")
```

**Examples:**

```bsl
// Dependency on a file
YAxTests
   .AddTest("Check")
   .DependsOn().ProjectFiles("fixtures/data.json");

// Dependency on an XDTO factory
YAxTests
   .AddTest("Check")
   .DependsOn().XDTOFactory("fixtures/schemas");

// Several dependencies
YAxTests
   .AddTest("Check")
   .DependsOn().ProjectFiles("fixtures/data.json")
   .DependsOn().XDTOFactory("fixtures/schemas")
   .AddTest("AnotherCheck");
```

### ReportProperty

Sets a report property for a test, suite or module.  
Properties are output to junit (properties) and allure (label).

```bsl
YAxTests.ReportProperty("Author", "Ivanov")
```

| Parameter     | Type      | Required | Description       |
|---------------|-----------|----------|-------------------|
| PropertyName  | String    | ✓        | Property name     |
| Value         | Arbitrary | ✓        | Property value    |

**Examples:**

```bsl
// One property
YAxTests
   .AddTest("Check")
   .ReportProperty("Author", "Ivanov");

// Several properties chained
YAxTests
   .AddTest("Check")
   .ReportProperty("Author", "Ivanov")
   .ReportProperty("Version", "1.0");
```

### ReportProperties

Sets a structure of report properties for a test, suite or module.  
Properties are output to junit (properties) and allure (label).

```bsl
YAxTests.ReportProperties(New Structure("Author,Version", "Ivanov,1.0"))
```

| Parameter  | Type      | Required | Description        |
|------------|-----------|----------|--------------------|
| Properties | Structure | ✓        | Properties structure |

**Examples:**

```bsl
// Properties structure
YAxTests
   .AddTest("Check")
   .ReportProperties(New Structure("Author, Version", "Ivanov", "1.0"));
```

### Configure

Allows an arbitrary configuration of the current object to be performed.

```bsl
YAxTests.Configure(ConfigureTest())
```

| Parameter       | Type     | Required | Description         |
|-----------------|----------|----------|---------------------|
| ConfigureFunction | Function | ✓      | Configuration function |

**Examples:**

```bsl
// Using a configuration function
YAxTests
   .AddTest("Check")
       .Configure(ConfigureTest())
   .AddTest("AnotherCheck")
       .Configure(YAxAllure
           .Identifier("TST-123")
           .Severity("critical")
           .Owner("Ivanov"));
;
```

---

## Allure integration (YAxAllure)

For advanced test descriptions the methods of the `YAxAllure` module are supported:

- `Identifier`, `Description`, `DescriptionHtml`, `Severity`, `Owner`, `Epic`, `Feature`, `Story`, `ParentSuite`, `Suite`, `SubSuite`, `Label`, `Package`, and others.

You can read more about setting Allure parameters in a separate [article](reports/allure-properties)

**Example:**

```bsl
YAxTests
   .Configure(YAxAllure
       .Epic("Unit tests")
       .Suite("Allure report generation check")
       .Feature("Allure report generation check")
       .Package("ReportGeneration.Allure")
       .Owner("alkoleft")
       .Label("Object under test", "YAxAllureReportInternalClient"))
   .AddTest("ReportGenerationParameters")
       .Configure(YAxAllure.Description("Allure report generation check. Steps: ...."))
   ;
```

---

## Examples from real test modules

### Example 1: Grouping and parameters

```bsl
YAxTests.AddTestSuite("PeopleNames")
   .AddTest("FirstName")
   .AddTest("LastName")
   .AddTest("MiddleName");

YAxTests
   .AddServerTest("MetadataObjectDescription")
   .WithParameters(True)
   .AddClientTest("MetadataObjectDescription")
   .WithParameters(False)
```

### Example 2: Using tags and handlers

```bsl
YAxTests.Tag("Test data")
   .AddTest("Builder")
   .AddTest("SetBody");

YAxTests
   .AddTestSuite("Localizations")
       .AddTest("SetLocalization")
       .After("ResetLocalization");
```

### Example 3: Parameterized tests

```bsl
YAxTests
   .AddTest("IsSystemEnum")
       .WithParameters(Type("AccountingMovementType"), True)
       .WithParameters(Type("Date"), False);
```

---

## Links

* Module programmatic interfaces
 * [YAxTests](/api/YAxTests)
 * [YAxDependencies](/api/YAxDependencies)
 * [YAxAllure](/api/YAxAllure)
* Related articles
 * [Events](events)
 * [Dependencies](dependencies)
 * [Allure properties](reports/allure-properties)
* [Examples of test modules](https://github.com/BIA-Technologies/YAxUnit/tree/main/tests/src/CommonModules)
