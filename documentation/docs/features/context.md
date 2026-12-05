---
tags: [Getting started, Context]
sidebar_position: 5
---

# Context

The global context mechanism plays a key role in the test engine. It provides the following main capabilities:

1. Passing data between tests. If you need to use certain data in several tests, you can pass it through contexts.
2. Working with [fluent expressions](/docs/getting-started/fluent-api.md). Contexts provide support for fluent expressions, which simplifies writing and reading test code.
3. [Deleting](test-data/test-data-deletion.md) test data. After the tests are executed you can use contexts to clean up test data that is no longer needed.
4. Passing [Mockito](mocking/mockito/mockito.md) settings. This allows you to configure the behavior of the mocked method directly from the test, which simplifies the testing process.

However, it should be noted that the context mechanism has some limitations.

* It is not synchronized between the client and the server.
* Test contexts have a limited lifetime. For example, the test context "lives" only within the test and the `BeforeEachTest`, `AfterEachTest` [events](events.md).

## Using contexts in tests

When developing tests, the following contexts may be useful to you:

1. Test context ([YAxUnit.TestContext](/api/YAxUnit#testcontext)). This is a `structure` that exists within a single test. It is available in every test and in the `BeforeEachTest` and `AfterEachTest` [event](events.md) handlers, as well as in the corresponding overridden handlers. This means that you can use this context to store and access data that is needed only within a single test.

2. Test suite context ([YAxUnit.TestSuiteContext](/api/YAxUnit#testsuitecontext)). This is a `structure` that exists within a test suite. It is available in every test of the suite and in the `BeforeTestSuite`, `AfterTestSuite`, `BeforeEachTest` and `AfterEachTest` [event](events.md) handlers, as well as in the corresponding overridden handlers. This means that you can use this context to store and access data that is needed within the whole test suite.

3. Test module context ([YAxUnit.ModuleContext](/api/YAxUnit#modulecontext)). This is a `structure` that exists within a test module. It is available in every test of the module and in the `BeforeAllTests`, `AfterAllTests`, `BeforeTestSuite`, `AfterTestSuite`, `BeforeEachTest` and `AfterEachTest` [event](events.md) handlers, as well as in the corresponding overridden handlers. This means that you can use this context to store and access data that is needed within the whole test module.

4. Context ([YAxUnit.Context](/api/YAxUnit#context)): This is a smart context that makes working with the various test contexts easier. It has two methods: `ContextValue` and `SetContextValue`.  
  The `ContextValue` method searches for the required value consistently in all contexts (test, suite, module) and returns the first one found.  
  The `SetContextValue` method automatically determines the context in which the value is being set and saves the value in the corresponding context. This allows you not to think about which context the data should be saved in, and to override values when necessary.

 ```bsl
 // Create an organization to be used in all tests
 // But override it for a specific suite
 // A shared data creation method that takes the organization from the context is used
 Procedure BeforeAllTests()
   YAxUnit.Context().SetContextValue("Organization", NewOrganization());
 EndProcedure
 
 Procedure BeforeTestSuiteAnotherOrganization()
   YAxUnit.Context().SetContextValue("Organization", NewAnotherOrganization()); // Override the setting from the module
 EndProcedure

 Procedure Test()
   Document = CreateDocument();
   ...
 EndProcedure

 Procedure Test2()
   YAxUnit.Context().SetContextValue("Organization", NewThirdOrganization()); // Override the setting
   Document = CreateDocument();
   ...
 EndProcedure

 Function CreateDocument()
   Document = NewDocument();
   Document.Organization = YAxUnit.Context().ContextValue("Organization");
 EndFunction
 ```

## Implementation

The implementation of the context mechanism includes the following aspects:

* All contexts are stored in a global structure. This means that they are available throughout the application and can be used in various parts of the code.
 * On the client side this global structure is represented as an application module variable.
 * On the server side this structure is stored in a temporary storage. The address of this storage is saved in the user settings and is also cached by the reuse module.
* For each task (for example, the fluent expression context or the mockito settings) its own predefined item is created in this structure.
* The methods for working with contexts are unified and collected in the YAxContextInternal module. However, it is not recommended to use them directly in tests.
* Each context can have its own lifecycle controlled by a specific engine mechanism. This allows flexible management of the context lifetime depending on the requirements of the task being solved.
