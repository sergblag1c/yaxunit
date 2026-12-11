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
	
	YAxTests.Configure(TestTags.Mocking())
		.DeleteTestData()
		.AddTest("FillCatalog")
		.AddTest("FillDocument")
		.AddTest("FillAccount")
		.AddTest("CreateInformationRegisterRecord")
		.AddTest("CreateInformationRegisterRecord_DataExchange")
		.AddTest("Fake")
		.AddTest("Fake_Typed")
		.AddTest("Fake_CommonAttribute")
		.AddTest("FakeRequiredFields")
		.AddTest("FakeAttributes")
		.AddTest("FakeUnfilled")
		.AddTest("FakeUnfilledExcept")
		.AddTest("CreateFolder")
		.AddTest("SetAttributes")
		.AddServerTest("SetAttributes_FromTable")
		.AddTest("SetNewObjectRef")
		.AddServerTest("ObjectCreation").InTransaction(False);
	
EndProcedure

Procedure FillCatalog() Export
	
#if Client Then
	Constructor = YAxUnit.TestData().ObjectBuilder("Catalogs.Products");
#Else
	Constructor = YAxUnit.TestData().ObjectBuilder(Catalogs.Products);
#EndIf
	
	SupplierName = YAxUnit.TestData().RandomString(20);
	Constructor
		.Fake("Description")
		.Fake("Article")
		.Set("Supplier", YAxUnit.TestData().ObjectBuilder("Catalogs.Counterparties")
			.Set("Description", SupplierName)
			.Write())
		.Fake("ProductType");
	
	ObjectData = Constructor.ObjectData();
	YAxUnit.ExpectThat(ObjectData, "Data of the object being created")
		.Property("Description").Filled().NotEqual(SupplierName)
		.Property("Article").Filled()
		.Property("Supplier").Filled()
		.Property("ProductType").Filled();
	
	Ref = Constructor.Write();
#if NOT Client Then
	YAxUnit.ExpectThat(Ref, "Created object")
		.Filled()
		.HasType("CatalogRef.Products")
		.Property("Description").Filled().Equal(ObjectData.Description)
		.Property("Article").Filled().Equal(ObjectData.Article)
		.Property("Supplier").Filled().Equal(ObjectData.Supplier)
		.Property("ProductType").Filled().Equal(ObjectData.ProductType);
#EndIf
	
	StoredSupplierName = YAxQueries.AttributeValue(Ref, "Supplier.Description");
	YAxUnit.ExpectThat(StoredSupplierName).Equal(SupplierName);
EndProcedure

Procedure FillDocument() Export
	
#if Client Then
	Constructor = YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt");
#Else
	Constructor = YAxUnit.TestData().ObjectBuilder(Documents.GoodsReceipt);
#EndIf
	
	Ref = Constructor
		.Fake("Supplier")
		.Fake("Warehouse")
		.TabularSection("Products")
		.AddRow()
			.Fake("Product")
			.Set("Price", YAxUnit.TestData().RandomPositiveNumber(9999, 2))
			.Set("Quantity", YAxUnit.TestData().RandomPositiveNumber(20))
			.Set("Amount", Constructor.RowData().Price * Constructor.RowData().Quantity)
		.AddRow()
			.Fake("Product")
			.Set("Price", YAxUnit.TestData().RandomPositiveNumber(9999, 2))
			.Set("Quantity", YAxUnit.TestData().RandomPositiveNumber(20))
			.Set("Amount", Constructor.RowData().Price * Constructor.RowData().Quantity)
		.Object()
			.Fake("Currency")
			.Fake("Organization")
		.Post();

#if NOT Client Then
	YAxUnit.ExpectThat(Ref, "Created object")
		.Filled()
		.HasType("DocumentRef.GoodsReceipt")
		.Property("Number").Filled()
		.Property("Supplier").Filled()
		.Property("Warehouse").Filled()
		.Property("Currency").Filled()
		.Property("Organization").Filled()
		.Property("Products").HasLength(2)
		.Property("Products[0].Product").Filled()
		.Property("Products[0].Price").Filled()
		.Property("Products[0].Quantity").Filled()
		.Property("Products[0].Amount").Filled()
		.Property("Products[1].Product").Filled()
		.Property("Products[1].Price").Filled()
		.Property("Products[1].Quantity").Filled()
		.Property("Products[1].Amount").Filled()
		.Property("Posted").IsTrue();
