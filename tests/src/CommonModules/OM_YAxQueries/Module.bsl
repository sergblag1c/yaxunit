//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2025 BIA-Technologies Limited Liability Company
//
//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//
//©///////////////////////////////////////////////////////////////////////////©//

#Region Internal

Procedure ExecutableScenarios() Export
	
	YAxTests.InTransaction().DeleteTestData()
		.AddTest("AttributeValues")
		.AddTest("AttributeValue")
		.AddTest("TableContainsRecords")
		.AddTest("QueryResult")
		.AddTest("ResultIsEmpty")
		.AddTest("Record")
		.AddTest("Records")
		.AddTest("Record_Subconto")
		.AddTest("Records_Subconto")
		.AddTest("RecordAttributeValues")
		.AddTest("RecordAttributeValue")
		.AddTest("DocumentMovements")
		.AddTest("Records_Condition_InList")
		.AddTest("Records_Condition_Between")
		.AddTest("RecordCount");

EndProcedure

Procedure AttributeValues() Export
	
	Builder = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Fake("Description")
		.Fake("Barcode")
		.Fake("Supplier");
	Data = Builder.ObjectData();
	Ref = Builder.Write();

	RefData = YAxQueries.AttributeValues(Ref, "Description");
	YAxUnit.ExpectThat(RefData)
		.HasType("Structure")
		.Filled()
		.Property("Description").Equal(Data.Description);

	RefData = YAxQueries.AttributeValues(Ref, "Barcode, Supplier");
	YAxUnit.ExpectThat(RefData)
		.HasType("Structure")
		.Filled()
		.Property("Barcode").Equal(Data.Barcode)
		.Property("Supplier").Equal(Data.Supplier);

	RefData = YAxQueries.AttributeValues(PredefinedValue("Catalog.Products.EmptyRef"), "Code, Supplier");
	YAxUnit.ExpectThat(RefData)
		.HasType("Structure")
		.Filled()
		.Property("Code").Equal(Undefined)
		.Property("Supplier").Equal(Undefined);

EndProcedure

Procedure AttributeValue() Export
	
	Builder = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Fake("Description")
		.Fake("Supplier");
	Data = Builder.ObjectData();
	Ref = Builder.Write();

	YAxUnit.ExpectThat(YAxQueries.AttributeValue(Ref, "Description"))
		.HasType("String")
		.Filled()
		.Equal(Data.Description);

	YAxUnit.ExpectThat(YAxQueries.AttributeValue(Ref, "Supplier"))
		.Equal(Data.Supplier);

	YAxUnit.ExpectThat(YAxQueries.AttributeValue(Ref, "Description, Supplier"))
		.Equal(Data.Description);

	YAxUnit.ExpectThat(YAxQueries.AttributeValue(PredefinedValue("Catalog.Products.EmptyRef"), "Description"))
		.Equal(Undefined);

EndProcedure

Procedure TableContainsRecords() Export
	
	Builder = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Fake("Description")
		.Fake("Supplier");
	Builder.Write();
	CatalogData = Builder.ObjectData();

	YAxUnit.ExpectThat(YAxQueries.TableContainsRecords("Catalog.Products")).IsTrue();
	YAxUnit.ExpectThat(YAxQueries.TableContainsRecords("Catalog.MobileDevices")).IsFalse();

	YAxUnit.ExpectThat(
		YAxQueries.TableContainsRecords("Catalog.Products",
			YAxUnit.Predicate()
				.Attribute("Description").Equal(CatalogData.Description)))
		.IsTrue();

	YAxUnit.ExpectThat(
		YAxQueries.TableContainsRecords("Catalog.Products",
			YAxUnit.Predicate()
				.Attribute("Description").Equal(1)))
		.IsFalse();

EndProcedure

Procedure QueryResult() Export
	
	Product = NewProduct();

	QueryDescriptor = YAxQueries.QueryDescription();
	QueryDescriptor.TableName = "Catalog.Products";
	QueryDescriptor.Conditions.Add("Ref = &Ref");
	QueryDescriptor.Conditions.Add("NOT DeletionMark");
	QueryDescriptor.ParameterValues.Insert("Ref", Product);
	QueryDescriptor.SelectedFields.Add("Ref");
	QueryDescriptor.SelectedFields.Add("1+1 AS Number");

	YAxUnit.ExpectThat(YAxQueries.QueryResult(QueryDescriptor))
		.HasLength(1)
		.Property("[0].Ref").Equal(Product)
		.Property("[0].Number").Equal(2);

