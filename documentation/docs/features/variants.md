# Test execution variability

Test execution variability is a powerful capability that allows executing the same test (check algorithm) with different sets of input data. This simplifies writing and maintaining tests and increases their efficiency by automating the verification of various scenarios.

## Parameterized tests

Parameterized tests allow developers to define test scenarios that will be executed with different parameter sets.
This is especially useful for verifying functionality that depends on input data, such as various value types, data structures, catalogs and other objects.

### Syntax and usage

To create a parameterized test you need to:

1. **Define the test scenario**: Create a procedure that will execute the test. This procedure must accept the parameters that will be passed on each test call.
2. **Add the test to the list of executable scenarios**: Use the [`.AddTest()`](/api/YAxTests#addtest) method to add the test scenario to the list of executable tests.
3. **Specify the parameters for each test call**: Use the [`.WithParameters()`](/api/YAxTests#withparameters) method to pass the parameter set the test will be executed with.

### Usage example

```bsl
Procedure ExecutableScenarios() Export

   Array = YAxCollections.ValueToArray(1, 2, "3");
   Structure = New Structure("String, Number, Array", "1", 1, Array);
   
   YAxTests
       .AddTest("ValuesEqual")
           .WithParameters(1, 1, True)
           .WithParameters("1", 1, False)
           .WithParameters("1", 1, False)
           .WithParameters(Array, Array, True)
           .WithParameters(Array, YAxCollections.ValueToArray(1, 2, 3), False)
           .WithParameters(Structure, Structure, True)
           .WithParameters(Structure, New Structure("String, Number, Array", "1", 1, "Array"), False)
   ;
   
EndProcedure

Procedure ValuesEqual(Value1, Value2, ExpectedResult) Export

   Result = YAxComparisonInternalClientServer.ValuesEqual(Value1, Value2);
   YAxUnit.ExpectThat(Result)
       .Equal(ExpectedResult);

EndProcedure
```

#### Explanation of the example

1. **The `ExecutableScenarios` procedure**:
  * In this procedure an array and a structure are created that will be used as parameters for the tests.
  * The test scenario `ValuesEqual` is added to the list of executable tests using the [`.AddTest()`](/api/YAxTests#addtest) method.
  * For each test call various parameters are specified using the [`.WithParameters()`](/api/YAxTests#withparameters) method. Each parameter set includes two values for comparison and the expected comparison result.

2. **The `ValuesEqual` procedure**:
  * This is the test scenario, which accepts three parameters: `Value1`, `Value2` and `ExpectedResult`.
  * Inside the procedure it checks whether `Value1` and `Value2` are equal, using the `YAxComparisonInternalClientServer.ValuesEqual()` method.
  * The comparison result is passed to the `YAxUnit.ExpectThat()` method, which checks that the comparison result matches `ExpectedResult`.

## Test run variants

**Test run variants** allow dynamically building various execution scenarios inside one test. This simplifies creating and maintaining tests and increases their efficiency by verifying various variants of input data and conditions.

### Capabilities

* **Defining variants:**
 * Run variants can be defined using the [`YAxUnit.Variants()`](/api/YAxUnit#variants) method, which accepts a string with the parameter and result names.
 * For each variant you can add a set of parameter values and expected results using the [`.Add()`](/api/YAxUnit#add) method.
 * You can add variants of all possible values using the [`AddCombinations()`](/api/YAxUnit#addcombinations) method. It automatically creates all possible value combinations for the specified parameters, simplifying the verification of various input data scenarios. A separate test run variant is created for each value combination.
 * Various data types of parameters and results are supported: strings, numbers, dates, booleans, metadata object references, data types and so on.

### Example of using run variants

```bsl
Procedure Manager() Export

   Variants = YAxUnit.Variants("Parameter, Result")
       .Add("Catalog.Products", Catalogs.Products)
       .Add("Catalogs.Products", Catalogs.Products)
       .Add(Catalogs.Products, Catalogs.Products)
       .Add(Catalogs.Products.EmptyRef(), Catalogs.Products)
       .Add(Type("CatalogManager.Products"), Catalogs.Products)
       .Add(Type("CatalogRef.Products"), Catalogs.Products)
       .Add(YAxMetadata.MetadataObjectDescription("Catalog.Products"), Catalogs.Products)
       .Add("AccumulationRegisters.Settlements", AccumulationRegisters.Settlements)
   ;

   For Each Variant In Variants.VariantList() Do
       
       Description = StrTemplate("%1 (%2)", Variant.Parameter, TypeOf(Variant.Parameter));
       YAxUnit.ExpectThat(YAxCommon.Manager(Variant.Parameter), Description)
           .Equal(Variant.Result);
       
   EndDo;

EndProcedure
```

#### Explanation of the run variants example

1. **Defining variants:**
   * A `Variants` object is created using the [`YAxUnit.Variants()`](/api/YAxUnit#variants) method, which defines two parameters: `Parameter` and `Result`.
   * For each run variant a set of parameter values and expected results is added using the [`.Add()`](/api/YAxUnit#add) method.
2. **Using variants in the test:**
   * The loop `For Each Variant In Variants.VariantList() Do` iterates over all run variants.
   * For each variant a description is built using the `StrTemplate()` function, which will be used when an error occurs.
   * The `YAxCommon.Manager()` method is called with the `Variant.Parameter` parameter and it is checked that the result equals `Variant.Result` using the `YAxUnit.ExpectThat().Equal()` method.

### Example of using parameter value combinations

```bsl
Procedure DocumentFormation() Export

   // Get all enumeration values for operation kinds and counterparty kinds
   OperationKinds = EnumValues(Enums.DocumentOperationKinds);
   CounterpartyKinds = EnumValues(Enums.CounterpartyKinds);

   // Create run variants by adding all possible value combinations
   Variants = YAxUnit.Variants("OperationKind, CounterpartyKind")
       .AddCombinations(OperationKinds, CounterpartyKinds);

   // Iterate over all run variants
   For Each Variant In Variants.VariantList() Do
       
       // Build the description of the current variant
       Description = StrTemplate("Operation kind: %1; counterparty kind: %2", Variant.OperationKind, Variant.CounterpartyKind);

       // Check the document with the current parameter values
       Result = CheckDocument(Variant.OperationKind, Variant.CounterpartyKind);

       // Check that the check result is true
       YAxUnit.ExpectThat(Result, Description)
           .IsTrue();
       
   EndDo;
   
EndProcedure
```

#### Explanation of the parameter value combinations example

1. **Getting enumeration values:**
   * Value arrays are created for all values of the operation kinds and counterparty kinds enumerations.
2. **Creating combinations:**
   * The `AddCombinations()` method builds all possible combinations of the passed value arrays, creating a separate run variant for each combination.
3. **Checking each variant:**
   * For each variant the document is checked with the current parameter values and the result is verified with an assertion.
   * The variant description built with `StrTemplate()` makes it clear which combination failed when an error occurs.
