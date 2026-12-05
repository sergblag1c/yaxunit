# Organizing tests

## Extension with tests

Tests are placed in configuration extensions; you can combine them with the engine or create a separate extension.

* Together with the engine.
  * Code completion is available.
  * The engine is harder to update: you have to use compare and merge.
* In a separate extension.
  * No completion for the engine methods.
  * The engine is updated by loading/replacing it.
  * Switching between versions is easier.
  * The engine does not have to be kept in the project repository.

In our projects we use the first option, because the convenience and time saved by code completion for every developer outweighs the downside of manual updates.

![Engine tests](images/structure.png)

## Test modules

Tests are placed in common modules (not adopted ones).
Test modules (test suites of an object) consist of the following blocks:

* The test registration method `ExecutableScenarios`.
  In the registration method you have to [list all the tests](../features/test-registration.md) and, if necessary, configure them.
* The test implementation, test methods, the tests themselves.
* [Event handlers](../features/events.md), if necessary.

It is customary to create one common module with tests per tested object module, for example, separate tests for the object module and for the manager module.

It is also useful to follow a naming convention for test modules, so that they are easier to work with in the future and easier to navigate.

We recommend considering the naming scheme for EDT; if you follow it, you will be able to easily switch between a test and the tested method.

### Module naming scheme

All tests must be placed in common modules.

The test module name must match the pattern `[Object type prefix_][Name of the tested object]{_Module type suffix}`, where the suffix is optional but highly desirable.

From a properly named module we can easily get information about the type of the tested object and its name, as well as the type of its module whose methods are tested. The list of supported prefixes and suffixes is given in the tables below.

#### Object type prefixes

| Tested object type        | Prefix     | Example                                          |
| ------------------------- | ---------- | ------------------------------------------------ |
| Common module             | `CM_`      | CM_GeneralUse                                    |
| Accounting register       | `AccReg_`  | AccReg_Main, AccReg_Main_RS                      |
| Accumulation register     | `AccumReg_`| AccumReg_StockBalances, AccumReg_StockBalances_MM|
| Calculation register      | `CalcReg_` | CalcReg_Salary, CalcReg_Salary_RS                |
| Information register      | `InfoReg_` | InfoReg_AddressClassifier                        |
| Business process          | `BP_`      | BP_Approval                                      |
| Catalog                   | `Cat_`     | Cat_Users, Cat_Users_OM                          |
| Chart of accounts         | `CoA_`     | CoA_Main                                         |
| Chart of calculation types| `CoCT_`    | CoCT_Salary                                      |
| Chart of characteristic types | `CoChT_` | CoChT_Subconto, CoChT_Subconto_MM              |
| Document                  | `Doc_`     | Doc_CashReceipt                                  |
| Enum                      | `Enum_`    | Enum_ApprovalStatus                              |
| Exchange plan             | `ExPlan_`  | ExPlan_DIB, ExPlan_DIB_MM                        |
| Task                      | `Task_`    | Task_Task                                        |
| Data processor            | `DP_`      | DP_MonthClose, DP_MonthClose_OM                  |
| Report                    | `Rep_`     | Rep_UniversalReport                              |

#### Module type suffixes

| Tested module type     | Suffix          | Example                                          |
| ---------------------- | --------------- | ------------------------------------------------ |
| Common module          | `<No suffix>`   | CM_GeneralUse                                    |
| Object module          | `_OM`           | Cat_Users_OM, DP_MonthClose_OM                   |
| Manager module         | `_MM`           | CoChT_Subconto_MM, ExPlan_DIB_MM                 |
| Record set module      | `_RS`           | AccReg_Main_RS, CalcReg_Salary_RS                |

## Test methods

A test consists of two mandatory parts:

* Registration in the `ExecutableScenarios` method
* The test implementation.