EndProcedure

Procedure ResultIsEmpty() Export
	
	Builder = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Fake("Description")
		.Fake("Supplier");
	Ref = Builder.Write();
	Builder.ObjectData();

	QueryDescriptor = YAxQueries.QueryDescription();
	QueryDescriptor.TableName = "Catalog.Products";
	QueryDescriptor.Conditions.Add("Ref = &Ref");
	QueryDescriptor.ParameterValues.Insert("Ref", Ref);

	YAxUnit.ExpectThat(YAxQueries.ResultIsEmpty(QueryDescriptor)).IsFalse();

	QueryDescriptor.Conditions.Add("DeletionMark");
	YAxUnit.ExpectThat(YAxQueries.ResultIsEmpty(QueryDescriptor)).IsTrue();

EndProcedure

Procedure Record() Export
	
	// Catalog
	Builder = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Fake("Description")
		.Fake("Supplier");
	Ref = Builder.Write();
	ObjectData = Builder.ObjectData();

	RecordData = YAxQueries.Record("Catalog.Products", YAxUnit.Predicate()
		.Attribute("Ref").Equal(Ref));

	RecordData = YAxQueries.Record("Catalog.Products", YAxUnit.Predicate()
		.Attribute("Supplier").Equal(ObjectData.Supplier));

	YAxUnit.ExpectThat(RecordData)
		.HasType("Structure")
		.Filled()
		.Property("Ref").Equal(Ref)
		.Property("Description").Equal(ObjectData.Description)
		.Property("Supplier").Equal(ObjectData.Supplier);

	// Catalog search by attribute
	RecordData = YAxQueries.Record("Catalog.Products", YAxUnit.Predicate()
		.Attribute("Supplier").Equal(ObjectData.Supplier));

	YAxUnit.ExpectThat(RecordData)
		.Property("Ref").Equal(Ref);

	// Search by an unlimited string
	FileName = YAxUnit.TestData().RandomString();
	Ref = YAxUnit.TestData().ObjectBuilder("Catalogs.StoredFiles")
		.FakeRequiredFields()
		.Set("FileName", FileName)
		.Write();

	RecordData = YAxQueries.Record("Catalog.StoredFiles", YAxUnit.Predicate()
		.Attribute("FileName").Equal(FileName));

	YAxUnit.ExpectThat(RecordData, "Search by an unlimited string")
		.Property("Ref").Equal(Ref);

	RecordData = YAxQueries.Record("Catalog.StoredFiles", YAxUnit.Predicate()
		.Attribute("FileName").Equal(5));
	YAxUnit.ExpectThat(RecordData, "Search by an unlimited string, number")
		.NotFilled();
		
	RecordData = YAxQueries.Record("Catalog.StoredFiles", YAxUnit.Predicate()
		.Attribute("FileName").Equal(Undefined));
	YAxUnit.ExpectThat(RecordData, "Search by an unlimited string, Undefined")
		.NotFilled();
		
	// Document, tabular section test
	Builder = ProductReceipt();

	Ref = Builder.Write();
	ObjectData = Builder.ObjectData();

	RecordData = YAxQueries.Record("Document.GoodsReceipt", YAxUnit.Predicate()
		.Attribute("Ref").Equal(Ref));

	YAxUnit.ExpectThat(RecordData)
		.Property("Ref").Equal(Ref)
		.Property("Supplier").Equal(ObjectData.Supplier)
		.Property("Products")
			.HasType("Array")
			.HasLength(2)
			.Property("Products[0].LineNumber").Equal(1)
			.Property("Products[0].Product").Equal(ObjectData.Products[0].Product);

	RecordData = YAxQueries.Record("Document.GoodsReceipt.Products", YAxUnit.Predicate()
		.Attribute("Product").Equal(ObjectData.Products[0].Product));
	YAxUnit.ExpectThat(RecordData)
		.Property("Ref").Equal(Ref)
		.Property("Product").Equal(ObjectData.Products[0].Product);

	// Registers
	Rate = YAxUnit.TestData().RandomPositiveNumber(99999);
	Builder = YAxUnit.TestData().ObjectBuilder("InformationRegisters.CurrencyRates")
		.Fake("Period")
		.Fake("Currency")
		.Set("Rate", Rate);
	Builder.Write();
	ObjectData = Builder.ObjectData();

	RecordData = YAxQueries.Record("InformationRegister.CurrencyRates", YAxUnit.Predicate()
		.Attribute("Currency").Equal(ObjectData.Currency));

	YAxUnit.ExpectThat(RecordData)
		.Property("Currency").Equal(ObjectData.Currency)
		.Property("Rate").Equal(Rate);

