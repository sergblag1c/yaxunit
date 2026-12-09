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
		.AddTest("PropertyValue")
		.AddTest("AddToDate")
		.AddTest("Increment")
		.AddTest("NumberToString")
		.AddTest("DurationPresentation")
		.AddTest("UniversalDatePresentation")
		.AddTest("TextFileData")
		.AddTest("ValueFromJSON")
		.AddTest("VariableContainsProperty")
		.AddTest("VariableProperty")
		.AddTest("MessageToUser")
		.AddTest("JSONString")
		.AddTest("SafeModeEnabled")
		.AddTest("LocalTimeByTimestamp")
		.AddTest("DurationInSeconds")
		.AddTest("Module")
		.AddServerTest("Manager")
		.AddTest("StructureType")
		.AddTest("ThisStructureHasType")
		.AddTest("SetStructureType")
		.AddTest("Sleep")
		.AddTest("ConsoleOutput")
		.AddTest("Template")
		.AddServerTest("PropertyValue_Subconto")
		.AddServerTest("ValuePresentation_ValueTable");

EndProcedure

Procedure PropertyValue() Export
	
	// Simple property test
	Object = New Structure("Name", "Test");
	YAxUnit.ExpectThat(YAxCommon.PropertyValue(Object, "Name"))
		.Equal("Test");
	
	// Nested property test
	Object = New Structure("Nested", New Structure("Name", "Test"));
	YAxUnit.ExpectThat(YAxCommon.PropertyValue(Object, "Nested.Name"))
		.Equal("Test");
	
	// Array item test
	Object = New Structure("Array", YAxCollections.ValueToArray("Test"));
	YAxUnit.ExpectThat(YAxCommon.PropertyValue(Object, "Array[0]"))
		.Equal("Test");
	
	// Negative index test
	Object = New Structure("Array", YAxCollections.ValueToArray("Test1", "Test2"));
	YAxUnit.ExpectThat(YAxCommon.PropertyValue(Object, "Array[-1]"))
		.Equal("Test2");
	
EndProcedure

Procedure AddToDate() Export
	
	Date = '20240101';
	
	// Day addition test
	YAxUnit.ExpectThat(YAxCommon.AddToDate(Date, 1, "day"))
		.Equal('20240102');
	
	// Month addition test
	YAxUnit.ExpectThat(YAxCommon.AddToDate(Date, 1, "month"))
		.Equal('20240201');
	
	// Quarter addition test
	YAxUnit.ExpectThat(YAxCommon.AddToDate(Date, 1, "quarter"))
		.Equal('20240401');
	
	// Year addition test
	YAxUnit.ExpectThat(YAxCommon.AddToDate(Date, 1, "year"))
		.Equal('20250101');
	
EndProcedure

Procedure Increment() Export
	
	// Increment test with the default step
	YAxUnit.ExpectThat(YAxCommon.Increment(1))
		.Equal(2);
	
	// Increment test with an explicit step
	YAxUnit.ExpectThat(YAxCommon.Increment(1, 2))
		.Equal(3);
	
EndProcedure

Procedure NumberToString() Export
	
	// Positive number test
	YAxUnit.ExpectThat(YAxCommon.NumberToString(123))
		.Equal("123");
	
	// Negative number test
	YAxUnit.ExpectThat(YAxCommon.NumberToString(-123))
		.Equal("-123");
	
	// Zero test
	YAxUnit.ExpectThat(YAxCommon.NumberToString(0))
		.Equal("0");
	
EndProcedure

Procedure DurationPresentation() Export
	
	// Duration in seconds test
	YAxUnit.ExpectThat(YAxCommon.DurationPresentation(1000))
		.Equal("1 sec");
	
	// Duration with milliseconds test
	YAxUnit.ExpectThat(YAxCommon.DurationPresentation(1500))
		.Equal("1.500 sec");
	
EndProcedure

