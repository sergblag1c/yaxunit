//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2024 BIA-Technologies Limited Liability Company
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
	
	YAxTests.DeleteTestData()
		.AddTest("ContainsRecords")
		.AddTest("DoesNotContainRecords")
		.AddTest("ContainsOnlyOneRecord")
		.AddTest("ContainsSeveralRecords")
		.AddTest("ErrorMessages")
		.AddTest("ContainsRecordsWithName")
		.AddTest("ContainsRecordsWithCode")
		.AddTest("ContainsRecordsWithNumber")
		.AddTest("DoesNotContainRecordsWithName")
		.AddTest("DoesNotContainRecordsWithCode")
		.AddTest("DoesNotContainRecordsWithNumber");
	
EndProcedure

Procedure ContainsRecords() Export
	
	Constructor = YAxUnit.TestData().ObjectBuilder("Catalogs.Products")
		.Fake("Description")
		.Fake("Supplier");
	Constructor.Write();
	CatalogData = Constructor.ObjectData();
	
	Rate = YAxUnit.TestData().RandomPositiveNumber(99999);
	Constructor = YAxUnit.TestData().ObjectBuilder("InformationRegisters.CurrencyRates")
		.Fake("Currency")
		.Fake("Period")
		.Set("Rate", Rate);
	
	RegisterData = Constructor.ObjectData();
	Constructor.Write();
	
	Constructor
		.Fake("Period")
		.Set("Rate", Rate)
		.Write();
	
	YAxUnit.ExpectThatDatabaseTable("Catalog.Products")
		.ContainsRecords();
	
	YAxUnit.ExpectThatDatabaseTable("Catalog.Products")
		.ContainsRecords(YAxUnit.Predicate()
			.Attribute("Description").Equal(CatalogData.Description));
	
	YAxUnit.ExpectThatDatabaseTable("Catalog.Products")
		.ContainsRecords(YAxUnit.Predicate()
			.Attribute("Supplier").Equal(CatalogData.Supplier));
	
	YAxUnit.ExpectThatDatabaseTable("Catalog.Products")
		.ContainsRecords(YAxUnit.Predicate()
			.Attribute("Description").Equal(CatalogData.Description)
			.Attribute("Supplier").Equal(CatalogData.Supplier));
	
	YAxUnit.ExpectThatDatabaseTable("InformationRegisters.CurrencyRates")
		.ContainsRecords();
	
	YAxUnit.ExpectThatDatabaseTable("InformationRegisters.CurrencyRates")
		.ContainsRecords(YAxUnit.Predicate()
			.Attribute("Currency").Equal(RegisterData.Currency));
	
EndProcedure

Procedure DoesNotContainRecords() Export
	
	Constructor = YAxUnit.TestData().ObjectBuilder("Catalogs.Products")
		.Fake("Description")
		.Fake("Supplier");
	
	TableName = "Catalog.Products";
	
	YAxUnit.ExpectThatDatabaseTable(TableName)
		.DoesNotContainRecords(YAxUnit.Predicate()
			.Attribute("Description").Equal(Constructor.ObjectData().Description));
	
	YAxUnit.ExpectThatDatabaseTable(TableName)
		.DoesNotContainRecords(YAxUnit.Predicate()
			.Attribute("Supplier").Equal(Constructor.ObjectData().Supplier));
	
	YAxUnit.ExpectThatDatabaseTable(TableName)
		.DoesNotContainRecords(YAxUnit.Predicate()
			.Attribute("Description").Equal(Constructor.ObjectData().Description)
			.Attribute("Supplier").Equal(Constructor.ObjectData().Supplier));
	Constructor.Write();
	
	YAxUnit.ExpectThatDatabaseTable(TableName)
		.ContainsRecords(YAxUnit.Predicate()
			.Attribute("Supplier").Equal(Constructor.ObjectData().Supplier));
	
EndProcedure

Procedure ContainsOnlyOneRecord() Export
	
	Supplier = YAxUnit.TestData().CreateItem("Catalogs.Counterparties");
	TableName = "Catalog.Products";
	Predicate = YAxUnit.Predicate().Attribute("Supplier").Equal(Supplier);
	ExpectedErrorDescription = "expected that checked table `Catalog.Products` contains only one record";
	
	Try
		YAxUnit.ExpectThatDatabaseTable(TableName).ContainsOnlyOneRecord(Predicate);
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(Undefined, Error, ExpectedErrorDescription);
	
	YAxUnit.TestData().ObjectBuilder("Catalogs.Products")
		.Fake("Description")
		.Set("Supplier", Supplier)
		.Write();
	
	YAxUnit.ExpectThatDatabaseTable(TableName).ContainsOnlyOneRecord(Predicate);
	
	YAxUnit.TestData().ObjectBuilder("Catalogs.Products")
		.Fake("Description")
		.Set("Supplier", Supplier)
		.Write();
	
	Try
		YAxUnit.ExpectThatDatabaseTable(TableName).ContainsOnlyOneRecord(Predicate);
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(Undefined, Error, ExpectedErrorDescription);
	
