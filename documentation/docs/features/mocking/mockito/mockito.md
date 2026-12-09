---
tags: [Mocking]
toc_max_heading_level: 4
---

# Mockito

[Mockito](/api/Mockito) is a module modeled after the popular Java testing framework [Mockito](https://site.mockito.org/). It extends testing capabilities by allowing the system behavior to be easily changed: replacing the results of methods, disabling algorithms and checks.

## What is mocking?

Mocking is a technique that allows the real behavior of methods to be replaced with a predefined one. This is useful when:

- You want to test code that depends on external systems or complex algorithms.
- You want to make sure that methods are called with the correct parameters.
- You want to disable part of the logic to focus on testing a specific area of the code.

## Mockito capabilities

With Mockito you can:

- **Change the behavior of methods**: specify in which cases methods must return specific values, throw exceptions or not be executed at all.
- **Configure conditions**: set conditions for method parameters so that changes apply only in the required cases.
- **Mock private and export methods**: mock both public and private methods of objects, documents, catalogs and other items.
- **Collect statistics**: observe method calls to make sure they are called with the correct parameters.

```bsl
ResponseBody = New Structure("success", True);
// Configuring mocking
Mockito.Train(HTTPWork)
 .When("SendRequest").ThenReturn(
   YAxUnit.TestData().HTTPResponse()
     .SetStatusCode(200)
     .SetBody(ResponseBody))
 .Run();

// Test run
Result = HTTPWork.SendRequest("https://example.com");

// Check
YAxUnit.ExpectThat(Result.StatusCode).Equal(200);
```

Mocking is available for any configuration methods (or almost any):

- Common module methods
- Manager methods
- Object methods (documents, catalogs, etc.)
- Report and data processor methods
- Configuration object events
- Methods of modules of other configuration objects

## What Mockito cannot do?

- Execute arbitrary logic when a method is called.
- Change method parameters.
- Store the results of calls when collecting statistics.

## How does Mockito work?

Mockito is based on two key mechanisms:

1. **Method extension**: configuration methods are replaced (`&Around`) with special handlers that allow their behavior to be controlled.
2. **Global context**: all settings and call statistics are stored in the global context, which makes them accessible both from the test (for configuration) and from the replaced methods (for analysis).

:::warning Limitation
Mockito works through **adoption of configuration methods**, which imposes certain limitations. Behavior replacement is possible **only for configuration methods**. This means that mocking is not available for:

- Platform methods (built-in 1C methods).
- Extension methods.
- Methods of external data processors or reports.

Thus, Mockito works effectively only within methods defined in the configuration itself. This is important to keep in mind when designing tests and choosing testing approaches.
:::

The principles of Mockito operation are described in detail in a separate [article](./how-to.md). It will help you understand the mocking mechanisms deeper, how method replacement, behavior configuration and call statistics collection work. This is useful for those who want to use Mockito as effectively as possible in their tests and better understand its internal logic.

## Preparation

First of all, the method to be mocked must be added to the configuration extension. This can be done with the standard IDE command **"Add method to extension"**. After that, the template code for mocking must be added.

To simplify the process:

- In **EDT** there are [special commands](/docs/getting-started/edt-plugin/#helper-commands) that automatically add the required code for mocks.
- In the **Designer** you can use ready-made templates to quickly configure mocking.

### Adopted method templates

- For a function:

 ```bsl
 &Around("<MethodName>")
 Function Mock_<MethodName>(<MethodParameters>)
   MethodParameters = Mockito.ParameterArray(<MethodParameters>);
   InterruptExecution = False;
   Result = MockitoInterception.CallAnalysis(<Object>, "<MethodName>", MethodParameters, InterruptExecution);
   If Not InterruptExecution Then
     Return ProceedWithCall(<MethodParameters>);
   Else
     Return Result;
   EndIf
 EndFunction
 ```

- For a procedure:

 ```bsl
 &Around("<MethodName>")
 Procedure Mock_<MethodName>(<MethodParameters>)
   MethodParameters = Mockito.ParameterArray(<MethodParameters>);
   InterruptExecution = False;
   MockitoInterception.CallAnalysis(<Object>, "<MethodName>", MethodParameters, InterruptExecution);
   If Not InterruptExecution Then
     ProceedWithCall(<MethodParameters>);
   EndIf
 EndProcedure
 ```

**Parameters:**

- `<MethodName>` — name of the method to be mocked.
- `<MethodParameters>` — parameters of the method to be mocked.
- `<Object>` — owner object of the method:
 - For common modules — a reference to the common module (for example, `CommonModule`). It is better not to use `ThisObject`.
 - For objects (catalogs, documents, record sets, forms) — `ThisObject`.
 - For managers — a reference to the manager (for example, `Catalogs.Users`).

:::tip Tip
If the method has no parameters, an empty array can be used:

```bsl
MethodParameters = New Array;
```

:::

## Testing stages with Mockito

After the adopted interceptor method has been added to the configuration extension, you can start writing tests using Mockito for this method.

```mermaid
flowchart LR
 training["Training"]
 run["Run, launching the test method"]
 check["Verification"]
 training --> run
 run --> check
```

In general, testing with Mockito consists of three stages:

1. **Training**:  
  At this stage mocking is configured — which methods must be mocked, under which conditions (parameters) and how they must behave. You set the behavior of the mocks, for example returning specific values, throwing exceptions or skipping execution.

2. **Run**:  
  At this stage the test method is executed with the configured mocks applied. The function under test that uses the mocked methods is called. During execution, mocks are used instead of the real methods, which allows the tested logic to be isolated.

3. **Verification**:  
  At the final stage method calls are analyzed to make sure everything works as expected. It is checked how many times the methods were called, with which parameters and in the correct order.

**Example:**

```bsl
// Preparation
Response = YAxUnit.TestData().HTTPResponse()
 .SetStatusCode(200)
 .SetBody(New Structure("id, status", "9999", "delivered"));

// Mockito training
Mockito.Train(SMSSending_Provider1)
 .When("EstablishConnection").ThenReturn(True)
 .When("SendMessage").ThenReturn(Response)
 .Run();

// Test run
SendingRobot.SendSMS();

// Statistics verification
Mockito.Verify(SMSSending_Provider1)
 .CallCount("SendMessage")
 .Equal(1);
```

### Mocking training

Training is the process of configuring Mockito. You specify which methods and under which conditions must change their behavior.

#### Main training methods

- [**When()**](/api/MockitoLearning#when):  
 Specifies which method and with which parameters must be mocked. Allows conditions for the method call to be set.

- [**ThenReturn()**](/api/MockitoLearning#thenreturn):  
 Configures the method to return a specific value. Used to imitate successful execution of the method.

- [**ThenThrow()**](/api/MockitoLearning#thenthrow):  
 Configures the method to throw an exception. Useful for testing error handling.

- [**Skip()**](/api/MockitoLearning#skip):  
 Disables the method execution. Used to imitate skipping the method call.

- [**Observe()**](/api/MockitoLearning#observe):  
 Collects statistics on method calls. Allows tracking how many times the method was called and with which parameters **without changing its behavior**.

- [**CallOriginalMethod()**](/api/MockitoLearning#calloriginalmethod):  
 Do not mock, but execute the configuration method. Used to call the real method instead of the mocked one.

:::tip Statistics collection
Call statistics are collected for all mocked methods, not only those specified in `Observe()`. This allows all calls to be analyzed, even if they were not explicitly configured for observation.
:::

**Example:**

```bsl
Mockito.Train(SMSSending_Provider1)
 .When("EstablishConnection").Skip()
 .When("SendMessage").ThenReturn(Response)
 .Observe("ProcessResponse")
```

### Verifying calls

After the test run you can check which methods were called and with which parameters. For this the `Mockito.Verify()` method is used.

**Example:**

```bsl
Mockito.Verify(HTTPWork)
 .CallCount("SendObjectToServer")
   .Equal(3);
```

```bsl
Mockito.Train(SuperIntegration)
 .Observe("CreateObject")
 .Observe("DeleteObject")
 .Observe("UpdateObject")
 .Run();

SuperIntegration.PerformSynchronization();

Mockito.Verify(SuperIntegration)
 .CallCount("CreateObject").Equal(1)
 .CallCount("DeleteObject").Empty()
 .CallCount("UpdateObject").Equal(1);
```

## Usage examples

### Example 1: Throwing an exception when writing an object

Let us look at an example of a test where Mockito is used to check exception handling when writing the "Payment" document.

```bsl
// Configuring mocking for the "BeforeWrite" method of the "Payment" document
Mockito.Train(Documents.Payment)
   .When("BeforeWrite") // Specifying that we mock the "BeforeWrite" method
   .ThenThrow("Failed to write the object") // Configuring the method to throw an exception
   .Run(); // Finishing the mock configuration

// Creating the "Payment" document object
Document = CreatePaymentDocument();

// Checking that calling the "Write" method with the "Posting" parameter throws an exception
YAxUnit.ExpectThat(Document)
   .Method("Write") // Specifying the method that must be called
   .Parameter(DocumentWriteMode.Posting) // Specifying the parameter with which the method must be called
   .ThrowsException("Failed to write the object"); // Expecting the method to throw an exception with the specified text
```

- The test demonstrates how mocking can be used to check exception handling scenarios.
- The `BeforeWrite` method is mocked to imitate an error when writing the document, which allows the system reaction to such situations to be checked.

### Example 2: Analyzing method calls

Let us look at an example of a test where Mockito is used to configure observation of calls of the `DataSynchronization` common module methods. In this test we check that the `CreateObject`, `DeleteObject` and `UpdateObject` methods are called the expected number of times during synchronization. This allows us to make sure that the method call logic meets the requirements.

```bsl
// Configuring mocking for the "DataSynchronization" object
Mockito.Train(DataSynchronization)
   .Observe("CreateObject") // Starting observation of the "CreateObject" method
   .Observe("DeleteObject") // Starting observation of the "DeleteObject" method
   .Observe("UpdateObject") // Starting observation of the "UpdateObject" method
   .Run(); // Finishing the mock configuration

// Executing the method under test
DataSynchronization.PerformSynchronization();

// Checking how many times the observed methods were called
Mockito.Verify(DataSynchronization)
   .CallCount("CreateObject").Equal(1) // Expecting the "CreateObject" method to be called once
   .CallCount("DeleteObject").Empty() // Expecting the "DeleteObject" method not to be called at all
   .CallCount("UpdateObject").Equal(1); // Expecting the "UpdateObject" method to be called once
```

1. **Observing methods**:
  - The `.Observe()` method is used to track method calls without changing their behavior.
  - This allows you to check which methods were called and how many times without interfering with their logic.

2. **Verifying the number of calls**:
  - The `CallCount()` method is used to check how many times each of the observed methods was called.
  - It is checked that:
    - `CreateObject` was called **1 time**.
    - `DeleteObject` was not called at all (emptiness check).
    - `UpdateObject` was called **1 time**.

- This approach is useful for checking the correctness of method call logic during complex operations.
- The test allows you to make sure that methods are called in the correct order and with the expected frequency.
- If necessary, the check can be made with a condition on the call parameters.

### Example 3: Testing parameter passing using exception throwing

Let us look at an example where Mockito is used to throw exceptions on "invalid" method calls, allow only valid calls with specific parameters, and check that the main algorithm executes without errors and calls methods the expected number of times.

```bsl
// Defining the exception text that will be thrown on "invalid" calls
ExceptionText = "Invalid call";

// Creating the object to update
RefToUpdate = CreateObject(Code);

// Configuring mocking for the "DataSynchronization" object
Mockito.Train(DataSynchronization)
   .When("CreateObject").ThenThrow(ExceptionText) // Throwing an exception on any "CreateObject" call
   .When("DeleteObject").ThenThrow(ExceptionText) // Throwing an exception on any "DeleteObject" call
   .When("UpdateObject").ThenThrow(ExceptionText) // Throwing an exception on any "UpdateObject" call
   .When("UpdateObject", Mockito.ParameterArray(RefToUpdate)).CallOriginalMethod() // Allowing "UpdateObject" only with a specific reference
   .Run(); // Finishing the mock configuration

// Checking that the "PerformSynchronization" method does not throw an exception
YAxUnit.ExpectThat(DataSynchronization)
   .Method("PerformSynchronization").DoesNotThrowException(); // Expecting the method to execute without errors

// Checking that the "UpdateObject" method was called exactly once
Mockito.Verify(DataSynchronization)
   .CallCount("UpdateObject").Equal(1); // Expecting the "UpdateObject" method to be called once
```

**Specifics**

1. **Configuring exceptions**:
  - The `CreateObject`, `DeleteObject` and `UpdateObject` methods are configured to throw an exception with the text `"Invalid call"`.
  - This allows "invalid" calls to be imitated and the system reaction to such situations to be checked.

2. **Allowing a valid call**:
  - For the `UpdateObject` method an exception is added: if the method is called with a specific reference (`RefToUpdate`), it executes without errors.
  - This allows you to check that only valid calls succeed.

### Example 4: Conditions on parameters

### Example 5: Predicates

```bsl
// Signature of the method under test:
// Integration.ExecuteRequest(URL: String, Body: Structure, String, Arbitrary);

// Defining the address for testing
Address = "service.ru";

// Using Mockito.AnyParameter() to indicate that the parameter can be anything
AnyParameter = Mockito.AnyParameter();

// Creating a condition to check the structure: it must contain the "Flag" property equal to 1
StructureCondition = YAxUnit.Predicate()
   .HasType("Structure") // Checking that the parameter is a structure
   .Property("Flag").Equal(1) // Checking that the "Flag" property equals 1
   .Get(); // Finishing the predicate creation

// Configuring mocking for the "ExecuteRequest" method
Mockito.Train(Integration)
   // If the call does not match any condition, throwing an exception
   .When("ExecuteRequest")
   .ThenThrow("Interception did not work")

   // Condition 1: a request to any address with a structure containing the "Flag" property equal to 1 as the body
   .When("ExecuteRequest", Mockito.ParameterArray(
     AnyParameter,
     StructureCondition))
   .ThenReturn(1) // Returning 1 if the condition is met

   // Condition 2: a request to any address with a structure containing the "Flag" property equal to 2 as the body
   .When("ExecuteRequest", Mockito.ParameterArray(
     AnyParameter,
     YAxUnit.Predicate()
       .Property("Flag").Equal(2)))
   .ThenReturn(2) // Returning 2 if the condition is met

   // Condition 3: a request to any address with an array whose first element equals 3 as the body
   .When("ExecuteRequest", Mockito.ParameterArray(
     AnyParameter,
     YAxUnit.Predicate()
       .HasType("Array")
       .Property(0).Equal(3)))
   .ThenReturn(3) // Returning 3 if the condition is met

   // Condition 4: a request to any address with the value 4 as the body
   .When("ExecuteRequest", Mockito.ParameterArray(
     AnyParameter,
     YAxUnit.Predicate().Equal(4)))
   .ThenReturn(4) // Returning 4 if the condition is met

   // Condition 5: a request to an address containing "com" with the body equal to 4
   .When("ExecuteRequest", Mockito.ParameterArray(
     YAxUnit.Predicate().Contains("com"),
     YAxUnit.Predicate().Equal(4)))
   .ThenReturn(5) // Returning 5 if the condition is met

   // Condition 6: a request to an address containing "org" with the body equal to 4
   .When("ExecuteRequest", Mockito.ParameterArray(
     YAxUnit.Predicate().Contains("org").Get(),
     YAxUnit.Predicate().Equal(4)))
   .ThenReturn(6) // Returning 6 if the condition is met
   .Run(); // Finishing the mock configuration

// Checking various scenarios of calling the "ExecuteRequest" method

// Scenario 1: a request with the address "service.ru" and a body as a structure with the "Flag" property equal to 1
YAxUnit.ExpectThat(Integration.ExecuteRequest(Address, New Structure("Flag", 1)))
   .Equal(1); // Expecting the method to return 1

// Scenario 2: a request with the address "service.ru" and the body equal to 4
YAxUnit.ExpectThat(Integration.ExecuteRequest(Address, 4))
   .Equal(4); // Expecting the method to return 4

// Scenario 3: a request with the address "service.com" and the body equal to 4
YAxUnit.ExpectThat(Integration.ExecuteRequest("service.com", 4))
   .Equal(4); // Expecting the method to return 4 (not 5, because the predicate is not finished with the Get method)

// Scenario 4: a request with the address "service.org" and the body equal to 4
YAxUnit.ExpectThat(Integration.ExecuteRequest("service.org", 4))
   .Equal(6); // Expecting the method to return 6

// Scenario 5: a request with the address "service.ru" and a body as an array whose first element equals 3
YAxUnit.ExpectThat(Integration.ExecuteRequest(Address, YAxCollections.ValueInArray(3)))
   .Equal(3); // Expecting the method to return 3

// Scenario 6: a request with the address "service.ru" and a body as a structure with the "Flag" property equal to 2
YAxUnit.ExpectThat(Integration.ExecuteRequest(Address, New Structure("Flag", 2)))
   .Equal(2); // Expecting the method to return 2
```

**Test description**

1. **Configuring mocks**:
  - `Mockito.Train` is used to configure the behavior of the `ExecuteRequest` method.
  - Various conditions for calling the method are defined, each of which returns a specific value.
  - If the call does not match any of the conditions, an exception is thrown.

2. **Checking scenarios**:
  - The test checks various scenarios of calling the `ExecuteRequest` method with different parameters.
  - Predicates are used to check the structure, data type and parameter values.

3. **Specifics**:
  - If several predicates are used in parameter conditions, they must be finished with the `Get` method, otherwise they will not work correctly, see scenario 5 which did not work.
  - The test demonstrates the flexibility of mocking and checking various conditions.

This test allows you to make sure that the `ExecuteRequest` method correctly handles various input data and returns the expected results.

### Example 6: Call chain

```bsl
// Configuring mocking for the "ExecuteRequest" method
Mockito.Train(Integration)
   .When("ExecuteRequest") // Specifying that we mock the "ExecuteRequest" method
   .ThenReturn(1) // The first call of the method returns 1
   .ThenReturn(2) // The second call of the method returns 2
   .ThenReturn(3) // The third and all subsequent calls of the method return 3
   .Run(); // Finishing the mock configuration

// Checking the call chain of the "ExecuteRequest" method

// First call: expecting the method to return 1
YAxUnit.ExpectThat(Integration.ExecuteRequest(AnyAddress))
   .Equal(1); // Checking that the result equals 1

// Second call: expecting the method to return 2
YAxUnit.ExpectThat(Integration.ExecuteRequest(AnyAddress))
   .Equal(2); // Checking that the result equals 2

// Third call: expecting the method to return 3
YAxUnit.ExpectThat(Integration.ExecuteRequest(AnyAddress))
   .Equal(3); // Checking that the result equals 3

// Fourth call: expecting the method to return 3 again (the last value in the chain)
YAxUnit.ExpectThat(Integration.ExecuteRequest(AnyAddress))
   .Equal(3); // Checking that the result equals 3
```

**Test description**

1. **Configuring mocks**:
  - `Mockito.Train` is used to configure the behavior of the `ExecuteRequest` method.
  - The method is configured to return different values on each call: first `1`, then `2`, and then `3` for all subsequent calls.

2. **Checking the call chain**:
  - The test checks that the `ExecuteRequest` method returns values according to the specified chain.
  - The first call returns `1`, the second — `2`, the third and all subsequent — `3`.

3. **Specifics**:
  - The test demonstrates the ability to configure sequential return values for the same method.
  - After the chain of values is exhausted the method keeps returning the last specified value (`3` in this case).

This test is useful for checking scenarios where the method is called several times and each of its executions must return different values depending on the call order.

## Advantages of Mockito

1. **Flexibility**:  
  Mockito allows both export and private methods to be mocked, and call conditions to be configured. This makes it possible to test complex scenarios that require isolation of individual system components.

2. **Ease of use**:  
  An intuitive API allows mocking to be configured quickly. Thanks to fluent expressions, configuring mocks becomes simple and readable, which speeds up writing tests.

3. **Global context**:  
  All settings and statistics are stored in one place, which simplifies mocking management. This makes it easy to track method calls and check their correctness.

---

## Conclusion

Mockito is a powerful tool for managing system behavior during testing. Its principles are based on extending configuration methods and using the global context to store settings and statistics. Understanding these principles will help you use Mockito effectively to write quality tests.
