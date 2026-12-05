---
tags: [Getting started, Events]
sidebar_position: 6
---

# Events

## Test events

Test events can be used to set up the test environment:

* Setting constants and other settings.
* Creating test data.
* Deleting created data.
* If the result of event processing needs to be passed to the test, this can be done using the [context](./context.md)

Here are some of the events that may be of interest to developers:

* `BeforeAllTests` - This event is called before running the module tests in each context (`&AtServer` and `&AtClient` for a client-server module). This can be useful for setting shared settings or data that will be used by all tests.
* `BeforeTestSuite` - This event is called before running the suite tests. This can be useful for setting or overriding settings or data for the suite tests.
* `BeforeEachTest` - This event is called before running each test. This can be useful for setting test-specific settings or data.
* `AfterEachTest` - This event is called after running each test. This can be useful for cleaning up data or settings set before the test.
* `AfterTestSuite` - This event is called after running all the suite tests.
* `AfterAllTests` - This event is called after running all the module tests for the context (after all client tests, or after all server tests).

:::info Transaction
When transactions are used ([YAxTests.InTransaction()](/api/YAxTests#intransaction)) the `BeforeEachTest` and `AfterEachTest` events are included in the transaction. The other events are executed outside the transaction.
:::

To handle these events you need to place an exported method with the same name and no parameters in the test module.

:::warning[Handlers may be called twice]
An important feature of all events related to test execution is that they may be called twice - for the client and for the server.
If we have a client-server module with tests available both on the client and on the server, the event will be called twice - both before running the client tests and before running the server tests. This applies to all events, both `BeforeAllTests` and `AfterEachTest`
:::

If necessary the developer can override the event handlers when registering tests by calling `Before` and/or `After` and specifying the name of the required method.

```bsl
Procedure ExecutableScenarios() Export

   YAxTests
       .Before("PrepareTestData") // Overriding the handler executed before running the module tests
       .After("ClearTestData")       // Overriding the handler executed after running the module tests
       .AddTestSuite("MyTestSuite")
           .AddTest("MyFirstTest")
           .AddTest("MySecondTest")
               .Before("PrepareFirstTestData") // Overriding the handler for a specific test
       .AddTestSuite("MyOtherTestSuite")
           .Before("PrepareOtherSuiteData") // Overriding the handler called before running the test suite
           .AddTest("MyThirdTest")

EndProcedure
```

Also, inside events you can get information about the current test, suite or module.

```bsl
TestDescription = YAxUnit.CurrentTestDescription();
SuiteDescription = YAxUnit.CurrentTestSuiteDescription();
ModuleDescription = YAxUnit.CurrentTestModuleDescription();
```

## Events in the engine

YAxUnit also uses events for the operation of internal mechanisms:

* Managing the lifecycle of [contexts](context.md)
* [Cleaning up test data](test-data/test-data-deletion.md)
* Logging
* and others.

Thanks to events you can develop and adapt the engine mechanisms to your needs, for example:

* Perform initial preparation of the database or configuration of the engine before runs
* Implement your own mechanisms (for example data deletion using subscriptions)
* Generate online test reports.

### Subscribing to engine events

To connect your own event handlers you need to:

#### Creating the subsystem structure

1. Create a subsystem whose name ends with `YAxPluggableModules` (for example, `Tests_YAxPluggableModules`)
2. Clear the `IncludeInCommandInterface` flag of the created subsystem
3. Create an `EventHandlers` subsystem inside it
4. Inside `EventHandlers` create subsystems for the event groups:
  * Initialization
  * TestLoading
  * TestExecution

#### Adding event handlers

1. Add a common module (or use a suitable existing one) where the event handlers will be placed.
2. The signatures and descriptions of the handlers are given below; examples of many of them can be seen in the engine.

#### Example

Task: enable the `InTransaction` setting by default for all tests.

To do this you need to subscribe to the [`SetDefaultLaunchParameters`](#setdefaultlaunchparameterslaunchparameters) event, which belongs to the [`Initialization`](#initialization) block

Subsystem structure:
![Subsystem structure](images/test-settings-events-tree.png)

```bsl title="YAxUnitSetup"
#Region Public

// Set the default settings.
// 
// Parameters:
//  LaunchParameters - see YAxFactory.LaunchParameters
Procedure SetDefaultLaunchParameters(LaunchParameters) Export

   LaunchParameters.settings.InTransaction = True;

EndProcedure

#EndRegion

```

## Engine event descriptions

### Initialization

#### SetDefaultLaunchParameters(LaunchParameters)

`&AtClient`.

Subscribing to this event allows you to:

* perform the basic configuration of the launch parameters
* this configuration can be overridden by the launch parameters (a json file with settings)
* it can be useful when extending the engine with new mechanisms
* the handler can (or rather should) modify `LaunchParameters`

Parameters:

* LaunchParameters - see [YAxFactory.LaunchParameters](/api/YAxFactory#launchparameters)

#### SetupEngineOptions(EngineOptions)

`&AtClient`.

Allows you to configure the engine behavior to your needs.

Parameters:

* EngineOptions - see [YAxFactory.EngineOptions](/api/YAxFactory#engineoptions)

#### InitializeContext(ContextData)

`&AtServer` and `&AtClient`.

Called during the initial initialization of the global context.  
Used for the initial filling of the context, the `ContextData` parameter.  

Parameters:

* ContextData - Structure

#### Initialize(LaunchParameters)

`&AtClient`

Called after the contexts are initialized and the settings are loaded.
Allows you to configure various engine mechanisms.

:::note In this handler you cannot change the `LaunchParameters` parameter.
:::

Parameters:

* LaunchParameters - see [YAxFactory.LaunchParameters](/api/YAxFactory#launchparameters)

### TestLoading

#### BeforeScenariosReading(Cancel)

`&AtClient`

Called before loading the tests.

In the event you can cancel the test loading by setting the `Cancel = True` parameter.

#### BeforeModuleScenariosReading(ModuleMetadata)

`&AtClient`/`&AtServer` depending on the module availability.

Called before reading the scenarios of a specific module (calling the `ExecutableScenarios` exported method).  
Allows you to configure the basic parameters before reading the module test settings.
Parameters:

* ModuleMetadata - see YAxFactoryInternal.ModuleDescription

#### AfterModuleScenariosReading(ModuleMetadata, ExecutableScenarios)

`&AtClient`/`&AtServer` depending on the module availability.

Allows you to configure/process the test scenarios read from the module before they are added to the registry.

#### TestFiltering_ModuleCheck(ModuleMetadata, Cancel)

`&AtClient`

Called when building the list of test modules. Allows you to exclude a module from the run by setting `Cancel = True`.

### TestExecution

#### BeforeTestsExecution(ExecutableModules, Cancel)

`&AtClient`

Called before the tests are executed. Allows you to cancel the execution by setting `Cancel = True`.

#### AfterTestsExecution(TestingResult)

`&AtClient`

Called after the tests are executed. Allows you to process the testing result.