EndProcedure

Procedure ContainsSeveralRecords() Export
	
	Supplier = YAxUnit.TestData().CreateItem("Catalogs.Counterparties");
	TableName = "Catalog.Products";
	Predicate = YAxUnit.Predicate().Attribute("Supplier").Equal(Supplier);
	ExpectedRecordCount = 2;
	ExpectedErrorDescription = "expected that checked table `Catalog.Products` contains several records (2)";
	
	Try
		YAxUnit.ExpectThatDatabaseTable(TableName).ContainsSeveralRecords(ExpectedRecordCount, Predicate);
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(Undefined, Error, ExpectedErrorDescription);
	
	YAxUnit.TestData().ObjectBuilder("Catalogs.Products")
		.Fake("Description")
		.Set("Supplier", Supplier)
		.Write();
	
	Try
		YAxUnit.ExpectThatDatabaseTable(TableName).ContainsSeveralRecords(ExpectedRecordCount, Predicate);
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(Undefined, Error, ExpectedErrorDescription);
	
	YAxUnit.TestData().ObjectBuilder("Catalogs.Products")
		.Fake("Description")
		.Set("Supplier", Supplier)
		.Write();
	
	YAxUnit.ExpectThatDatabaseTable(TableName).ContainsSeveralRecords(ExpectedRecordCount, Predicate);
	
	YAxUnit.TestData().ObjectBuilder("Catalogs.Products")
		.Fake("Description")
		.Set("Supplier", Supplier)
		.Write();
	
	Try
		YAxUnit.ExpectThatDatabaseTable(TableName).ContainsSeveralRecords(ExpectedRecordCount, Predicate);
	Except
		Error = ErrorInfo();
	EndTry;
	
EndProcedure

Procedure ErrorMessages() Export
	
	MethodDoesNotContainRecords = "DoesNotContainRecords";
	MethodContainsRecords = "ContainsRecords";
	CatalogTable = "Catalog.Products";
	TableWithoutRecords = "Catalog.MobileDevices";
	
	Name = YAxUnit.TestData().RandomString();
	PredicateByName = YAxUnit.Predicate()
		.Attribute("Description").Equal(Name)
		.Get();
		
	YAxUnit.TestData().ObjectBuilder("Catalogs.Products")
		.Set("Description", Name)
		.Write();
	Prefix = "expected that checked table ";
	Variants = YAxUnit.Variants("TableName, Method, Predicate, ExpectedMessage, CheckDescription, AssertionDescription")
		
		.Add(CatalogTable, MethodDoesNotContainRecords, Undefined,
			Prefix + "`Catalog.Products` does not contain records, but it is not so.")
		
		.Add(CatalogTable, MethodDoesNotContainRecords, PredicateByName,
			StrTemplate("%1`Catalog.Products` does not contain records with `Description` equal to `%2`, but it is not so.", Prefix, Name))
		
		.Add(TableWithoutRecords, MethodContainsRecords, Undefined,
			Prefix + "`Catalog.MobileDevices` contains records, but it is not so.")
		
		.Add(TableWithoutRecords, MethodContainsRecords, Undefined,
			StrTemplate("Check description: %1`Catalog.MobileDevices` contains records, but it is not so.", LowerFirstLetter(Prefix)), "Check description")
		
		.Add(TableWithoutRecords, MethodContainsRecords, Undefined,
			StrTemplate("Check description: %1`Catalog.MobileDevices` contains records, but it is not so.", LowerFirstLetter(Prefix)), , "Check description")
		
		.Add(TableWithoutRecords, MethodContainsRecords, Undefined,
			StrTemplate("Description checks: %1`Catalog.MobileDevices` contains records, but it is not so.", LowerFirstLetter(Prefix)), "Description", "checks");
	
	Index = 1;
	
	For Each Variant In Variants.GetVariants() Do
		
		YAxUnit.ExpectThatDatabaseTable(Variant.TableName, Variant.CheckDescription);
		
		Error = Undefined;
		Try
			If Variant.Method = MethodDoesNotContainRecords Then
				YAxAssertionsInfobase.DoesNotContainRecords(Variant.Predicate, Variant.AssertionDescription);
			ElsIf Variant.Method = MethodContainsRecords Then
				YAxAssertionsInfobase.ContainsRecords(Variant.Predicate, Variant.AssertionDescription);
			EndIf;
		Except
			Error = ErrorInfo();
		EndTry;
		
		CheckAssertionError("Variant " + Index, Error, Variant.ExpectedMessage);
		Index = Index + 1;
		
	EndDo;
	
EndProcedure

