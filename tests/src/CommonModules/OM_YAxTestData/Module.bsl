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
	
	YAxTests.Tag("TestData").DeleteTestData()
		.AddTest("Delete")
		.AddTest("ParameterVariants")
		.AddTest("CreateFolder")
		.AddServerTest("CreateObjectWithParameterPassing")
			.WithParameters("CreateItem")
			.WithParameters("CreateFolder")
			.WithParameters("CreateDocument")
		.AddTest("LoadFromTemplate_SpreadsheetDocument")
		.AddTest("LoadFromTemplate_MarkDown")
		.AddTest("LoadFromTemplate_PartialDataLoading")
		.AddTest("LoadFromTemplate_Checks")
		.AddTest("LoadFromTemplate_LoadChain")
		.AddTest("LoadFromTemplate_DataExchangeLoading")
		.AddTest("RandomIdentifier")
		.AddTest("RandomEnumValue")
		.AddTest("SetAttributeValue")
		.AddTest("RandomNegativeNumber")
		.AddTest("RandomPhoneNumber")
		.AddTest("Fake")
			.WithParameters(Type("String"))
			.WithParameters(Type("CatalogRef.Banks"))
			.WithParameters(New TypeDescription("CatalogRef.Banks"))
			.WithParameters(New TypeDescription("Number", New NumberQualifiers(3, 1, AllowedSign.Nonnegative)))
			.WithParameters(New TypeDescription("CatalogRef.Banks, DocumentRef.Order"))
		.AddTest("RandomPredefinedValue")
		.AddTest("RandomDate")
		.AddTest("RandomTime")
		.AddTest("RandomDateAfter")
		.AddTest("RandomDateBefore")
		.AddServerTest("SetBackgroundLock")
		.AddTest("LoadMovementsFromTemplate")
		.AddTest("LoadFromTemplateToTable_Catalog")
		.AddTest("LoadFromTemplateToTable_Document")
		.AddTest("LoadFromTemplateToTable_InformationRegister")
		.AddTest("LoadFromTemplateToTable_InformationRegister_DuplicateValues")
		.AddTest("FakeUUID")
		.AddTest("LoadFromTemplate_CompositeTypeColumnFromCache");
	
EndProcedure

