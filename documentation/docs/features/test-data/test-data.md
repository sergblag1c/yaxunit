---
tags: [Getting started, Test data]
sidebar_position: 2
---
# Test data

Test data, in my opinion, is one of the most difficult topics in testing solutions based on 1C:Enterprise.

Almost all algorithms of a system rely on database data: they create, process, modify and use it in their logic. To post one document correctly you may need many catalog records, register settings/balances, constant values and so on.
You will have to create all of this in the test that checks the posting of that document. And that will check only one case. To check posting under other conditions you will have to create another batch of data, and so on.

You can reduce the amount of created data by using [mockito](/docs/features/mocking/mockito/mockito.md) and disabling part of the logic for some cases, but you will still need a lot of data.

To make working with data easier you need to think through a scheme for how you will work with it, where to get it, how to create it, search it and so on.

## Approaches to working with data

1. Manual filling of the test database (we pre-create everything needed for the tests in the database, and then use it to run the tests)
2. Using data files (templates - files with a description of test data generated in the required format, loaded when the tests are executed)
3. Programmatic creation of the required data inside the test

Each option has its pros and cons, and with proper composition the best result can be achieved.

* Manual filling of the database does not account for subsequent improvements of the system; migration to new algorithms and structures is needed. Also in this case we have to depend on specific records in the system, and when a test changes them we can break other tests. Therefore, preliminary filling of the database should be minimal.
* When data templates are used, some difficulties arise with their refinement and variability; for example, a new test needs data from a template but with some changes. In this case we need to create a new template or check whether our changes break other tests. Also with this approach it is hard to control and find which templates are used and by whom.
* Programmatic creation of test data increases the time and complexity of the test.

If test data is properly distributed across creation methods, an optimal result can be achieved.
For example, create static data manually, put complex data cases into templates, and for programmatic creation implement builder methods that we will reuse. Thus we can move away from the downsides of a particular approach or minimize their harm.

Below I want to tell you how we work with data.

### Test database image

To run the tests a pre-prepared database image is used, on which tests are run both in CI and on development databases.

The database image is a dump (a dt file) or the database itself (a 1cd file), on the basis of which a database for running tests is created by copying or loading.

### Manual filling of the test database

The image is pre-configured manually (or by update/migration methods), the minimum necessary information and basic settings are entered.

The image should not contain documents, catalogs and other things users usually deal with, only a minimal set of immutable data.

### Programmatic data creation

All other data is prepared by the tests themselves.

In most cases programmatic data creation is used

* Data is created by code using the [engine mechanisms](data-generation/index.md)
* Random value generation is used where it does not contradict the requirements
* Tests try to [clean up after themselves](test-data-deletion.md), using transactions or the data deletion mechanism
* Separate [helper modules](../../getting-started/auxiliary-modules.md) are created implementing typical data cases

#### Thanks to programmatic data generation you get

* Good old 1C code that is understandable and requires no additional materials to study
* Reuse and customization of data generation algorithms - common modules, exported methods, parameters.
* The ability to create new unique data
* The ability to use the already existing logic of the tested solution

```bsl title="Common module TestData"
Function NewProduct() Export
   // Generation logic
EndFunction

Function NewSupplier() Export
   // Generation logic
EndFunction

Function NewGoodsReceipt(Warehouse, Val Product = Undefined, Val Supplier = Undefined) Export
   
   If Supplier = Undefined Then
       Supplier = NewSupplier();
   EndIf;

   If Product = Undefined Then
       Product = NewProduct();
   EndIf;

   Return YAxUnit.TestData().ObjectBuilder(Documents.GoodsReceipt)
       .Set("Warehouse", Warehouse)
       .Set("Supplier", Supplier)
       .FakeRequiredFields();
       .TabularSection("Products")
           .AddRow()
           .Set("Product", Product)
           .Fake("Quantity")
           .Fake("Price")
       .Post();
   
EndFunction
```

#### Using random value generation allows you to

* Reduce the amount of code
* Focus attention on the "important" values
 For example, in the test below it is important that `product` and `warehouse` in the documents match, the issue date must be later than the receipt date, the issue quantity less than the receipt quantity.

   ```bsl title="Test"
   Warehouse = TestData.NewWarehouse();
   Product = TestData.NewProduct();

   ReceiptDate = YAxUnit.TestData().RandomDate();
   IssueDate = YAxUnit.TestData().RandomDateAfter(ReceiptDate);

   IssueQuantity = YAxUnit.TestData().RandomPositiveNumber(100);
   ReceiptQuantity = IssueQuantity + YAxUnit.TestData().RandomPositiveNumber(100);

   TestData.NewGoodsReceipt(Warehouse, Product, ReceiptQuantity, ReceiptDate);
   TestData.NewGoodsIssue(Warehouse, Product, IssueQuantity, IssueDate);

   // Checks
   ```

* Reveal unexpected problems: thanks to data randomness you cover more cases. True, this also has a negative effect - tests can "flap", sometimes failing, sometimes passing, and a failed test is harder to reproduce.

By organizing work with test data properly you will significantly ease the process of creating and maintaining tests

* Regulate the approach to naming modules and methods, this will make them easier to find
* Agree on how you will create common modules and how builders are distributed across them, for example:
 * Use one module for all builder methods, suitable for small solutions.
 * Create modules by subsystems (accounting/functionality dimensions) - for small and medium configurations.
 * For each object/functionality a dedicated module with builders is created - for large and complex projects.
* Perform cross reviews and share knowledge within the team.