#EndIf
	
EndProcedure

Procedure CreateInformationRegisterRecord() Export
	
	Rate = YAxUnit.TestData().RandomPositiveNumber(99999);
	Result = YAxUnit.TestData().ObjectBuilder("InformationRegisters.CurrencyRates")
		.Fake("Currency")
		.Set("Rate", Rate)
		.Set("Period", CurrentDate())
		.Write();
	
	YAxUnit.ExpectThat(Result)
		.HasType(Type("InformationRegisterRecordKey.CurrencyRates"))
		.Filled();
	
EndProcedure

Procedure CreateInformationRegisterRecord_DataExchange() Export
	
	RegisterName = "InformationRegisters.CurrencyRates";
	
	Constructor = YAxUnit.TestData().ObjectBuilder(RegisterName)
		.Fake("Period")
		.Fake("Currency")
		.Set("Rate", -1);
	
	ObjectData = Constructor.ObjectData();
	
	YAxUnit.ExpectThat(Constructor)
		.Method("Write").Parameter(False).Parameter(True)
		.DoesNotThrowException();
	
	YAxUnit.ExpectThatDatabaseTable("InformationRegister.CurrencyRates")
		.ContainsRecords(YAxUnit.Predicate(ObjectData));
	
	YAxUnit.ExpectThat(Constructor)
		.Method("Write").Parameter(False).Parameter(False)
		.ThrowsException("Exchange rate cannot be negative or zero");
	
EndProcedure

Procedure Fake() Export
	
	Supplier = YAxUnit.TestData().CreateItem("Catalogs.Counterparties");
	
	Data = YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt")
		.Set("Supplier", Supplier)
		.Fake("Date")
		.Fake("Number")
		.Fake("Warehouse")
		.Fake("Currency")
		.TabularSection("Products")
			.AddRow()
			.Fake("Product", New Structure("Supplier", Supplier))
			.Fake("Price")
		.ObjectData();
	
	YAxUnit.ExpectThat(Data)
		.Property("Date").Filled()
		.Property("Number").Filled()
		.Property("Warehouse").Filled()
		.Property("Currency").Filled()
		.Property("Products[0].Product").Filled();
	
	ProductSupplier = YAxQueries.AttributeValue(Data.Products[0].Product, "Supplier");
	YAxUnit.ExpectThat(ProductSupplier).Equal(Supplier);
	
EndProcedure

Procedure Fake_Typed() Export
	
	TypeName = "ExchangePlanRef.Mobile";
	ValueType = Type(TypeName);
	
	Variants = YAxUnit.Variants("Type, ExpectedType, Description")
		.Add(TypeName, ValueType, "By type presentation")
		.Add(ValueType, ValueType, "By type")
		.Add(New TypeDescription(TypeName), ValueType, "By type description")
		.Add("String", Type("String"), "Another type");
	
	For Each Variant In Variants.GetVariants() Do
		
		Data = YAxUnit.TestData().ObjectBuilder("Catalog.MobileDevices")
			.Fake("Subscriber", , Variant.Type)
			.ObjectData();
		
		YAxUnit.ExpectThat(Data, Variant.Description).Property("Subscriber")
			.Filled()
			.HasType(Variant.ExpectedType);
		
	EndDo;
	//
	Variants = YAxUnit.Variants("Type, Description")
		.Add("Date", "Unsuitable type")
		.Add(New TypeDescription("Number, Date"), "Unsuitable type description")
		.Add("Undefined", "Undefined")
		.Add(Type("Undefined"), "Undefined type");
	
	Constructor = YAxUnit.TestData().ObjectBuilder("Catalog.MobileDevices");
	
	For Each Variant In Variants.GetVariants() Do
		
		YAxUnit.ExpectThat(Constructor, Variant.Description).Method("Fake", YAxCollections.ValueToArray("Subscriber", Undefined, Variant.Type))
			.ThrowsException("Fix the type restriction for attribute `Subscriber`");
		
	EndDo;
	
EndProcedure