EndProcedure

Procedure Records() Export
	
	SupplierProducts = New Map();
	Supplier = YAxUnit.TestData().CreateItem("Catalogs.Counterparties");

	For Idx = 1 To 5 Do
		Builder = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
			.Fake("Description")
			.Set("Supplier", Supplier);
		SupplierProducts.Insert(Builder.Write(), Builder.ObjectData());
	EndDo;

	RecordsData = YAxQueries.Records("Catalog.Products", YAxUnit.Predicate()
		.Attribute("Supplier").Equal(Supplier));

	YAxUnit.ExpectThat(RecordsData)
		.HasType("Array")
		.HasLength(5);

	For Each RecordItem In RecordsData Do
		YAxUnit.ExpectThat(RecordItem)
			.HasType("Structure")
			.Property("Ref")
			.Property("Supplier").Equal(Supplier)
			.Property("Code");
	EndDo;

EndProcedure

Procedure Record_Subconto() Export
	
	Ref = ProductReceipt().Post();
	RecordData = YAxQueries.Record("AccountingRegister.Main.RecordsWithExtDimensions", YAxUnit.Predicate()
		.Attribute("Recorder").Equal(Ref));

	YAxUnit.ExpectThat(RecordData)
		.HasType("Structure")
		.HasProperty("ExtDimensionType1")
		.HasProperty("ExtDimensionType2")
		.HasProperty("ExtDimensionType3")
		.HasProperty("ExtDimension1")
		.HasProperty("ExtDimension2")
		.HasProperty("ExtDimension3");

EndProcedure

Procedure Records_Subconto() Export
	
	Ref = ProductReceipt().Post();
	RecordsData = YAxQueries.Records("AccountingRegister.Main.RecordsWithExtDimensions", YAxUnit.Predicate()
		.Attribute("Recorder").Equal(Ref));

	YAxUnit.ExpectThat(RecordsData)
		.HasType("Array")
		.HasLength(2)
		.EveryItemHasProperty("ExtDimensionType1")
		.EveryItemHasProperty("ExtDimensionType2")
		.EveryItemHasProperty("ExtDimensionType3")
		.EveryItemHasProperty("ExtDimension1")
		.EveryItemHasProperty("ExtDimension2")
		.EveryItemHasProperty("ExtDimension3");

EndProcedure

Procedure RecordAttributeValues() Export
	
	Builder = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Fake("Description")
		.Fake("Barcode")
		.Fake("Supplier");
	Data = Builder.ObjectData();
	Builder.Write();

	Predicate = YAxUnit.Predicate().Attribute("Description").Equal(Data.Description);
	RefData = YAxQueries.RecordAttributeValues("Catalog.Products", Predicate, "Description");
	YAxUnit.ExpectThat(RefData)
		.HasType("Structure")
		.Filled()
		.Property("Description").Equal(Data.Description);

	Predicate = YAxUnit.Predicate()
		.Attribute("Barcode").Equal(Data.Barcode)
		.Attribute("Supplier").Equal(Data.Supplier);
	RefData = YAxQueries.RecordAttributeValues("Catalog.Products", Predicate, "Barcode, Supplier, Supplier.Description");
	YAxUnit.ExpectThat(RefData)
		.HasType("Structure")
		.Filled()
		.Property("Barcode").Equal(Data.Barcode)
		.Property("Supplier").Equal(Data.Supplier)
		.Property("SupplierDescription").Equal(String(Data.Supplier));

	Predicate = YAxUnit.Predicate().Attribute("Ref").Equal(PredefinedValue("Catalog.Products.EmptyRef"));
	RefData = YAxQueries.RecordAttributeValues("Catalog.Products", Predicate, "Code, Supplier");
	YAxUnit.ExpectThat(RefData)
		.HasType("Structure")
		.Filled()
		.Property("Code").Equal(Undefined)
		.Property("Supplier").Equal(Undefined);

EndProcedure