Procedure ContainsRecordsWithName() Export
	
	TableName = "Catalog.Products";
	
	Constructor = YAxUnit.TestData().ObjectBuilder("Catalogs.Products")
		.Fake("Description");
	Data = Constructor.ObjectData();
	
	YAxUnit.ExpectThatDatabaseTable(TableName).DoesNotContainRecordsWithName(Data.Description);
	
	Object = Constructor.Write();
	YAxUnit.ExpectThatDatabaseTable(TableName).ContainsRecordsWithName(Data.Description);
	
	TestingAssistantServerCall.SetAttribute(Object, "DeletionMark", True);
	YAxUnit.ExpectThatDatabaseTable(TableName).ContainsRecordsWithName(Data.Description, False);
	
	Try
		YAxUnit.ExpectThatDatabaseTable(TableName).ContainsRecordsWithName(Data.Description);
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(Undefined, Error, "expected that checked table `Catalog.Products` contains records with `Description` equal to");
	
EndProcedure

Procedure ContainsRecordsWithCode() Export
	
	TableName = "Catalog.Products";
	Code = "t00000001";
	Constructor = YAxUnit.TestData().ObjectBuilder("Catalogs.Products")
		.Set("Code", Code);

	YAxUnit.ExpectThatDatabaseTable(TableName).DoesNotContainRecordsWithCode(Code);

	Object = Constructor.Write();
	YAxUnit.ExpectThatDatabaseTable(TableName).ContainsRecordsWithCode(Code);

	TestingAssistantServerCall.SetAttribute(Object, "DeletionMark", True);
	YAxUnit.ExpectThatDatabaseTable(TableName).ContainsRecordsWithCode(Code, False);

	Try
		YAxUnit.ExpectThatDatabaseTable(TableName).ContainsRecordsWithCode(Code);
	Except
		Error = ErrorInfo();
	EndTry;

	CheckAssertionError(Undefined, Error, "`Catalog.Products` contains records with `Code` equal to");
	
EndProcedure

Procedure ContainsRecordsWithNumber() Export
	
	TableName = "Document.Payment";
	Number = "t00000001";
	Constructor = YAxUnit.TestData().ObjectBuilder("Documents.Payment")
		.Set("Number", Number);

	YAxUnit.ExpectThatDatabaseTable(TableName).DoesNotContainRecordsWithNumber(Number);

	Object = Constructor.Write();
	YAxUnit.ExpectThatDatabaseTable(TableName).ContainsRecordsWithNumber(Number);

	TestingAssistantServerCall.SetAttribute(Object, "DeletionMark", True);
	YAxUnit.ExpectThatDatabaseTable(TableName).ContainsRecordsWithNumber(Number, False);

	Try
		YAxUnit.ExpectThatDatabaseTable(TableName).ContainsRecordsWithNumber(Number);
	Except
		Error = ErrorInfo();
	EndTry;

	CheckAssertionError(Undefined, Error, "`Document.Payment` contains records with `Number` equal to");
	
EndProcedure

Procedure DoesNotContainRecordsWithName() Export
	
	TableName = "Catalog.Products";
	Constructor = YAxUnit.TestData().ObjectBuilder("Catalogs.Products")
		.Fake("Description")
		.Set("DeletionMark", True);
	Data = Constructor.ObjectData();
	
	Constructor.Write();
	YAxUnit.ExpectThatDatabaseTable(TableName).DoesNotContainRecordsWithName(Data.Description);
	Try
		YAxUnit.ExpectThatDatabaseTable(TableName).DoesNotContainRecordsWithName(Data.Description, False);
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(Undefined, Error, "`Catalog.Products` does not contain records with `Description` equal to");
	
EndProcedure

Procedure DoesNotContainRecordsWithCode() Export
	
	TableName = "Catalog.Products";
	Code = "t00000001";
	Constructor = YAxUnit.TestData().ObjectBuilder("Catalogs.Products")
		.Set("Code", Code)
		.Set("DeletionMark", True);
	
	Constructor.Write();
	YAxUnit.ExpectThatDatabaseTable(TableName).DoesNotContainRecordsWithCode(Code);
	Try
		YAxUnit.ExpectThatDatabaseTable(TableName).DoesNotContainRecordsWithCode(Code, False);
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(Undefined, Error, "`Catalog.Products` does not contain records with `Code` equal to");
	
EndProcedure

Procedure DoesNotContainRecordsWithNumber() Export
	
	TableName = "Document.Payment";
	Number = "t00000001";
	Constructor = YAxUnit.TestData().ObjectBuilder("Documents.Payment")
		.Set("Number", Number)
		.Set("DeletionMark", True);
	
	Constructor.Write();
	YAxUnit.ExpectThatDatabaseTable(TableName).DoesNotContainRecordsWithNumber(Number);
	Try
		YAxUnit.ExpectThatDatabaseTable(TableName).DoesNotContainRecordsWithNumber(Number, False);
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(Undefined, Error, "`Document.Payment` does not contain records with `Number` equal to");
	
EndProcedure

#EndRegion

#Region Private

Procedure CheckAssertionError(Prefix, ErrorInfo, ExpectedDescription) Export
	
	YAxUnit.ExpectThat(ErrorInfo, Prefix)
		.IsNotUndefined()
		.Property("Description")
			.StartsWith("[Failed]")
			.Contains(ExpectedDescription);
	
EndProcedure

Function LowerFirstLetter(String)
	Return Lower(Left(String, 1)) + Mid(String, 2);
EndFunction

#EndRegion