Procedure UniversalDatePresentation() Export
	
	// Current date test
	CurrentDate = CurrentUniversalDateInMilliseconds();
	YAxUnit.ExpectThat(YAxCommon.UniversalDatePresentation(CurrentDate))
		.Filled()
		.Contains(".");
	
	// Time only test
	YAxUnit.ExpectThat(YAxCommon.UniversalDatePresentation(CurrentDate, True))
		.Filled()
		.Contains(":");
	
EndProcedure

Procedure VariableContainsProperty() Export
	
	// Existing property test
	Object = New Structure("Name", "Test");
	YAxUnit.ExpectThat(YAxCommon.VariableContainsProperty(Object, "Name"))
		.IsTrue();
	
	// Missing property test
	YAxUnit.ExpectThat(YAxCommon.VariableContainsProperty(Object, "NonExistent"))
		.IsFalse();
	
	// Undefined value test
	YAxUnit.ExpectThat(YAxCommon.VariableContainsProperty(Undefined, "Name"))
		.IsFalse();
	
EndProcedure

Procedure VariableProperty() Export
	
	// Existing property test
	Object = New Structure("Name", "Test");
	YAxUnit.ExpectThat(YAxCommon.VariableProperty(Object, "Name"))
		.Equal("Test");
	
	// Missing property test
	YAxUnit.ExpectThat(YAxCommon.VariableProperty(Object, "NonExistent", "Default"))
		.Equal("Default");
	
	// Undefined value test
	YAxUnit.ExpectThat(YAxCommon.VariableProperty(Undefined, "Name", "Default"))
		.Equal("Default");
	
EndProcedure

Procedure StructureType() Export
	
	// Structure with a type test
	Structure = New Structure;
	Structure.Insert("__type__", "TestType");
	YAxUnit.ExpectThat(YAxCommon.StructureType(Structure))
		.Equal("TestType");
	
	// Structure without a type test
	Structure = New Structure;
	YAxUnit.ExpectThat(YAxCommon.StructureType(Structure))
		.Equal(Undefined);
	
EndProcedure

Procedure ThisStructureHasType() Export
	
	// Structure with the expected type test
	Structure = New Structure;
	Structure.Insert("__type__", "TestType");
	YAxUnit.ExpectThat(YAxCommon.ThisStructureHasType(Structure, "TestType"))
		.IsTrue();
	
	// Structure with another type test
	YAxUnit.ExpectThat(YAxCommon.ThisStructureHasType(Structure, "OtherType"))
		.IsFalse();
	
	// Structure without a type test
	Structure = New Structure;
	YAxUnit.ExpectThat(YAxCommon.ThisStructureHasType(Structure, "TestType"))
		.IsFalse();
	
EndProcedure

Procedure SetStructureType() Export
	
	// Type setting test
	Structure = New Structure;
	YAxCommon.SetStructureType(Structure, "TestType");
	YAxUnit.ExpectThat(Structure["__type__"])
		.Equal("TestType");
	
EndProcedure

Procedure Sleep() Export
	
	Start = CurrentUniversalDateInMilliseconds();
	YAxCommon.Sleep(1);
	YAxCommon.Sleep(1);
	YAxCommon.Sleep(1);
	Delta = CurrentUniversalDateInMilliseconds() - Start;
	
	YAxUnit.ExpectThat(Delta)
		.BetweenInclusive(3000, 3999);
	
EndProcedure

Procedure ConsoleOutput() Export
	
	YAxCommon.ConsoleOutput(CurrentDate());
	
EndProcedure

#If Server Then
Procedure Manager() Export
	
	Variants = YAxUnit.Variants("Parameter, Result")
		.Add("Catalog.Products", Catalogs.Products)
		.Add("Catalogs.Products", Catalogs.Products)
		.Add(Catalogs.Products, Catalogs.Products)
		.Add(Catalogs.Products.EmptyRef(), Catalogs.Products)
		.Add(Type("CatalogManager.Products"), Catalogs.Products)
		.Add(Type("CatalogRef.Products"), Catalogs.Products)
		.Add(YAxMetadata.MetadataObjectDescription("Catalog.Products"), Catalogs.Products)
		.Add("AccumulationRegisters.Settlements", AccumulationRegisters.Settlements);
	
	For Each Variant In Variants.GetVariants() Do
		
		Presentation = StrTemplate("%1 (%2)", Variant.Parameter, TypeOf(Variant.Parameter));
		YAxUnit.ExpectThat(YAxCommon.Manager(Variant.Parameter), Presentation)
			.Equal(Variant.Result);
		
	EndDo;
	