Procedure RecordAttributeValue() Export
	
	Builder = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Fake("Description")
		.Fake("Supplier");
	Data = Builder.ObjectData();
	Builder.Write();

	Predicate = YAxUnit.Predicate().Attribute("Description").Equal(Data.Description);
	YAxUnit.ExpectThat(YAxQueries.RecordAttributeValue("Catalog.Products", Predicate, "Description"))
		.HasType("String")
		.Filled()
		.Equal(Data.Description);

	Predicate = YAxUnit.Predicate().Attribute("Supplier").Equal(Data.Supplier);
	YAxUnit.ExpectThat(YAxQueries.RecordAttributeValue("Catalog.Products", Predicate, "Supplier"))
		.Equal(Data.Supplier);

	Predicate = YAxUnit.Predicate()
		.Attribute("Description").Equal(Data.Description)
		.Attribute("Supplier").Equal(Data.Supplier);
	YAxUnit.ExpectThat(YAxQueries.RecordAttributeValue("Catalog.Products", Predicate, "Description, Supplier"))
		.Equal(Data.Description);

	Predicate = YAxUnit.Predicate().Attribute("Ref").Equal(PredefinedValue("Catalog.Products.EmptyRef"));
	YAxUnit.ExpectThat(YAxQueries.RecordAttributeValue("Catalog.Products", Predicate, "Description"))
		.Equal(Undefined);

EndProcedure

Procedure DocumentMovements() Export
	
	Builder = ProductReceipt();
	Document = Builder.Post();
	ObjectData = Builder.ObjectData();

	YAxUnit.ExpectThat(YAxQueries.DocumentMovements(Document, "Settlements"))
		.Filled()
		.HasLength(1)
		.Property("[0].Recorder").Equal(Document)
		.Property("[0].LineNumber").Equal(1)
		.Property("[0].Counterparty").Equal(ObjectData.Supplier)
		.Property("[0].Currency")
		.Property("[0].Amount").Equal(ObjectData.Products[0].Amount + ObjectData.Products[1].Amount);

	YAxUnit.ExpectThat(YAxQueries.DocumentMovements(Document, "Inventory"))
		.Filled()
		.HasLength(2)
		.Property("[0].Recorder").Equal(Document)
		.Property("[0].LineNumber").Equal(1)
		.Property("[0].Product").Equal(ObjectData.Products[0].Product)
		.Property("[0].Warehouse").Equal(ObjectData.Warehouse)
		.Property("[0].Quantity").Equal(ObjectData.Products[0].Quantity)
		.Property("[1].Recorder").Equal(Document)
		.Property("[1].LineNumber").Equal(2)
		.Property("[1].Product").Equal(ObjectData.Products[1].Product)
		.Property("[1].Warehouse").Equal(ObjectData.Warehouse)
		.Property("[1].Quantity").Equal(ObjectData.Products[1].Quantity);

EndProcedure

Procedure Records_Condition_InList() Export
	
	TableName = "Catalog.Products";
	ProductKind = PredefinedValue("Enum.ProductTypes.Good");
	ServiceKind = PredefinedValue("Enum.ProductTypes.Service");

	// Create test products with unique names to isolate the test
	Product = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Fake("Description")
		.Fake("Supplier")
		.Set("ProductType", ProductKind)
		.Write();

	Service = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Fake("Description")
		.Fake("Supplier")
		.Set("ProductType", ServiceKind)
		.Write();

	// Test 1: Search by two product kinds
	Result = YAxQueries.Records(TableName, YAxUnit.Predicate()
		.Property("ProductType").InList(YAxCollections.ValueToArray(ProductKind, ServiceKind))
		.Property("Ref").InList(YAxCollections.ValueToArray(Product, Service)));

	YAxUnit.ExpectThat(Result, "Search by two product kinds")
		.HasLength(2)
		.AnyItemHasPropertyWithValue("Ref", Product)
		.AnyItemHasPropertyWithValue("Ref", Service);

	// Test 2: Search only by the "Product" kind among the products we created
	Result = YAxQueries.Records(TableName, YAxUnit.Predicate()
		.Property("ProductType").Equal(ProductKind)
		.Property("Ref").Equal(Product));

	YAxUnit.ExpectThat(Result, "Search of a product by kind")
		.HasLength(1)
		.Property("[0].Ref").Equal(Product);

	// Test 3: Search only by the "Service" kind among the products we created
	Result = YAxQueries.Records(TableName, YAxUnit.Predicate()
		.Property("ProductType").Equal(ServiceKind)
		.Property("Ref").Equal(Service));

	YAxUnit.ExpectThat(Result, "Search of a service by kind")
		.HasLength(1)
		.Property("[0].Ref").Equal(Service);

