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
	
	ProductCode = YAxCommon.NumberToString(YAxUnit.TestData().RandomPositiveNumber(999999999));
	Period = CurrentDate();
	
	YAxTests.Tag("TestData").DeleteTestData()
		.AddTest("Fake")
			.WithParameters(New TypeDescription("Number"))
			.WithParameters(New TypeDescription("String"))
			.WithParameters(New TypeDescription("Date"))
			.WithParameters(New TypeDescription("Boolean"))
			.WithParameters(New TypeDescription("Number", , , New NumberQualifiers(3, 2, AllowedSign.Nonnegative)))
			.WithParameters(New TypeDescription("String", , , , New StringQualifiers(3)))
			.WithParameters(New TypeDescription("Date", , , , , New DateQualifiers(DateFractions.Time)))
			.WithParameters(New TypeDescription("CatalogRef.Banks"))
			.WithParameters(New TypeDescription("DocumentRef.Order"))
			.WithParameters(New TypeDescription("EnumRef.OrderStates"))
			.WithParameters(New TypeDescription("ChartOfCharacteristicTypesRef.CharacteristicTypes"))
			.WithParameters(New TypeDescription("ChartOfCharacteristicTypesRef.CharacteristicTypes, CatalogRef.Banks, EnumRef.OrderStates"))
			.WithParameters(New TypeDescription("AccumulationRecordType"))
		.AddTest("DeleteTestDataCatalog")
			.WithParameters(ProductCode)
			.WithParameters(ProductCode)
		.AddTest("DeleteTestDataDocument")
			.WithParameters(ProductCode)
			.WithParameters(ProductCode)
		.AddTest("DeleteTestDataInformationRegister")
			.WithParameters(Period)
			.WithParameters(Period)
		.AddTest("DeleteTestDataServerCall");
	
EndProcedure

Procedure Fake(TypeDescription) Export
	
	Result = YAxTestDataInternal.Fake(TypeDescription);
	
	YAxUnit.ExpectThat(Result)
		.Filled()
		.HasType(TypeDescription);
	
EndProcedure

Procedure DeleteTestDataCatalog(Code) Export
	
	CreateRef("Test", Code);
	
	Refs = YAxUnit.Context().Value("Refs");
	RefExists(Refs.Set, "Set");
	
EndProcedure

Procedure DeleteTestDataServerCall() Export
	
	Ref = TestingAssistantServerCall.NewProduct();
	YAxUnit.Context().Value("Refs").Insert("TestServerCall", Ref);
	
EndProcedure

Procedure DeleteTestDataDocument(DocumentNumber) Export
	
	YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt")
		.Set("Number", DocumentNumber)
		.Post();
	
EndProcedure

Procedure DeleteTestDataInformationRegister(Period) Export
	
	YAxUnit.ExpectThatDatabaseTable("InformationRegister.CurrencyRates")
		.DoesNotContainRecords(YAxUnit.Predicate()
			.Attribute("Period").Equal(Period));
	Rate = YAxUnit.TestData().RandomPositiveNumber(99999);
	YAxUnit.TestData().ObjectBuilder("InformationRegisters.CurrencyRates")
		.Fake("Currency")
		.Set("Rate", Rate)
		.Set("Period", Period)
		.Write();
	
EndProcedure

#EndRegion

#Region Private

Procedure BeforeAllTests() Export
	
	Refs = New Structure("Set, Test");
	YAxUnit.Context().SetValue("Refs", Refs);
	CreateRef("Module", "Module"); // If the data created in this event is not deleted, then the run in another context must fail (on the server)
	
EndProcedure

Procedure BeforeTestSuite() Export
	
	CreateRef("Set");
	
EndProcedure

Procedure AfterTestSuite() Export
	
	Refs = YAxUnit.Context().Value("Refs");
	RefExists(Refs.Set, "Set");
	
EndProcedure

Procedure AfterAllTests() Export
	
	Refs = YAxUnit.Context().Value("Refs");
	RefDoesNotExist(Refs.Set, "Set");
	If Refs.Property("Test") And Refs.Test <> Undefined Then
		RefDoesNotExist(Refs.Test, "Test");
	EndIf;
	
	If Refs.Property("TestServerCall") Then
		RefDoesNotExist(Refs.TestServerCall, "TestServerCall");
	EndIf;
	
EndProcedure

Procedure CreateRef(VariableName, Val Code = Undefined)
	
	If Code = Undefined Then
		Code = YAxCommon.NumberToString(YAxUnit.TestData().RandomPositiveNumber(999999999));
	EndIf;
	
	Ref = YAxUnit.TestData().ObjectBuilder("Catalogs.Products")
		.Set("Description", Code)
		.Set("Code", Code)
		.Write();
	YAxUnit.Context().Value("Refs").Insert(VariableName, Ref);
	
EndProcedure

Procedure RefExists(Ref, Description)
	
	YAxUnit.ExpectThat(Ref, Description).HasType("CatalogRef.Products");
	YAxUnit.ExpectThatDatabaseTable("Catalog.Products", Description).ContainsRecords(YAxUnit.Predicate().Attribute("Ref").Equal(Ref));
	
EndProcedure

Procedure RefDoesNotExist(Ref, Description)
	
	YAxUnit.ExpectThat(Ref, Description).HasType("CatalogRef.Products");
	YAxUnit.ExpectThatDatabaseTable("Catalog.Products", Description).DoesNotContainRecords(YAxUnit.Predicate().Attribute("Ref").Equal(Ref));
	
EndProcedure

#EndRegion