Procedure Delete() Export
	
	Refs = New Array;
	Refs.Add(YAxUnit.TestData().CreateItem("Catalogs.Banks"));
	Refs.Add(YAxUnit.TestData().CreateDocument("Documents.GoodsReceipt"));
	Refs.Add(YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt").Post());
	
	For Each Ref In Refs Do
		
		RefExists = TestingAssistantServerCall.RefExists(Ref);
		YAxUnit.ExpectThat(RefExists, "Reference to a non-existent object").IsTrue();
		
	EndDo;
	
	YAxUnit.TestData().Delete(Refs);
	
	For Each Ref In Refs Do
		
		RefExists = TestingAssistantServerCall.RefExists(Ref);
		YAxUnit.ExpectThat(RefExists, "Object was not deleted by reference").IsFalse();
		
	EndDo;
	
#If Server Then
	Objects = New Array;
	Objects.Add(YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt").Write(True));
	Objects.Add(YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt").NewObject());
	YAxUnit.TestData().Delete(Objects);
	
	For Each Object In Objects Do
		
		RefExists = TestingAssistantServerCall.RefExists(Object.Ref);
		YAxUnit.ExpectThat(RefExists, "Object was not deleted").IsFalse();
		
	EndDo;
#EndIf
	
EndProcedure

Procedure ParameterVariants() Export
	
	Keys = "Numbers, Strings";
	BaseStructure = New Structure(Keys);
	Values = New Structure(Keys, YAxCollections.ValueToArray(1, 2), YAxCollections.ValueToArray("1", "2"));
	
	Result = YAxUnit.TestData().ParameterVariants(BaseStructure, Values);
	
	YAxUnit.ExpectThat(Result)
		.HasType("Array")
		.HasLength(7)
		.Item(0).Equal(BaseStructure)
		.Item(1).Equal(New Structure(Keys, 1))
		.Item(2).Equal(New Structure(Keys, 1, "1"))
		.Item(3).Equal(New Structure(Keys, 1, "2"))
		.Item(5).Equal(New Structure(Keys, 2, "1"))
		.Item(6).Equal(New Structure(Keys, 2, "2"));
	
EndProcedure

Procedure CreateFolder() Export
	
	Folder = YAxUnit.TestData().CreateFolder("Catalogs.Products");
	
	IsFolder = YAxQueries.AttributeValue(Folder, "IsFolder");
	YAxUnit.ExpectThat(IsFolder).IsTrue();
	
EndProcedure

#If Server Then

Procedure CreateObjectWithParameterPassing(TestedMethod) Export
	
	IsDocumentCreation = (TestedMethod = "CreateDocument");
	If IsDocumentCreation Then
		TestedType = "DocumentObject.GoodsReceipt";
		TestedManager = "Document.GoodsReceipt";
		MockedMethod = "BeforeDocumentWrite";
	Else
		TestedType = "CatalogObject.Products";
		TestedManager = "Catalog.Products";
		MockedMethod = "BeforeCatalogWrite";
	EndIf;
	
	RandomProperty = "Property" + YAxUnit.TestData().RandomString();
	RandomValue = New UUID();
	ExceptionText = "Check passed successfully";
	
	AnyParameter = Mockito.AnyParameter();
	ConditionPredicate = YAxUnit.Predicate()
		.HasType(TestedType)
		.Attribute("DataExchange.Load").Equal(True)
		.Attribute("AdditionalProperties." + RandomProperty).Equal(RandomValue)
		.Get();
	
	Mockito.Train(EventSubscriptions)
		.When(MockedMethod,
			Mockito.ParameterArray(ConditionPredicate))
		.ThenThrow(ExceptionText)
		.Run();
	
	WriteParameters = YAxCommon.WriteParameters();
	WriteParameters.DataExchangeLoading = True;
	WriteParameters.AdditionalProperties.Insert(RandomProperty, RandomValue);
	
	MethodParameters = YAxCollections.ValueToArray(
		TestedManager, Undefined, WriteParameters);
	
	If Not IsDocumentCreation Then
		MethodParameters.Insert(1, "Test name");
	EndIf;
	
	YAxAssertions.What(YAxTestData)
		.Method(TestedMethod, MethodParameters)
		.ThrowsException(ExceptionText);
	
	Mockito.Reset();
	
EndProcedure

#EndIf

Procedure RandomIdentifier() Export
	
	Check = New Structure();
	
	For Index = 1 To 100 Do
		
		Identifier = YAxUnit.TestData().RandomIdentifier(Index);
		
		YAxUnit.ExpectThat(Check)
			.Method("Insert").Parameter(Identifier)
			.DoesNotThrowException( , "Invalid identifier generated: " + Identifier);
		
	EndDo;
	
EndProcedure

Procedure LoadFromTemplate_SpreadsheetDocument() Export
	
	// Preparing the test environment
	
	TypeDescriptions = New Map;
	TypeDescriptions.Insert("Period", New TypeDescription("Date"));
	TypeDescriptions.Insert("Product", New TypeDescription("CatalogRef.Products"));
	TypeDescriptions.Insert("Price", New TypeDescription("Number"));
	TypeDescriptions.Insert("Quantity", New TypeDescription("Number"));
	
	ValueCache = Undefined;
	
	Supplier = YAxUnit.TestData().CreateItem("Catalogs.Counterparties", "Supplier");
	
	ReplacementValues = New Map;
	ReplacementValues.Insert("Supplier 1", Supplier);
	
	ResultTable = YAxUnit.TestData().LoadFromTemplate("CommonTemplate.YAx_TestDataTemplate.R2C1:R5C11",
													  TypeDescriptions,
													  ValueCache,
													  ReplacementValues);
	
	// Checking the behavior and the results
	
#If Server Then
	YAxUnit.ExpectThat(ResultTable)
		.HasType("ValueTable")
		.HasLength(3)
		.Property("[0].Product.Supplier").Equal(Supplier)
		.Property("[0].Product.Article").Equal("Article 1")
		.Property("[0].Product.ProductType").Equal(PredefinedValue("Enum.ProductTypes.Good"))
		.Property("[0].Product.DetailedDescription").Filled()
		.Property("[0].Quantity").Equal(1)
		.Property("[0].Price").Equal(100.55)
		.Property("[1].Product.Supplier").Filled().NotEqual(Supplier)
		.Property("[1].Product.Article").Equal("Article 2")
		.Property("[1].Product.ProductType").Equal(PredefinedValue("Enum.ProductTypes.Good"))
		.Property("[1].Product.DetailedDescription").NotFilled()
		.Property("[1].Quantity").Equal(1)
		.Property("[1].Price").Equal(1500.2)
		.Property("[2].Product.Supplier").NotFilled()
		.Property("[2].Product.Article").Equal("Article 3")
		.Property("[2].Product.ProductType").Equal(PredefinedValue("Enum.ProductTypes.Service"))
		.Property("[2].Product.DetailedDescription").Filled()
		.Property("[2].Quantity").Equal(1)
		.Property("[2].Price").Equal(1000000);
#Else
	YAxUnit.ExpectThat(ResultTable)
		.HasType("Array")
		.HasLength(3)
		.EveryItemMatchesPredicate(YAxUnit.Predicate()
			.Attribute("Product").Filled().HasType("CatalogRef.Products")
			.Attribute("Period").Filled().HasType("Date")
			.Attribute("Quantity").Filled().HasType("Number")
			.Attribute("Price").Filled().HasType("Number"))
		.Property("[0].Quantity").Equal(1)
		.Property("[0].Price").Equal(100.55)
		.Property("[1].Quantity").Equal(1)
		.Property("[1].Price").Equal(1500.2)
		.Property("[2].Quantity").Equal(1)
		.Property("[2].Price").Equal(1000000);
#EndIf
	
EndProcedure

Procedure LoadFromTemplate_MarkDown() Export
	
	TemplateName = "CommonTemplate.YAx_TestDataMarkdown";
	Template = YAxCommon.Template(TemplateName);
	
	Variants = YAxUnit.Variants("Data, Description")
		.Add(TemplateName, "By template name")
		.Add(Template, "From a text document")
		.Add(Template.GetText(), "From a string");
	
	For Each Variant In Variants.GetVariants() Do
		
		TypeDescriptions = New Map;
		TypeDescriptions.Insert("Product", New TypeDescription("CatalogRef.Products"));
		TypeDescriptions.Insert("Price", New TypeDescription("Number"));
		TypeDescriptions.Insert("Quantity", New TypeDescription("Number"));
		TypeDescriptions.Insert("Amount", New TypeDescription("Number"));
		
		// Calling the tested scenario
		
		ResultTable = YAxUnit.TestData().LoadFromTemplate(Variant.Data, TypeDescriptions);
		
		// Checking the behavior and the results
		
#If Server Then
		YAxUnit.ExpectThat(ResultTable, Variant.Description)
			.HasType("ValueTable")
			.HasLength(4)
			.Property("[0].Product.Description").Equal("Product 1")
			.Property("[0].Quantity").Equal(1)
			.Property("[0].Price").Equal(100)
			.Property("[0].Amount").Equal(100)
			.Property("[1].Product.Description").Equal("Product 2")
			.Property("[1].Quantity").Equal(1)
			.Property("[1].Price").Equal(2000)
			.Property("[1].Amount").Equal(2000)
			.Property("[2].Product.Description").Equal("Service")
			.Property("[2].Quantity").Equal(1)
			.Property("[2].Price").Equal(300.9)
			.Property("[2].Amount").Equal(300.9)
			.Property("[3].Product.Description").Equal("Set")
			.Property("[3].Quantity").Equal(2)
			.Property("[3].Price").Equal(3000)
			.Property("[3].Amount").Equal(6000);
#Else
		YAxUnit.ExpectThat(ResultTable, Variant.Description)
			.HasType("Array")
			.HasLength(4)
			.EveryItemMatchesPredicate(YAxUnit.Predicate()
				.Attribute("Product").Filled().HasType("CatalogRef.Products")
				.Attribute("Price").Filled().HasType("Number")
				.Attribute("Amount").Filled().HasType("Number"))
			.Property("[0].Quantity").Equal(1)
			.Property("[0].Price").Equal(100)
			.Property("[0].Amount").Equal(100)
			.Property("[1].Quantity").Equal(1)
			.Property("[1].Price").Equal(2000)
			.Property("[1].Amount").Equal(2000)
			.Property("[2].Quantity").Equal(1)
			.Property("[2].Price").Equal(300.9)
			.Property("[2].Amount").Equal(300.9)
			.Property("[3].Quantity").Equal(2)
			.Property("[3].Price").Equal(3000)
			.Property("[3].Amount").Equal(6000);
#EndIf
	EndDo;
	
EndProcedure

Procedure LoadFromTemplate_PartialDataLoading() Export
	
	TypeDescriptions = New Structure;
	TypeDescriptions.Insert("Period", New TypeDescription("Date"));
	TypeDescriptions.Insert("Quantity", New TypeDescription("Number"));
	
	ResultTable = YAxUnit.TestData().LoadFromTemplate("CommonTemplate.YAx_TestDataTemplate.R2C1:R5C11", TypeDescriptions);
	
#If Server Then
	YAxUnit.ExpectThat(ResultTable)
		.HasLength(3)
		.Property("Columns").HasLength(2)
		.Contains("Period")
		.Contains("Quantity");
#Else
	YAxUnit.ExpectThat(ResultTable)
		.HasType("Array")
		.HasLength(3)
		.EveryItemMatchesPredicate(YAxUnit.Predicate()
			.HasLength(2)
			.HasProperty("Period")
			.HasProperty("Quantity"));
#EndIf
EndProcedure

Procedure LoadFromTemplate_Checks() Export
	
	YAxUnit.ExpectThat(YAxUnit.TestData())
		.Method("LoadFromTemplate")
			.Parameter(Undefined)
			.Parameter(New Array)
		.ThrowsException("Specify the data source (Template)");
	
	YAxUnit.ExpectThat(YAxUnit.TestData())
		.Method("LoadFromTemplate")
			.Parameter("CommonTemplate.YAx_TestDataMarkdown")
			.Parameter(New Array)
		.ThrowsException("Specify the description of loaded columns (TypeDescriptions)");
	
	ExpectedMessage = StrTemplate("Invalid type of parameter `%1` of method `%2`. The method expects `%3`, got `%4` (%5)",
								  "TypeDescriptions",
								  "YAxTestData.LoadFromTemplate",
								  StrTemplate("%1, %2", Type("Map"), Type("Structure")),
								  Type("Number"),
								  1);
	YAxUnit.ExpectThat(YAxUnit.TestData())
		.Method("LoadFromTemplate")
			.Parameter("CommonTemplate.YAx_TestDataMarkdown")
			.Parameter(1)
		.ThrowsException(ExpectedMessage);
	
	YAxUnit.ExpectThat(YAxUnit.TestData())
		.Method("LoadFromTemplate")
			.Parameter("CommonTemplate.YAx_TestDataTemplate.R2C4:R5C5")
			.Parameter(New Structure("Product", New TypeDescription("CatalogRef.Products")))
		.ThrowsException("The main column named `Product` was not found in the template");
	
	ExpectedMessage = ?(YAxEnvironment.UsesEnglishPlatformLocale(), "Section not found", "Область не найдена");
	
	If YAxUnit.Environment().OrdinaryApplication Then
		ExpectedException = ?(YAxEnvironment.UsesEnglishPlatformLocale(),
			"Error when calling the context method (GetArea)",
			"Ошибка при вызове метода контекста (ПолучитьОбласть)");
	Else
		ExpectedException = ExpectedMessage + ": MainTable";
	EndIf;
	
	YAxUnit.ExpectThat(YAxUnit.TestData())
		.Method("LoadFromTemplate")
			.Parameter("CommonTemplate.YAx_TestDataTemplate.MainTable")
			.Parameter(New Structure("Price", New TypeDescription("Date")))
		.ThrowsException(ExpectedException);
	
EndProcedure

Procedure LoadFromTemplate_LoadChain() Export
	
	TypeDescriptions = New Map;
	TypeDescriptions.Insert("Period", New TypeDescription("Date"));
	TypeDescriptions.Insert("Product", New TypeDescription("CatalogRef.Products"));
	TypeDescriptions.Insert("Price", New TypeDescription("Number"));
	TypeDescriptions.Insert("Quantity", New TypeDescription("Number"));
	
	ValueCache = Undefined;
	
	ResultTable = YAxUnit.TestData().LoadFromTemplate("CommonTemplate.YAx_TestDataTemplate.R2C1:R5C11",
													  TypeDescriptions,
													  ValueCache);
	
	TypeDescriptions = New Map;
	TypeDescriptions.Insert("Period", New TypeDescription("Date"));
	TypeDescriptions.Insert("Active", New TypeDescription("Boolean"));
	TypeDescriptions.Insert("Product", New TypeDescription("CatalogRef.Products"));
	TypeDescriptions.Insert("Price", New TypeDescription("Number"));
	TypeDescriptions.Insert("Quantity", New TypeDescription("Number"));
	TypeDescriptions.Insert("Amount", New TypeDescription("Number"));
	
	ExpectedValues = YAxUnit.TestData().LoadFromTemplate("CommonTemplate.YAx_TestDataTemplate.R8C1:R11C6",
														 TypeDescriptions,
														 ValueCache);
	
	YAxUnit.ExpectThat(ValueCache).NotEqual(Undefined);
	
	For Each Row In ResultTable Do
		
		YAxUnit.ExpectThat(ExpectedValues)
			.Contains(YAxUnit.Predicate().Attribute("Product").Equal(Row.Product));
	EndDo;
	
EndProcedure

Procedure LoadFromTemplate_DataExchangeLoading() Export
	
	TypeDescriptions = New Map;
	TypeDescriptions.Insert("Account", New TypeDescription("CatalogRef.BankAccounts"));
	
	ObjectCreationParameters = YAxFactory.ObjectCreationParameters();
	ObjectCreationParameters.RecordParameters.DataExchangeLoading = True;
	
	CallParameters = YAxCollections.ValueToArray("CommonTemplate.YAx_TestDataTemplate.R14C1:R16C3", TypeDescriptions, Undefined, Undefined, ObjectCreationParameters);
	
	YAxUnit.ExpectThat(YAxUnit.TestData())
		.Method("LoadFromTemplate", CallParameters)
		.DoesNotThrowException();
	
	ObjectCreationParameters.RecordParameters.DataExchangeLoading = False;
	CallParameters = YAxCollections.ValueToArray("CommonTemplate.YAx_TestDataTemplate.R14C1:R16C3", TypeDescriptions, Undefined, Undefined, ObjectCreationParameters);
	
	MessageText = YAxStrings.LocalizedPlatformMessage("ru = 'не заполнено или заполнено неверно'; en = 'is blank or has an invalid value'");
	YAxUnit.ExpectThat(YAxUnit.TestData())
		.Method("LoadFromTemplate", CallParameters)
		.ThrowsException(MessageText);
	
EndProcedure

Procedure RandomEnumValue() Export
	
	Variants = YAxUnit.Variants("Enumeration, Description")
		.Add("Enum.PushNotifications", "By name")
		.Add("Enums.PushNotifications", "By collection name");
#If Server Then
	Variants.Add(Enums.PushNotifications, "Via the manager");
#EndIf
	
	For Each Variant In Variants.GetVariants() Do
		
		YAxUnit.ExpectThat(YAxUnit.TestData().RandomEnumValue(Variant.Enumeration))
			.Filled()
			.HasType("EnumRef.PushNotifications");
		
	EndDo;
	
EndProcedure

Procedure SetAttributeValue() Export
	
	Counterparty = YAxUnit.TestData().CreateItem("Catalogs.Counterparties");
	
	YAxUnit.ExpectThat(YAxQueries.AttributeValue(Counterparty, "PostalCode"))
		.NotFilled();
	
	Index = YAxUnit.TestData().RandomString();
	YAxUnit.TestData().SetAttributeValue(Counterparty, "PostalCode", Index);
	
	YAxUnit.ExpectThat(YAxQueries.AttributeValue(Counterparty, "PostalCode"))
		.Filled()
		.Equal(Index);
	
EndProcedure

Procedure RandomNegativeNumber() Export
	
	YAxUnit.ExpectThat(YAxUnit.TestData().RandomNegativeNumber())
		.HasType("Number")
		.LessThan(0);
	
EndProcedure

Procedure RandomPhoneNumber() Export
	
	YAxUnit.ExpectThat(YAxUnit.TestData().RandomPhoneNumber())
		.HasType("String")
		.HasLength(16);
	
	YAxUnit.ExpectThat(YAxUnit.TestData().RandomPhoneNumber("997"))
		.HasType("String")
		.HasLength(18)
		.StartsWith("+997");
	
EndProcedure

Procedure Fake(ValueType) Export
	
	Value = YAxUnit.TestData().Fake(ValueType);
	
	YAxUnit.ExpectThat(Value)
		.Filled()
		.HasType(ValueType);
	
EndProcedure

Procedure RandomPredefinedValue() Export
	
	ExpectedValue = PredefinedValue("Catalog.PriceTypes.Purchase");
	Value = YAxUnit.TestData().RandomPredefinedValue("Catalogs.PriceTypes");
	YAxUnit.ExpectThat(Value).Equal(ExpectedValue);
	
	Value = YAxUnit.TestData().RandomPredefinedValue("Catalogs.PriceTypes", New Structure("DeletionMark", False));
	YAxUnit.ExpectThat(Value).Equal(ExpectedValue);
	
	Value = YAxUnit.TestData().RandomPredefinedValue("Catalogs.PriceTypes", New Structure("DeletionMark", True));
	YAxUnit.ExpectThat(Value).Equal(Undefined);
	
EndProcedure

Procedure RandomDate() Export
	
	Variants = YAxUnit.Variants("Start, End")
		.Add('20000101', '20000101')
		.Add('20000101', '20000102')
		.Add('20000101', '20000101235959')
		.Add('20000101', '20000101010000')
		.Add('20000101', '20000101000001');
	
	For Each Variant In Variants.GetVariants() Do
		
		Result = YAxTestData.RandomDate(Variant.Start, Variant.End);
		
		YAxUnit.ExpectThat(Result)
			.HasType("Date")
			.BetweenInclusive(Variant.Start, Variant.End);
		
	EndDo;
	
EndProcedure

Procedure RandomTime() Export
	
	For Index = 1 To 50 Do
		
		Result = YAxTestData.RandomTime();
		
		YAxUnit.ExpectThat(Result)
			.HasType("Date")
			.BetweenInclusive('00010101000000', '00010101235959');
		
	EndDo;
	
EndProcedure

Procedure RandomDateAfter() Export
	
	Variants = YAxUnit.Variants("Start, Interval, IntervalType, Maximum")
		.Add('20000101', 3, "seconds", '20000101000003')
		.Add('20000101', 5, "minutes", '20000101000500')
		.Add('20000101', 1, "hours", '20000101010000')
		.Add('20000101', 7, "days", '20000108')
		.Add('20000101', 2, "weeks", '20000117')
		.Add('20000101', 12, "months", '20010101')
		.Add('20000101', 1, "quarters", '20000401')
		.Add('20000101', 5, "years", '20050101')
		.Add('20000101', Undefined, Undefined, '39991231');
	
	For Each Variant In Variants.GetVariants() Do
		
		Result = YAxTestData.RandomDateAfter(Variant.Start, Variant.Interval, Variant.IntervalType);
		
		YAxUnit.ExpectThat(Result)
			.HasType("Date")
			.BetweenIncludingEnd(Variant.Start, Variant.Maximum);
		
	EndDo;
	
EndProcedure

Procedure RandomDateBefore() Export
	
	Variants = YAxUnit.Variants("Date, Interval, IntervalType, Minimum")
		.Add('20010101', 3, "seconds", '20001231235957')
		.Add('20010101', 5, "minutes", '20001231235500')
		.Add('20010101', 1, "hours", '20001231230000')
		.Add('20010101', 7, "days", '20001225')
		.Add('20010101', 2, "weeks", '20001218')
		.Add('20010101', 12, "months", '20000101')
		.Add('20010101', 1, "quarters", '20001001')
		.Add('20010101', 5, "years", '19960101')
		.Add('20010101', Undefined, Undefined, '00010101');
	
	For Each Variant In Variants.GetVariants() Do
		
		Result = YAxTestData.RandomDateBefore(Variant.Date, Variant.Interval, Variant.IntervalType);
		
		YAxUnit.ExpectThat(Result)
			.HasType("Date")
			.BetweenIncludingStart(Variant.Minimum, Variant.Date);
		
	EndDo;
	
EndProcedure

#If Server Then
Procedure SetBackgroundLock() Export
	
	Currency = YAxUnit.TestData().CreateItem(Catalogs.Currencies);
	Rate = YAxUnit.TestData().RandomPositiveNumber(99999);
	
	Builder = YAxUnit.TestData().ObjectBuilder("InformationRegister.CurrencyRates")
		.Set("Currency", Currency)
		.Fake("Period")
		.Set("Rate", Rate);
	
	Lock = New DataLock();
	LockItem = Lock.Add("InformationRegister.CurrencyRates");
	LockItem.Mode = DataLockMode.Exclusive;
	LockItem.SetValue("Currency", Currency);
	
	YAxUnit.TestData().SetBackgroundLock(Lock);
	
	ExpectedError = ?(YAxEnvironment.UsesEnglishPlatformLocale(),
		"Lock conflict during the transaction",
		"Конфликт блокировок при выполнении транзакции");
	
	YAxUnit.ExpectThat(Builder)
		.Method("Write")
		.ThrowsException(ExpectedError);
	
EndProcedure

#EndIf

Procedure LoadMovementsFromTemplate() Export
	
	Document = YAxUnit.TestData().CreateDocument("GoodsAccountingOperation");
	Template =
		"| Product  | Warehouse    | Quantity | RecordType |
		||--------|----------|------------|-------------|
		|| Product1 | Main | 10         | Receipt      |
		|| Product2 | Main | 20         | Expense      |";
	TemplateLoadParameters = YAxUnit.TestData().TemplateLoadParameters();
	YAxUnit.TestData().LoadMovementsFromTemplate(Document, "Inventory", Template, , TemplateLoadParameters);
	
	Data = YAxQueries.DocumentMovements(Document, "Inventory");
	YAxUnit.ExpectThat(Data)
		.HasLength(2)
		.Property("[0].Quantity").Equal(10)
		.Property("[0].RecordType").Equal(AccumulationRecordType.Receipt)
		.Property("[1].Quantity").Equal(20)
		.Property("[1].RecordType").Equal(AccumulationRecordType.Expense);
EndProcedure

Procedure LoadFromTemplateToTable_Catalog() Export
	
	Template =
	"| Description | Code       |
	||--------------|-----------|
	|| Price1        | 100000022 |
	|| Price2        | 100000021 |";
	
	TemplateLoadParameters = YAxUnit.TestData().TemplateLoadParameters();
	YAxUnit.TestData().LoadFromTemplateToTable("Catalog.PriceTypes", Template, , TemplateLoadParameters);
	
	YAxUnit.ExpectThatDatabaseTable("Catalog.PriceTypes")
		.ContainsRecordsWithCode("100000022")
		.ContainsRecordsWithCode("100000021");
EndProcedure

Procedure LoadFromTemplateToTable_Document() Export
	
	TableName = "Document.GoodsReceipt";
	Template =
	"| Number     | Supplier  | Warehouse  | Currency |
	||-----------|------------|--------|--------|
	|| 200000001 | Supplier1 | Warehouse1 |        |
	|| 200000002 | Supplier1 | Warehouse2 |        |";
	
	Organization = YAxUnit.TestData().CreateItem("Catalog.Organizations");
	CommonAttributes = New Structure("Posted, Organization", True, Organization);
	YAxUnit.TestData().LoadFromTemplateToTable(TableName, Template, CommonAttributes);
	
	YAxUnit.ExpectThatDatabaseTable(TableName)
		.ContainsRecordsWithNumber("200000001")
		.ContainsRecordsWithNumber("200000002");
	DocumentData = YAxQueries.Record(TableName, YAxUnit.Predicate().Attribute("Number").Equal("200000001"));
	YAxUnit.ExpectThat(DocumentData)
		.Property("Supplier").Filled()
		.Property("Warehouse").Filled()
		.Property("Currency").NotFilled()
		.Property("Organization").Equal(Organization)
		.Property("Posted").IsTrue();
	
EndProcedure

Procedure LoadFromTemplateToTable_InformationRegister() Export
	
	TableName = "InformationRegister.CurrencyRates";
	Template =
		"| Currency   | Rate |
		||----------|------|
		|| Tubrick   | 1    |
		|| Tubrick2  | 2    |
		|| NotTubrick | 1    |";
	
	TemplateLoadParameters = YAxUnit.TestData().TemplateLoadParameters();
	Currency = YAxUnit.TestData().CreateItem("Catalog.Currencies");
	ExpectedRate = 9999;
	
	YAxUnit.TestData().ObjectBuilder(TableName)
		.Set("Currency", Currency)
		.Set("Rate", ExpectedRate)
		.Set("Period", CurrentDate())
		.Write(); // Creating a record to check that the data is not overwritten
	
	Day = 3600 * 24;
	TemplateLoadParameters.ReplacementValues.Insert("Tubrick2", Currency);
	CommonAttributes = New Structure("Period", CurrentDate() - Day);
	YAxUnit.TestData().LoadFromTemplateToTable(TableName, Template, CommonAttributes, TemplateLoadParameters);
	
	Currencies = TemplateLoadParameters.ValueCache["CatalogRef.Currencies"];
	YAxUnit.ExpectThatDatabaseTable(TableName)
		.ContainsRecords(YAxUnit.Predicate()
			.Attribute("Currency").Equal(Currencies["Tubrick"]))
		.ContainsRecords(YAxUnit.Predicate()
			.Attribute("Currency").Equal(Currency))
		.ContainsRecords(YAxUnit.Predicate()
			.Attribute("Currency").Equal(Currencies["NotTubrick"]));
	Slice = YAxQueries.Record(TableName + ".SliceLast", YAxUnit.Predicate()
			.Attribute("Currency").Equal(Currency));
	YAxUnit.ExpectThat(Slice, "The period data was overwritten")
		.Property("Rate").Equal(ExpectedRate);
	
EndProcedure

Procedure LoadFromTemplateToTable_InformationRegister_DuplicateValues() Export
	
	TableName = "InformationRegister.CurrencyRates";
	Template =
		"| Currency   | Rate |
		||----------|------|
		|| Tubrick   | 1    |
		|| Tubrick   | 2    |
		|| NotTubrick | 1    |";
	
	CommonAttributes = New Structure("Period", CurrentDate());
	Loader = YAxUnit.TestData();
	MessageText = YAxStrings.LocalizedPlatformMessage(
		"ru = 'Запись с такими ключевыми полями существует!'; en = 'Record with these key fields exists!'");
	YAxUnit.ExpectThat(Loader)
		.Method("LoadFromTemplateToTable", YAxCollections.ValueToArray(TableName, Template, CommonAttributes))
		.ThrowsException(MessageText);
	
EndProcedure

Procedure FakeUUID() Export
	
	// Checking generation via a direct type
	Value1 = YAxUnit.TestData().Fake(Type("UUID"));
	YAxUnit.ExpectThat(Value1)
		.HasType("UUID")
		.Filled();
	
	// Checking generation via a type description
	TypeDescription = New TypeDescription("UUID");
	Value2 = YAxUnit.TestData().Fake(TypeDescription);
	YAxUnit.ExpectThat(Value2)
		.HasType("UUID")
		.Filled();
	
	// Checking the uniqueness of the generated values
	YAxUnit.ExpectThat(Value1)
		.NotEqual(Value2);
	
EndProcedure

Procedure LoadFromTemplate_CompositeTypeColumnFromCache() Export
	
	// Preparing the test environment
	
	ValueCache = Undefined;
	
	TypeDescriptions = New Map;
	TypeDescriptions.Insert("Counterparty", New TypeDescription("CatalogRef.Counterparties"));
	
	DataSource =
	"| Counterparty          |
	||---------------------|
	|| Reliable counterparty |";
	
	ValueTable = YAxUnit.TestData().LoadFromTemplate(
		DataSource,
		TypeDescriptions,
		ValueCache);
	
	PreviouslyCreatedCounterparty = ValueTable[0].Counterparty;
	
	AnalyticsTypeArray = New Array;
	AnalyticsTypeArray.Add(Type("CatalogRef.Warehouses"));
	AnalyticsTypeArray.Add(Type("CatalogRef.Counterparties"));
	
	TypeDescriptions = New Map;
	TypeDescriptions.Insert("Analytics", New TypeDescription(AnalyticsTypeArray));
	
	DataSource =
	"| Analytics           |
	||---------------------|
	|| Reliable counterparty |
	|| Wholesale warehouse       |";
	
	// Calling the tested scenario
	
	ResultTable = YAxUnit.TestData().LoadFromTemplate(
		DataSource,
		TypeDescriptions,
		ValueCache);
	
	// Checking the behavior and the results
	
	#If Server Then
		
	YAxUnit.ExpectThat(ResultTable)
		.HasType("ValueTable")
		.HasLength(2)
		.Property("[0].Analytics").HasType("CatalogRef.Counterparties").Equal(PreviouslyCreatedCounterparty)
		.Property("[1].Analytics").HasType("CatalogRef.Warehouses").Filled();
	
	#Else
	
	YAxUnit.ExpectThat(ResultTable)
		.HasType("Array")
		.HasLength(2)
		.Property("[0].Analytics").HasType("CatalogRef.Counterparties").Equal(PreviouslyCreatedCounterparty)
		.Property("[1].Analytics").HasType("CatalogRef.Warehouses").Filled();
	
	#EndIf
	
EndProcedure

#EndRegion
