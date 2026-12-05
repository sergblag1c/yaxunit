---
sidebar_position: 7
---

# Customizing the YAxUnit engine

YAxUnit provides extensive capabilities for configuring and customizing the behavior of the testing engine. This allows you to adapt the engine mechanisms to the specific needs of your project.

## Main customization approaches

### Subscribing to engine events

The engine uses an event system to manage various aspects of its operation. You can subscribe to these events to implement your own logic.

Which events exist and how to connect handlers is described in a separate [article](events#subscribing-to-engine-events).

### Useful events

#### Initialization

* `SetDefaultLaunchParameters(LaunchParameters)` - configuring the [default launch parameters](/api/YAxFactory#launchparameters)
* `SetupEngineOptions(EngineOptions)` - configuring the [engine options](/api/YAxFactory#engineoptions)

#### TestLoading

* `TestFiltering_ModuleCheck(ModuleMetadata, Cancel)` - filtering test modules

### Engine options

Engine options allow you to configure the engine behavior without changing the source code. The options are set when the engine is initialized and affect various aspects of its operation.

To configure engine options you can use the `SetupEngineOptions(EngineOptions)` event.

#### Available engine options

| Option                        | Type    | Default value | Description                                                                              |
|-------------------------------|---------|---------------|------------------------------------------------------------------------------------------|
| `DataExchangeLoadOnCreation`  | Boolean | `False`       | Sets the `DataExchange.Load = True` mode when test data is created                        |
| `DeferredTestRun`             | Boolean | `False`       | Deferred test run after the full initialization of the infobase is complete              |

#### Example of setting engine options

## Customization examples

### Enabling transactions by default

Create a **client** module in the `Tests_YAxPluggableModules -> Initialization` subsystem:

```bsl title="EngineInitialization"
Procedure SetDefaultLaunchParameters(LaunchParameters) Export
   LaunchParameters.settings.InTransaction = True;
EndProcedure
```

### Configuring engine parameters

Create a **client** module in the `Tests_YAxPluggableModules -> Initialization` subsystem:

```bsl title="EngineInitialization"
Procedure SetupEngineOptions(EngineOptions) Export
   EngineOptions.DataExchangeLoadOnCreation = True;
EndProcedure
```

### Selecting the tests to load

Create a **client** module in the `Tests_YAxPluggableModules -> TestLoading` subsystem:

```bsl title="TestLoading"
Procedure TestFiltering_ModuleCheck(ModuleMetadata, Cancel) Export
   
   If ModuleMetadata.Extension <> "tests" Then
       Cancel = True;
   EndIf;
   
EndProcedure
```

## Customization recommendations

1. Create separate subsystems for customization, do not modify the engine subsystems
2. Document your customizations to make support easier