Procedure Fake_CommonAttribute() Export
	
	Warehouse = YAxUnit.TestData().ObjectBuilder("Catalog.Warehouses")
		.Fake("Organization")
		.ObjectData();
	
	YAxUnit.ExpectThat(Warehouse)
		.Property("Organization").Filled();
	
EndProcedure

Procedure FakeRequiredFields() Export
	
	Data = YAxUnit.TestData().ObjectBuilder("Catalogs.Counterparties")
		.FakeRequiredFields()
		.ObjectData();
	
	YAxUnit.ExpectThat(Data)
		.HasLength(2)
		.Property("PriceType").Filled()
		.Property("Description").Filled();
	
	Data = YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt")
		.FakeRequiredFields()
		.TabularSection("Products")
			.AddRow()
			.FakeRequiredFields()
		.ObjectData();
	
	YAxUnit.ExpectThat(Data)
		.HasLength(6)
		.Property("Date").Filled()
		.Property("Supplier").Filled()
		.Property("Warehouse").Filled()
		.Property("Currency").Filled()
		.Property("Organization").Filled()
		.Property("Products").Filled()
		.Property("Products[0]").HasLength(4);
	
	Data = YAxUnit.TestData().ObjectBuilder("InformationRegisters.CurrencyRates")
		.FakeRequiredFields()
		.ObjectData();
	
	YAxUnit.ExpectThat(Data)
		.HasLength(3)
		.Property("Period").Filled()
		.Property("Currency").Filled()
		.Property("Rate").Filled();
	
EndProcedure

Procedure FakeAttributes() Export
	
	Data = YAxUnit.TestData().ObjectBuilder("InformationRegisters.CurrencyRates")
		.FakeAttributes("Period, Currency, Rate")
		.ObjectData();
	
	YAxUnit.ExpectThat(Data)
		.HasLength(3)
		.Property("Period").Filled()
		.Property("Currency").Filled()
		.Property("Rate").Filled();
	
EndProcedure

Procedure FakeUnfilled() Export
	
	Supplier = YAxUnit.TestData().CreateItem("Catalogs.Counterparties");
	
	Data = YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt")
		.Set("Supplier", Supplier)
		.FakeUnfilled("Date, Number, Warehouse, Currency")
		.ObjectData();
	
	YAxUnit.ExpectThat(Data)
		.Property("Supplier").Equal(Supplier)
		.Property("Date").Filled()
		.Property("Number").Filled()
		.Property("Warehouse").Filled()
		.Property("Currency").Filled();
	
EndProcedure

Procedure FakeUnfilledExcept() Export
	
	// Create a document with a single filled attribute
	Data = YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt")
		.FakeUnfilledExcept("Supplier") // Exclude only the supplier from filling
		.ObjectData();
	
	// Check that all the attributes except the excluded ones are filled
	YAxUnit.ExpectThat(Data)
		.DoesNotHaveProperty("Supplier")
		.Property("Warehouse").Filled()
		.Property("Currency").Filled()
		.Property("Organization").Filled();
	
	// Check the handling of a tabular section
	Data = YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt")
		.TabularSection("Products")
		.AddRow()
			.FakeUnfilledExcept("Quantity") // Exclude only the quantity
		.ObjectData();
	
	// Check that all the row attributes except the excluded ones are filled
	YAxUnit.ExpectThat(Data)
		.DoesNotHaveProperty("Products[0].Quantity")
		.Property("Products").HasLength(1)
		.Property("Products[0].Product").Filled()
		.Property("Products[0].Price").Filled()
		.Property("Products[0].Amount").Filled();
	
EndProcedure

Procedure CreateFolder() Export
	
	Folder = YAxUnit.TestData().ObjectBuilder("Catalogs.Products")
		.Set("IsFolder", True)
		.Write();
	
	IsFolder = YAxQueries.AttributeValue(Folder, "IsFolder");
	YAxUnit.ExpectThat(IsFolder).IsTrue();
	
EndProcedure

