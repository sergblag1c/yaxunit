# Naming test suites and tests

When choosing names and presentations for test suites and tests it is important to achieve the following goals:
- Simple navigation in the test module. The name should make clear what is tested in the suite/test/test method and how it differs from the others.
- Simple navigation in the GUI when running tests manually. The presentation should make clear what is tested in the suite/test and how it differs from the others.
- Simple navigation in the test report. The presentation of the suite/test should make clear which test was executed and what it checked.

Below is a naming template for test suites and tests that handles the goals outlined above quite well. It is recommended to follow this template together with the [module naming scheme](../getting-started/structure#module-naming-scheme).

## Test suite name

The test suite name (which is also its presentation) is set in the following format:

`Metadata type name` `Metadata object name`.[ `Object module type name`.] `Name of the tested method without parameters`

For objects that have only one module (for example, common modules), the module type name can be omitted.

Specifying the module and the metadata object helps navigation in the GUI and in the test report.

Using the metadata object name instead of the synonym makes it easier to find the test module by the data from the test report.

For consistency it is recommended to always create a test suite, even if it currently contains only one test.

## Test name and presentation

The test name is set in the following format:
`Tested method name`_`Clarification of the purpose of the specific test in the suite`

The test presentation is set in the following format:
`Tested method name without parameters`_`Clarification of the purpose of the specific test in the suite in a human-readable form`

Specifying the presentation is good practice; it improves readability in the GUI and in the test report.

## Examples

Module `CM_ArithmeticCalculations`
``` bsl
Procedure ExecutableScenarios() Export

   YAxTests
       .AddTestSuite("Common module ArithmeticCalculations. Add()")
           .AddTest("Add_AdditionOfPositiveValues",
               "Add(). Addition of positive values")
           .AddTest("Add_AdditionOfZeroValues",
               "Add(). Addition of zero values")
   ;

EndProcedure
```

Module `Doc_GoodsAndServicesSales_OM`
``` bsl
Procedure ExecutableScenarios() Export

   YAxTests
       .AddTestSuite("Document GoodsAndServicesSales. Object module. Posting()")
           .AddTest("Posting_SaleOfServices",
               "Posting(). Sale of services")
   ;

EndProcedure
```
