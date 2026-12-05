---
tags: [Getting started, Test data]
sidebar_position: 2
---

# Deleting test data

When using test data it is often necessary to delete the created objects.

For this you can use

## Automatic transactions

The simplest way to roll back the changes made by a test is to wrap the test in a transaction.  
In order for YAxUnit to wrap tests in transactions itself, when registering a test you need to call the [`InTransaction()`](/api/YAxTests#intransaction) method.

* If the method is called at the very beginning, the setting applies to all tests of the module;
* if after adding a suite, then to all tests of that suite;
* if after adding a test, then only to that test.
* You can also disable the use of a transaction by passing the `InTransaction(False)` parameter

```bsl title=InTransaction.bsl
YAxTests
   .AddTest("Fiction").InTransaction() // Using a transaction for a specific test
;

YAxTests
   .AddTestSuite("Main").InTransaction() // Using a transaction for a test suite
   .AddTest("Fiction")
;

YAxTests.InTransaction() // Using a transaction for the module tests
   .AddTest("Fiction")
;
```

And then the test engine will wrap **every server test** in a transaction (client tests are ignored)

Behavior specifics:

* Only the test and the `BeforeEachTest\BeforeTest` and `AfterEachTest\AfterTest` [events](../events.md) are wrapped in the transaction
* For client tests the setting is ignored

### Transaction behavior scheme

For the setting

```bsl title='Suite tests with the InTransaction setting'
YAxTests
   .AddTestSuite("Main").InTransaction()
       .AddTest("Test1")
       .AddTest("Test2")
```

The execution scheme will look like this:

```mermaid
flowchart TB
   bm(BeforeAllTests)-->b(BeforeTestSuite)
   b-->Transaction1
   Transaction1-->Transaction2
   Transaction2-->a(AfterTestSuite)
   a-->am(AfterAllTests)

   subgraph Transaction1
       direction LR
       b1(BeforeEachTest)-->t1(Test1)
       t1-->a1(AfterEachTest)
   end
   subgraph Transaction2
       b2(BeforeEachTest)-->t2(Test2)
       t2-->a2(AfterEachTest)
   end
```

It will look exactly the same for the setting

```bsl
YAxTests.InTransaction()
   .AddTestSuite("Main")
       .AddTest("Test1")
       .AddTest("Test2")
```

:::caution Keep in mind
A test is wrapped in a transaction, not a module or a suite, so data created outside the test will not be deleted.
Such data must be deleted manually if necessary.

For example, the setting

```bsl
YAxTests
   .AddTestSuite("Main").InTransaction() // Using a transaction for a test suite
```

indicates that each test of the suite will be executed in its own transaction, which will be rolled back at the end of each test.
:::

## Test data deletion mechanism

In some situations testing in a transaction is impossible:

* A client test
* The tested method is not designed to work in a transaction (for example, internal transactions are used)
* Data must be created outside the test (shared parameters)

In such cases the test data deletion mechanism may be suitable for deleting the created data.

To enable it you need to call the [`TestDataDeletion()`](/api/YAxTests#testdatadeletion) method when registering a test.

:::caution The mechanism has a number of limitations and does not work for the following cases:

* Data created not through the API
* Data created inside the tested code
* Data created in a client module through a call to its own server module, even if it uses the test engine API
:::

```bsl title=TestDataDeletion.bsl
YAxTests
   .AddTest("Fiction").TestDataDeletion() // Using for a specific test

YAxTests
   .AddTestSuite("Main").TestDataDeletion() // Using for all tests of the suite
   .AddTest("Fiction")

YAxTests.TestDataDeletion() // Using for all tests of the module
   .AddTest("Fiction")

YAxTests.InTransaction().TestDataDeletion() // Together with a transaction
   .AddTest("Fiction")

```

The mechanism does not use transactions; instead it remembers in the context all objects and information register records created via the API.
It allows you to:

* Delete data created from the client
* Delete data created outside the test (in event handlers)

:::caution Deletion only
The mechanism only deletes the created objects; changes are not rolled back
:::

:::tip Different data lifetimes
The mechanism understands within which execution context (test, suite, module) the data was created and deletes it when leaving that context.
:::

Let us consider the lifetime of objects created at different testing stages; for example, we have such a module.

```bsl title=TestDataDeletionLifetime.bsl
Procedure BeforeAllTests() Export
   ModuleData = YAxUnit.TestData().CreateItem();
EndProcedure

Procedure BeforeTestSuite() Export
   SuiteData = YAxUnit.TestData().CreateItem();
EndProcedure

Procedure AfterAllTests() Export
   TestData = YAxUnit.TestData().CreateItem();
EndProcedure

Procedure Test() Export
   Ref = YAxUnit.TestData().CreateItem();
EndProcedure
```

For the variables we get different lifetimes

* `ModuleData` - Lives while the module tests of one context (Server, Client) are executing.
* `SuiteData` - Lives while the suite tests are executing.
* `TestData` and `Ref` -  Live while the test is executing.

### Scheme of the "TestDataDeletion" mechanism

```mermaid
sequenceDiagram
   actor Y as YAxUnit
   participant M as Test module
   participant D as Test data
   box rgb(132 132 132 / 10%) Contexts
   participant MC as ModuleContext
   participant SC as SuiteContext
   participant TC as TestContext
   end
   
   Y->>M: BeforeAllTests
   activate M
   M->>D: CreateItem
   activate D
   D ->> MC: RememberRef
   D ->> M: Created item
   deactivate D
   deactivate M

   Y->>M: BeforeTestSuite
   activate M
   M->>D: CreateItem
   activate D
   D ->> SC: RememberRef
   D ->> M: Created item
   deactivate D
   deactivate M

   Y->>M: BeforeEachTest
   activate M
   M->>D: CreateItem
   activate D
   D ->> TC: RememberRef
   D ->> M: Created item
   deactivate D
   deactivate M

   Y->>M: AfterEachTest
   activate M
   M->>D: DeleteTestData
   D->>TC: GetRefs
   D->>D: Delete objects
   deactivate D
   deactivate M
```
