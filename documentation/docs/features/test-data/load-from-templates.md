---
tags: [Getting started, Test data]
sidebar_position: 3
---

# Loading data from templates

## Description

To load data from templates the [`YAxUnit.TestData().LoadFromTemplate`](/api/YAxTestData#loadfromtemplate) method is suitable

It allows you to:

* Load data from a spreadsheet template (`SpreadsheetDocument` or a `TextDocument` with a markdown table)
* Load data on the client and on the server
* Load not the whole template but a specific area (a single template can contain several data tables)
* Convert values to the specified types and create records in the database

Example of a spreadsheet document:

| Product | Product.Supplier | Product.Kind | Price | Quantity | Amount |
|---------|------------------|--------------|-------|----------|--------|
| Product 1 | Supplier 1     | Product      | 100   | 1        | 100    |
| Product 1 |                |              | 100   | 2        | 200    |
| Product 1 | Supplier 2     | Product      | 100   | 3        | 300    |
| Product 2 | Supplier 1     | Product      | 2 000 | 1        | 2000   |
| Service   |                | Service      | 300,5 | 1        | 300.5  |

```bsl
TypeDescriptions = New Map;
TypeDescriptions.Insert("Product", New TypeDescription("CatalogRef.Products"));
TypeDescriptions.Insert("Price", New TypeDescription("Number"));
TypeDescriptions.Insert("Amount", New TypeDescription("Number"));
TypeDescriptions.Insert("Quantity", New TypeDescription("Number"));

YAxUnit.TestData().LoadFromTemplate("CommonTemplate.TestDataTemplate", TypeDescriptions);
```

### Syntax

```bsl
Function LoadFromTemplate(
   Template,
   TypeDescriptions,
   ValueCache = Undefined,
   ReplacedValues = Undefined,
   ObjectCreationParameters = Undefined) Export
```

### Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `Template` | `SpreadsheetDocument`, `TextDocument`, `String` | Yes | Data source:<br />- A template<br />- A configuration [template name](#template-name-formats)<br />- A markdown table |
| `TypeDescriptions` | `Map`, `Structure` | Yes | A map of `ColumnName ➝ TypeDescription` |
| `ValueCache` | `Map` | No | A cache for storing created objects (reuse) |
| `ReplacedValues` | `Map` | No | Value substitution in the `Template cell value ➝ Database data` format |
| `ObjectCreationParameters` | `Structure` | No | Object creation settings (see `YAxFactory.ObjectCreationParameters`) |

### Template name formats

| Description | Example |
|-------------|---------|
| A common configuration template |`"CommonTemplate.GoodsTemplate"` |
| A named area of a common template |`"CommonTemplate.GoodsTemplate.SpecificationArea"` |
| A data processor template |`"DataProcessor.DataImport"` |
| A data processor template area by coordinates |`"DataProcessor.DataImport.R2C1:R5C11"` |
| Data directly in the markdown format |`"\| Product \| Quantity \| Price \|..."` |

### Specifics

* Data in the database is always created; no search for existing references is performed. If necessary, you can find the data yourself and pass it in the `ReplacedValues` parameter
 :::tip
 When converting a spreadsheet document to a value table existing metadata objects are not modified, only new ones are created. Be careful if the database already contains data with the same code/name (with uniqueness control applied) as in the spreadsheet document.
 :::
* Values of nested attributes can be specified; for example, when creating products (the `Product` column) you need to specify specific values of the supplier and the product kind. To do this add the `Product.Supplier` and `Product.Kind` columns and specify the required values in them.
* Reuse of created data is provided by `ValueCache`, into which all created data is placed; if the cache contains data of a suitable type with the specified identifier, the previously created value from the cache is used. For example, in the example above, for the first row a product with the identifier `Product 1` will be created. In rows 2 and 3 the value from the cache — `Product 1` — will be used, and in rows 4 and 5 new products will be created.

 :::tip
 The value cache can be passed between loads of different templates; for example, there is a template with a document tabular section and a second template with the expected movements set. For the products created from the tabular section to correspond to the movement products, `ValueCache` must be passed between loads.

 ```bsl
 ValueCache = Undefined;
 TabularSection = YAxUnit.TestData().LoadFromTemplate("CommonTemplate.DocumentData.TabularSection", TabularSectionTypeDescriptions, ValueCache);
 ExpectedMovements = YAxUnit.TestData().LoadFromTemplate("CommonTemplate.DocumentData.Register1Movements", Register1TypeDescriptions, ValueCache);
 ```

 :::

* The value in a reference type column is a reference identifier. For a catalog the value of this column is written by default to the "Name" or "Code" attribute, depending on which of these attributes is the main presentation. For a document this value is not written anywhere, it is only an identifier. Thus, if one value in the "Product" column corresponds to different values in other columns, the attributes from the first row will be written to the catalog item, and for other rows a reference to this item will be set by the corresponding identifier
* If the template being loaded corresponds to some database table (a catalog, a document, a register or a tabular section), the type descriptions can be obtained using the [`YAxMetadata.AttributeTypes`](/api/YAxMetadata#attributetypes) method

 ```bsl
 TypeDescriptions = YAxMetadata.AttributeTypes("Document.Sales.Goods", True);
 ```

## Examples

### Loading the whole template

The whole spreadsheet document can be used as the data source. In this case a value table will be obtained starting from the 1st row and the 1st column of the spreadsheet document up to the first empty row.

_Source data_

| Product | Product.Supplier | Product.Kind | Price | Quantity | Amount |
|---------|------------------|--------------|-------|----------|--------|
| Product 1 | Supplier 1     | Product      | 100   | 1        | 100    |
| Product 1 |                |              | 100   | 2        | 200    |
| Product 1 | Supplier 2     | Product      | 100   | 3        | 300    |
| Product 2 | Supplier 1     | Product      | 2 000 | 1        | 2000   |
| Service   |                | Service      | 300,5 | 1        | 300.5  |

:::info
This code works both on the client and on the server. On the server the result will be a value table, on the client — an array of structures
:::

```bsl
TypeDescriptions = New Map;
TypeDescriptions.Insert("Product", New TypeDescription("CatalogRef.Products"));
TypeDescriptions.Insert("Price", New TypeDescription("Number"));
TypeDescriptions.Insert("Quantity", New TypeDescription("Number"));
TypeDescriptions.Insert("Amount", New TypeDescription("Number"));

ProductTable = YAxUnit.TestData().LoadFromTemplate("CommonTemplate.YAx_TestDataTemplate", TypeDescriptions);

YAxUnit.ExpectThat(ProductTable)
   .HasType("ValueTable")
   .HasLength(5)
   .Property("[0].Product.Name").Equal("Product 1")
   .Property("[0].Product.Supplier.Name").Equal("Supplier")
   .Property("[0].Product.Kind").Equal(Enums.ProductKinds.Product)
   .Property("[0].Quantity").Equal(1)
   .Property("[0].Price").Equal(100)
   .Property("[0].Amount").Equal(100)
   .Property("[1].Product").Equal(ProductTable[0].Product)
   .Property("[1].Quantity").Equal(2)
   .Property("[1].Price").Equal(100)
   .Property("[1].Amount").Equal(200)
   .Property("[2].Product").Equal(ProductTable[0].Product)
   .Property("[2].Quantity").Equal(3)
   .Property("[2].Price").Equal(100)
   .Property("[2].Amount").Equal(300)
   .Property("[3].Product.Name").Equal("Product 2")
   .Property("[3].Product.Supplier.Name").Equal("Supplier")
   .Property("[3].Product.Kind").Equal(Enums.ProductKinds.Product)
   .Property("[3].Quantity").Equal(1)
   .Property("[3].Price").Equal(2000)
   .Property("[3].Amount").Equal(2000)
   .Property("[4].Product.Name").Equal("Service")
   .Property("[4].Product.Supplier").NotFilled()
   .Property("[4].Product.Kind").Equal(Enums.ProductKinds.Service)
   .Property("[4].Quantity").Equal(1)
   .Property("[4].Price").Equal(300.5)
   .Property("[4].Amount").Equal(300.5);
```

### Loading an area from a spreadsheet template

A separate area can be obtained from a spreadsheet document and used as the data source for a value table. This way several tables can be stored in one spreadsheet document.

An example of a unit test for checking a method. As input it receives a value table which it fills and/or returns. One area of the spreadsheet document holds the source data passed as the input parameter, and another holds the table with the expected value.

_Source data_

| Product | Product.Supplier | Product.Kind | Quantity |
|---------|------------------|--------------|----------|
| Product 1 | Supplier 1     | Product      | 1        |
| Product 2 | Supplier 1     | Product      | 1        |
| Service   |                | Service      | 1        |
| Product | Price            | Quantity     | Amount   |
| Product 1 | 100            | 1            | 100      |
| Product 2 | 2 000          | 1            | 2000     |
| Service   | 300,5          | 1            | 300.5    |

```bsl
TypeDescriptions = New Map;
TypeDescriptions.Insert("Product", New TypeDescription("CatalogRef.Products"));
TypeDescriptions.Insert("Quantity", New TypeDescription("Number"));

// The ValueCache variable is used for common reuse of created values.
// The two spreadsheet documents have the same set of products. 
// For the same catalog value to correspond to this product in both tables - 
// a variable storing the mappings of names to object references must be passed
// to the function parameter. 
ValueCache = New Map;

SourceDataTable = YAxUnit.TestData().LoadFromTemplate(
   "CommonTemplate.YAx_TestDataTemplate.R1C1:R4C4",
   TypeDescriptions,
   ValueCache
);

TypeDescriptions = New Map;
TypeDescriptions.Insert("Product", New TypeDescription("CatalogRef.Products"));
TypeDescriptions.Insert("Price", New TypeDescription("Number"));
TypeDescriptions.Insert("Quantity", New TypeDescription("Number"));
TypeDescriptions.Insert("Amount", New TypeDescription("Number"));

ExpectedValuesTable = YAxUnit.TestData().LoadFromTemplate(
   "CommonTemplate.YAx_TestDataTemplate.R5C1:R8C4",
   TypeDescriptions,
   ValueCache
);

ResultTable = CommonModule1.ProductTableWithPricesFromStock(SourceDataTable);
   
YAxUnit.ExpectThat(ResultTable)
   .Equal(ExpectedValuesTable);
```

### Loading an area from a text template

Separate areas can also be obtained from a text document, which allows several markdown tables to be stored in one template. To split a text document into separate named areas use the `#Region...#EndRegion` (`#Region...#EndRegion`) directives in the same way as they are used in configuration modules.

An example of a unit test for checking a method. As input it receives a value table which it fills and/or returns. One area of the spreadsheet document holds the source data passed as the input parameter, and another holds the table with the expected value.

_Source data_

```txt
#Region SourceData
| Product | Product.Supplier | Product.Kind | Quantity |
|---------|------------------|--------------|----------|
| Product 1 | Supplier 1     | Product      | 1        |
| Product 2 | Supplier 1     | Product      | 1        |
| Service   |                | Service      | 1        |
#EndRegion
#Region Result
| Product | Price            | Quantity     | Amount   |
| Product 1 | 100            | 1            | 100      |
| Product 2 | 2 000          | 1            | 2000     |
| Service   | 300,5          | 1            | 300.5    |
#EndRegion
```

```bsl
TypeDescriptions = New Map;
TypeDescriptions.Insert("Product", New TypeDescription("CatalogRef.Products"));
TypeDescriptions.Insert("Quantity", New TypeDescription("Number"));

ValueCache = New Map;

SourceDataTable = YAxUnit.TestData().LoadFromTemplate(
   "CommonTemplate.YAx_TestDataTemplate.SourceData",
   TypeDescriptions,
   ValueCache
);

TypeDescriptions = New Map;
TypeDescriptions.Insert("Product", New TypeDescription("CatalogRef.Products"));
TypeDescriptions.Insert("Price", New TypeDescription("Number"));
TypeDescriptions.Insert("Quantity", New TypeDescription("Number"));
TypeDescriptions.Insert("Amount", New TypeDescription("Number"));

ExpectedValuesTable = YAxUnit.TestData().LoadFromTemplate(
   "CommonTemplate.YAx_TestDataTemplate.Result",
   TypeDescriptions,
   ValueCache
);

ResultTable = CommonModule1.ProductTableWithPricesFromStock(SourceDataTable);
   
YAxUnit.ExpectThat(ResultTable)
   .Equal(ExpectedValuesTable);
```

### Loading a document with a tabular section and checking movements

An integration test for checking the formation of document movements on a certain register. The first table holds the document tabular section. The second holds the attributes of the document itself. The third holds the expected movements on the register to be tested.

In the template we will create three named areas with tables

The `Document_attributes` area

| GoodsReceipt | Date | Supplier | Currency | Warehouse | Organization |
|--------------|------|----------|----------|-----------|--------------|
| Document 1   | Date | Supplier | Currency | Warehouse | Organization |

The `Document_tabular_section` area

| Document   | Product | Product.Supplier | Product.Kind | Price | Quantity | Amount |
|------------|---------|------------------|--------------|-------|----------|--------|
| Document 1 | Product 1 | Supplier       | Product      | 100   | 1        | 100    |
| Document 1 | Product 2 | Supplier       | Product      | 2 000 | 1        | 2000   |
| Document 1 | Service   |                | Service      | 300,5 | 1        | 300.5  |

The `Expected_movements` area

| Period | Active | MovementKind | Registrar  | Warehouse | Product | Quantity |
|--------|--------|--------------|------------|-----------|---------|----------|
| Date   | True   | Receipt      | Document 1 | Warehouse | Product 1 | 1      |
| Date   | True   | Receipt      | Document 1 | Warehouse | Product 2 | 1      |
| Date   | True   | Receipt      | Document 1 | Warehouse | Service   | 1      |

```bsl
ValueCache = New Map;

Organization = YAxUnit.ModuleContext().Organization;
Supplier = YAxUnit.TestData().CreateItem(Catalogs.Counterparties, "Supplier");
DocumentDate = BeginningOfDay(CurrentSessionDate());

// If you need not to create a new value but to use an existing one, 
// for example created earlier, you can use a map - 
// the value from the spreadsheet document to the required value.    
ReplacedValues = New Map;
ReplacedValues.Insert("Organization", Organization);
ReplacedValues.Insert("Supplier", Supplier);
ReplacedValues.Insert("Date", DocumentDate);

TypeDescriptions = New Map;
TypeDescriptions.Insert("GoodsReceipt", New TypeDescription("DocumentRef.GoodsReceipt"));
TypeDescriptions.Insert("Date", New TypeDescription("Date"));
TypeDescriptions.Insert("Organization", New TypeDescription("CatalogRef.Organizations"));
TypeDescriptions.Insert("Supplier", New TypeDescription("CatalogRef.Counterparties"));
TypeDescriptions.Insert("Warehouse", New TypeDescription("CatalogRef.Warehouses"));
TypeDescriptions.Insert("Currency", New TypeDescription("CatalogRef.Currencies"));

DocumentsTable = YAxUnit.TestData().LoadFromTemplate(
   "CommonTemplate.YAx_TestDataTemplate.Document_attributes",
   TypeDescriptions,
   ValueCache,
   ReplacedValues
);
   
TypeDescriptions = New Map;
TypeDescriptions.Insert("Document", New TypeDescription("DocumentRef.GoodsReceipt"));
TypeDescriptions.Insert("Product", New TypeDescription("CatalogRef.Products"));
TypeDescriptions.Insert("Price", New TypeDescription("Number"));
TypeDescriptions.Insert("Quantity", New TypeDescription("Number"));
TypeDescriptions.Insert("Amount", New TypeDescription("Number"));

ProductsTable = YAxUnit.TestData().LoadFromTemplate(
   "CommonTemplate.YAx_TestDataTemplate.Document_tabular_section",
   TypeDescriptions,
   ValueCache,
   ReplacedValues
);

TypeDescriptions = New Map;
TypeDescriptions.Insert("Period", New TypeDescription("Date"));
TypeDescriptions.Insert("Active", New TypeDescription("Boolean"));
TypeDescriptions.Insert("MovementKind", New TypeDescription("AccumulationRecordType"));
TypeDescriptions.Insert("Registrar", New TypeDescription("DocumentRef.GoodsReceipt"));
TypeDescriptions.Insert("Warehouse", New TypeDescription("CatalogRef.Warehouses"));
TypeDescriptions.Insert("Product", New TypeDescription("CatalogRef.Products"));
TypeDescriptions.Insert("Quantity", New TypeDescription("Number"));

MovementsTable = YAxUnit.TestData().LoadFromTemplate(
   "CommonTemplate.YAx_TestDataTemplate.Expected_movements",
   TypeDescriptions,
   ValueCache,
   ReplacedValues
);
   
For Each DocumentData In DocumentsTable Do

   Filter = New Structure("Document", DocumentData.GoodsReceipt);
   DocumentProducts = ProductsTable.Copy(Filter);
       
   DocumentObject = DocumentData.Document.GetObject();
   DocumentObject.Goods.Load(DocumentProducts);
   DocumentObject.Write(DocumentWriteMode.Posting);
       
   ProductStock = DocumentObject.Movements.ProductStock;
   ProductStock.Read();
   ProductStockTable = ProductStock.Unload();

   Filter = New Structure("Registrar", DocumentData.GoodsReceipt);
   ExpectedProductStock = MovementsTable.Copy(Filter);
       
   YAxUnit.ExpectThat(ProductStockTable)
       .Equal(ExpectedProductStock);
   
EndDo;
```

### Replaced values

Creation and filling of objects with double nesting or deeper (for example, "Product.Supplier.CounterpartyKind") is not supported. If such a need arises, the "ReplacedValues" variable should be used. That is, you should create and fill the required object before converting the spreadsheet document to a value table, and then pass it to the function that returns the value table.

```bsl
Supplier = YAxUnit.TestData().ObjectBuilder(Catalogs.Counterparties)
  .Set("CounterpartyKind", CounterpartyKind)
  .Write();
       
// The spreadsheet document must have a [Product.Supplier] column with the value "Some supplier".
// In this case the value obtained from the map will be put into the value table
ReplacedValues = New Map;
ReplacedValues.Insert("Some supplier", Supplier);
       
ValueTable = YAxUnit.TestData().LoadFromTemplate(
  SpreadsheetDocument,
  TypeDescriptions,
  Undefined,
  ReplacedValues
);

YAxUnit.ExpectThat(ValueTable)
  .Property("[0].Product.Supplier.CounterpartyKind").Equal(CounterpartyKind);
```

### Composite types

Composite types can be used in value table columns, but metadata objects for such a column will be created by the first type from the list of the specified column types.
To avoid creating unnecessary data there are 2 options for filling a composite type column:

1. Use a value from the cache when it contains a value with a matching type and identifier.
  
```bsl
ValueCache = Undefined;

AnalyticsTypesArray = New Array;	
AnalyticsTypesArray.Add(Type("CatalogRef.Warehouses"));
AnalyticsTypesArray.Add(Type("CatalogRef.Counterparties"));

TypeDescriptions = New Map;
TypeDescriptions.Insert("Analytics", New TypeDescription(AnalyticsTypesArray));
TypeDescriptions.Insert("Supplier", New TypeDescription("CatalogRef.Counterparties"));

Text =
"#Region Suppliers
|
|| Supplier           |
||--------------------|
|| Reliable supplier  |
|
|#EndRegion
|
|#Region Analytics
|
|| Analytics          |
||--------------------|
|| Reliable supplier  |
|| Analytics (Warehouse) |
|
|#EndRegion";

SourceData = New TextDocument;
SourceData.SetText(Text);

SuppliersTable = YAxUnit.TestData().LoadFromTemplate(
  SourceData.GetArea("Suppliers"),
  TypeDescriptions,
  ValueCache
);

Supplier = SuppliersTable[0].Supplier;

// Calling the scenario under test

ResultsTable = YAxUnit.TestData().LoadFromTemplate(
  SourceData.GetArea("Analytics"),
  TypeDescriptions,
  ValueCache
);
													 
// Checking the behavior and results
	
YAxUnit.ExpectThat(ResultsTable)
  .HasType("ValueTable")
  .HasLength(2)
  .Property("[0].Analytics").HasType("CatalogRef.Counterparties").Equal(Supplier)
  .Property("[1].Analytics").HasType("CatalogRef.Warehouses").Filled();
```

2. The "ReplacedValues" map can be used.
```bsl

AnalyticsTypesArray = New Array;	
AnalyticsTypesArray.Add(Type("CatalogRef.Warehouses"));
AnalyticsTypesArray.Add(Type("CatalogRef.Counterparties"));

TypeDescriptions = New Map;
TypeDescriptions.Insert("Analytics", New TypeDescription(AnalyticsTypesArray));

Supplier = YAxUnit.TestData().CreateItem(Catalogs.Counterparties);
Warehouse = YAxUnit.TestData().CreateItem(Catalogs.Warehouses);
   
ReplacedValues = New Map;
ReplacedValues.Insert("Analytics (Supplier)", Supplier);
ReplacedValues.Insert("Analytics (Warehouse)", Warehouse);

SourceData = "| Analytics             |
                ||-----------------------|
                || Analytics (Supplier)  |
                || Analytics (Warehouse) |";
  
ValueTable = YAxUnit.TestData().LoadFromTemplate(
  SourceData,
  TypeDescriptions,
  Undefined,
  ReplacedValues
);
   
YAxUnit.ExpectThat(ValueTable)
  .Property("[0].Analytics").Equal(Supplier)
  .Property("[1].Analytics").Equal(Product)
;
```

### Inline templates, loading from Markdown

If necessary you can place the data table directly in the code.

:::tip
If you use EDT, it is more convenient to edit multi-line strings in the `Query editor`
:::

```bsl
MarkdownTable =
"| Product | Price | Quantity | Amount |
||---------|-------|----------|--------|
|| Product 1 | 100   | 1        | 100    |
|| Product 2 | 2 000 | 1        | 2000   |
|| Service   | 300,9 | 1        | 300,9  |";

TypeDescriptions = New Map;
TypeDescriptions.Insert("Product", New TypeDescription("CatalogRef.Products"));
TypeDescriptions.Insert("Price", New TypeDescription("Number"));
TypeDescriptions.Insert("Quantity", New TypeDescription("Number"));
TypeDescriptions.Insert("Amount", New TypeDescription("Number"));

Data = YAxUnit.TestData().LoadFromTemplate(MarkdownTable, TypeDescriptions);
```

## Loading data from a template into the infobase

Template data is often used to create the test environment - loading data into the infobase.

To simplify this task the following methods were added

### Loading document movements

The [`YAxUnit.TestData().LoadMovementsFromTemplate`](/api/YAxTestData#loadmovementsfromtemplate) method allows test data to be imported from spreadsheet/text templates into document movements

#### Syntax

```bsl
Procedure LoadMovementsFromTemplate(
   Document,
   RegisterName,
   Template,
   CommonAttributes = Undefined,
   TemplateLoadParameters = Undefined) Export
```

#### Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| **Document** | `DocumentRef` | Yes | Reference to the document the movements are bound to |
| **RegisterName** | `String` | Yes | Short or full register name (for example, "ProductStock") |
| **Template** | `SpreadsheetDocument`, `TextDocument`, `String` | Yes | Data source:<br />- A template<br />- A configuration [template name](#template-name-formats)<br />- Data in the markdown format |
| **CommonAttributes** | `Structure` | No | Common values for all movement records (for example, `New Structure("Organization, Department", Org, Dept)`) |
| **TemplateLoadParameters** | `Structure` | No | [Parameters](#template-load-parameters) for loading templates |

#### Template load parameters

The `TemplateLoadParameters` structure can contain:

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `ValueCache` | `Map` | `New Map` | A cache for storing created objects (reuse) |
| `ReplacedValues` | `Map` | `New Map` | Value substitution in the `Template cell value ➝ Database data` format |
| `ObjectCreationParameters` | `Structure` | [`YAxFactory.ObjectCreationParameters()`](/api/YAxFactory#objectcreationparameters) | Settings for deserializing template values |
| `WriteParameters` | `Structure` | [`YAxCommon.WriteParameters()`](/api/YAxCommon#writeparameters) | Settings for creating the main objects (register records) |

#### Usage examples

##### Markdown table

```bsl
Doc = YAxUnit.TestData().CreateDocument("GoodsAccountingTransaction");

TemplateData = "
|| Product | Warehouse | Quantity | MovementKind |
||---------|-----------|----------|--------------|
|| Product1 | Main      | 10       | Receipt      |
|| Product2 | Main      | 20       | Expense      |";

YAxUnit.TestData().LoadMovementsFromTemplate(
   Doc,
   "AccumulationRegister.ProductsInWarehouses",
   TemplateData);
```

##### Using a common template

```bsl
Doc = Documents.CustomerOrder.CreateDocument();
CommonAttributes = New Structure("Responsible", Catalogs.Employees.FindByName("Ivanov"));

YAxUnit.TestData().LoadMovementsFromTemplate(
   Doc,
   "Sales",
   "CommonTemplate.SalesTestData",
   CommonAttributes);
```

### Loading data into an infobase table

**Purpose**  
The [`YAxUnit.TestData().LoadFromTemplateToTable`](/api/YAxTestData#loadfromtemplatetotable) method allows data to be loaded directly from spreadsheet/text templates into infobase objects (catalogs, documents, registers). The main scenarios:

* Mass creation of catalog items, documents, etc.
* Filling information registers

#### Syntax

```bsl
Procedure LoadFromTemplateToTable(
   TableName,
   Template,
   CommonAttributes = Undefined,
   TemplateLoadParameters = Undefined) Export
```

#### Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| **TableName** | `String` | Yes | Target object in the format: <br />- `Catalog.CatalogName`<br />- `Document.DocumentName`<br />- `InformationRegister.RegisterName` |
| **Template** | `SpreadsheetDocument`, `TextDocument`, `String` | Yes | Data source:<br />- A template<br />- A configuration [template name](#template-name-formats)<br />- Data in the markdown format |
| **CommonAttributes** | `Structure` | No | Common values for all records (for example, `New Structure("Organization, Department", Org, Dept)`) |
| **TemplateLoadParameters** | `Structure` | No | [Parameters](#template-load-parameters) for loading templates |

#### Usage examples

##### Loading a catalog

```bsl
Template = "
   || Name         | Code  |
   ||--------------|-------|
   || CategoryA    | CAT-1 |
   || CategoryB    | CAT-2 |";

YAxUnit.TestData().LoadFromTemplateToTable(
   "Catalog.ProductCategories",
   Template);
```

##### Creating documents with common attributes

```bsl
CommonAttributes = New Structure("Organization, Posted", Organization, True);
Parameters = YAxUnit.TestData().TemplateLoadParameters();
Parameters.ReplacedValues.Insert("Supplier1", Counterparty);

YAxUnit.TestData().LoadFromTemplateToTable(
   "Document.GoodsReceiptNote",
   "DataProcessor.TestData.ReceiptNotesTemplate",
   CommonAttributes,
   Parameters);
```

##### Importing data into an information register

```bsl
TableName = "InformationRegister.CurrencyRates";
Template =
   "| Currency      | Rate |
   ||----------     |------|
   || Cowrie shells | 1    |
   || Rai stones    | 2    |
   || Notgeld       | 3    |";

Currency = YAxUnit.TestData().CreateItem("Catalog.Currencies");
TemplateLoadParameters = YAxUnit.TestData().TemplateLoadParameters();
TemplateLoadParameters.ReplacedValues.Insert("Rai stones", Currency);

CommonAttributes = New Structure("Period", CurrentDate() - 3600 * 24);

YAxUnit.TestData().LoadFromTemplateToTable(
   TableName,
   Template,
   CommonAttributes,
   TemplateLoadParameters);
```

## Other loading methods

* [`YAxUnit.TestData().MarkdownTable`](/api/YAxTestData#markdowntable) - Reads a Markdown table into an array of structures

```bsl
   Template =
   "| Name                   | CollectionName          | Builder              | Folders | Reference | Attributes | Dimensions | Resources | AddressingAttributes | TabularSections |
   ||------------------------|-------------------------|----------------------|---------|-----------|------------|------------|-----------|----------------------|-----------------|
   || Catalog                | Catalogs                | CreateItem           | +       | +         | +          |            |           |                      | +               |
   || Document               | Documents               | CreateDocument       |         | +         | +          |            |           |                      | +               |
   || ChartOfCharacteristicTypes | ChartsOfCharacteristicTypes | CreateItem    | +       | +         | +          |            |           |                      | +               |
   || ChartOfAccounts        | ChartsOfAccounts        | CreateAccount        |         | +         | +          |            |           |                      | +               |
   || ChartOfCalculationTypes | ChartsOfCalculationTypes | CreateCalculationType |       | +         | +          |            |           |                      | +               |
   || ExchangePlan           | ExchangePlans           | CreateNode           |         | +         | +          |            |           |                      | +               |
   || InformationRegister    | InformationRegisters    | CreateRecordSet      |         |           | +          | +          | +         |                      |                 |
   || AccumulationRegister   | AccumulationRegisters   | CreateRecordSet      |         |           | +          | +          | +         |                      |                 |
   || AccountingRegister     | AccountingRegisters     | CreateRecordSet      |         |           | +          | +          | +         |                      |                 |
   || CalculationRegister    | CalculationRegisters    | CreateRecordSet      |         |           | +          | +          | +         |                      |                 |
   || BusinessProcess        | BusinessProcesses       | CreateBusinessProcess|         | +         | +          |            |           |                      | +               |
   || Task                   | Tasks                   | CreateTask           |         | +         | +          |            |           | +                    | +               |
   |";
   DescriptionsCollection = YAxTestData.MarkdownTable(Template);

   MetadataTypes = New Structure();

   For Each Record In DescriptionsCollection Do
       
       Description = New Structure();
       Description.Insert("Name", Record.Name);
       Description.Insert("CollectionName", Record.CollectionName);
       Description.Insert("Builder", Record.Builder);
       Description.Insert("Folders", Record.Folders = "+");
       Description.Insert("Reference", Record.Reference = "+");
       Description.Insert("Attributes", Record.Attributes = "+");
       Description.Insert("Dimensions", Record.Dimensions = "+");
       Description.Insert("Resources", Record.Resources = "+");
       Description.Insert("AddressingAttributes", Record.AddressingAttributes = "+");
       Description.Insert("TabularSections", Record.TabularSections = "+");
       
       MetadataTypes.Insert(Description.Name, Description);
       MetadataTypes.Insert(Description.CollectionName, Description);
       
   EndDo;

   Return MetadataTypes;
```

* [`YAxUnit.TestData().MarkdownStructure`](/api/YAxTestData#markdownstructure) - Reads a Markdown table into a structure

```bsl
   Function CollectionName(Name) Export
       Template =
       "| Name                   | CollectionName          |
       ||------------------------|-------------------------|
       || Catalog                | Catalogs                |
       || Document               | Documents               |
       || ChartOfCharacteristicTypes | ChartsOfCharacteristicTypes |
       || ChartOfAccounts        | ChartsOfAccounts        |
       || ChartOfCalculationTypes | ChartsOfCalculationTypes |
       || ExchangePlan           | ExchangePlans           |
       || InformationRegister    | InformationRegisters    |
       || AccumulationRegister   | AccumulationRegisters   |
       || AccountingRegister     | AccountingRegisters     |
       || CalculationRegister    | CalculationRegisters    |
       || BusinessProcess        | BusinessProcesses       |
       || Task                   | Tasks                   |
       |";
       Descriptions = YAxTestData.MarkdownStructure("Name", Template);

       Return Descriptions[Name].CollectionName;

   EndFunction
```
