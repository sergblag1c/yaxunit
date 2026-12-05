# Document movements builder

YAxUnit provides a powerful tool for creating test data — the **Document movements builder** ([`YAxUnit.TestData()`](/api/YAxUnit#testdata)[`.MovementsBuilder`](/api/YAxTestData#movementsbuilder)). This tool allows document movements to be built quickly and conveniently, which greatly simplifies preparing data for tests. The builder supports various kinds of documents and registers and also automates generating fake values for attributes.

## Main capabilities

- **Fluent interface**: a convenient call chain for building data.
- **Fake value generation**: simplifies filling attributes, keeping the focus on the data important for the test.
- **Required field support**: automatically fills required attributes.
- **Universality**: works with any documents and movement registers.
- **Client support:** can create data on the client and [delete it at the end of the test](../test-data-deletion.md).
- **Error handling**: provides clear error messages.

## Usage examples

Besides the examples below you can look at the [engine tests](https://github.com/bia-technologies/yaxunit/blob/develop/tests/src/CommonModules/DP_YAxMovementBuilder_OM/Module.bsl)

### Movements on an accumulation register

Let us look at an example of building movements on the "ProductInventory" accumulation register.

```bsl
// Creating an empty "GoodsReceipt" document
Document = YAxUnit.TestData().CreateDocument("Documents.GoodsReceipt");

// Building movements on the "ProductInventory" register
YAxUnit.TestData().MovementsBuilder(Document, "ProductInventory")
   .AddRow()
       .FakeAttributes("Product, Warehouse")
       .Set("Quantity", 10)
   .AddRow()
       .FakeAttributes("Product, Warehouse")
       .Set("Quantity", 5)
   .Write();
```

### Movements on an accumulation register with different movement kinds

```bsl
Doc = YAxUnit.TestData().CreateDocument("Documents.GoodsTransfer");
Product = YAxUnit.TestData().CreateItem("Catalogs.Products");
Quantity = 100500;

// Creating a builder for the "ProductStock" register
Builder = YAxUnit.TestData().MovementsBuilder(Doc, "ProductStock");

// Receipt to the destination warehouse
Builder.AddRow()
   .Set("MovementKind", AccumulationRecordType.Receipt)
   .Fake("Warehouse")
   .Set("Product", Product)
   .Set("Quantity", Quantity);

// Expense from the source warehouse
Builder.AddRow()
   .Set("MovementKind", AccumulationRecordType.Expense)
   .Fake("Warehouse")
   .Set("Product", Product)
   .Set("Quantity", Quantity);

Builder.Write();

// Checking the written movements
Movements = YAxQueries.DocumentMovements(Doc, "ProductStock");
YAxUnit.ExpectThat(Movements)
   .HasLength(2)
   .That(Movements[0].MovementKind).Equal(AccumulationRecordType.Receipt)
   .That(Movements[1].MovementKind).Equal(AccumulationRecordType.Expense);
```

### Movements on an accounting register

An example of building entries on the "MainAccounting" accounting register.

```bsl
// Creating an empty "AccountingTransaction" document
Document = YAxUnit.TestData().CreateDocument("Documents.AccountingTransaction");

// Building entries on the "MainAccounting" register
YAxUnit.TestData().MovementsBuilder(Document, "MainAccounting")
   .AddRow()
       .FakeAttributes("DebitAccount, CreditAccount")
       .Set("Amount", 1000)
   .AddRow()
       .FakeAttributes("DebitAccount, CreditAccount")
       .Set("Amount", 500)
   .Write();
```

### Movements on a calculation register

An example of building movements on the "Payroll" calculation register.

```bsl
// Creating an empty "Payroll" document
Document = YAxUnit.TestData().CreateDocument("Documents.Payroll");

// Building movements on the "Payroll" register
YAxUnit.TestData().MovementsBuilder(Document, "Payroll")
   .AddRow()
       .FakeAttributes("Employee, CalculationType")
       .Set("Amount", 50000)
   .AddRow()
       .FakeAttributes("Employee, CalculationType")
       .Set("Amount", 30000)
   .Write();
```

### Setting an arbitrary period for a movement

By default the builder uses the document date as the period, but you can specify your own period for each movement row.

```bsl
Doc = YAxUnit.TestData().CreateDocument("Documents.InventoryAdjustment");
ArbitraryDate = '20240101';

Builder = YAxUnit.TestData().MovementsBuilder(Doc, "ProductInventory")
   .AddRow()
       .FakeRequiredFields()
       .Set("Period", ArbitraryDate);

Builder.Write();

// Checking the period in the register record
Record = YAxQueries.DocumentMovements(Doc, "ProductInventory")[0];
YAxUnit.ExpectThat(Record.Period).Equal(ArbitraryDate);
```

### Automatic filling of required attributes

```bsl
Doc = YAxUnit.TestData().CreateDocument("Documents.CompletedWorksAct");

Builder = YAxUnit.TestData().MovementsBuilder(Doc, "CompletedServices")
   .AddRow()
       .FakeRequiredFields()
       .Set("Amount", 10000);

Builder.Write();

// Checking that required fields are filled
Record = YAxQueries.DocumentMovements(Doc, "CompletedServices");
YAxUnit.ExpectThat(Record[0])
   .Property("Service").Filled()
   .Property("Counterparty").Filled()
   .Property("Amount").Equal(10000);
```

### Balance control

```bsl
ReceiptDoc = YAxUnit.TestData().CreateDocument("Documents.GoodsReceipt");

Product = YAxUnit.TestData().CreateItem("Catalogs.Products");
Warehouse = YAxUnit.TestData().CreateItem("Catalogs.Warehouses");

Builder = YAxUnit.TestData().MovementsBuilder(ReceiptDoc, "ProductStock")
   .AddRow()
       .Set("MovementKind", AccumulationRecordType.Receipt)
       .Set("Product", Product)
       .Set("Warehouse", Warehouse)
       .Set("Quantity", 1);

DocumentBuilder = YAxUnit.TestData().ObjectBuilder("Documents.GoodsIssue")
   .FakeRequiredFields()
   .TabularSection("Goods")
       .AddRow()
           .Set("Product", Product)
           .Set("Warehouse", Warehouse)
           .Set("Quantity", 100);

// Attempt to issue more than the balance
YAxUnit.ExpectThat(DocumentBuilder)
   .Method("Post")
   .ThrowsException("Not enough goods in the warehouse");
```

## Movements builder methods

### Adding a movement row

The `AddRow` method adds a new record to the movement record set. If necessary, attribute values can be set at once.

```bsl
Function AddRow(AttributeValues = Undefined) Export
```

**Parameters:**

- `AttributeValues` (Structure, `Undefined` by default): attribute values to set for the new record.

**Example:**

```bsl
YAxUnit.TestData().MovementsBuilder(Document, "ProductInventory")
   .AddRow()
       .Set("Product", YAxUnit.TestData().CreateItem("Catalogs.Products"));
```

### Setting an attribute value

The `Set` method allows the value of a specific attribute of the current record to be set.

```bsl
Function Set(AttributeName, Value) Export
```

**Parameters:**

- `AttributeName` (String): name of the record attribute.
- `Value` (Arbitrary): attribute value.

**Example:**
```bsl
YAxUnit.TestData().MovementsBuilder(Document, "MainAccounting")
   .AddRow()
       .Set("DebitAccount", YAxUnit.TestData().CreateItem("ChartsOfAccounts.MainAccounting"));
```

### Setting values of several attributes

The `SetAttributes` method allows several attributes to be set at once.

```bsl
Function SetAttributes(AttributeValues) Export
```

**Parameters:**
- `AttributeValues` (Structure): attribute values to set.

**Example:**
```bsl
Values = New Structure;
Values.Insert("DebitAccount", YAxUnit.TestData().CreateItem("ChartsOfAccounts.MainAccounting"));
Values.Insert("CreditAccount", YAxUnit.TestData().CreateItem("ChartsOfAccounts.MainAccounting"));

YAxUnit.TestData().MovementsBuilder(Document, "MainAccounting")
   .AddRow()
       .SetAttributes(Values);
```

### Fake value generation

The `Fake` method automatically fills an attribute with a fake value based on its type.

```bsl
Function Fake(AttributeName, FillAttributes = Undefined, TypeRestriction = Undefined) Export
```

**Parameters:**

- `AttributeName` (String): name of the record attribute.
- `FillAttributes` (Structure, `Undefined` by default): attribute values of the created object used for filling.
- `TypeRestriction` (Type, TypeDescription, `Undefined` by default): used to restrict the type of a composite attribute.

**Example:**

```bsl
YAxUnit.TestData().MovementsBuilder(Document, "ProductInventory")
   .AddRow()
       .Fake("Product");
```

### Fake value generation for several attributes

The `FakeAttributes` method fills several attributes with fake values at once.

```bsl
Function FakeAttributes(AttributeNames) Export
```

**Parameters:**

- `AttributeNames` (String or Array of String): names of the record attributes, separated by commas or passed as an array.

**Example:**

```bsl
YAxUnit.TestData().MovementsBuilder(Document, "ProductInventory")
   .AddRow()
       .FakeAttributes("Product, Warehouse");
```

### Faking required fields

The `FakeRequiredFields` method automatically fills the required record attributes with fake values.

```bsl
Function FakeRequiredFields() Export
```

**Example:**

```bsl
YAxUnit.TestData().MovementsBuilder(Document, "ProductInventory")
   .AddRow()
       .FakeRequiredFields()
   .Write();
```

### Faking unfilled attributes

The `FakeUnfilled` method automatically fills all unfilled record attributes with fake values.

The attribute type is derived from the manager and the attribute name, and a fake value is generated by type:
* For primitive values a random value is generated
* For reference types a new object is created
* For enums (including system ones) an enum value is chosen randomly

```bsl
Function FakeUnfilled(AttributeNames) Export
```

**Parameters:**
- `AttributeNames` (String, Array of String) - names of the record attributes. When passed as a string, the names are separated by commas.

**Example:**

```bsl
YAxUnit.TestData().MovementsBuilder(Document, "ProductInventory")
   .AddRow()
       .Set("Warehouse", Warehouse)
       .FakeUnfilled() // Will fill all the remaining attributes
   .Write();

Doc = YAxUnit.TestData().CreateDocument("Documents.GoodsReceipt");
Product = YAxUnit.TestData().CreateItem("Catalogs.Products");

Builder = YAxUnit.TestData().MovementsBuilder(Doc, "ProductStock");
Builder.AddRow()
   .Set("Product", Product)
   .FakeUnfilled("Warehouse, Quantity");
```

### Faking unfilled attributes except some

The `FakeUnfilledExcept` method automatically fills all unfilled record attributes with fake values except those in the exclusion list.

```bsl
Function FakeUnfilledExcept(ExcludedNames) Export
```

**Parameters:**
- `ExcludedNames` (String, Array of String) - names of the attributes that must not be filled. When passed as a string, the names are separated by commas.

**Example:**

```bsl
YAxUnit.TestData().MovementsBuilder(Document, "ProductInventory")
   .AddRow()
       .FakeUnfilledExcept("Quantity, Amount") // Will fill all attributes except Quantity and Amount
   .Write();
```

### Setting an additional property

The `SetAdditionalProperty` method allows an additional property of the record set to be set.

```bsl
Function SetAdditionalProperty(PropertyName, Value = Undefined) Export
```

**Parameters:**

- `PropertyName` (String): name of the additional property.
- `Value` (Arbitrary, `Undefined` by default): value of the additional property.

**Example:**

```bsl
YAxUnit.TestData().MovementsBuilder(Document, "MainAccounting")
   .SetAdditionalProperty("MovementSign", "Receipt");
```

### Getting row data

The `RowData` method returns the data of the current record of the set.

```bsl
Function RowData() Export
```

**Example:**

```bsl
Data = YAxUnit.TestData().MovementsBuilder(Document, "ProductInventory")
   .AddRow()
       .FakeAttributes("Product, Warehouse")
       .RowData();
```

### Getting record set data

The `Data` method returns the data of the whole record set.

```bsl
Function Data() Export
```

**Example:**

```bsl
Data = YAxUnit.TestData().MovementsBuilder(Document, "ProductInventory")
   .AddRow()
       .FakeAttributes("Product, Warehouse")
   .Data();
```

### Writing movements

The `Write` method persists the built document movements.

```bsl
Procedure Write(DataExchangeLoad = Undefined) Export
```

**Parameters:**

- `DataExchangeLoad` (Boolean, `Undefined` by default): whether to write with the `DataExchange.Load = True` flag.

**Example:**

```bsl
YAxUnit.TestData().MovementsBuilder(Document, "ProductInventory")
   .AddRow()
       .FakeAttributes("Product, Warehouse")
   .Write();
```

## Conclusion

The document movements builder in YAxUnit is a powerful tool for creating test data that greatly simplifies and speeds up the testing process. Using it allows you to focus on the logic of tests rather than on routine data preparation.
