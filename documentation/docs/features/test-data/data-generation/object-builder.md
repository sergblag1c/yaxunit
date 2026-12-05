---
tags: [Getting started, Test data]
toc_max_heading_level: 4
---

# Object builder

The `Object builder` is a key tool for creating test data in the context of the YAxUnit framework. It is implemented as a [fluent interface](/docs/getting-started/fluent-api), which allows objects, tabular sections and attributes to be configured flexibly and conveniently. It is accessed through the factory [`YAxUnit.TestData()`](/api/YAxUnit#testdata)[`.ObjectBuilder(<Metadata kind>)`](/api/YAxTestData#objectbuilder).

This guide contains a detailed description of the class methods, their parameters, return values and usage examples.

The main capabilities include:

- **Creating reference objects:** Supports creating catalogs, documents, charts of characteristic types and other reference objects.
- **Creating information register records:** Allows records of information registers not subordinated to a registrar to be created.
- **Compact object filling:** Allows objects to be filled in a more compact form, which simplifies writing tests.
- **Flexible data management:** Allows objects to be written with the `DataExchange.Load = True` flag, unique reference identifiers to be set, and additional properties to be added to objects.
- **Write and post methods:** Supports writing and posting documents.
- **Fake value generation for attributes.** Sets randomly generated attribute values. This allows you to focus on the attributes important for the test and saves time on generating unnecessary values.
- **Client support:** It can create data on the client and [delete it at the end of the test](../test-data-deletion.md).
- **Creating objects without writing:** Supports creating objects without writing them to the database, which is useful for checking data in tests.
- **Error handling:** On error it wraps them in more human-readable descriptions.

---

## Usage examples

#### Creating a new "Counterparties" catalog item

```bsl
Counterparty = YAxUnit.TestData().ObjectBuilder("Catalog.Counterparties")
   .FakeRequiredFields() // Automatically filling the required fields
   .Set("Name", "Test counterparty")
   .Set("Code", "00001")
   .Write();

Message("Created counterparty: " + Counterparty.Name);
```

---

#### Creating and posting the "GoodsReceiptOrder" document

```bsl
GoodsReceiptOrder = YAxUnit.TestData().ObjectBuilder("Document.GoodsReceiptOrder")
   .FakeRequiredFields() // Automatically filling the required fields
   .Set("Counterparty", Catalogs.Counterparties.FindByCode("00001"))
   .TabularSection("Goods")
     .AddRow()
       .Set("Product", Catalogs.Products.FindByCode("00001"))
       .Set("Quantity", 10)
   .Post(True); // Posting the document and returning the object

Message("Posted document: " + GoodsReceiptOrder.Number);
```

---

#### Creating a record in the "ProductPrices" information register

```bsl
YAxUnit.TestData().ObjectBuilder("InformationRegister.ProductPrices")
   .FakeRequiredFields() // Automatically filling the required fields
   .Set("Product", Catalogs.Products.FindByCode("00001"))
   .Set("Price", 1000)
   .AddRecord(); // Writing the record to the register
```

---

#### Creating a new "CounterpartyTypes" chart of characteristic types item

```bsl
CounterpartyType = YAxUnit.TestData().ObjectBuilder("ChartOfCharacteristicTypes.CounterpartyTypes")
   .FakeRequiredFields() // Automatically filling the required fields
   .Set("Code", "00001")
   .Set("Name", "Test counterparty type")
   .Write();

Message("Created counterparty type: " + CounterpartyType.Name);
```

---

#### Creating a "Products" object without writing to the database

```bsl
Product = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
   .FakeRequiredFields() // Automatically filling the required fields
   .Set("Name", "Test product")
   .NewObject(); // Creating the object without writing

Message("Created product: " + Product.Name);
```

---

#### Automatic value generation for the "GoodsIssueOrder" document

```bsl
GoodsIssueOrder = YAxUnit.TestData().ObjectBuilder("Document.GoodsIssueOrder")
   .FakeRequiredFields() // Automatically filling the required fields
   .Fake("Counterparty") // Generating a fake value for the counterparty
   .Fake("Amount", Undefined, New TypeDescription(Type("Number"), New NumberQualifiers(10, 2))) // Generating a fake value for the amount
   .TabularSection("Goods")
     .AddRow()
       .Fake("Product") // Generating a fake value for the product
       .Fake("Quantity") // Generating a fake value for the quantity
   .Write();

Message("Created document: " + GoodsIssueOrder.Number);
```

---

#### Creating a "Counterparty" object with a specified GUID

```bsl
Counterparty = YAxUnit.TestData().ObjectBuilder("Catalog.Counterparties")
   .FakeRequiredFields() // Automatically filling the required fields
   .SetNewObjectRef("00000000-0000-0000-0000-000000000001") // Setting the GUID
   .Set("Name", "Counterparty with a specified GUID")
   .Write();

Message("Created counterparty with GUID: " + Counterparty.Name);
```

## Methods

### Filling the object

#### `Set(AttributeName, Value)`

Sets the value of an attribute of the object being created. If the method is called after `TabularSection`, the value of a tabular section row attribute is set.

- **Parameters:**
 - `AttributeName` (String): name of the object or tabular section attribute.
 - `Value` (Arbitrary): value of the object or tabular section attribute.

- **Return value:**
 - The builder for further configuration.

**Example:**

```bsl
YAxUnit.TestData().ObjectBuilder("Document.GoodsReceiptOrder")
   .Set("Number", "0001")
   .Set("Date", Date(2023, 10, 01))
   .Write();
```

---

#### `SetAttributes(AttributeValues)`

Sets the values of several attributes of the object being created. If the method is called after `TabularSection`, the values of tabular section row attributes are set.

- **Parameters:**
 - `AttributeValues` (Structure): attribute values to set in the `AttributeName = Value` format.

- **Return value:**
 - The builder for further configuration.

**Example:**

```bsl
Values = New Structure;
Values.Insert("Number", "0002");
Values.Insert("Date", Date(2023, 10, 02));
Values.Insert("Counterparty", Catalogs.Counterparties.FindByCode("00001"));

YAxUnit.TestData().ObjectBuilder("Document.GoodsReceiptOrder")
   .SetAttributes(Values)
   .Write();
```

---

#### `Fake(AttributeName, FillAttributes, TypeRestriction)`

Sets a fake value of an attribute of the object being created. The fake value is generated based on the attribute type:

- For primitive types — a random value.
- For reference types — a new object.
- For enums — a random enum value.

- **Parameters:**
 - `AttributeName` (String): name of the object or tabular section attribute.
 - `FillAttributes` (Structure, Undefined): attribute values of the created database object used for filling.
 - `TypeRestriction` (Type, TypeDescription, Undefined): used to restrict the type of a composite attribute.

- **Return value:**
 - The builder for further configuration.

**Example:**

```bsl
YAxUnit.TestData().ObjectBuilder("Document.GoodsReceiptOrder")
   .Fake("Counterparty")
   .Fake("Amount", Undefined, New TypeDescription(Type("Number"), New NumberQualifiers(10, 2)))
   .Write();
```

---

#### `FakeAttributes(AttributeNames)`

Sets fake values for several attributes of the object being created.

- **Parameters:**
 - `AttributeNames` (String, Array of String): names of the object or tabular section attributes.

- **Return value:**
 - The builder for further configuration.

**Example:**

```bsl
YAxUnit.TestData().ObjectBuilder("Document.GoodsReceiptOrder")
   .FakeAttributes("Counterparty, Amount, Date")
   .Write();
```

---

#### `FakeRequiredFields()`

Automatically fills all required object fields defined in the metadata (with the "Fill check = Throw error" flag) with fake values.

- **Return value:**
 - The builder for further configuration.

**Example:**

```bsl
YAxUnit.TestData().ObjectBuilder("Document.GoodsReceiptOrder")
   .FakeRequiredFields()
   .Write();
```

---

#### `FakeUnfilled(AttributeNames)`

Sets fake values for unfilled attributes of the object being created. If the method is called after `TabularSection`, the values of tabular section row attributes are set.

- **Parameters:**
 - `AttributeNames` (String, Array of String): names of the object or tabular section attributes.

- **Return value:**
 - The builder for further configuration.

**Example:**

```bsl
Data = YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt")
   .Set("Supplier", Supplier)
   .FakeUnfilled("Date, Number, Warehouse, Currency")
   .ObjectData();
```

---

#### `FakeUnfilledExcept(AttributeNames)`

Sets fake values for all unfilled attributes of the object being created except those in the exclusion list. If the method is called after `TabularSection`, the values of tabular section row attributes are set.

- **Parameters:**
 - `AttributeNames` (String, Array of String): names of the object or tabular section attributes that must not be filled.

- **Return value:**
 - The builder for further configuration.

**Example:**

```bsl
// Creating a document and filling all attributes except the supplier
Data = YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt")
   .FakeUnfilledExcept("Supplier")
   .ObjectData();

// Creating a tabular section row and filling all attributes except the quantity
Data = YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt")
   .TabularSection("Goods")
   .AddRow()
   .FakeUnfilledExcept("Quantity")
   .ObjectData();
```

---

#### `TabularSection(TabularSectionName)`

Switches the builder to work with the specified tabular section of the object.

- **Parameters:**
 - `TabularSectionName` (String): name of the tabular section.

- **Return value:**
 - The builder for further configuration.

**Example:**

```bsl
YAxUnit.TestData().ObjectBuilder("Document.GoodsReceiptOrder")
   .TabularSection("Goods")
       .AddRow()
           .Set("Product", Catalogs.Products.FindByCode("00001"))
           .Set("Quantity", 10)
   .Write();
```

---

#### `AddRow(AttributeValues)`

Adds a new row to the tabular section of the object. If necessary, attribute values of the new row can be set at once.

- **Parameters:**
 - `AttributeValues` (Structure, Undefined): attribute values to set for the new row.

- **Return value:**
 - The builder for further configuration.

**Example:**

```bsl
YAxUnit.TestData().ObjectBuilder("Document.GoodsReceiptOrder")
   .TabularSection("Goods")
       .AddRow()
           .Set("Product", Catalogs.Products.FindByCode("00001"))
           .Set("Quantity", 5)
       .AddRow()
           .Set("Product", Catalogs.Products.FindByCode("00002"))
           .Set("Quantity", 3)
   .Write();
```

### Writing

---

#### `Write(ReturnObject, DataExchangeLoad)`

Creates and writes the object to the database. Returns the object or a reference to it.

- **Parameters:**
 - `ReturnObject` (Boolean): if `True`, returns the object, otherwise — a reference.
 - `DataExchangeLoad` (Boolean): if `True`, writes the object with the `DataExchange.Load = True` flag.

- **Return value:**
 - Arbitrary: the created object or a reference to it.

**Example:**

```bsl
Ref = YAxUnit.TestData().ObjectBuilder("Document.GoodsReceiptOrder")
   .FakeRequiredFields()
   .Write();
```

---

#### `Post(ReturnObject)`

Creates, writes and posts the document. Returns the object or a reference to it.

- **Parameters:**
 - `ReturnObject` (Boolean): if `True`, returns the object, otherwise — a reference.

- **Return value:**
 - Arbitrary: the created object or a reference to it.

**Example:**

```bsl
Ref = YAxUnit.TestData().ObjectBuilder("Document.GoodsReceiptOrder")
   .FakeRequiredFields()
   .Post();
```

---

#### `AddRecord(DataExchangeLoad)`

Writes a new object to the database, but unlike `Write` or `Post` it returns the builder, which allows you to continue creating test data. This method is useful when you need to write an object and continue configuring other objects or tabular sections.

- **Parameters:**
 - `DataExchangeLoad` (Boolean): if `True`, writes the object with the `DataExchange.Load = True` flag.

- **Important:** After the object is created the data is not cleared, so calling the method repeatedly will create many identical objects. If a new object is required, the builder must be initialized again.

- **Return value:**
 - The builder for further configuration.

**Example:**

```bsl
YAxUnit.TestData().ObjectBuilder("Document.GoodsReceiptOrder")
   .FakeRequiredFields()
   .AddRecord(True) // Writing the object with the "DataExchange.Load = True" flag
   .TabularSection("Goods")
       .AddRow()
           .Set("Product", Catalogs.Products.FindByCode("00001"))
   .AddRecord(); // Writing the object without the "DataExchange.Load" flag
```

This method allows the process of creating and writing objects to be managed flexibly while keeping the ability to continue configuring test data.

---

#### `NewObject()`

Creates a new object but does not write it to the database. This method is useful when you need an object for further work in tests without saving it to the database.

- **Important:** After the object is created the data is not cleared, so calling the method repeatedly will create many identical objects. If a new object is required, the builder must be initialized again.

- **Return value:**
 - Arbitrary: the created object.

**Example:**

```bsl
Object = YAxUnit.TestData().ObjectBuilder("Document.GoodsReceiptOrder")
   .FakeRequiredFields()
   .NewObject();

// Now you can work with the object without writing it to the database
Message("Document number: " + Object.Number);
```

### Additional capabilities

---

#### `SetNewObjectRef(Value)`

Sets a unique reference identifier for the object being created. This method is useful when the object identifier must be set explicitly, for example to create an object with a known GUID.

- **Parameters:**
 - `Value` (UUID, String): unique reference identifier of the new object. It can be represented as a string or as a `UUID` object.

- **Return value:**
 - The builder for further configuration.

**Example:**

```bsl
YAxUnit.TestData().ObjectBuilder("Catalog.Counterparties")
   .SetNewObjectRef("00000000-0000-0000-0000-000000000001")
   .FakeRequiredFields()
   .Write();
```

---

#### `SetAdditionalProperty(PropertyName, Value)`

Sets an additional property for the object being created. This method allows arbitrary data that is not an object attribute to be added, which can be useful for tests.

- **Parameters:**
 - `PropertyName` (String): name of the additional property.
 - `Value` (Arbitrary): value of the additional property.

- **Return value:**
 - The builder for further configuration.

**Example:**

```bsl
YAxUnit.TestData().ObjectBuilder("Document.GoodsReceiptOrder")
   .FakeRequiredFields()
   .SetAdditionalProperty("Tag", "TestDocument")
   .Write();
```

---

#### `Object()`

Switches the builder to filling the object. This method is used to return to configuring object attributes after working with a tabular section.

- **Return value:**
 - The builder for further configuration.

**Example:**

```bsl
YAxUnit.TestData().ObjectBuilder("Document.GoodsReceiptOrder")
   .TabularSection("Goods")
       .AddRow()
           .Set("Product", Catalogs.Products.FindByCode("00001"))
   .Object()
   .Set("Counterparty", Catalogs.Counterparties.FindByCode("00001"))
   .Write();
```

---

#### `RowData()`

Returns the data of the current tabular section row of the object. If the builder is configured to fill the object, `Undefined` is returned.

- **Return value:**
 - Structure: data of the tabular section row.
 - Undefined: if the object is being filled.

**Example:**

```bsl
YAxUnit.TestData().ObjectBuilder("Document.GoodsReceiptOrder")
   .TabularSection("Goods")
       .AddRow()
           .Set("Product", Catalogs.Products.FindByCode("00001"))
           .Set("Quantity", 10)
       .RowData(); // Returns the data of the tabular section row
```

---

#### `ObjectData()`

Returns the data of the object being created as a structure. This method is useful for checking or using object data in tests.

- **Return value:**
 - Structure: object data.

**Example:**

```bsl
Data = YAxUnit.TestData().ObjectBuilder("Document.GoodsReceiptOrder")
   .FakeRequiredFields()
   .ObjectData();

Message("Document number: " + Data.Number);
```

---

## Conclusion

The `Object builder` provides a powerful and flexible tool for creating test data in 1C. Its fluent interface allows objects, tabular sections and attributes to be configured easily, and fake values to be generated automatically. Use this class to simplify the process of writing tests and improve their quality.
