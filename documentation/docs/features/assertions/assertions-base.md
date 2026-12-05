---
tags: [Getting started, Assertions]
---

# Base assertions

Assertions for checking values

Access to assertions is provided by the [`YAxUnit.ExpectThat`](/api/YAxUnit#expectthat) method, which returns an initialized [`YAxAssertions`](/api/YAxAssertions) module that implements assertion handling.

:::tip
It is not recommended to access the `YAxAssertions` module directly, use `YAxUnit.ExpectThat`
:::

* A sufficient set of value checks is implemented
 * [Value comparison](#value-comparison)
 * [Positioning methods](#positioning-methods)
 * [Filled check](#filled-check)
 * [String checks](#string-checks)
 * [Check that a value falls within an interval](#check-that-a-value-falls-within-an-interval)
 * [Value type check](#value-type-check)
 * [Method execution check](#method-execution-check)
 * [Check that properties/attributes exist](#check-that-propertiesattributes-exist)
 * [Collection checks](#collection-checks)
 * [Check for matching a set of conditions, a predicate](#check-for-matching-a-set-of-conditions-a-predicate)
* Most methods are comparisons of the actual and expected results, but there are several configuration methods
 * [`What`](/api/YAxAssertions#what) - sets the object under test. All further checks will be performed against this object
 * [`Method`](/api/YAxAssertions#method) - sets the name and parameters of the method under test. To check methods there are the assertions [`ThrowsException`](/api/YAxAssertions#throwsexception) and [`DoesNotThrowException`](/api/YAxAssertions#doesnotthrowexception)
 * [`Parameter`](/api/YAxAssertions#parameter) - adds a method parameter. Designed for convenience of setting the parameters of the method under test
 * [`Property`](/api/YAxAssertions#property) - sets the property under test and checks that it exists.
   * Subsequent checks called after this method will refer to the object property.
     For example, `YAxUnit.ExpectThat(Context).Property("MethodName").Equal("MethodWithoutException")` is equivalent to checking `Context.MethodName = "MethodWithoutException"`
* Property methods allow a property chain to be specified (access to nested properties through a dot)
 For example:
 * `Property("Context.MethodName")` - a nested property
 * `HasProperty("Context.MethodParameters[0]")` - an element of a nested collection
 * `DoesNotHaveProperty("[0].Property")` - a property of a collection element
* All methods have a `CheckDescription` parameter for a detailed description.

## Available methods

:::tip
For the full and current set of methods see the API description
:::

### Value comparison

* [`Equal`](/api/YAxAssertions#equal) - checks equality to a specific value. For serializable objects comparison is by value
* [`NotEqual`](/api/YAxAssertions#notequal) - checks inequality to a specific value. For serializable objects comparison is by value
* [`GreaterThan`](/api/YAxAssertions#greaterthan) - the value under test must be greater than the specified one
* [`GreaterOrEqual`](/api/YAxAssertions#greaterorequal) - the value under test must be greater than or equal to the specified one
* [`LessThan`](/api/YAxAssertions#lessthan) - the value under test must be less than the specified one
* [`LessOrEqual`](/api/YAxAssertions#lessorequal) - the value under test must be less than or equal to the specified one
* [`IsUndefined`](/api/YAxAssertions#isundefined) - the value under test must be equal to `Undefined`
* [`IsNotUndefined`](/api/YAxAssertions#isnotundefined) - the value under test must not be equal to `Undefined`
* [`IsNull`](/api/YAxAssertions#isnull) - the value under test must be equal to `Null`
* [`IsNotNull`](/api/YAxAssertions#isnotnull) - the value under test must not be equal to `Null`
* [`IsTrue`](/api/YAxAssertions#istrue) - the value under test must be true
* [`IsNotTrue`](/api/YAxAssertions#isnottrue) - the value under test must not be true
* [`IsFalse`](/api/YAxAssertions#isfalse) - the value under test must be false
* [`IsNotFalse`](/api/YAxAssertions#isnotfalse) - the value under test must not be false
* [`InList`](/api/YAxAssertions#inlist) - the value under test must be included in the specified list.

```bsl
Value = 1;
YAxAssertions.What(Value)
 .Equal(1)
 .NotEqual(2)
 .GreaterThan(0)
 .GreaterOrEqual(-10)
 .LessThan(10)
 .LessOrEqual(2)
 .IsNotTrue()
 .IsNotFalse()
 .InList(YAxCollections.ValueInArray(0, 1, 2));
```

#### Comparison specifics

* When comparing values their types are compared. This differs from the standard 1C:Enterprise behavior where some values of different types can be equal, for example `1 = True`
 ```bsl
 YAxUnit.ExpectThat(1 = True).IsTrue(); // The check succeeds
 YAxUnit.ExpectThat(1).Equal(True); // The check fails
 ```
* For most data types comparison "by value" is implemented, where the values of object attributes are compared (recursively).
* Comparison of structures and maps is supported.
 ```bsl
 Value1 = New Structure("Attribute", 1);
 Value2 = New Structure("Attribute", 1);
 YAxUnit.ExpectThat(Value1 = Value2).IsTrue(); // The check fails
 YAxUnit.ExpectThat(Value1).Equal(Value2); // The check succeeds
 ```
* Comparison of arrays, tables and spreadsheet documents is supported.
* Comparison of values packed into `ValueStorage` is supported.
* For other serializable values (non-primitives) comparison is done through serialization to JSON.

### Positioning methods

Any of the assertions can be applied both to the analyzed object itself and to its properties, attributes and nested elements.  
For example, to check that a document tabular section is filled, use the expression

```bsl
YAxUnit.ExpectThat(Document)
 .Property("Goods").Filled()
 .Property("Goods[0].Product").Equal(ExpectedProduct)
;
```

Thanks to the [`Property`](/api/YAxAssertions#property) and [`Item`](/api/YAxAssertions#item) methods you can position (switch the object under test of) assertions to a nested attribute/element.

The [`Property`](/api/YAxAssertions#property) and [`Item`](/api/YAxAssertions#item) methods switch the object under test for the subsequent assertion methods. They will be applied to the property value or collection element. However, the context itself is not switched to this value — it is always applied to the original object passed to [`ExpectThat`](/api/YAxUnit#expectthat).

* [`Property`](/api/YAxAssertions#property) - checks that the property exists and positions further checks on the specified property.
* [`Item`](/api/YAxAssertions#item) - checks that the collection element exists and positions further checks on the specified element. It is actually just an alias for the `Property` method and does the same.
* [`Object`](/api/YAxAssertions#object) - positions further checks on the object specified in the [`ExpectThat`](/api/YAxUnit#expectthat) method.
* [`NoProperty`](/api/YAxAssertions#noproperty) - checks that the property is absent and positions further checks on the object specified in the [`ExpectThat`](/api/YAxUnit#expectthat) method.

:::caution
The [`Property`](/api/YAxAssertions#property) and [`Item`](/api/YAxAssertions#item) methods always compute the path from the object specified in [`ExpectThat`](/api/YAxUnit#expectthat); they do not take previous position changes into account.

For example, to check the value of the `Attribute.NestedAttribute` attribute

```bsl title="Incorrect"
Object = New Structure("Attribute", New Structure("NestedAttribute", 1));

YAxUnit.ExpectThat(Object)
 .Property("Attribute")
   .Property("NestedAttribute").Equal(1) // Will throw an exception, because the object has no "NestedAttribute" property
;
```

In such an example the correct way is to specify the full path for the property at once.

```bsl title="Correct"
YAxUnit.ExpectThat(Object)
 .Property("Attribute.NestedAttribute").Equal(1)
;
```

:::

The [`Property`](/api/YAxAssertions#property) and [`Item`](/api/YAxAssertions#item) methods accept not just an attribute name but an expression for navigating to the required property, so you can position:

* On object properties
 ```bsl
 YAxUnit.ExpectThat(Object)
   .Property("Attribute").Equal(ExpectedValue)
 ```
* On nested object properties `Property("Attribute.NestedAttribute")`
 ```bsl
 YAxUnit.ExpectThat(Object)
   .Property("Attribute.NestedAttribute").Equal(ExpectedValue)
 ```
* On collection elements
 ```bsl
 YAxUnit.ExpectThat(Document.Goods)
   .Property("[0].Product").Equal(ExpectedValue);
 // Or
 YAxUnit.ExpectThat(Document)
   .Property("Goods[0].Product").Equal(ExpectedValue);
 ```
* You can position on collection elements from the end  
 ```bsl
 YAxUnit.ExpectThat(Document.Goods)
   .Property("[-1].Product").Equal(ExpectedValue) // The last element;
   .Item(-1).HasProperty("Product") // The last element
 ```

### Filled check

* [`Filled`](/api/YAxAssertions#filled) - checks that the value is filled
 ```bsl
 YAxUnit.ExpectThat(ObjectUnderTest)
   .Filled()
   .Property("Number").Filled();
 ```
* [`NotFilled`](/api/YAxAssertions#notfilled) - checks that the value is not filled
 ```bsl
 Values = YAxCollections.ValueInArray(0, "", " ", Undefined, Null, '00010101', New Structure(), Catalogs.Products.EmptyRef());
 For Each Value In Values Do
   YAxUnit.ExpectThat(Value)
     .NotFilled()
 EndDo;
 ```
* [`Exists`](/api/YAxAssertions#exists) - checks that the value exists (is not equal to `Null` and `Undefined`)
 ```bsl
 YAxUnit.ExpectThat(QuerySelection)
   .Property("Number").Exists();
 ```
* [`DoesNotExist`](/api/YAxAssertions#doesnotexist) - checks that the value does not exist (is not equal to `Null` and `Undefined`)
 ```bsl
 YAxUnit.ExpectThat(QuerySelection)
   .Property("Number").DoesNotExist();
 ```

### String checks

* [`HasLength`](/api/YAxAssertions#haslength) - checks that the string has the specified length
* [`HasLengthGreaterThan`](/api/YAxAssertions#haslengthgreaterthan) - checks that the string length is greater than the specified one
* [`HasLengthLessThan`](/api/YAxAssertions#haslengthlessthan) - checks that the string length is less than the specified one
* [`DoesNotHaveLength`](/api/YAxAssertions#doesnothavelength) - checks that the string length differs from the specified one
* [`Contains`](/api/YAxAssertions#contains) - the string under test contains the specified substring
* [`DoesNotContain`](/api/YAxAssertions#doesnotcontain) - the string under test does not contain the specified substring
* [`StartsWith`](/api/YAxAssertions#startswith) - the string under test starts with the specified string
* [`EndsWith`](/api/YAxAssertions#endswith) - the string under test ends with the specified string

```bsl
ValueUnderTest = "Oh, what a hard job - dragging a hippo out of the swamp";
YAxUnit.ExpectThat("ValueUnderTest")
 .HasLengthGreaterThan(10)
 .HasLengthLessThan(100)
 .HasLength(51)
 .Contains("job")
 .DoesNotContain("salary")
 .StartsWith("Oh")
 .EndsWith("swamp")
```

* [`ContainsStringByPattern`](/api/YAxAssertions#containsstringbypattern) - the string under test contains a substring matching the regular expression
* [`DoesNotContainStringByPattern`](/api/YAxAssertions#doesnotcontainstringbypattern) - the string under test does not contain a substring matching the regular expression

```bsl
ValueUnderTest = "Oh, what a hard job - dragging a hippo out of the swamp";
YAxUnit.ExpectThat("ValueUnderTest")
 .ContainsStringByPattern("^[a-zA-Z\s,\-]*$") // The string contains only letters, spaces and punctuation marks
 .DoesNotContainStringByPattern("\\d") // Does not contain digits
```

### Check that a value falls within an interval

* [`BetweenInclusive`](/api/YAxAssertions#betweeninclusive) - the value under test is within the specified interval (including the bounds)
* [`BetweenExclusive`](/api/YAxAssertions#betweenexclusive) - the value under test is within the specified interval (excluding the bounds)
* [`BetweenIncludingStart`](/api/YAxAssertions#betweenincludingstart) - the value under test is within the specified interval (including the left bound and excluding the right one)
* [`BetweenIncludingEnd`](/api/YAxAssertions#betweenincludingend) - the value under test is within the specified interval (excluding the left bound and including the right one)

```bsl
YAxUnit.ExpectThat(10)
 .BetweenInclusive(0, 10)
 .BetweenExclusive(0, 100);
YAxUnit.ExpectThat(CurrentDate())
 .BetweenIncludingStart(BeginningOfDay, BeginningOfNextDay);
```

### Value type check

* [`HasType`](/api/YAxAssertions#hastype) - the value under test must have the specified type
* [`DoesNotHaveType`](/api/YAxAssertions#doesnothavetype) - the type of the value under test must differ from the specified one

As the argument you can specify

* A type name as a string or a list of type names separated by commas.  
 `HasType("String").HasType("String, Number")`
* A specific type.  
 `HasType(Type("String"))`
* A type description.  
 `HasType(New TypeDescription("String, Number"))`

### Method execution check

An API for checking exceptions thrown by a method of the object under test.  
First you need to describe which method must be checked, which object it belongs to and with which parameters it must be called. For these purposes use:

* [`YAxUnit.ExpectThat`](/api/YAxUnit#expectthat) - sets the owner of the method
* [`Method`](/api/YAxAssertions#method) - sets the name and parameters of the method under test
* [`Parameter`](/api/YAxAssertions#parameter) - adds a method parameter. Designed for convenience of setting the parameters of the method under test

After that we form the expectation - whether the method must throw an exception and with which text.

* [`ThrowsException`](/api/YAxAssertions#throwsexception) - executes the configured object method with the parameters and checks that the method throws an exception and that the exception text contains (includes) the specified string. If necessary, the method can be configured (a parameter passed) to be executed **in a transaction**.

 ```bsl
 YAxUnit.ExpectThat(Document) // The object whose method we check
   .Method("Write").Parameter(DocumentWriteMode.Posting) // Specifying the method under test and the call parameters
   .ThrowsException("Field value ""Date"" cannot be an empty date") // The assertion check; the exception must contain the specified text.
   .ThrowsException("""Date""") // You can specify only a part of the exception and check that the specified string is included.
   .ThrowsException("""Date""", , True) // Executing the specified method in a transaction
 ```

 :::info Question
 Can the exception text be **omitted**?  
 **Answer:** No, you must specify your expectations and record which error you expect, otherwise the behavior may change and the test will not catch it.
 :::
* [`DoesNotThrowException`](/api/YAxAssertions#doesnotthrowexception) - executes the configured object method with the parameters and checks that the method does not throw an exception or throws an exception with a text different from the specified one. If necessary, the method can be configured (a parameter passed) to be executed **in a transaction**.

 ```bsl
 YAxUnit.ExpectThat(Document) // The object whose method we check
   .Method("Write").Parameter(DocumentWriteMode.Posting) // Specifying the method under test and the call parameters
   .DoesNotThrowException() // The assertion check; the method will execute without an error.
   .DoesNotThrowException("""Date""") // The assertion check; the method will execute without an error, or with an error that does not contain "Date".
   .DoesNotThrowException("""Date""", , True) // Executing the specified method in a transaction
 ```

 :::caution Do not overuse the `DoesNotThrowException` check
 Many people use this assertion to call almost every method under test.
 You should not do that.  
 This assertion should be used rarely; if your method fails, it will be reflected in the report anyway.
 One of the cases when it can be used — you use it **before** the exception checks to make sure the method works.

 ```bsl
 Document = CreateDocument();
 Assertion = YAxUnit.ExpectThat(Document)
   .Method("Write").Parameter(DocumentWriteMode.Posting)
   .DoesNotThrowException("""Date"""); // Checking that with normal filling there is no error

 Document.Date = Undefined;
 Assertion.ThrowsException("""Date""", "The document was posted with an empty date");
 ```

 :::

 :::caution The method under test must not be called explicitly
 I would like to draw your attention. When you check a method for exceptions or their absence you must specify:
 
 ```bsl
 YAxUnit.ExpectThat(Document)              // 1. The owner of the method
   .Method("Write")                        // 2. The method name
   .Parameter(DocumentWriteMode.Posting)   // 3. The method call parameters

 // The method must not be called explicitly.
 YAxUnit.ExpectThat(Document)
   .Method(Document.Write(DocumentWriteMode.Posting)) // This is wrong, the check will not work this way.
 ```
 
 You **must not** call the method explicitly; the test engine must do it in order to catch and analyze the error.
 :::

### Check that properties/attributes exist

* [`HasProperty`](/api/YAxAssertions#hasproperty) - the object under test must contain the specified property
* [`DoesNotHaveProperty`](/api/YAxAssertions#doesnothaveproperty) - the object under test does not contain the specified property
* [`HasEqualProperties`](/api/YAxAssertions#hasequalproperties) - the object under test must contain the specified set of properties/attributes and values

Checking that a property exists is supported for various objects: structures, arrays, tables, documents and so on.  
You can check that a property exists not only on the current object but also on its children.  
For example, `HasProperty("Parent.Name")` will check that the `Parent` property exists on the current object and that the `Name` property exists on the parent.

You can also check that properties exist on collections.  
For example, `HasProperty("Goods[0].Name")`; the assertion will check that the `Goods` property exists, that it has a first element, and that the `Name` property exists on this element.

```bsl
Document = Documents.GoodsReceipt.CreateDocument();

YAxUnit.ExpectThat(Document)
 .HasProperty("Goods[0]")
 .Property("Goods[0]")
   .HasProperty("Product")
   .HasProperty("Quantity")
   .HasProperty("Price");
```

As you may have noticed, the property name is specified as an expression, the same as in regular code.

```bsl
Document = Documents.GoodsReceipt.CreateDocument();

Property = Document.Goods[0].Name;
YAxUnit.ExpectThat(Document)
 .Property("Goods[0].Name");
// In both cases the same expression is used to get to the name.
```

### Collection checks

* [`HasLength`](/api/YAxAssertions#haslength) - checks that the collection has the specified size
* [`HasLengthGreaterThan`](/api/YAxAssertions#haslengthgreaterthan) - checks that the collection has a size greater than the specified one
* [`HasLengthLessThan`](/api/YAxAssertions#haslengthlessthan) - checks that the collection has a size less than the specified one
* [`DoesNotHaveLength`](/api/YAxAssertions#doesnothavelength) - checks that the collection size differs from the specified one
 
 ```bsl
 Collection = YAxCollections.ValueInArray(1, 2, 3);
 YAxUnit.ExpectThat(Collection)
   .HasLength(3)
   .HasLengthGreaterThan(2)
   .HasLengthLessThan(4)
   .DoesNotHaveLength(4)
 ;
 ```

* [`Contains`](/api/YAxAssertions#contains) - the collection under test must contain the specified element
* [`DoesNotContain`](/api/YAxAssertions#doesnotcontain) - the collection under test must not contain the specified element
 
 ```bsl
 Collection = YAxCollections.ValueInArray(1, 2, 3);
 YAxUnit.ExpectThat(Collection)
   .Contains(1) // A specific value
   .Contains(YAxUnit.Predicate() // A value matching the conditions
     .HasType("Number")
     .GreaterThan(2))
   .DoesNotContain(0)
   .DoesNotContain(YAxUnit.Predicate()  // Does not contain strings
     .HasType("String"))
 ;
 ```

* [`EveryItemHasProperty`](/api/YAxAssertions#everyitemhasproperty) - checks that every collection element has the specified property
* [`EveryItemHasPropertyWithValue`](/api/YAxAssertions#everyitemhaspropertywithvalue) - checks that every collection element has the specified property equal to the expected value
* [`AnyItemHasProperty`](/api/YAxAssertions#anyitemhasproperty) - checks that the collection has an element containing the specified property
* [`AnyItemHasPropertyWithValue`](/api/YAxAssertions#anyitemhaspropertywithvalue) - checks that the collection has an element containing the specified property equal to the expected value
 
 ```bsl
 Collection = YAxCollections.ValueInArray(
   New Structure("P1", 1),
   New Structure("P1, P2", 1, 2)
 );
 YAxUnit.ExpectThat(Collection)
   .EveryItemHasProperty("P1")               // Checking that all collection elements contain the `P1` property
   .EveryItemHasPropertyWithValue("P1", 1)   // Checking that all collection elements contain the `P1` property with the value `1`
   .AnyItemHasProperty("P2")                 // Checking that at least one collection element contains the `P2` property
   .AnyItemHasPropertyWithValue("P2", 2)     // Checking that at least one collection element contains the `P2` property with the value `2`
 ;
 ```

* [`EveryItemMatchesPredicate`](/api/YAxAssertions#everyitemmatchespredicate) - checks that the collection elements match the passed conditions
 
 ```bsl
 Collection = YAxCollections.ValueInArray(1, 2, 3);
 YAxUnit.ExpectThat(Collection)
   .EveryItemMatchesPredicate(YAxUnit.Predicate()
     .HasType("Number") // All elements are numbers
     .NotEqual(0))       // and each is not equal to `0`
 ```

* [`AnyItemMatchesPredicate`](/api/YAxAssertions#anyitemmatchespredicate) - checks that the collection contains an element that matches the passed conditions

 ```bsl
 Collection = YAxCollections.ValueInArray(1, 2, 3);
 YAxUnit.ExpectThat(Collection)
   .AnyItemMatchesPredicate(YAxUnit.Predicate()
     .HasType("Number") // There is an element that is a number
     .GreaterThan(2))   // and is greater than `2`
 ```

### Check for matching a set of conditions, a predicate

* [`Contains`](/api/YAxAssertions#contains)/[`AnyItemMatchesPredicate`](/api/YAxAssertions#anyitemmatchespredicate) - the collection under test must contain an element that matches the passed conditions
* [`DoesNotContain`](/api/YAxAssertions#doesnotcontain) - the collection under test must not contain an element that matches the passed conditions
* [`EveryItemMatchesPredicate`](/api/YAxAssertions#everyitemmatchespredicate) - checks that the collection elements match the passed conditions
* [`MatchesPredicate`](/api/YAxAssertions#matchespredicate) - checks that the object or its property matches a set of conditions

The operation and essence of predicates is described in a [separate article](../predicates.md).

#### Predicates allow every collection element to be checked against a set of conditions

Suppose we need to check that the document movements made on the register perform a receipt. Then the test may look like this.

```bsl
Document = CreateAndPostDocument(...);
Movements = YAxQueries.DocumentMovements(Document, "ProductInventory");

YAxUnit.ExpectThat(Movements)
 .Filled()
 .HasLength(Document.Goods.Count())
 .EveryItemMatchesPredicate(
   YAxUnit.Predicate()
     .Property("MovementKind").Equal(AccumulationRecordType.Receipt)
     .Property("Quantity").GreaterThan(0)
 )
;

// The predicate conditions will be applied to each movement record. If the expectations do not match, an error will be thrown.
```

#### Predicates allow the presence of an element to be checked by complex conditions

```bsl
Document = CreateAndPostDocument(...);
Movements = YAxQueries.DocumentMovements(Document, "ProductInventory");

YAxUnit.ExpectThat(GetUserMessages())
 .Filled()
 .Contains(
   YAxUnit.Predicate()
     .Property("Text")
       .StartsWith("Start")
       .EndsWith("end")
       .DoesNotContain("exception")
 )
;
```

## Examples

### Basic checks

Suppose we have an `Addition` function that adds two parameters.

The checks for it may look like this:

```bsl title="Test for 'Addition'"
Result = Addition(2, 3);
YAxUnit.ExpectThat(Result, "Adding numbers") // Using the assertions module we set the value under test and an explanation
 .HasType("Number") // Checking the type
 .Filled() // The value under test is filled
 .GreaterThan(0) // Comparing with zero
 .Equal(5); // Checking the expected result

Result = Addition("2", 3);
YAxUnit.ExpectThat(Result, "Adding a string and a number")
 .HasType("String")
 .Equal("23");

Result = Addition('2000010101', 3);
YAxUnit.ExpectThat(Result, "Adding a date and a number")
 .Equal('2000010101000003');
```

In the example the number of checks decreases at each step. In a real test an equality check is enough; the other checks are given to demonstrate the capabilities of the mechanism.

### Checking a complex object

```bsl
YAxUnit.ExpectThat(Ref, "Created object")
 .Filled()
 .HasType("DocumentRef.GoodsReceipt")
 .Property("Number").Filled()
 .Property("Date").Filled()
 .Property("Supplier").Equal(Supplier)
 .Property("Warehouse").Equal(Warehouse)
 .Property("Currency").Equal(Currency)
 .Property("Organization").Equal(Organization)
 .Property("Goods").HasLength(2)
 .Property("Goods[0].Product").Equal(Product1)
 .Property("Goods[0].Price").GreaterThan(0)
 .Property("Goods[0].Quantity").GreaterThan(0)
 .Property("Goods[0].Amount").Equal(100)
 .Property("Goods[-1].Product").Equal(Product2)
 .Property("Goods[-1].Amount").Equal(200)
 .Property("Posted").IsTrue()
```

### Checking a method call

```bsl
YAxAssertions.What(OM_YAxAssertions)
 .Method("MethodWithoutException", YAxMethods.ParameterArray("Exception"))
 .DoesNotThrowException()
 .DoesNotThrowException("Expected exception");
YAxAssertions.What(OM_YAxAssertions)
 .Method("MethodException", YAxMethods.ParameterArray("Exception", 2))
 .ThrowsException("Too many actual parameters");
YAxAssertions.What(OM_YAxAssertions)
 .Method("MethodException", YAxMethods.ParameterArray("Exception"))
 .ThrowsException("Exception");
YAxAssertions.What(OM_YAxAssertions)
 .Method("MethodWithoutException")
 .ThrowsException("Not enough actual parameters");
```

### Checking a method call using default parameters

Suppose there is a method

```bsl
Function MethodWithDefaultValue(Value = 999, RequiredValue) Export
```

To check the method using the default parameter, just skip this parameter when forming the parameter array.

```bsl
YAxAssertions.What(OM_YAxAssertions)
 .Method("MethodWithDefaultValue", YAxMethods.ParameterArray(, "Exception"))
 .DoesNotThrowException()
;
```

### Checking conformance to a predicate

```bsl
Date = YAxUnit.TestData().RandomDate();

Object = New Structure;
Object.Insert("Number", 1);
Object.Insert("String", "1");
Object.Insert("Date", Date);
Object.Insert("Array", YAxCollections.ValueInArray(1, "1"));

NumberCheck = YAxUnit.Predicate().Property("Number")
 .HasType(Type("Number"))
 .GreaterOrEqual(1)
 .LessOrEqual(10)
 .Get();
DateCheck = YAxUnit.Predicate().Property("Date")
 .HasType(New TypeDescription("Date"))
 .Equal(Date)
 .Get();

YAxUnit.ExpectThat(Object)
 .MatchesPredicate(YAxUnit.Predicate()
   .Filled()
   .HasType("Structure"))
 .MatchesPredicate(NumberCheck)
 .MatchesPredicate(DateCheck)
;
```

### Checking collection elements against a predicate

```bsl
ResultTable = YAxUnit.TestData().LoadFromTemplate("CommonTemplate.YAx_TestDataTemplate.R2C1:R5C11", TypeDescriptions);
YAxUnit.ExpectThat(ResultTable)
 .HasType("Array")
 .HasLength(3)
 .EveryItemMatchesPredicate(YAxUnit.Predicate()
   .Property("Product").Filled().HasType("CatalogRef.Products")
   .Property("Period").Filled().HasType("Date")
   .Property("Quantity").Filled().HasType("Number")
   .Property("Price").Filled().HasType("Number")
 );

YAxUnit.ExpectThat(ResultTable)
 .Contains(YAxUnit.Predicate()
   .Property("Product").Equal(Product1)) // The table contains a row with Product1
 .Contains(YAxUnit.Predicate(New Structure("Product", Product2))) // The table contains a row with Product2
 .Contains(YAxUnit.Predicate()
   .Property("Product").Equal(Product3)  // The table contains a row with Product3
   .Property("Quantity").Equal(2))       // and a quantity of 2
 
```
