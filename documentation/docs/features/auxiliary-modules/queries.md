---
tags: [Getting started, Infobase data]
sidebar_position: 1
---

# Queries

To get database data a query execution API is provided - [`YAxQueries`](/api/YAxQueries).

It allows getting infobase data both from the server and from the client and has the following methods:

* `AttributeValues` - Returns the attribute values of a reference as a structure.
   ```bsl
   RefData = YAxQueries.AttributeValues(Ref, "Barcode, Supplier");
   YAxUnit.ExpectThat(RefData)
       .HasType("Structure")
       .Filled()
       .Property("Barcode").Equal(Data.Barcode)
       .Property("Supplier").Equal(Data.Supplier);
   ```
* `AttributeValue` - Returns the value of a reference attribute
   ```bsl
   YAxUnit.ExpectThat(YAxQueries.AttributeValue(Ref, "Name"))
       .HasType("String")
       .Filled()
       .Equal(Data.Name);
   ```
* `Record` - Returns the first table record matching the conditions. A structure is returned with all the object data, including tabular sections.
   ```bsl
   RecordData = YAxQueries.Record("Document.GoodsReceipt",
       YAxUnit.Predicate()
           .Attribute("Ref").Equal(Ref));

   YAxUnit.ExpectThat(RecordData)
       .Property("Ref").Equal(Ref)
       .Property("Supplier").Equal(ObjectData.Supplier)
       .Property("Products")
           .HasType("Array")
           .HasLength(1)
           .Property("Products[0].LineNumber").Equal(1)
           .Property("Products[0].Product")
               .Equal(ObjectData.Products[0].Product);
   ```
* `Records` - Returns the table records matching the conditions. An array of structures is returned with all the object data, including tabular sections.
   ```bsl
   Records = YAxQueries.Records("Catalog.Products",
       YAxUnit.Predicate()
           .Attribute("Supplier").Equal(Supplier));

   YAxUnit.ExpectThat(Records)
       .HasType("Array")
       .HasLength(5);

   For Each Record In Records Do
       YAxUnit.ExpectThat(Record)
           .HasType("Structure")
           .Property("Ref")
           .Property("Supplier").Equal(Supplier)
           .Property("Code");
   EndDo;
   ```
* `RecordAttributeValues` - Returns the attribute values of the first table record matching the conditions
   ```bsl
   Predicate = YAxUnit.Predicate()
       .Attribute("Barcode").Equal(Data.Barcode);
   
   RefData = YAxQueries.RecordAttributeValues("Catalog.Products", Predicate, "Barcode, Supplier, Supplier.Name");

   YAxUnit.ExpectThat(RefData)
       .HasType("Structure")
       .Filled()
       .Property("Barcode").Equal(Data.Barcode)
       .Property("Supplier").Equal(Data.Supplier)
       .Property("SupplierName").Equal(String(Data.Supplier));
   ```
* `RecordAttributeValue` - Returns the attribute value of the first table record matching the conditions
   ```bsl
   Predicate = YAxUnit.Predicate()
       .Attribute("Supplier").Equal(Data.Supplier);
   
   Value = YAxQueries.RecordAttributeValue("Catalog.Products", Predicate, "Supplier");

   YAxUnit.ExpectThat(Value)
       .Equal(Data.Supplier);
   ```
* `TableContainsRecords` - Returns a flag indicating whether the table contains records satisfying the passed conditions
   ```bsl
   YAxUnit.ExpectThat(
       YAxQueries.TableContainsRecords("Catalog.Products",
           YAxUnit.Predicate()
               .Attribute("Name").Equal(CatalogData.Name)))
       .IsTrue();
   ```
* `QueryResult` - Returns the result of executing a simple query using a query description
   ```bsl
   QueryDescriptor = YAxQueries.QueryDescription();
   QueryDescriptor.TableName = "Catalog.Products";
   QueryDescriptor.Conditions.Add("Ref = &Ref");
   QueryDescriptor.Conditions.Add("NOT DeletionMark");
   QueryDescriptor.ParameterValues.Insert("Ref", Product);
   QueryDescriptor.SelectableFields.Add("Ref");
   QueryDescriptor.SelectableFields.Add("1+1 AS Number");

   YAxUnit.ExpectThat(YAxQueries.QueryResult(QueryDescriptor))
       .HasLength(1)
       .Property("[0].Ref").Equal(Product)
       .Property("[0].Number").Equal(2);
   ```
* `ResultIsEmpty` - Determines whether the result contains records, using a query description
   ```bsl
   QueryDescriptor = YAxQueries.QueryDescription();
   QueryDescriptor.TableName = "Catalog.Products";
   QueryDescriptor.Conditions.Add("Ref = &Ref");
   QueryDescriptor.ParameterValues.Insert("Ref", Ref);

   YAxUnit.ExpectThat(YAxQueries.ResultIsEmpty(QueryDescriptor)).IsFalse();
   ```
* `QueryDescription` - Builds a description of a simple query
   ```bsl
   QueryDescriptor = YAxQueries.QueryDescription();
   QueryDescriptor.TableName = "Catalog.Products";
   QueryDescriptor.Conditions.Add("Ref = &Ref");
   QueryDescriptor.Conditions.Add("NOT DeletionMark");
   QueryDescriptor.ParameterValues.Insert("Ref", Product);
   QueryDescriptor.SelectableFields.Add("Ref");
   QueryDescriptor.SelectableFields.Add("1+1 AS Number");
   ```
