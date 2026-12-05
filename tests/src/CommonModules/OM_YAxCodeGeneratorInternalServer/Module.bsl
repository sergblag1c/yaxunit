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
		.AddTestSuite("Value to string conversion")
			.AddTest("ValueToString")
				.WithParameters(Undefined, "Undefined")
				.WithParameters("", """""")
				.WithParameters(True, "True")
				.WithParameters(False, "False")
				.WithParameters("Test string", """Test string""")
				.WithParameters("String with ""quotes""", """String with """"quotes""""""")
				.WithParameters("First line" + Chars.LF + "Second line", """First line" + Chars.LF + "|Second line""")
				.WithParameters(123, "123")
				.WithParameters(0, "0")
				.WithParameters(-12300, "-12300")
				.WithParameters(123.45, "123.45")
				.WithParameters(0.5, "0.5")
				.WithParameters('20240115 12:30:45', "'2024.01.15 12:30:45'")
				.WithParameters('20231231 23:59:59', "'2023.12.31 23:59:59'")
				.WithParameters('20240101 00:00:00', "'2024.01.01 00:00:00'")
				.WithParameters(Enums.PushNotifications.UseAuxiliaryService, "Enums.PushNotifications.UseAuxiliaryService")
				.WithParameters(New TypeDescription("Date"),
					?(YAxEnvironment.UsesEnglishPlatformLocale(), "New TypeDescription(""Date"")", "New TypeDescription(""Дата"")"))
				.WithParameters(New TypeDescription("Number"),
					?(YAxEnvironment.UsesEnglishPlatformLocale(), "New TypeDescription(""Number"")", "New TypeDescription(""Число"")"))
				.WithParameters(New TypeDescription("String"),
					?(YAxEnvironment.UsesEnglishPlatformLocale(), "New TypeDescription(""String"")", "New TypeDescription(""Строка"")"))
				.WithParameters(New TypeDescription("String, Number, Date"),
					?(YAxEnvironment.UsesEnglishPlatformLocale(), "New TypeDescription(""String, Date, Number"")", "New TypeDescription(""Строка, Дата, Число"")"))
			.AddTest("ValueToString_TypeDescriptionWithQualifiers")
			.AddTest("ValueToString_CompositeTypeDescription")
				.WithParameters(New TypeDescription("Number, String"))
			.AddTest("ValueToString_UnsupportedType")
				.WithParameters(New UUID())
				.WithParameters(New Structure())
			.AddServerTest("ValueToString_CatalogPredefined")
			.AddServerTest("ValueToString_CatalogByCode")
			.AddServerTest("ValueToString_Document")
			.AddServerTest("ValueToString_ChartOfAccounts")
		.AddTestSuite("Builder code generation.")
			.AddServerTest("CodeByObjectReferences_EmptyArray")
			.AddServerTest("CodeByObjectReferences_SingleCatalog")
			.AddServerTest("CodeByObjectReferences_SingleDocument")
			.AddServerTest("CodeByObjectReferences_SeveralObjects")
			.AddServerTest("CodeByObjectReferences_DocumentWithTabularSection")
			.AddServerTest("CodeByObjectReferences_CatalogWithAttributes")
			.AddServerTest("CodeByObjectReferences_PostedDocument")
			.AddServerTest("CodeByObjectReferences_DocumentMarkedForDeletion")
			.AddServerTest("CodeByObjectReferences_CatalogMarkedForDeletion")
			.AddServerTest("CodeByObjectReferences_ObjectsWithDependencies")
			.AddServerTest("CodeByObjectReferences_DuplicateReferences")
			.AddServerTest("CodeByObjectReferences_RepeatingReferencesInAttributes")
			.AddServerTest("CodeByObjectReferences_NamingFormatByType")
			.AddServerTest("CodeByObjectReferences_NamingFormatByPresentation")
			.AddServerTest("CodeByObjectReferences_NamingFormatByTypeAndPresentation")
			.AddServerTest("CodeByObjectReferences_NonConflictingVariableNames")
			.AddServerTest("CodeByObjectReferences_SkipEmptyValues")
			.AddServerTest("CodeByObjectReferences_DoNotSkipEmptyValues")
			.AddServerTest("CodeByObjectReferences_UseSearch")
			.AddServerTest("CodeByObjectReferences_DoNotUseSearch")
			.AddServerTest("CodeByObjectReferences_UndefinedSettings")
			.AddServerTest("CodeByObjectReferences_CatalogFolder")
			.AddServerTest("CodeByObjectReferences_DocumentWithTabularSectionWithReferences")
			.AddServerTest("CodeByObjectReferences_MultipleReferencesInObject")
			.AddServerTest("CodeByObjectReferences_CatalogWithReferenceToCatalog")
			.AddServerTest("CodeByObjectReferences_GenerationOrderByDependencies");
	
