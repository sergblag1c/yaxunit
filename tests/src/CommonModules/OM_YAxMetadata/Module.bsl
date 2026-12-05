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
	
	YAxTests
		.AddServerTest("MetadataObjectDescription").WithParameters(True)
		.AddClientTest("MetadataObjectDescription").WithParameters(False)
		.AddTest("DocumentMovementRegisters")
		.AddTest("NormalizedTableName")
		.AddTest("AttributeTypes")
		.AddTest("MetadataObjectKindByEnglishName")
		.AddTest("KeyStandardAttributes");
	
EndProcedure

Procedure MetadataObjectDescription(OnServer) Export
	
	Data = TestingAssistantServerCall.TestDataForMetadataObjectDescription(OnServer);
	
	For Each Value In Data Do
		
		Description = YAxMetadata.MetadataObjectDescription(Value);
		
		YAxUnit.ExpectThat(Description).Filled();
		
	EndDo;
	
	Description = YAxMetadata.MetadataObjectDescription("Catalog.Warehouses");
	YAxUnit.ExpectThat(Description, "Check of a common attribute")
		.Property("Attributes")
			.HasProperty("Organization");
	
EndProcedure

Procedure DocumentMovementRegisters() Export
	
	YAxUnit.ExpectThat(YAxMetadata.DocumentMovementRegisters("Document.Order"))
		.HasType("Structure")
		.NotFilled();
	
	YAxUnit.ExpectThat(YAxMetadata.DocumentMovementRegisters("Documents.GoodsAccountingOperation"))
		.HasType("Structure")
		.Filled()
		.Property("Inventory").Equal("AccumulationRegister.Inventory");
	
	YAxUnit.ExpectThat(YAxMetadata.DocumentMovementRegisters(PredefinedValue("Document.GoodsReceipt.EmptyRef")))
		.HasType("Structure")
		.Filled()
		.HasLength(3)
		.Property("Inventory").Equal("AccumulationRegister.Inventory")
		.Property("Settlements").Equal("AccumulationRegister.Settlements")
		.Property("Main").Equal("AccountingRegister.Main");
	
	YAxUnit.ExpectThat(YAxMetadata)
		.Method("DocumentMovementRegisters").Parameter("AccumulationRegisters.Inventory")
		.ThrowsException("Getting movements for AccumulationRegisters.Inventory is not supported");
	
EndProcedure

Procedure NormalizedTableName() Export
	
	Variants = YAxCollections.ValueToArray("Catalog.Banks", "Catalogs.Banks", PredefinedValue("Catalog.Banks.EmptyRef"));
	
#If Server Then
	Variants.Add(Catalogs.Banks);
	Variants.Add(Catalogs.Banks.CreateElement());
#EndIf
	
	For Each Variant In Variants Do
		
		Description = StrTemplate("%1 (%2)", Variant, TypeOf(Variant));
		ActualValue = YAxMetadata.NormalizedTableName(Variant);
		
		YAxUnit.ExpectThat(ActualValue, Description).Equal("Catalog.Banks");
		
	EndDo;
	
	YAxUnit.ExpectThat(YAxMetadata)
		.Method("NormalizedTableName").Parameter("123")
		.ThrowsException("Unsupported method parameter");
	
EndProcedure

Procedure AttributeTypes() Export
	
	YAxUnit.ExpectThat(YAxMetadata.AttributeTypes("Document.Order"), "By the metadata object name")
		.HasType("Structure")
		.Property("Date").HasType("TypeDescription").Equal(New TypeDescription("Date"))
		.Property("Author")
		.Property("PriceType");
	
#If Server Then
	YAxUnit.ExpectThat(YAxMetadata.AttributeTypes(InformationRegisters.CurrencyRates), "By the manager")
		.HasType("Structure")
		.HasProperty("Period")
		.HasProperty("Currency")
		.HasProperty("Rate");
#EndIf
	
	YAxUnit.ExpectThat(YAxMetadata.AttributeTypes("AccumulationRegisters.Settlements", True), "As a map")
		.HasType("Map")
		.HasProperty("Counterparty")
		.HasProperty("Recorder")
		.HasProperty("Amount");
	YAxUnit.ExpectThat(YAxMetadata.AttributeTypes("Document.Order.Products"), "Attributes of the tabular section")
		.HasType("Structure")
		.HasProperty("Product")
		.DoesNotHaveProperty("LineNumber")
		.HasProperty("Quantity");
