---
tags: [Mocking]
toc_max_heading_level: 4
---

# How Mockito works

## Basic principles of Mockito

Mockito is based on two key components:

1. **Configuration method extension**: Mockito replaces real configuration methods with special handlers that allow you to control their behavior.
2. **Global context**: All mocking settings and call statistics are stored in the global context, which allows data to be synchronized between tests and mocked methods.

## How does Mockito replace methods?

Mockito uses the configuration extension mechanism to intercept method calls. To do this:

1. **Methods are added to the extension**:  
  Configuration methods are adopted in the extension with the `&Around` directive. This allows their behavior to be redefined within tests.

2. **Adopted methods are formatted according to a special template**:  
  Methods are formatted according to the [template](mockito.md#adopted-method-templates), which allows calls of the method to be controlled. The template includes logic for analyzing parameters and applying mocking settings.

3. **Handlers intercept calls**:  
  When the method is called, instead of the real logic a handler runs that analyzes the call and applies the mocking settings. This allows the method behavior to be changed depending on the conditions.

4. **Calling the original configuration method**:  
  If the call does not match the conditions specified in the test, the original configuration method is called via `ProceedWithCall`. This provides flexibility, allowing tests to work with both mocked and real methods.

## Global context

Mockito uses the global [context](../../context.md) to store mocking settings and call statistics. This allows:

- **Configuring mocking from a test**:  
 Mocking settings, such as returned values, exceptions or call conditions, are set in the test and saved in the global context. This makes the configuration process simple and convenient.

- **Intercepting methods to read settings from the global context**:  
 When the method is called, the interceptor accesses the global context to get the current mocking settings. This ensures consistency between tests and mocked methods.

- **Collecting statistics on method calls**:  
 All information about method calls (number of calls, parameters) is saved in the global context. This statistics is available in the test for analysis, which allows you to check that the code under test works correctly.

Thus, the global context serves as a centralized storage for managing mocking and analyzing calls, providing flexibility and convenience when writing tests.

## Stages of Mockito operation

### Training stage

Training is the configuration of Mockito, during which the conditions for mocking methods and the actions performed when mocking are specified.

Using the Mockito programmatic interface, the **conditions** for intercepting methods are specified in the test:

- **Owner object of the method**:  
 Specified with [`Mockito.Train(Object)`](/api/Mockito#train). This is the object whose method will be mocked.

- **Method name**:  
 Specified with [`When(MethodName)`](/api/MockitoLearning#when) or [`Observe(MethodName)`](/api/MockitoLearning#observe). Determines which method will be intercepted.

- **Call parameters (if necessary)**:  
 Specified with [`When(MethodName, ParameterCollection)`](/api/MockitoLearning#when) or [`Observe(MethodName, ParameterCollection)`](/api/MockitoLearning#observe). Allows conditions for the method parameters to be set.

**Example**

```bsl title="Mockito training"
// Starting the mocking configuration for the "HTTPWork" object
Mockito.Train(HTTPWork)
 // Specifying that we mock the "SendObjectToServer" method
 // and set the call parameters: "DataSource" and "Data"
 .When("SendObjectToServer", Mockito.ParameterArray(DataSource, Data))
 // Configuring the method to return the value "2" when called with the specified parameters
 .ThenReturn(2);
```

In this example:

- **Condition**: The `SendObjectToServer` method of the `HTTPWork` common module is called with the `DataSource` and `Data` parameters.
- **Reaction**: The method returns the value `2`.

#### Specifics of configuring conditions on call parameters

- If parameters are not specified, **all calls of the method** match the conditions.
- If **part of the parameters** is not specified (for example, the first two out of three), then calls for which the specified parameters match fall under the conditions. The remaining parameters do not affect the success of the condition check.
- Instead of specific parameter values you can use [predicates](/docs/features/predicates) and patterns:
 - [`Mockito.AnyParameter()`](/api/Mockito#anyparameter): Any parameter matches.
 - [`Mockito.NumericParameter()`](/api/Mockito#numericparameter): Any numeric parameter matches.
 - [`Mockito.StringParameter()`](/api/Mockito#stringparameter): Any string parameter matches.
 - [`Mockito.TypedParameter(Type)`](/api/Mockito#typedparameter): A parameter of the specified type matches.

:::tip AnyParameter
If the parameter value does not matter, you can use the `Mockito.AnyParameter()` mask. However, if it is the last parameter, it can be omitted - the effect will be the same. This simplifies the code and makes it more readable.

```bsl
// 1. Full notation using the "AnyParameter" mask for the second parameter
// Specifying that the first parameter must be "CorrectAddress" and the second one can be anything.
Mockito.Train(HTTPWork)
   .When("SendObjectToServer", Mockito.ParameterArray(CorrectAddress, Mockito.AnyParameter()));

// 2. Simplified notation (if the last parameter does not matter)
// The second parameter can be omitted, as it is automatically considered "any".
Mockito.Train(HTTPWork)
   .When("SendObjectToServer", Mockito.ParameterArray(CorrectAddress));
```

:::

#### Training specifics for configuration objects

Each configuration object has different data types

- Object manager
- Configuration object
- Object reference

The manager and the object have their own sets of methods, while a reference has only platform methods. On the one hand everything is simple: to mock manager methods you should train the manager, and for object methods - the object.
But what if you need to mock a method for any object, or you do not have the object itself but only a reference to it, or the object is created in the code under test?

To solve these problems a custom logic was added to Mockito:

* Through the manager you can mock methods of any object
* Through a reference - methods of the object with the specified reference

|                                | Manager methods | Object methods                     |
|--------------------------------|-----------------|------------------------------------|
| Training via **manager**       | +               | For all objects                    |
| Training via **object**        | -               | For a specific object              |
| Training via **reference**     | -               | For objects with this reference    |

### Training specifics for methods of configuration objects

Each configuration object has different data types:

- **Object manager** — with methods for working with objects.
- **Configuration object** — an object instance with object methods.
- **Object reference** — having only platform methods.

The manager and the object have their own sets of methods, while a reference supports only platform methods. At first glance everything is simple: to mock manager methods you need to train the manager, and for object methods — the object.
However, difficulties arise if you need to mock a method for any object, or you do not have the object itself but only a reference to it, or the object is created in the code under test.

To solve these problems a custom logic was added to Mockito:

|                                | Manager methods | Object methods                     |
|--------------------------------|-----------------|------------------------------------|
| Training via **manager**       | +               | For all objects                    |
| Training via **object**        | -               | For a specific object              |
| Training via **reference**     | -               | For objects with this reference    |

##### 1. Mocking **via manager**

```bsl
// Mocking the user method "GetStatus" for all "Order" documents
Mockito.Train(Documents.Orders)
   .When("GetStatus")
   .ThenReturn("In progress");

// Call
Doc1 = Documents.Orders.CreateDocument();
Doc2 = Documents.Orders.CreateDocument();
Status1 = Doc1.GetStatus(); // Will return "In progress"
Status2 = Doc2.GetStatus(); // Will return "In progress"
```

##### 3. Mocking **via reference**

If there is only a reference to an object, you can mock methods for the **specific object** with this reference.

```bsl
// Reference to the document
DocRef = Catalogs.Orders.FindByNumber("Order-789");

// Mocking the user method "GetComment" for the object with this reference
Mockito.Train(DocRef)
   .When("GetComment")
   .ThenReturn("Test order");

// Call
Doc = DocRef.GetObject();
Comment = Doc.GetComment(); // Will return "Test order"
```

#### Configuring a condition through a method call

Mockito allows a call condition to be specified through a real method call. This makes the configuration more intuitive and convenient.

```bsl
// Starting the mocking configuration for the "HTTPWork" object
Mockito.Train(HTTPWork)
 // Specifying the call condition through a real call of the "SendObjectToServer" method
 // with the "DataSource" and "Data" parameters
 .When(HTTPWork.SendObjectToServer(DataSource, Data))
 // Configuring the method to return the value "2" when called with the specified parameters
 .ThenReturn(2);
```

After calling `Mockito.Train(HTTPWork)` all calls of functions of this common module return information about the call parameters and do not perform the real work implemented in the method. This allows mocking conditions to be configured safely.

:::danger Trained object
Keep in mind that any access to methods of the trained object simply returns information about the call and does not perform any useful work until training is finished. This is important for correct configuration of mocks.
:::

#### Reaction to a call

If the conditions are met, Mockito invokes a **reaction** to this call. The reaction is set in the test using the methods:

- [`ThenReturn()`](/api/MockitoLearning#thenreturn)  
 Configures the method to return a specific value.
- [`ThenThrow()`](/api/MockitoLearning#thenthrow)  
 Configures the method to throw an exception.
- [`Skip()`](/api/MockitoLearning#skip)  
 Disables the method execution.
- [`CallOriginalMethod()`](/api/MockitoLearning#calloriginalmethod)  
 Executes the real configuration method instead of the mocked one.

All settings are saved to the global context, which makes them available for analysis and management during testing.

#### Training workflow diagram

```mermaid
sequenceDiagram
   autonumber
   actor Test
   participant Mockito
   participant Context
   Test-->Mockito: Mockito.Train(). Enable training.
   loop Configuring mocking of configuration methods
     Test->>+Mockito: When(). Specifying interception conditions.
     Mockito-->>Context: Saving interception conditions
     Test->>Mockito: ThenReturn(). Configuring behavior/reaction.
     Mockito-->>Context: Binding the reaction to the interception conditions
     Mockito->>-Test: Finishing interception configuration
   end
```

### Run stage

After configuring mocking you need to switch Mockito to run mode. To do this the `Run()` method is called. This method finishes the training stage and activates the mocking settings.

```bsl
// Finishing the mocking configuration and switching Mockito to run mode
Mockito.Train(HTTPWork)
 .When("SendObjectToServer", Mockito.ParameterArray(DataSource, Data))
 .ThenReturn(2)
 .Run(); // Activating the mocking settings

// Performing a test call of the method and checking the result
YAxUnit.ExpectThat(HTTPWork.SendObjectToServer(DataSource, Data))
 .Equal(2);
```

After switching to run mode all method calls are handled according to the mocking settings, which makes tests more predictable and manageable.

#### Diagram of Mockito call interception and handling

```mermaid
sequenceDiagram
   autonumber
   actor Test
   participant Configuration
   participant Extension
   participant Mockito
   participant Context
   Test-->Mockito: Mockito.Run(). Moving to testing
   Test->>Configuration: Calling a configuration method.
   Configuration->>Extension: Calling the extending method.
   Extension->>Extension: Collecting information about the call
   Extension->>+Mockito: Analyzing the method call
   Mockito->>Context: Getting settings
   Context-->>Mockito: Mocking settings
   Mockito->>Mockito: Searching for the required setting
   Mockito-->>Context: Saving information about the method call
   Mockito-->>-Extension: The value the method must return
   Extension-->>Test: The value the method must return
```

#### Logic of prioritizing conditions for parameters in Mockito

The **Mockito** tool allows conditions for method parameters to be configured flexibly using:

- **Specific values**;
- **Masks** (for example, `AnyParameter`, `NumericParameter`);
- **Predicates** (custom conditions).

It is not uncommon for call parameters to match different conditions.

```bsl
// Configuring the behavior of the "WriteObject" method:
// 1. By default the method throws the "Invalid call" exception.
// 2. If the method is called with the "RequiredDocument" parameter, it executes as usual.
Mockito.Train(DataSynchronization)
   .When("WriteObject").ThenThrow("Invalid call")
   .When("WriteObject", Mockito.ParameterArray(RequiredDocument)).CallOriginalMethod()
```

This example configures the `WriteObject` method so that:

- By default an exception is thrown.
- And for a specific document (`RequiredDocument`) the method executes as usual.

This example works due to condition prioritization.
Condition priorities are determined based on the **type of the specified condition** (parameter).
Let us look at how this works.

##### Condition types and their priorities

Each condition has a **priority** (a number) that determines its weight when choosing a reaction to a method call.  
The higher the priority, the more important the condition.

| **Condition type**      | **Priority** | **Description**                                                          |
|-------------------------|--------------|--------------------------------------------------------------------------|
| **Specific value**      | `100`        | Exact match of the parameter value (for example, `42`, `"Test"`).        |
| **Predicate**           | `90`         | Custom condition function (for example, `Value > 0`).                    |
| **Data type**           | `10`         | Check of the parameter type (for example, `NumericParameter`, `Type("String")`). |
| **Any parameter**       | `0`          | Universal mask that matches any value (`AnyParameter`).                  |

---

##### How is a condition chosen?

1. **Parameter matching**:  
  When the method is called the system checks all registered conditions and calculates the **total priority** for each parameter set.  
  For example:  
  - Condition 1: `[NumericParameter(), AnyParameter()]` → sum of priorities: `10 + 0 = 10`.  
  - Condition 2: `[42, "Test"]` → sum of priorities: `100 + 100 = 200`.  

  The system chooses the condition with the **highest total priority** (in the example — condition 2).

2. **Registration order**:  
 If several conditions have the same total priority, the **first registered** condition is chosen.

---

##### Prioritization examples

###### 1. **Specific value vs. data type**

```bsl

Mockito.Train(Object)
   // Condition 1: Any number
   .When("Method", Mockito.ParameterArray(Mockito.NumericParameter()))
   .ThenReturn(0);
   // Condition 2: The specific value 42
   .When("Method", Mockito.ParameterArray(42))
   .ThenReturn(100)
 .Run();

// Call:
Object.Method(42); // Condition 2 will be triggered (priority 100 > 10)
```

###### 2. **Predicate vs. specific value**

```bsl
// Condition 1: Value > 0 (predicate)
Mockito.Train(Object)
   .When("Method", Mockito.ParameterArray(Mockito.Parameter(YAxUnit.Predicate().GreaterThan(0))))
   .ThenReturn(200);

// Condition 2: The specific value 10
Mockito.Train(Object)
   .When("Method", Mockito.ParameterArray(10))
   .ThenReturn(100);

// Call:
Object.Method(10); // Condition 2 will be triggered (priority 100 > 90)
```

##### Recommendations

- Use **specific values** for exact checks.
- Apply **predicates** for complex conditions (for example, number ranges, partial string matching, checking structure attributes).