Procedure SetAttributes() Export
	
	Supplier = YAxUnit.TestData().CreateItem("Catalog.Counterparties");
	Warehouse = YAxUnit.TestData().CreateItem("Catalog.Warehouses");
	Product = YAxUnit.TestData().CreateItem("Catalog.Products");
	Price = YAxUnit.TestData().RandomNumber(99, 2);
	
	Attributes = New Structure("Supplier, Warehouse", Supplier, Warehouse);
	RowAttributes = New Structure("Product, Price", Product, Price);
	
	Data = YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt")
		.SetAttributes(Attributes)
		.TabularSection("Products")
			.AddRow()
				.SetAttributes(RowAttributes)
			.AddRow(RowAttributes)
		.ObjectData();
	
	YAxUnit.ExpectThat(Data)
		.Property("Supplier").Equal(Supplier)
		.Property("Warehouse").Equal(Warehouse)
		.Property("Products[0].Product").Equal(Product)
		.Property("Products[0].Price").Equal(Price)
		.Property("Products[1].Product").Equal(Product)
		.Property("Products[1].Price").Equal(Price);
	
EndProcedure

Procedure SetNewObjectRef() Export

	Constructor = YAxUnit.TestData().ObjectBuilder("Catalogs.Products");

	UniqueIdentifier = New UUID();
	Ref = Constructor.SetNewObjectRef(UniqueIdentifier).Write();
	YAxUnit.ExpectThat(Ref.UUID(), "Unique identifier")
		.Equal(UniqueIdentifier);
		
	UniqueIdentifier = New UUID();
	UniqueIdentifierString = String(UniqueIdentifier);
	Ref = Constructor.SetNewObjectRef(UniqueIdentifierString).Write();
	YAxUnit.ExpectThat(Ref.UUID(), "Unique identifier as a string")
		.Equal(UniqueIdentifier);

	RandomNumber = YAxUnit.TestData().RandomNumber();
	RandomString = YAxUnit.TestData().RandomString();
	YAxUnit
		.ExpectThat(Constructor, "Number")
			.Method("SetNewObjectRef").Parameter(RandomNumber)
			.ThrowsException("Invalid value type for the new object reference")
		.What(Constructor, "String")
			.Method("SetNewObjectRef").Parameter(RandomString)
			.ThrowsException("Invalid value type for the new object reference");
	
EndProcedure

Procedure FillAccount() Export
	
	Account = YAxUnit.TestData().ObjectBuilder("ChartsOfAccounts.Main")
		.Set("Currency", True)
		.Set("Quantity", True)
		.TabularSection("ExtDimensionTypes")
			.AddRow()
				.Set("ExtDimensionType", PredefinedValue("ChartOfCharacteristicTypes.ExtDimensionTypes.Currency"))
				.Fake("Amount")
				.Set("Currency", True)
				.Set("Quantity", True)
			.AddRow()
				.FakeRequiredFields()
			.AddRow()
				.Set("ExtDimensionType", PredefinedValue("ChartOfCharacteristicTypes.ExtDimensionTypes.CounterpartyBankAccount"))
				.Set("TurnoversOnly", True)
				.Set("Predefined", False)
		.Write(False, True);
	
	YAxUnit.ExpectThat(Account)
		.Filled()
		.HasType("ChartOfAccountsRef.Main");
	
EndProcedure

#If Server Then
Procedure SetAttributes_FromTable() Export
	
	Product = YAxUnit.TestData().CreateItem("Catalog.Products");
	
	Table = New ValueTable();
	Table.Columns.Add("Product");
	Table.Columns.Add("Price");
	For Idx = 1 To 10 Do
		Row = Table.Add();
		Row.Product = Product;
		Row.Price = Idx;
	EndDo;
	
	Constructor = YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt")
		.TabularSection("Products");
	For Each Row In Table Do
		Constructor.AddRow()
			.SetAttributes(Row);
	EndDo;
	
	Data = Constructor.ObjectData();
	For Idx = 0 To Data.Products.Count() - 1 Do
		YAxUnit.ExpectThat(Data.Products[Idx], "Data row " + Idx)
			.Property("Product").Equal(Product)
			.Property("Price").Equal(Idx + 1);
	EndDo;
	
EndProcedure

Procedure ObjectCreation() Export
	
	Object = YAxUnit.TestData().ObjectBuilder("Catalogs.Products")
		.Write(True);
	
	YAxUnit.ExpectThat(Object)
		.HasType("CatalogObject.Products");
	
EndProcedure
#EndIf

#EndRegion
