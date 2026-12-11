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
	
	YAxTests.InTransaction()
		.AddTest("Initialize")
		.AddTest("AddRow")
		.AddTest("Set")
		.AddTest("Set_Period")
		.AddTest("SetAttributes")
		.AddTest("Fake")
		.AddTest("FakeAttributes")
		.AddTest("FakeUnfilled")
		.AddTest("FakeUnfilledExcept")
		.AddTest("FakeRequiredFields")
		.AddTest("Write_InformationRegister")
		.AddTest("Write_AccumulationRegister")
		.AddTest("Write_MovementType")
		.AddTest("Write_AccountingRegisterWithSubconto");
	
EndProcedure

Procedure Initialize() Export
	
	// Create a document
	Document = YAxUnit.TestData().CreateDocument("Documents.GoodsReceipt");
	
	// Initialize the movements builder
	Constructor = YAxUnit.TestData().MovementsBuilder(Document, "Inventory");
	
	// Check that the builder is initialized
	YAxUnit.ExpectThat(Constructor, "The builder must be initialized")
		.NotEqual(Undefined);
	
	// Check that the builder data is empty
	Data = Constructor.Data();
	YAxUnit.ExpectThat(Data, "The builder data must be an empty array")
		.HasType("Array")
		.Equal(New Array);
	
	YAxUnit.ExpectThat(YAxUnit.TestData())
		.Method("MovementsBuilder", YAxCollections.ValueToArray(Document, "NonExistentRegister"))
		.ThrowsException("Document " + Document + " does not make movements for the register ""NonExistentRegister""");
	
EndProcedure

Procedure AddRow() Export
	
	Document = YAxUnit.TestData().CreateDocument("Documents.GoodsIssue");
	Constructor = YAxUnit.TestData().MovementsBuilder(Document, "Sales");
	
	YAxUnit.ExpectThat(Constructor)
		.Method("AddRow").DoesNotThrowException();
	
	Data = Constructor.Data();
	YAxUnit.ExpectThat(Data)
		.Filled()
		.HasType("Array")
		.HasLength(1)
		.Property(0)
			.HasType("Structure")
			.NotFilled();
	
	Constructor.AddRow(New Structure("Customer, NotBuyer", 1, 2));
	YAxUnit.ExpectThat(Constructor.RowData(), "Movements row according to the filled data")
		.HasType("Structure")
		.Filled()
		.DoesNotHaveProperty("NotBuyer")
		.Property("Customer").Equal(1);
	
EndProcedure

Procedure Set() Export
	
	MaximumNumber = 99999;
	
	Document = YAxUnit.TestData().CreateDocument("Documents.GoodsIssue");
	Buyer = YAxUnit.TestData().CreateItem("Catalogs.Counterparties");
	Amount = YAxUnit.TestData().RandomPositiveNumber(MaximumNumber);
	
	Constructor = YAxUnit.TestData().MovementsBuilder(Document, "Sales");
	
	YAxUnit.ExpectThat(Constructor)
		.Method("Set", YAxCollections.ValueToArray("Customer", Buyer)).ThrowsException("You must add a row first");
	
	Constructor
		.AddRow()
		.Set("Customer", Buyer)
		.Set("Amount", Amount);
	Data = Constructor.RowData();
	YAxUnit.ExpectThat(Data)
		.Filled()
		.Property("Customer").Equal(Buyer)
		.Property("Amount").Equal(Amount);
	
EndProcedure

Procedure Set_Period() Export
	
	Document = YAxUnit.TestData().CreateDocument("Documents.GoodsIssue");
	Period = YAxUnit.TestData().RandomDate();
	
	Constructor = YAxUnit.TestData().MovementsBuilder(Document, "Sales")
		.AddRow()
			.FakeAttributes("Customer, Amount")
			.Set("Period", Period);
	
	Data = Constructor.RowData();
	YAxUnit.ExpectThat(Data, "Check of the record data")
		.Filled()
		.Property("Customer").Filled()
		.Property("Amount").Filled()
		.Property("Period").Equal(Period);
	
	Constructor.Write();
	RegisterRecords = YAxQueries.DocumentMovements(Document, "Sales");
	YAxUnit.ExpectThat(RegisterRecords, "Check of the built movements")
		.Filled()
		.HasLength(1)
		.What(RegisterRecords[0])
		.Property("Customer").Filled()
		.Property("Amount").Filled()
		.Property("Period").Equal(Period);
	
