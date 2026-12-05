---
tags: [Mocking]
toc_max_heading_level: 2
---

# Examples

Mockito is a powerful tool for mocking methods in 1C that allows you to control the system behavior during testing. In this article we will look at all the main Mockito capabilities with examples and explanations.

More examples in the tests [here](https://github.com/bia-technologies/yaxunit/blob/develop/tests/src/CommonModules/OM_Mockito/Module.bsl), [here](https://github.com/bia-technologies/yaxunit/blob/develop/tests/src/CommonModules/OM_MockitoLearning/Module.bsl) and [here](https://github.com/bia-technologies/yaxunit/blob/develop/tests/src/CommonModules/OM_MockitoInternal/Module.bsl). And always up to date.

---

## Replacing a common module method, it must return the required result

### Example

```bsl
// Configuring mocking
Mockito.Train(HTTPWork)
 .When("SendRequest").ThenReturn(New HTTPServiceResponse(200))
 .Run();

// Test run
Result = HTTPWork.SendRequest("https://example.com");

// Check
YAxUnit.ExpectThat(Result.StatusCode).Equal(200);
```

### Explanation:
The `SendRequest` method of the `HTTPWork` common module returns a predefined response (HTTP code 200).

---

## Throwing an exception from a document method

### Example:
```bsl
// Configuring mocking
Mockito.Train(Documents.GoodsReceipt)
 .When("Posting").ThenThrow("Posting error")
 .Run();

// Test run
Document = Documents.GoodsReceipt.CreateDocument();
YAxUnit.ExpectThat(Document)
 .Method("Write").Parameter(DocumentWriteMode.Posting)
 .ThrowsException("Posting error");
```

### Explanation:
The `Posting` method of the `GoodsReceipt` document throws an exception when called. To check exceptions the `ThrowsException` method is used with the expected exception text.

---

## Skipping a catalog method

### Example:
```bsl
// Configuring mocking
Mockito.Train(Catalogs.Products)
 .When("UpdatePrice").Skip()
 .Run();

// Test run
Catalogs.Products.UpdatePrice("Product1", 100);

// Check
YAxUnit.ExpectThat(Catalogs.Products.GetPrice("Product1")).Equal(0);
```

### Explanation:
The `UpdatePrice` method of the `Products` catalog is skipped, and its execution does not affect the data.

---

## Training by an object reference

### Example:
```bsl
// Configuring mocking
Ref = Catalogs.Products.FindByName("Product1");
Mockito.Train(Ref)
 .When("GetPrice").ThenReturn(100)
 .Run();

// Test run
Price = Ref.GetObject().GetPrice();

// Check
YAxUnit.ExpectThat(Price).Equal(100);
```

### Explanation:
The `GetPrice` method is mocked for the object specified by the reference.

---

## Replacing the result of a manager method

### Example:
```bsl
// Configuring mocking
Mockito.Train(Documents.GoodsReceipt)
 .When("GetProductsQuantity").ThenReturn(10)
 .Run();

// Test run
Quantity = Documents.GoodsReceipt.GetProductsQuantity();

// Check
YAxUnit.ExpectThat(Quantity).Equal(10);
```

### Explanation:
The `GetProductsQuantity` method of the manager module of the `GoodsReceipt` document returns a predefined value.

---

## Replacing the result of a report method

### Example:
```bsl
// Configuring mocking
Mockito.Train(Reports.TrialBalance)
 .When("GenerateReport").ThenReturn(New SpreadsheetDocument)
 .Run();

// Test run
Report = Reports.TrialBalance.CreateReport();
Result = Report.GenerateReport();

// Check
YAxUnit.ExpectThat(Result).HasType("SpreadsheetDocument");
```

### Explanation:
The `GenerateReport` method of the `TrialBalance` report returns an empty spreadsheet document.

---

## Replacing the result of a data processor method

### Example:
```bsl
// Configuring mocking
Mockito.Train(DataProcessors.OrderManagement)
 .When("ProcessOrder").ThenReturn(True)
 .Run();

// Test run
Result = DataProcessors.OrderManagement.ProcessOrder(123);

// Check
YAxUnit.ExpectThat(Result).Equal(True);
```

### Explanation:
The `ProcessOrder` method of the `OrderManagement` data processor returns a predefined value.

---

## Various variants of parameter conditions

### Condition by specific values

```bsl
Mockito.Train(HTTPWork)
 .When("SendRequest", Mockito.ParameterArray("https://example.com", New Structure("id", 123)))
   .ThenReturn(New HTTPServiceResponse(200))
 .Run();
```

### Conditions using `AnyParameter`, `NumericParameter`

```bsl
Mockito.Train(HTTPWork)
 .When("SendRequest", Mockito.ParameterArray(Mockito.AnyParameter(), Mockito.NumericParameter()))
   .ThenReturn(New HTTPServiceResponse(200))
 .Run();
```

### Conditions when not all method parameters are specified

```bsl
Mockito.Train(HTTPWork)
 .When("SendRequest", Mockito.ParameterArray("https://example.com"))
   .ThenReturn(New HTTPServiceResponse(200))
 .Run();
```

### Conditions using predicates

```bsl
Mockito.Train(HTTPWork)
 .When("SendRequest", Mockito.ParameterArray(Mockito.AnyParameter(), YAxUnit.Predicate().HasProperty("id")))
   .ThenReturn(New HTTPServiceResponse(200))
 .Run();
```

### Several conditions in one case

```bsl
Mockito.Train(HTTPWork)
 .When("SendRequest").ThenThrow("Network error")
 .When("SendRequest", Mockito.ParameterArray("https://example.com", New Structure("id", 123)))
   .ThenReturn(New HTTPServiceResponse(200))
 .Run();
```

### Call chain

```bsl
Mockito.Train(HTTPWork)
 .When("SendRequest")
   .ThenReturn(New HTTPServiceResponse(200))
   .ThenReturn(New HTTPServiceResponse(404))
   .ThenReturn(New HTTPServiceResponse(500))
 .Run();
```

---

## Example of mocking several methods of an object

### Example:
```bsl
// Configuring mocking
Mockito.Train(Documents.GoodsReceipt)
 .When("Posting").Skip()
 .When("GetProductsQuantity").ThenReturn(10)
 .Run();

// Test run
Document = Documents.GoodsReceipt.CreateDocument();
Quantity = Document.GetProductsQuantity();
Document.Write(DocumentWriteMode.Posting);

// Check
YAxUnit.ExpectThat(Quantity).Equal(10);
YAxUnit.ExpectThat(Document.Posted).Equal(False);
```

### Explanation:
The `Posting` and `GetProductsQuantity` methods are mocked for the `GoodsReceipt` document.

---

## Example of mocking methods of several objects

### Example:
```bsl
// Configuring mocking
Mockito.Train(Documents.GoodsReceipt)
 .When("Posting").Skip()
 .Run();

Mockito.Train(Catalogs.Products)
 .When("GetPrice").ThenReturn(100)
 .Run();

// Test run
Document = Documents.GoodsReceipt.CreateDocument();
Price = Catalogs.Products.GetPrice("Product1");
Document.Write(DocumentWriteMode.Posting);

// Check
YAxUnit.ExpectThat(Price).Equal(100);
YAxUnit.ExpectThat(Document.Posted).Equal(False);
```

### Explanation:
Methods of two different objects - the `GoodsReceipt` document and the `Products` catalog - are mocked independently of each other.