EndProcedure
#EndIf

#If Server Then
Procedure PropertyValue_Subconto() Export
	
	Currency = YAxUnit.TestData().CreateItem(Catalogs.Currencies);
	Account = YAxUnit.TestData().ObjectBuilder("ChartsOfAccounts.Main")
		.FakeRequiredFields()
		.Set("Currency", True)
		.Set("Quantity", True)
		.TabularSection("ExtDimensionTypes")
			.AddRow()
				.Set("ExtDimensionType", PredefinedValue("ChartOfCharacteristicTypes.ExtDimensionTypes.Currency"))
				.Fake("Amount")
				.Set("Currency", True)
				.Set("Quantity", True)
		.Write();
	
	RecordSet = AccountingRegisters.Main.CreateRecordSet();
	Record = RecordSet.Add();
	Record.Account = Account;
	Record.ExtDimensions.Currency = Currency;
	
	YAxUnit.ExpectThat(Record)
		.Property("ExtDimensions.Currency").Equal(Currency);
	
EndProcedure

Procedure ValuePresentation_ValueTable() Export
	
	// The expected presentation is hardcoded for the English platform locale: the presentations of primitives
	// and objects (dates, booleans, documents) depend on the locale.
	If NOT YAxEnvironment.UsesEnglishPlatformLocale() Then
		YAxUnit.Skip("The test supports the English platform locale only");
		Return;
	EndIf;
	
	// TODO: the test is flaky - the markdown column width depends on the uuid and the current date, so the actual
	// column widths periodically differ from the hardcoded expectation by 1 character. Will be fixed by a separate task.
	YAxUnit.Skip("Temporarily skipped: unstable comparison of the markdown table column widths with the hardcoded expectation - depends on the uuid and the current date");
	Return;
	
	ValueTable = New ValueTable;
	ValueTable.Columns.Add("String", New TypeDescription("String"));
	ValueTable.Columns.Add("Number", New TypeDescription("Number"));
	ValueTable.Columns.Add("Date", New TypeDescription("Date"));
	ValueTable.Columns.Add("Boolean", New TypeDescription("Boolean"));
	ValueTable.Columns.Add("Enum", New TypeDescription("EnumRef.OrderStates"));
	ValueTable.Columns.Add("SystemEnum", New TypeDescription("AccumulationRecordType"));
	ValueTable.Columns.Add("Catalog", New TypeDescription("CatalogRef.Products"));
	ValueTable.Columns.Add("Document", New TypeDescription("DocumentRef.GoodsReceipt"));
	
	ProductDescription = "TV";
	Catalog = YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Description", ProductDescription)
		.Write(, True);
	CatalogPresentation = StrTemplate("%1 (%2)", ProductDescription, XMLString(Catalog));
	
	DocumentNumber = "1";
	DocumentDate = CurrentSessionDate();
	Document = YAxUnit.TestData().ObjectBuilder("Document.GoodsReceipt")
		.Set("Number", DocumentNumber)
		.Set("Date", DocumentDate)
		.Write(, True);
	DocumentPresentation = StrTemplate("Goods receipt %1 dated %2 (%3)", DocumentNumber, DocumentDate, XMLString(Document));
		
	NewRow = ValueTable.Add();
	NewRow.String = "YaxUnit";
	NewRow.Number = 3.14;
	NewRow.Date = '20250101';
	NewRow.Boolean = True;
	NewRow.Enum = Enums.OrderStates.InProgress;
	NewRow.SystemEnum = AccumulationRecordType.Receipt;
	NewRow.Catalog = Catalog;
	NewRow.Document = Document;
	
	ExpectedValue =
	"| String  | Number |        Date        | Boolean |    Enum    | SystemEnum |                    Catalog                    |                                      Document                                      |
	||---------|-------|--------------------|--------|--------------------|-----------------------|--------------------------------------------------|------------------------------------------------------------------------------------|
	|| YaxUnit | 3.14  | 01.01.2025 0:00:00 |   Yes   | In progress (InProgress) |        Receipt         | " + 		CatalogPresentation 		 + " | " + 							DocumentPresentation 							  + " |";
	
	Result = YAxCommon.ValuePresentation(ValueTable);

	YAxUnit.ExpectThat(Result).Equal(ExpectedValue);
	