EndProcedure

Procedure SetAttributes() Export
	
	MaximumNumber = 99999;
	
	// Create a document and a counterparty
	Document = YAxUnit.TestData().CreateDocument("Documents.GoodsIssue");
	Counterparty = YAxUnit.TestData().CreateItem("Catalogs.Counterparties");
	Amount = YAxUnit.TestData().RandomPositiveNumber(MaximumNumber);
	Quantity = YAxUnit.TestData().RandomPositiveNumber(MaximumNumber);
	
	// Initialize the movements builder
	Constructor = YAxUnit.TestData().MovementsBuilder(Document, "Sales")
		.AddRow().SetAttributes(New Structure);
	
	YAxUnit.ExpectThat(Constructor.RowData()).NotFilled();
	
	// Add a row and set the attributes
	AttributeValues = New Structure("Customer, Amount", Counterparty, Amount);
	Constructor.SetAttributes(AttributeValues);
	
	AttributeValues = New Structure("Quantity", Quantity);
	Constructor.SetAttributes(AttributeValues);
	
	// Get the row data
	Data = Constructor.RowData();
	
	// Check that the attributes are set correctly
	YAxUnit.ExpectThat(Data)
		.Filled("The builder data must be filled with a structure")
		.HasType("Structure")
		.Property("Customer").Equal(Counterparty, "The counterparty must match")
		.Property("Amount").Equal(Amount, "The amount must be equal to " + Amount)
		.Property("Quantity").Equal(Quantity, "The quantity must be equal to " + Quantity);
	
EndProcedure

Procedure Fake() Export
	
	// Create a document
	Document = YAxUnit.TestData().CreateDocument("Documents.GoodsReceipt");
	
	// Initialize the movements builder
	Constructor = YAxUnit.TestData().MovementsBuilder(Document, "Inventory");
	
	// Add a row and set a fake attribute value
	Constructor.AddRow().Fake("Product");
	
	// Get the row data
	Data = Constructor.RowData();
	
	// Check that the "Product" attribute is filled
	YAxUnit.ExpectThat(Data, "The row data must be filled")
		.Filled()
		.Property("Product")
			.Filled("The product must be filled")
			.HasType("CatalogRef.Products");
	
	// Check that the method raises an exception
	ParameterArray = YAxCollections.ValueToArray("NonExistentAttribute");
	YAxUnit.ExpectThat(Constructor)
		.Method("Fake", ParameterArray)
		.ThrowsException("`AccumulationRegister.Inventory` does not contain attribute `NonExistentAttribute`");
	
EndProcedure

Procedure FakeAttributes() Export
	
	// Create a document
	Document = YAxUnit.TestData().CreateDocument("Documents.GoodsReceipt");
	
	// Initialize the movements builder
	Constructor = YAxUnit.TestData().MovementsBuilder(Document, "Inventory");
	
	// Add a row and set fake attribute values
	Constructor.AddRow().FakeAttributes("Product, Warehouse, Quantity");
	
	// Get the row data
	Data = Constructor.RowData();
	
	// Check that all the attributes are filled
	YAxUnit.ExpectThat(Data, "The row data must be filled")
		.Filled()
		.Property("Product")
			.Filled("The product must be filled")
			.HasType("CatalogRef.Products")
		.Property("Warehouse")
			.Filled("The warehouse must be filled")
			.HasType("CatalogRef.Warehouses")
		.Property("Quantity")
			.Filled("The quantity must be filled")
			.HasType("Number");
	
	// Check that an exception is raised when non-existent attributes are specified
	ParameterArray = YAxCollections.ValueToArray("NonExistent1");
	YAxUnit.ExpectThat(Constructor)
		.Method("FakeAttributes", ParameterArray)
		.ThrowsException("`AccumulationRegister.Inventory` does not contain attributes: `NonExistent1`");
	
