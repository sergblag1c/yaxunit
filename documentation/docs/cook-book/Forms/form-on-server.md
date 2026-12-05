---
tags: [Forms, OnServer]
sidebar_position: 2
---

# Testing server methods that work with a form

Sometimes we want to test a server method that is intended to work with a form, for example adding items to a form.  
The main problem in such a test is getting the form on the server, since you cannot create a form on the server and cannot pass it from the client.

Here is one of the ways to implement such a test:
<details>
<summary>Full code</summary>

Test:
```bsl
Procedure ActionsOnForm(Form = Undefined) Export
#If Client Then
   FormParameters = New Structure("Method", "yaxunit_GeneralUse.ActionsOnForm(ThisObject)");
   Form = OpenForm("CommonForm.OurCommonForm", FormParameters);
   Form.Close();
#Else
   Result = OurTestedMethod(Form);
   YAxUnit.ExpectThat(Result, "Label decoration creation")
       .Property("Type").Equal(FormDecorationTypes.Label);
#EndIf
EndProcedure
```

Form:
```bsl
&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
   Execute(Parameters.Method);
EndProcedure
```
</details>

----

## Preparation
1. Create a client-server test module
2. Register our test method as a **client test**.

```bsl
Procedure ExecutableScenarios() Export
   
   YAxTests.AddClientTest("ActionsOnForm");
EndProcedure
```

2. Add an exported method that will implement the test and specify a **Form** as its input parameter.

```bsl
Procedure ActionsOnForm(Form = Undefined) Export
EndProcedure
```

3. Create a **common form** in the extension on which we will check our method, and add a **OnCreateAtServer** event handler to the form module.

## Implementation

Our test will consist of 3 steps:
```mermaid
sequenceDiagram
   participant Test
   participant Form
   rect rgb(191, 223, 255)
   note right of Test: Client
   Test->>+Form: Open the form and pass the test address
   end
   rect rgb(191, 255, 223)
   note left of Form: Server
   Form-->>-Test: OnCreateAtServer. Call the test passing the form as a parameter
   Test->>Tested method: Execute the test with the form
   Tested method -->> Test: Result
   Test ->>Test: Check
   end
   rect rgb(191, 223, 255)
   note right of Test: Client
   Test->>+Form: Close the form
   end
```

1. First we open the form and pass the address of our test method in the parameters.
2. In the **OnCreateAtServer** form module handler we call our test back, passing this form as a parameter.
3. We call the tested method with our form and check the result.

```bsl
Procedure ActionsOnForm(Form = Undefined) Export
#If Client Then // Step 1
   // specify the path to our test method as a form opening parameter
   FormParameters = New Structure("Method", "yaxunit_GeneralUse.ActionsOnForm(ThisObject)");
   // open the form
   Form = OpenForm("CommonForm.OurCommonForm", FormParameters);
   Form.Close();
#Else // Step 3
// we get into this branch after the test method is called from the OnCreateAtServer form module handler and we have the Form at our disposal
   // call the method we want to test
   Result = OurTestedMethod(Form);
   // Check the result:
   // Suppose our method adds a label decoration to the form and returns the created form item.
   YAxUnit.ExpectThat(Result, "Label decoration creation")
       .Property("Type").Equal(FormDecorationTypes.Label);
#EndIf
EndProcedure
```

In the form module, in the **OnCreateAtServer** handler, we call back the test passed to the form:
```bsl
&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
   Execute(Parameters.Method); // Step 2
EndProcedure
```