EndProcedure

Procedure MetadataObjectKindByEnglishName() Export
	
	YAxUnit.ExpectThat(YAxMetadata.IsCatalog("Catalog.Banks"), "Catalog").IsTrue();
	YAxUnit.ExpectThat(YAxMetadata.IsCatalog("Catalogs.Banks"), "Catalogs").IsTrue();
	YAxUnit.ExpectThat(YAxMetadata.IsDocument("Document.Order"), "Document").IsTrue();
	
	// In English configurations the metadata type description contains English names (`Catalog`)
	Description = DescriptionWithEnglishType("Catalog.Banks", "Catalog");
	YAxUnit.ExpectThat(YAxMetadata.IsCatalog(Description), "Catalog").IsTrue();
	YAxUnit.ExpectThat(YAxMetadata.IsDocument(Description), "Catalog is not a document").IsFalse();
	
	Description = DescriptionWithEnglishType("Document.Order", "Document");
	YAxUnit.ExpectThat(YAxMetadata.IsDocument(Description), "Document").IsTrue();
	YAxUnit.ExpectThat(YAxMetadata.IsRegister(Description), "Document is not a register").IsFalse();
	
	Description = DescriptionWithEnglishType("ChartOfCharacteristicTypes.ExtDimensionTypes", "ChartOfCharacteristicTypes");
	YAxUnit.ExpectThat(YAxMetadata.IsChartOfCharacteristicTypes(Description), "ChartOfCharacteristicTypes").IsTrue();
	
	Description = DescriptionWithEnglishType("ChartsOfAccounts.Main", "ChartOfAccounts");
	YAxUnit.ExpectThat(YAxMetadata.IsChartOfAccounts(Description), "ChartOfAccounts").IsTrue();
	
	Description = DescriptionWithEnglishType("Enum.ProductTypes", "Enum");
	YAxUnit.ExpectThat(YAxMetadata.IsEnum(Description), "Enum").IsTrue();
	
	Description = DescriptionWithEnglishType("InformationRegister.CurrencyRates", "InformationRegister");
	YAxUnit.ExpectThat(YAxMetadata.IsInformationRegister(Description), "InformationRegister").IsTrue();
	YAxUnit.ExpectThat(YAxMetadata.IsRegister(Description), "InformationRegister is a register").IsTrue();
	
	Description = DescriptionWithEnglishType("AccountingRegister.Main", "AccountingRegister");
	YAxUnit.ExpectThat(YAxMetadata.IsAccountingRegister(Description), "AccountingRegister").IsTrue();
	
EndProcedure

Procedure KeyStandardAttributes() Export
	
	// The standard attribute names in the description match the metadata names: `Ref` or `Ref`
	RefName = ?(YAxEnvironment.UsesEnglishScriptVariant(), "Ref", "Ref");
	DateName = ?(YAxEnvironment.UsesEnglishScriptVariant(), "Date", "Date");
	PeriodName = ?(YAxEnvironment.UsesEnglishScriptVariant(), "Period", "Period");
	
	Attributes = YAxMetadata.MetadataObjectDescription("Document.CashReceipt").Attributes;
	YAxUnit.ExpectThat(Attributes[RefName].IsKey, "Document reference").IsTrue();
	YAxUnit.ExpectThat(Attributes[DateName].IsKey, "Document date").IsFalse();
	
	Attributes = YAxMetadata.MetadataObjectDescription("Catalog.Products").Attributes;
	YAxUnit.ExpectThat(Attributes[RefName].IsKey, "Catalog reference").IsTrue();
	
	Attributes = YAxMetadata.MetadataObjectDescription("InformationRegister.CurrencyRates").Attributes;
	YAxUnit.ExpectThat(Attributes[PeriodName].IsKey, "Information register period").IsTrue();
	
EndProcedure

#EndRegion

#Region Private

// Metadata object description in the form produced by an English configuration.
// 
// Parameters:
//  FullName - String - Full name of the metadata object
//  TypeName - String - English metadata type name, for example `Catalog`
// 
// Returns:
//  see YAxMetadata.MetadataObjectDescriptionStructure
Function DescriptionWithEnglishType(FullName, TypeName)
	
	Description = New Structure(YAxMetadata.MetadataObjectDescription(FullName));
	Description.TypeDescription = YAxMetadata.MetadataTypes()[TypeName];
	
	//@skip-check constructor-function-return-section
	Return Description;
	
EndFunction

#EndRegion