EndProcedure

Procedure FakeUnfilled() Export
	
	Product = YAxUnit.TestData().ObjectBuilder("Catalogs.Products").Write( , True);
	Warehouse = Undefined;
	
	// Create a document
	Document = YAxUnit.TestData().CreateDocument("Documents.GoodsReceipt");
	
	// Initialize the movements builder
	Constructor = YAxUnit.TestData().MovementsBuilder(Document, "Inventory");
	
	// Add a row and set fake attribute values
	Constructor.AddRow()
		.Set("Product", Product)
		.Set("Warehouse", Warehouse)
		.FakeUnfilled("Product, Warehouse")
		.FakeAttributes("Quantity");
	
	// Get the row data
	Data = Constructor.RowData();
	
	// Check that all the attributes are filled
	YAxUnit.ExpectThat(Data, "The row data must be filled")
		.Filled()
		.Property("Product")
			.Equal(Product, "The product must be filled with the set value")
		.Property("Warehouse")
			.Filled("The warehouse must be filled")
			.HasType("CatalogRef.Warehouses")
		.Property("Quantity")
			.Filled("The quantity must be filled")
			.HasType("Number");
	
	// Check that an exception is raised when non-existent attributes are specified
	ParameterArray = YAxCollections.ValueToArray("NonExistent1");
	YAxUnit.ExpectThat(Constructor)
		.Method("FakeUnfilled", ParameterArray)
		.ThrowsException("`AccumulationRegister.Inventory` does not contain attributes: `NonExistent1`");
	
EndProcedure

Procedure FakeUnfilledExcept() Export
	
	Product = YAxUnit.TestData().ObjectBuilder("Catalogs.Products").Write( , True);
	
	// Create a document
	Document = YAxUnit.TestData().CreateDocument("Documents.GoodsReceipt");
	
	// Initialize the movements builder
	Constructor = YAxUnit.TestData().MovementsBuilder(Document, "Inventory");
	
	// Add a row, set the product and fill all the other attributes except the warehouse and the quantity
	Constructor.AddRow()
		.Set("Product", Product)
		.FakeUnfilledExcept("Warehouse, Quantity");
	
	// Get the row data
	Data = Constructor.RowData();
	
	// Check that all the attributes except the excluded ones are filled
	YAxUnit.ExpectThat(Data, "The row data must be filled")
		.Filled()
		.Property("Product")
			.Filled("The product must be filled")
			.Equal(Product)
		.Object()
			.DoesNotHaveProperty("Warehouse", "The warehouse must not be filled")
			.DoesNotHaveProperty("Quantity", "The quantity must not be filled");
	
	// Check that an exception is raised when non-existent attributes are specified
	ParameterArray = YAxCollections.ValueToArray("NonExistent1");
	YAxUnit.ExpectThat(Constructor)
		.Method("FakeUnfilledExcept", ParameterArray)
		.ThrowsException("`AccumulationRegister.Inventory` does not contain attributes: `NonExistent1`");
	
EndProcedure

Procedure FakeRequiredFields() Export
	
	// Create a document
	Document = YAxUnit.TestData().CreateDocument("Documents.GoodsIssue");
	
	// Initialize the movements builder
	Constructor = YAxUnit.TestData().MovementsBuilder(Document, "Inventory");
	
	// Add a row and fill the required fields with fake values
	Constructor.AddRow().FakeRequiredFields();
	
	// Get the row data
	Data = Constructor.RowData();
	
	// Get the list of required fields from the metadata
	RequiredFields = YAxCollections.ValueToArray("Product", "Warehouse");
	
	// Check that all the required fields are filled
	Assertion = YAxUnit.ExpectThat(Data);
	For Each Field In RequiredFields Do
		Assertion.Property(Field)
			.Filled();
	EndDo;
	
EndProcedure