EndProcedure

Procedure Records_Condition_Between() Export
	
	Day = 24 * 3600;

	TableName = "InformationRegister.CurrencyRates";
	Currency = YAxUnit.TestData().CreateItem("Catalog.Currencies");
	Period = BegOfDay(YAxUnit.TestData().RandomDate());
	PeriodAfter = Period + Day;
	PeriodBefore = Period - Day;

	YAxUnit.TestData().ObjectBuilder(TableName)
		.Set("Currency", Currency)
		.Set("Period", PeriodBefore).Set("Rate", 5)
		.AddRecord()
		.Set("Period", Period).Set("Rate", 10)
		.AddRecord()
		.Set("Period", PeriodAfter).Set("Rate", 15)
		.AddRecord();

	Result = YAxQueries.Records(TableName, YAxUnit.Predicate()
		.Property("Currency").Equal(Currency));
	YAxUnit.ExpectThat(Result, "Check of the register records")
		.HasLength(3);
	// Between
	Result = YAxQueries.Records(TableName, YAxUnit.Predicate()
		.Property("Currency").Equal(Currency)
		.Property("Period").Between(Period, PeriodAfter));
	YAxUnit.ExpectThat(Result, "Between")
		.HasLength(2)
		.Property("[0].Rate").Equal(10)
		.Property("[1].Rate").Equal(15);
	// BetweenExclusive
	Result = YAxQueries.Records(TableName, YAxUnit.Predicate()
		.Property("Currency").Equal(Currency)
		.Property("Period").BetweenExclusive(Period, PeriodAfter));
	YAxUnit.ExpectThat(Result, "BetweenExclusive")
		.HasLength(0);
	Result = YAxQueries.Records(TableName, YAxUnit.Predicate()
		.Property("Currency").Equal(Currency)
		.Property("Period").BetweenExclusive(Period, PeriodAfter + 1));
	YAxUnit.ExpectThat(Result, "BetweenExclusive with a shifted date")
		.HasLength(1)
		.Property("[0].Rate").Equal(15);

	// BetweenIncludingStart
	Result = YAxQueries.Records(TableName, YAxUnit.Predicate()
		.Property("Currency").Equal(Currency)
		.Property("Period").BetweenIncludingStart(PeriodBefore, Period));
	YAxUnit.ExpectThat(Result, "BetweenIncludingStart")
		.HasLength(1)
		.Property("[0].Rate").Equal(5);

	// BetweenIncludingEnd
	Result = YAxQueries.Records(TableName, YAxUnit.Predicate()
		.Property("Currency").Equal(Currency)
		.Property("Period").BetweenIncludingEnd(Period, PeriodAfter));
	YAxUnit.ExpectThat(Result, "BetweenIncludingEnd")
		.HasLength(1)
		.Property("[0].Rate").Equal(15);

EndProcedure

Procedure RecordCount() Export
	
	Supplier = YAxUnit.TestData().CreateItem("Catalogs.Counterparties");

	For Idx = 1 To 5 Do
		YAxUnit.TestData().ObjectBuilder("Catalog.Products")
			.Fake("Description")
			.Set("Supplier", Supplier)
			.Write();
	EndDo;

	Predicate = YAxUnit.Predicate().Attribute("Supplier").Equal(Supplier);
	Result = YAxQueries.RecordCount("Catalog.Products", Predicate);

	YAxUnit.ExpectThat(Result).Equal(5);

EndProcedure

#EndRegion

#Region Private

Function NewProduct(ProductKind = Undefined)
	
	Builder = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Fake("Description")
		.Fake("Supplier");

	If ValueIsFilled(ProductKind) Then
		Builder.Set("ProductType", ProductKind);
	Else
		Builder.Fake("ProductType");
	EndIf;

	Return Builder.Write();

EndFunction

Function ProductReceipt()
	
	Return YAxUnit.TestData().ObjectBuilder("Document.GoodsReceipt")
		.Fake("Warehouse")
		.Fake("Organization")
		.Fake("Supplier")
		.Fake("Currency")
		.TabularSection("Products")
			.AddRow()
				.Set("Amount", YAxUnit.TestData().RandomPositiveNumber(999999)) // otherwise an overflow is possible
				.FakeRequiredFields()
			.AddRow()
				.Set("Amount", YAxUnit.TestData().RandomPositiveNumber(999999)) // otherwise an overflow is possible
				.FakeRequiredFields();

EndFunction

#EndRegion