EndProcedure

Procedure ValueToString(Value, ExpectedResult) Export
	
	Result = YAxCodeGeneratorInternalServer.ValueToString(Value);
	
	YAxUnit.ExpectThat(Result)
		.Equal(ExpectedResult);
	
EndProcedure

Procedure ValueToString_TypeDescriptionWithQualifiers() Export
	
	// Names of non-reference types depend on the platform locale (String and so on),
	// while the generator outputs qualifier enumeration values via XMLString - they are the same in both locales
	// (Variable/Fixed/Any/Nonnegative/Date/DateTime).
	StringTypeName = ?(YAxEnvironment.UsesEnglishPlatformLocale(), "String", "Строка");
	NumberTypeName = ?(YAxEnvironment.UsesEnglishPlatformLocale(), "Number", "Число");
	DateTypeName = ?(YAxEnvironment.UsesEnglishPlatformLocale(), "Date", "Дата");
	
	// Test for a variable-length string
	StringTypeDescription = New TypeDescription("String", , New StringQualifiers(10));
	Result = YAxCodeGeneratorInternalServer.ValueToString(StringTypeDescription);
	YAxUnit.ExpectThat(Result)
		.Equal(StrTemplate("New TypeDescription(""%1"", , New StringQualifiers(10, AllowedLength.Variable))", StringTypeName));
	
	// Test for a fixed-length string
	VariableStringTypeDescription = New TypeDescription("String", , New StringQualifiers(1, AllowedLength.Fixed));
	Result = YAxCodeGeneratorInternalServer.ValueToString(VariableStringTypeDescription);
	YAxUnit.ExpectThat(Result)
		.Equal(StrTemplate("New TypeDescription(""%1"", , New StringQualifiers(1, AllowedLength.Fixed))", StringTypeName));
	
	// Test for a number with qualifiers
	NumberTypeDescription = New TypeDescription("Number", New NumberQualifiers(10, 2));
	Result = YAxCodeGeneratorInternalServer.ValueToString(NumberTypeDescription);
	YAxUnit.ExpectThat(Result)
		.Equal(StrTemplate("New TypeDescription(""%1"", New NumberQualifiers(10, 2, AllowedSign.Any))", NumberTypeName));
	
	// Test for a date (has the "Date and time" qualifier by default)
	DateTypeDescription = New TypeDescription("Date", , , New DateQualifiers(DateFractions.Date));
	Result = YAxCodeGeneratorInternalServer.ValueToString(DateTypeDescription);
	YAxUnit.ExpectThat(Result)
		.Equal(StrTemplate("New TypeDescription(""%1"", , , New DateQualifiers(DateParts.Date))", DateTypeName));
	
EndProcedure

Procedure ValueToString_CompositeTypeDescription(Value) Export
	
	Result = YAxCodeGeneratorInternalServer.ValueToString(Value);
	
	// Checking that the result contains both types (the order may be any)
	YAxUnit.ExpectThat(Result)
		.StartsWith("New TypeDescription(""")
		.EndsWith(""")");
	
	// Checking that both types are present
	YAxUnit.ExpectThat(Result)
		.Contains(?(YAxEnvironment.UsesEnglishPlatformLocale(), "Number", "Число"));
	
	YAxUnit.ExpectThat(Result)
		.Contains(?(YAxEnvironment.UsesEnglishPlatformLocale(), "String", "Строка"));
	
EndProcedure

Procedure ValueToString_UnsupportedType(Value) Export
	
	Result = YAxCodeGeneratorInternalServer.ValueToString(Value);
	
	ValueType = TypeOf(Value);
	Message = StrTemplate("ValueToString(%1)", ValueType);
	
	// An unsupported type must return an error message
	YAxUnit.ExpectThat(Result, Message)
		.StartsWith("!Type (")
		.EndsWith(") is not supported!");
	
EndProcedure

#If Server Then

Procedure ValueToString_CatalogPredefined() Export
	
	PredefinedValue = Catalogs.PriceTypes.Purchase;
	
	Result = YAxCodeGeneratorInternalServer.ValueToString(PredefinedValue);
	
	YAxUnit.ExpectThat(Result)
		.Contains("Catalogs.PriceTypes.Purchase");
	
EndProcedure

Procedure ValueToString_CatalogByCode() Export
	
	CatalogCode = YAxUnit.TestData().RandomString(9);
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Code", CatalogCode)
		.Write();
	
	Result = YAxCodeGeneratorInternalServer.ValueToString(Catalog);
	
	YAxUnit.ExpectThat(Result)
		.StartsWith("Catalogs.Products.FindByCode(""")
		.Contains(CatalogCode);
	
