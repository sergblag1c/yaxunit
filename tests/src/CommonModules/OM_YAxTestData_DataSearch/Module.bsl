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

// Common module with tests
Procedure ExecutableScenarios() Export
	YAxTests.InTransaction().DeleteTestData()
		.AddTest("RefByAttributeByCode")
		.AddServerTest("RefByAttributeByName")
		.AddServerTest("RefByAttributeNonExistentCode")
		.AddServerTest("RandomRefWithoutFilters")
		.AddTest("RandomRefWithPredicate")
		.AddTest("RandomRefWithStructure")
		.AddTest("RandomRefNonExistentCode")
		.AddTest("RefByCode")
		.AddTest("RefByName")
		.AddTest("RefNonExistentCode")
		.AddTest("RandomRefForDocument")
		.AddTest("RandomRefForChartOfCharacteristicTypes")
		.AddTest("RandomRefForEnum");
EndProcedure

// Test of searching a reference by name
#If Server Then
Procedure RefByAttributeByName() Export
	// Preparing the data
	Counterparty = YAxUnit.TestData().ObjectBuilder("Catalog.Counterparties")
		.Set("Description", "Test organization")
		.Write();
	
	// Running the code under test
	FoundRef = YAxTestData.RefByAttribute(
		Metadata.Catalogs.Counterparties,
		"Description",
		"Test organization");
	
	// Checks
	YAxUnit.ExpectThat(FoundRef)
		.Equal(Counterparty);
EndProcedure
#EndIf

// Test of searching a reference by code
Procedure RefByAttributeByCode() Export
	// Preparing the data
	Counterparty = YAxUnit.TestData().ObjectBuilder("Catalog.Counterparties")
		.Set("Code", "000001")
		.Write();
	
	// Running the code under test
	FoundRef = YAxTestData.RefByAttribute(
		"Catalog.Counterparties",
		"Code",
		"000001");
	
	// Checks
	YAxUnit.ExpectThat(FoundRef)
		.Equal(Counterparty);
EndProcedure

// Test of searching a reference by a non-existent code
#If Server Then
Procedure RefByAttributeNonExistentCode() Export
	// Running the code under test
	FoundRef = YAxTestData.RefByAttribute(
		Metadata.Catalogs.Counterparties,
		"Code",
		"NonExistentCode");
	
	// Checks
	YAxUnit.ExpectThat(FoundRef)
		.IsUndefined();
EndProcedure
#EndIf

// Test of getting a random reference without filters
#If Server Then
Procedure RandomRefWithoutFilters() Export
	// Preparing the data
	Counterparty = YAxUnit.TestData().ObjectBuilder("Catalog.Counterparties")
		.Write();
	
	// Running the code under test
	FoundRef = YAxTestData.RandomRef(
		Metadata.Catalogs.Counterparties,
		Undefined);
	
	// Checks
	YAxUnit.ExpectThat(FoundRef)
		.Filled();
EndProcedure
#EndIf

Procedure RandomRefForDocument() Export
	// Preparing the data
	Document = YAxUnit.TestData().ObjectBuilder("Document.CashReceipt")
		.FakeRequiredFields()
		.Write();
	
	// Running the code under test
	FoundRef = YAxTestData.RandomRef(
		"Document.CashReceipt",
		Undefined);
	
	// Checks
	YAxUnit.ExpectThat(FoundRef)
		.Filled();
EndProcedure

Procedure RandomRefForChartOfCharacteristicTypes() Export
	// Preparing the data
	CharacteristicTypes = YAxUnit.TestData().ObjectBuilder("ChartOfCharacteristicTypes.ExtDimensionTypes")
		.Write();
	
	// Running the code under test
	FoundRef = YAxTestData.RandomRef(
		"ChartOfCharacteristicTypes.ExtDimensionTypes",
		Undefined);
	
	// Checks
	YAxUnit.ExpectThat(FoundRef)
		.Filled();
EndProcedure

Procedure RandomRefForEnum() Export
	// Running the code under test
	FoundRef = YAxTestData.RandomRef(
		"Enum.ProductTypes",
		Undefined);
	
	// Checks
	YAxUnit.ExpectThat(FoundRef)
		.Filled()
		.HasType("EnumRef.ProductTypes");
EndProcedure

// Test of getting a random reference with a predicate
Procedure RandomRefWithPredicate() Export
	// Preparing the data
	Counterparty = YAxUnit.TestData().ObjectBuilder("Catalog.Counterparties")
		.Set("Code", "000001")
		.Write();
	
	// Running the code under test
	FoundRef = YAxTestData.RandomRef(
		"Catalogs.Counterparties",
		YAxUnit.Predicate().Attribute("Code").Equal("000001"));
	
	// Checks
	YAxUnit.ExpectThat(FoundRef)
		.Equal(Counterparty);
EndProcedure

// Test of getting a random reference with a structure
Procedure RandomRefWithStructure() Export
	// Preparing the data
	Counterparty = YAxUnit.TestData().ObjectBuilder("Catalog.Counterparties")
		.Set("Code", "000001")
		.Write();
	
	// Running the code under test
	FoundRef = YAxTestData.RandomRef(
		"Catalog.Counterparties",
		New Structure("Code", "000001"));
	
	// Checks
	YAxUnit.ExpectThat(FoundRef)
		.Equal(Counterparty);
EndProcedure

// Test of getting a random reference with a non-existent code
Procedure RandomRefNonExistentCode() Export
	// Running the code under test
	FoundRef = YAxTestData.RandomRef(
		"Catalog.Counterparties",
		YAxUnit.Predicate().Attribute("Code").Equal("NonExistentCode"));
	
	// Checks
	YAxUnit.ExpectThat(FoundRef)
		.IsUndefined();
EndProcedure

// Test of searching a reference by code
Procedure RefByCode() Export
	// Preparing the data
	Code = "987654";
	Counterparty = YAxUnit.TestData().ObjectBuilder("Catalog.Counterparties")
		.Set("Code", Code)
		.Write();
	
	// Running the code under test
	FoundRef = YAxTestData.Ref(
		"Catalogs.Counterparties",
		Code,
		Undefined);
	
	// Checks
	YAxUnit.ExpectThat(FoundRef)
		.Equal(Counterparty);
EndProcedure

// Test of searching a reference by name
Procedure RefByName() Export
	// Preparing the data
	Name = YAxUnit.TestData().RandomString();
	Counterparty = YAxUnit.TestData().ObjectBuilder("Catalog.Counterparties")
		.Set("Description", Name)
		.Write();
	
	// Running the code under test
	FoundRef = YAxTestData.Ref(
		"Catalogs.Counterparties",
		Name,
		Undefined);
	
	// Checks
	YAxUnit.ExpectThat(FoundRef)
		.Equal(Counterparty);
EndProcedure

// Test of searching a reference by a non-existent code
Procedure RefNonExistentCode() Export
	// Running the code under test
	FoundRef = YAxTestData.Ref(
		"Catalogs.Counterparties",
		"NonExistentCode",
		Undefined);
	
	// Checks
	YAxUnit.ExpectThat(FoundRef)
		.IsUndefined();
EndProcedure

#EndRegion
