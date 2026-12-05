---
tags: [Getting started, Assertions, Infobase data]
---

# Assertions for checking the presence of infobase data

Most tested methods leave their mark on the infobase in one way or another, creating or modifying records - documents, registers, catalogs and so on.  
To verify that such methods work correctly we need to check what changed in the database. Assertions that work with infobase records can help here.

Access to these assertions is provided by the [`YAxUnit.ExpectThatDatabaseTable`](/api/YAxUnit#expectthatdatabasetable) method, which returns an initialized [`YAxAssertionsInfobase`](/api/YAxAssertionsInfobase) module implementing work with infobase assertions.

Infobase assertions allow you to check the presence and absence of records by various conditions specified with [predicates](../predicates.md)

```bsl
YAxUnit.ExpectThatDatabaseTable("Catalog.Products")
   .DoesNotContainRecords(); // There are no products in the database

YAxUnit.ExpectThatDatabaseTable("Catalog.Products")
   .ContainsRecords(); // There are products in the database

YAxUnit.ExpectThatDatabaseTable("Catalog.Products")
   .ContainsRecords(YAxUnit.Predicate() // There are products of a specific supplier in the database
       .Attribute("Supplier").Equal(CatalogData.Supplier));

YAxUnit.ExpectThatDatabaseTable("InformationRegister.CurrencyRates")
   .DoesNotContainRecords(YAxUnit.Predicate() // The currency rate is not set
       .Attribute("Currency").Equal(RegisterData.Currency)
       .Attribute("Period").GreaterOrEqual(RegisterData.Period));
```

## Available methods

* [`ContainsRecords`](/api/YAxAssertionsInfobase#containsrecords) - checks the presence of records by conditions
* [`DoesNotContainRecords`](/api/YAxAssertionsInfobase#doesnotcontainrecords) - checks the absence of records by conditions
* [`ContainsRecordsWithName`](/api/YAxAssertionsInfobase#containsrecordswithname) - checks the presence in the table of records with the specified name
* [`ContainsRecordsWithCode`](/api/YAxAssertionsInfobase#containsrecordswithcode) - checks the presence in the table of records with the specified code
* [`ContainsRecordsWithNumber`](/api/YAxAssertionsInfobase#containsrecordswithnumber) - checks the presence in the table of records with the specified number
* [`DoesNotContainRecordsWithName`](/api/YAxAssertionsInfobase#doesnotcontainrecordswithname) - checks the absence in the table of records with the specified name
* [`DoesNotContainRecordsWithCode`](/api/YAxAssertionsInfobase#doesnotcontainrecordswithcode) - checks the absence in the table of records with the specified code
* [`DoesNotContainRecordsWithNumber`](/api/YAxAssertionsInfobase#doesnotcontainrecordswithnumber) - checks the absence in the table of records with the specified number

## Examples

```bsl title="Catalog creation test"
// Checking and preparing the context
ProductArticle = YAxUnit.TestData().RandomString();
ProductSearchCondition = YAxUnit.Predicate()
   .Attribute("Article").Equal(ProductArticle)
   .Get(); // Needed to save the built predicate into a variable

YAxUnit.ExpectThatDatabaseTable("Catalog.Products", "The product already exists in the database")
   .DoesNotContainRecords(ProductSearchCondition);

// Executing the tested method
CreateProduct(ProductArticle);

// Checking the result
YAxUnit.ExpectThatDatabaseTable("Catalog.Products", "The product was not created")
   .ContainsRecords(ProductSearchCondition);

// Let us check that the new item is filled
CreatedProduct = YAxQueries.Record("Catalog.Products", ProductSearchCondition);
YAxUnit.ExpectThat(CreatedProduct, "Data of the new product")
   .Filled()
   .Property("Name").Filled()
   .Property("Code").Filled()
   .Property("Article").Filled();
```

:::tip Checking that data is filled
I do not recommend using `YAxUnit.ExpectThatDatabaseTable` to check that created/modified data is filled.
It is better to first get the record using `YAxQueries.Record` and check that it is filled with `YAxUnit.ExpectThat`.

The difference will be in the error text:

* `YAxUnit.ExpectThatDatabaseTable` will say that the record is missing in the database, regardless of whether the product was created or was filled incorrectly.
* `YAxQueries.Record` + `YAxUnit.ExpectThat` allows you to separately check the presence of the record in the database and the correctness of filling.  
 If it is missing, an error will be reported that the data is not filled, and if it is filled incorrectly, the property that is not filled will be indicated.
:::