Procedure Write_InformationRegister() Export
	
	MaximumNumber = 99999;
	
	// Create the "PriceSetting" document
	Document = YAxUnit.TestData().CreateDocument("Documents.PriceSetting");
	Product = YAxUnit.TestData().CreateItem("Catalogs.Products");
	PriceTypes = YAxUnit.TestData().CreateItem("Catalogs.PriceTypes");
	Price = YAxUnit.TestData().RandomPositiveNumber(MaximumNumber);
	
	// Initialize the movements builder for the "GoodsPrices" information register
	Constructor = YAxUnit.TestData().MovementsBuilder(Document, "GoodsPrices");
	// Add a row and fill the required attributes
	Constructor.AddRow().SetAttributes(New Structure("Product, PriceType, Price", Product, PriceTypes, Price));
	
	// Write the movements
	Constructor.Write();
	
	// Check that the movements were written to the information register
	YAxUnit.ExpectThatDatabaseTable("InformationRegister.GoodsPrices")
		.ContainsRecords(YAxUnit.Predicate()
			.Attribute("Recorder").Equal(Document));
	
	// Get the register records of the document movements
	RegisterRecords = YAxQueries.DocumentMovements(Document, "GoodsPrices");
	
	// Check that the movements were written to the information register
	YAxUnit.ExpectThat(RegisterRecords)
		.Filled()
		.HasLength(1)
		.Property("[0].Recorder").Equal(Document)
		.Property("[0].Product").Equal(Product)
		.Property("[0].PriceType").Equal(PriceTypes)
		.Property("[0].Price").Equal(Price);
	
EndProcedure

Procedure Write_AccumulationRegister() Export
	
	// Create a document
	Document = YAxUnit.TestData().CreateDocument("Documents.GoodsIssue");
	
	// Initialize the movements builder
	YAxUnit.TestData().MovementsBuilder(Document, "Inventory")
		.AddRow()
		.FakeAttributes("Product, Warehouse, Quantity")
		.Write();
	
	YAxUnit.ExpectThatDatabaseTable("AccumulationRegister.Inventory")
		.ContainsRecords(YAxUnit.Predicate()
			.Attribute("Recorder").Equal(Document));
	
EndProcedure

Procedure Write_MovementType() Export
	
	// Create a document
	Document = YAxUnit.TestData().CreateDocument("Documents.GoodsIssue");
	
	// Initialize the movements builder
	YAxUnit.TestData().MovementsBuilder(Document, "Inventory")
		.AddRow()
			.Set("RecordType", AccumulationRecordType.Receipt)
			.FakeAttributes("Product, Warehouse, Quantity")
		.AddRow()
			.Set("RecordType", AccumulationRecordType.Expense)
			.FakeAttributes("Product, Warehouse, Quantity")
		.Write();
	
	YAxUnit.ExpectThatDatabaseTable("AccumulationRegister.Inventory")
		.ContainsRecords(YAxUnit.Predicate()
			.Attribute("Recorder").Equal(Document));
	
EndProcedure

Procedure Write_AccountingRegisterWithSubconto() Export
	
	// Create a document
	Document = YAxUnit.TestData().CreateDocument("Documents.GoodsIssue");
	CounterpartyRef = YAxUnit.TestData().CreateDocument("Catalogs.Counterparties");
	
	// Initialize the movements builder
	RecordData = New Structure();
	RecordData.Insert("Account", PredefinedValue("ChartOfAccounts.Main.Products"));
	RecordData.Insert("ExtDimensionType1", PredefinedValue("ChartOfCharacteristicTypes.ExtDimensionTypes.Counterparty"));
	RecordData.Insert("ExtDimension1", CounterpartyRef);
	RecordData.Insert("Amount", 10);
	YAxUnit.TestData().MovementsBuilder(Document, "Main")
		.AddRow(RecordData)
		.Write();
		
	// Check the resulting document movements
	YAxUnit.ExpectThatDatabaseTable("AccountingRegister.Main")
		.ContainsRecords(YAxUnit.Predicate()
			.Attribute("Recorder").Equal(Document));
	YAxUnit.ExpectThatDatabaseTable("AccountingRegister.Main.ExtDimensions")
		.ContainsRecords(YAxUnit.Predicate()
			.Attribute("Recorder").Equal(Document)
			.Attribute("Type").Equal(RecordData.ExtDimensionType1)
			.Attribute("Value").Equal(RecordData.ExtDimension1));
		
EndProcedure

#EndRegion