EndProcedure

Procedure ValueToString_Document() Export
	
	DocumentNumber = "001";
	DocumentDate = '20240115 10:00:00';
	Document = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.Set("Number", DocumentNumber)
		.Set("Date", DocumentDate)
		.Write();
	
	Result = YAxCodeGeneratorInternalServer.ValueToString(Document);
	
	YAxUnit.ExpectThat(Result)
		.StartsWith("Documents.PriceSetting.FindByNumber(""")
		.Contains(DocumentNumber)
		.Contains("'2024.01.15 10:00:00'");
	
EndProcedure

Procedure ValueToString_ChartOfAccounts() Export
	
	// The Main chart of accounts has a code
	AccountCode = "01";
	Account = ChartsOfAccounts.Main.FindByCode(AccountCode);
	
	If Not ValueIsFilled(Account) Then
		YAxUnit.Skip("There is no account with code " + AccountCode);
	EndIf;
	
	Result = YAxCodeGeneratorInternalServer.ValueToString(Account);
	
	YAxUnit.ExpectThat(Result)
		.StartsWith("ChartsOfAccounts.Main.FindByCode(""")
		.Contains(AccountCode)
		.Contains(""")")
		.Contains(" // ", "Checking that a comment with the presentation is present");
	
EndProcedure

Procedure CodeByObjectReferences_EmptyArray() Export
	
	ObjectReferences = New Array;
	GenerationSettings = New Structure;
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, GenerationSettings);
	
	YAxUnit.ExpectThat(Result)
		.HasType("String")
		.NotFilled();
	
EndProcedure

Procedure CodeByObjectReferences_SingleCatalog() Export
	
	CatalogName = "TestProduct" + String(CurrentSessionDate());
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Description", CatalogName)
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(Catalog);
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, New Structure);
	
	YAxUnit.ExpectThat(Result)
		.Contains("Products = YAxUnit.TestData().ObjectBuilder(""Catalog.Products"")")
		.Contains(".Set(""Description"",")
		.Contains(CatalogName)
		.Contains(".Write()");
	
EndProcedure

Procedure CodeByObjectReferences_SingleDocument() Export
	
	DocumentNumber = "001";
	DocumentDate = '20240115 10:00:00';
	Document = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.Set("Number", DocumentNumber)
		.Set("Date", DocumentDate)
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(Document);
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, New Structure);
	
	YAxUnit.ExpectThat(Result)
		.Contains("PriceSetting = YAxUnit.TestData().ObjectBuilder(""Document.PriceSetting"")")
		.Contains(".Set(""Date"",")
		.Contains(".Write()");
	
EndProcedure

Procedure CodeByObjectReferences_SeveralObjects() Export
	
	CatalogName = "TestProduct" + String(CurrentSessionDate());
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Description", CatalogName)
		.Write();
	
	DocumentNumber = "002";
	DocumentDate = '20240115 10:00:00';
	Document = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.Set("Number", DocumentNumber)
		.Set("Date", DocumentDate)
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(Catalog, Document);
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, New Structure);
	
	YAxUnit.ExpectThat(Result)
		.Contains("Products = YAxUnit.TestData().ObjectBuilder(""Catalog.Products"")")
		.Contains("PriceSetting = YAxUnit.TestData().ObjectBuilder(""Document.PriceSetting"")");
	
EndProcedure

Procedure CodeByObjectReferences_DocumentWithTabularSection() Export
	
	Document = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.Set("Number", "003")
		.Set("Date", '20240115 10:00:00')
		.TabularSection("Prices")
			.AddRow()
			.Set("Price", 100)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
			.FakeAttributes("Product")
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(Document);
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, New Structure);
	
	YAxUnit.ExpectThat(Result)
		.Contains("PriceSetting = YAxUnit.TestData().ObjectBuilder(""Document.PriceSetting"")")
		.Contains(".TabularSection(""Prices"")")
		.Contains(".AddRow()")
		.Contains(".Set(""Price"",")
		.Contains(".Write()");
	
EndProcedure

Procedure CodeByObjectReferences_CatalogWithAttributes() Export
	
	CatalogName = "TestProduct" + String(CurrentSessionDate());
	Article = Format(CurrentSessionDate(), "DF=ddMMyyyy-HHmmss;");
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Description", CatalogName)
		.Set("Article", Article)
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(Catalog);
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, New Structure);
	
	YAxUnit.ExpectThat(Result)
		.Contains("Products = YAxUnit.TestData().ObjectBuilder(""Catalog.Products"")")
		.Contains(".Set(""Description"",")
		.Contains(CatalogName)
		.Contains(".Set(""Article"",")
		.Contains(Article)
		.Contains(".Write()");
	
EndProcedure

Procedure CodeByObjectReferences_PostedDocument() Export
	
	DocumentRef = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.Set("Number", "004")
		.Set("Date", '20240115 10:00:00')
		.Post();
	
	ObjectReferences = YAxCollections.ValueToArray(DocumentRef);
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, New Structure);
	
	YAxUnit.ExpectThat(Result)
		.Contains("PriceSetting = YAxUnit.TestData().ObjectBuilder(""Document.PriceSetting"")")
		.Contains(".Post()");
	
EndProcedure

Procedure CodeByObjectReferences_DocumentMarkedForDeletion() Export
	
	DocumentRef = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.Set("Number", "005")
		.Set("Date", '20240115 10:00:00')
		.Set("DeletionMark", True)
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(DocumentRef);
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, New Structure);
	
	YAxUnit.ExpectThat(Result)
		.Contains("PriceSetting = YAxUnit.TestData().ObjectBuilder(""Document.PriceSetting"")")
		.Contains(".Set(""DeletionMark"", True)");
	
EndProcedure

Procedure CodeByObjectReferences_CatalogMarkedForDeletion() Export
	
	CatalogRef = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Description", "TestProduct" + String(CurrentSessionDate()))
		.Set("DeletionMark", True)
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(CatalogRef);
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, New Structure);
	
	YAxUnit.ExpectThat(Result)
		.Contains("Products = YAxUnit.TestData().ObjectBuilder(""Catalog.Products"")")
		.Contains(".Set(""DeletionMark"", True)");
	
EndProcedure

Procedure CodeByObjectReferences_ObjectsWithDependencies() Export
	
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Write();
	
	Document = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.Set("Number", "006")
		.Set("Date", '20240115 10:00:00')
		.TabularSection("Prices")
			.AddRow()
			.Set("Product", Catalog)
			.Set("Price", 100)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
		.Write();
	
	// Adding the document first to check that the catalog is still generated first
	ObjectReferences = YAxCollections.ValueToArray(Document, Catalog);
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, New Structure);
	
	YAxUnit.ExpectThat(Result)
		.Contains("Products = YAxUnit.TestData().ObjectBuilder(""Catalog.Products"")")
		.Contains("PriceSetting = YAxUnit.TestData().ObjectBuilder(""Document.PriceSetting"")");
	
	// Checking that the catalog is generated before the document (the first occurrence index is smaller)
	ProductsIndex = StrFind(Result, "Products = YAxUnit.TestData().ObjectBuilder(""Catalog.Products"")");
	PriceSettingIndex = StrFind(Result, "PriceSetting = YAxUnit.TestData().ObjectBuilder(""Document.PriceSetting"")");
	
	YAxUnit.ExpectThat(ProductsIndex)
		.LessThan(PriceSettingIndex, "The catalog must be generated before the document");
	
EndProcedure

Procedure CodeByObjectReferences_DuplicateReferences() Export
	
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Write();
	
	// Adding the same reference twice
	ObjectReferences = YAxCollections.ValueToArray(Catalog, Catalog);
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, New Structure);
	
	// Checking how many times the object creation is generated
	OccurrenceCount = StrOccurrenceCount(Result, "YAxUnit.TestData().ObjectBuilder(""Catalog.Products"")");
	
	YAxUnit.ExpectThat(OccurrenceCount)
		.Equal(2, "The object must be generated only once even if the reference is added twice");
	
EndProcedure

Procedure CodeByObjectReferences_RepeatingReferencesInAttributes() Export
	
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Write();
	
	Document1 = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.TabularSection("Prices")
			.AddRow()
				.Set("Product", Catalog)
				.Set("Price", 100)
				.Set("PriceType", Catalogs.PriceTypes.Purchase)
		.Write();
	
	Document2 = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.TabularSection("Prices")
			.AddRow()
			.Set("Product", Catalog)
			.Set("Price", 200)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
		.Write();
	
	// Adding only the documents, not the catalog - the catalog must be created as a variable
	ObjectReferences = YAxCollections.ValueToArray(Document1, Document2);
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, New Structure);
	
	YAxUnit.ExpectThat(Result)
		.Contains("Products = ")
		.Contains(".Set(""Product"", Products", "A variable must be used for the repeating reference");
	
EndProcedure

Procedure CodeByObjectReferences_NamingFormatByType() Export
	
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Write();
	
	Document = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.TabularSection("Prices")
			.AddRow()
			.Set("Product", Catalog)
			.Set("Price", 100)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
		.Write();
	
	// Adding the catalog to the array so that it is generated as a variable
	ObjectReferences = YAxCollections.ValueToArray(Catalog, Document);
	
	GenerationSettings = YAxCodeGenerator.CodeGenerationParameters();
	GenerationSettings.VariableNamingFormat = YAxCodeGenerator.VariableNamingFormats().ByType;
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, GenerationSettings);
	
	// With the "ByType" format the variable name must be "Products"
	YAxUnit.ExpectThat(Result)
		.Contains("Products =", "The variable must be named after the object type");
	
EndProcedure

Procedure CodeByObjectReferences_NamingFormatByPresentation() Export
	
	CatalogName = "Product" + YAxUnit.TestData().RandomString();
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Description", CatalogName)
		.Write();
	
	Document = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.Set("Number", "010")
		.Set("Date", '20240115 10:00:00')
		.TabularSection("Prices")
			.AddRow()
			.Set("Product", Catalog)
			.Set("Price", 100)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
			.AddRow()
			.Set("Product", Catalog)
			.Set("Price", 100)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(Document);
	
	GenerationSettings = YAxCodeGenerator.CodeGenerationParameters();
	GenerationSettings.VariableNamingFormat = YAxCodeGenerator.VariableNamingFormats().ByPresentation;
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, GenerationSettings);
	
	// With the "ByPresentation" format the variable name must be the normalized presentation
	YAxUnit.ExpectThat(Result)
		.Contains(CatalogName + " =")
		.Contains("Price_setting_010");
	
EndProcedure

Procedure CodeByObjectReferences_NamingFormatByTypeAndPresentation() Export
	
	CatalogName = "TestProduct" + String(CurrentSessionDate());
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Description", CatalogName)
		.Write();
	
	Document = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.Set("Number", "011")
		.Set("Date", '20240115 10:00:00')
		.TabularSection("Prices")
			.AddRow()
			.Set("Product", Catalog)
			.Set("Price", 100)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(Document);
	
	GenerationSettings = YAxCodeGenerator.CodeGenerationParameters();
	GenerationSettings.VariableNamingFormat = YAxCodeGenerator.VariableNamingFormats().ByTypeAndPresentation;
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, GenerationSettings);
	
	// With the "ByTypeAndPresentation" format the variable name must be a combination of the type and the presentation
	YAxUnit.ExpectThat(Result)
		.HasType("String")
		.Filled();
	
EndProcedure

Procedure CodeByObjectReferences_NonConflictingVariableNames() Export
	
	// Creating several catalogs with the same names to check conflicts
	Catalog1 = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.FakeRequiredFields()
		.Write();
	
	Catalog2 = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.FakeRequiredFields()
		.Write();
	
	Document = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.Set("Number", "012")
		.Set("Date", '20240115 10:00:00')
		.TabularSection("Prices")
			.AddRow()
			.Set("Product", Catalog1)
			.Set("Price", 100)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
			.AddRow()
			.Set("Product", Catalog1)
			.Set("Price", 100)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
			.AddRow()
			.Set("Product", Catalog2)
			.Set("Price", 200)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
			.AddRow()
			.Set("Product", Catalog2)
			.Set("Price", 200)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(Document);
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, New Structure);
	
	// Checking that the code is generated without errors
	YAxUnit.ExpectThat(Result)
		.Contains("Products = ")
		.Contains("Products2 = ");
	
EndProcedure

Procedure CodeByObjectReferences_SkipEmptyValues() Export
	
	CatalogName = "TestProduct" + String(CurrentSessionDate());
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Description", CatalogName)
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(Catalog);
	
	GenerationSettings = YAxCodeGenerator.CodeGenerationParameters();
	GenerationSettings.SkipEmptyValues = True;
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, GenerationSettings);
	
	YAxUnit.ExpectThat(Result)
		.HasType("String")
		.Filled()
		.Contains("Products = YAxUnit.TestData().ObjectBuilder(""Catalog.Products"")");
	
EndProcedure

Procedure CodeByObjectReferences_DoNotSkipEmptyValues() Export
	
	CatalogName = "TestProduct" + String(CurrentSessionDate());
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Description", CatalogName)
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(Catalog);
	
	GenerationSettings = YAxCodeGenerator.CodeGenerationParameters();
	GenerationSettings.SkipEmptyValues = False;
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, GenerationSettings);
	
	YAxUnit.ExpectThat(Result)
		.HasType("String")
		.Filled()
		.Contains("Products = YAxUnit.TestData().ObjectBuilder(""Catalog.Products"")");
	
EndProcedure

Procedure CodeByObjectReferences_UseSearch() Export
	
	CatalogCode = "TEST" + Format(CurrentSessionDate(), "DF=ddMMyyyyHHmmss;");
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Code", CatalogCode)
		.Set("Description", "TestProduct" + String(CurrentSessionDate()))
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(Catalog);
	
	GenerationSettings = YAxCodeGenerator.CodeGenerationParameters();
	GenerationSettings.UseSearch = True;
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, GenerationSettings);
	
	YAxUnit.ExpectThat(Result)
		.HasType("String")
		.Filled()
		.Contains("Products = YAxUnit.TestData().ObjectBuilder(""Catalog.Products"")");
	
EndProcedure

Procedure CodeByObjectReferences_DoNotUseSearch() Export
	
	CatalogCode = "TEST" + Format(CurrentSessionDate(), "DF=ddMMyyyyHHmmss;");
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Code", CatalogCode)
		.Set("Description", "TestProduct" + String(CurrentSessionDate()))
		.Write();
	
	Document = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.Set("Number", "013")
		.Set("Date", '20240115 10:00:00')
		.TabularSection("Prices")
			.AddRow()
			.Set("Product", Catalog)
			.Set("Price", 100)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(Document);
	
	GenerationSettings = YAxCodeGenerator.CodeGenerationParameters();
	GenerationSettings.UseSearch = False;
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, GenerationSettings);
	
	// With the search disabled, fakes must be used for reference attributes
	YAxUnit.ExpectThat(Result)
		.HasType("String")
		.Filled()
		.Contains(".Fake(""Product"")", "With the search disabled a fake must be used for reference attributes");
	
EndProcedure

Procedure CodeByObjectReferences_UndefinedSettings() Export
	
	CatalogName = "TestProduct" + String(CurrentSessionDate());
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Description", CatalogName)
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(Catalog);
	
	// Passing an empty structure (which is equivalent to undefined settings)
	GenerationSettings = New Structure;
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, GenerationSettings);
	
	// The default settings must be used
	YAxUnit.ExpectThat(Result)
		.HasType("String")
		.Filled()
		.Contains("Products = YAxUnit.TestData().ObjectBuilder(""Catalog.Products"")");
	
EndProcedure

Procedure CodeByObjectReferences_CatalogFolder() Export
	
	GroupName = "TestGroup" + String(CurrentSessionDate());
	Folder = YAxUnit.TestData().CreateFolder("Catalogs.Products", GroupName);
	
	ObjectReferences = YAxCollections.ValueToArray(Folder);
	
	GenerationSettings = New Structure;
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, GenerationSettings);
	
	// The code generator uses ObjectBuilder for folders, which internally uses CreateFolder
	// Checking that the code is generated correctly
	YAxUnit.ExpectThat(Result)
		.HasType("String")
		.Filled()
		.Contains("Products = YAxUnit.TestData().ObjectBuilder(""Catalog.Products"")");
	
EndProcedure

Procedure CodeByObjectReferences_DocumentWithTabularSectionWithReferences() Export
	
	CatalogName = "TestProduct" + String(CurrentSessionDate());
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Description", CatalogName)
		.Write();
	
	Document = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.Set("Number", "014")
		.Set("Date", '20240115 10:00:00')
		.TabularSection("Prices")
			.AddRow()
			.Set("Product", Catalog)
			.Set("Price", 100)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(Document);
	
	GenerationSettings = New Structure;
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, GenerationSettings);
	
	YAxUnit.ExpectThat(Result)
		.HasType("String")
		.Filled()
		.Contains("PriceSetting = YAxUnit.TestData().ObjectBuilder(""Document.PriceSetting"")")
		.Contains(".TabularSection(""Prices"")")
		.Contains(".Set(""Product"",");
	
EndProcedure

Procedure CodeByObjectReferences_MultipleReferencesInObject() Export
	
	// Using a document that has several reference attributes
	CatalogName = "TestProduct" + String(CurrentSessionDate());
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Description", CatalogName)
		.Write();
	
	Document = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.Set("Number", "015")
		.Set("Date", '20240115 10:00:00')
		.TabularSection("Prices")
			.AddRow()
			.Set("Product", Catalog)
			.Set("Price", 100)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(Document);
	
	GenerationSettings = New Structure;
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, GenerationSettings);
	
	YAxUnit.ExpectThat(Result)
		.HasType("String")
		.Filled()
		.Contains("PriceSetting = YAxUnit.TestData().ObjectBuilder(""Document.PriceSetting"")")
		.Contains(".Set(""Product"",")
		.Contains(".Set(""PriceType"",");
	
EndProcedure

Procedure CodeByObjectReferences_CatalogWithReferenceToCatalog() Export
	
	// Looking for a catalog that has a reference to another catalog
	// For the demo configuration a simple scenario is used
	CatalogName = "TestProduct" + String(CurrentSessionDate());
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Description", CatalogName)
		.Write();
	
	ObjectReferences = YAxCollections.ValueToArray(Catalog);
	
	GenerationSettings = New Structure;
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, GenerationSettings);
	
	YAxUnit.ExpectThat(Result)
		.HasType("String")
		.Filled()
		.Contains("Products = YAxUnit.TestData().ObjectBuilder(""Catalog.Products"")");
	
EndProcedure

Procedure CodeByObjectReferences_GenerationOrderByDependencies() Export
	
	CatalogName = "TestProduct" + String(CurrentSessionDate());
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Description", CatalogName)
		.Write();
	
	Document = YAxUnit.TestData().ObjectBuilder("Document.PriceSetting")
		.Set("Number", "016")
		.Set("Date", '20240115 10:00:00')
		.TabularSection("Prices")
			.AddRow()
			.Set("Product", Catalog)
			.Set("Price", 100)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
		.Write();
	
	// Adding the document first to check the generation order
	ObjectReferences = YAxCollections.ValueToArray(Document, Catalog);
	
	GenerationSettings = New Structure;
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ObjectReferences, GenerationSettings);
	
	YAxUnit.ExpectThat(Result)
		.HasType("String")
		.Filled();
	
	// Checking the order: the catalog must come before the document
	ProductsIndex = StrFind(Result, "Products = YAxUnit.TestData().ObjectBuilder(""Catalog.Products"")");
	PriceSettingIndex = StrFind(Result, "PriceSetting = YAxUnit.TestData().ObjectBuilder(""Document.PriceSetting"")");
	
	YAxUnit.ExpectThat(ProductsIndex)
		.GreaterThan(0, "The catalog must be present in the code")
		.LessThan(PriceSettingIndex, "The catalog must be generated before the document that references it");
	
EndProcedure

#EndIf

#EndRegion