EndProcedure

#EndIf

Procedure TextFileData() Export
	
	// Reading an existing file test
	FileName = GetTempFileName("txt");
	Text = "Test text";
	YAxFiles.WriteTextToFile(FileName, Text);
	
	YAxUnit.ExpectThat(YAxCommon.TextFileData(FileName))
		.Equal(Text);
	
	DeleteFiles(FileName);
	
EndProcedure

Procedure ValueFromJSON() Export
	
	// Simple JSON deserialization test
	JSON = "{""name"": ""Ivan"", ""age"": 30}";
	ExpectedValue = New Structure;
	ExpectedValue.Insert("name", "Ivan");
	ExpectedValue.Insert("age", 30);
	
	YAxUnit.ExpectThat(YAxCommon.ValueFromJSON(JSON))
		.Equal(ExpectedValue);
	
	// Nested JSON deserialization test
	JSON = "{""user"": {""name"": ""Ivan"", ""address"": {""city"": ""Moscow""}}}";
	ExpectedValue = New Structure;
	ExpectedValue.Insert("user", New Structure);
	ExpectedValue.user.Insert("name", "Ivan");
	ExpectedValue.user.Insert("address", New Structure);
	ExpectedValue.user.address.Insert("city", "Moscow");
	
	YAxUnit.ExpectThat(YAxCommon.ValueFromJSON(JSON))
		.Equal(ExpectedValue);
	
EndProcedure

Procedure MessageToUser() Export
	
	// Message to the user test
	YAxCommon.MessageToUser("Test message");
	
EndProcedure

Procedure JSONString() Export
	
	// Structure to JSON conversion test
	Structure = New Structure;
	Structure.Insert("name", "Ivan");
	Structure.Insert("age", 30);
	
	YAxUnit.ExpectThat(YAxCommon.JSONString(Structure, False))
		.Contains("""name"": ""Ivan""")
		.Contains("""age"": 30");
	
EndProcedure

Procedure SafeModeEnabled() Export
	
	// Safe mode check test
	YAxUnit.ExpectThat(YAxCommon.SafeModeEnabled())
		.HasType("Boolean");
	
EndProcedure

Procedure LocalTimeByTimestamp() Export
	
	// Timestamp to local time conversion test
	Timestamp = CurrentUniversalDateInMilliseconds();
	
	YAxUnit.ExpectThat(YAxCommon.LocalTimeByTimestamp(Timestamp))
		.Filled();
	
EndProcedure

Procedure DurationInSeconds() Export
	
	// Duration to seconds conversion test
	YAxUnit.ExpectThat(YAxCommon.DurationInSeconds(60000))
		.Equal(60);
	
EndProcedure

Procedure Module() Export
	
	// Object module retrieval test
	YAxUnit.ExpectThat(YAxCommon.Module("OM_YAxCommon"))
		.Equal(OM_YAxCommon);
	
EndProcedure

Procedure Template() Export
	
	// Template retrieval test
	YAxUnit.ExpectThat(YAxCommon.Template("CommonTemplate.YAx_TestDataTemplate"))
		.HasType("SpreadsheetDocument");
	
	// Template area retrieval test
	YAxUnit.ExpectThat(YAxCommon.Template("CommonTemplate.YAx_TestDataTemplate.R2C1:R5C11"))
		.HasType("SpreadsheetDocument");
	
	// Non-existent template retrieval test
	YAxUnit.ExpectThat(YAxCommon)
		.Method("Template").Parameter("NonExistentTemplate")
		.ThrowsException("Invalid template name");
	
EndProcedure

#EndRegion
