// Tests of CommonModule.DataImportToolProceduresServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Data import and conversion")
		.AddTestSuite("Common module DataImportToolProceduresServer. Type descriptions")
			.AddServerTest("NumberType", "NumberType(). Non-negative, conversion of -5.126")
				.WithParameters(False, -5.13)
				.WithParameters(True, 0)
			.AddServerTest("StringType", "StringType(). Limits the length")
			.AddServerTest("DateType", "DateType(). Use time, conversion of a date with time")
				.WithParameters(False, '20240115')
				.WithParameters(True, '20240115103000')
			.AddServerTest("MultiTypeDescription", "MultiTypeDescription(). Accepts an array of types and one type")
			.AddServerTest("TypeDescriptionAutocreatableType", "TypeDescriptionAutocreatableType(). String of the description length or a reference")
		.AddTestSuite("Common module DataImportToolProceduresServer. CheckDateFormatForAttribute()")
			.AddServerTest("CheckDateFormatForAttribute", "CheckDateFormatForAttribute(). Text, format, date")
				.WithParameters("01/15/2024", "mmddyyyy_Slashed", '20240115')
				.WithParameters("01-15-2024", "mmddyyyy_Dashed", '20240115')
				.WithParameters("15.01.2024", "ddmmyyyy_Dotted", '20240115')
				.WithParameters("2024-01-15", "yyyymmdd_Dashed", '20240115')
				.WithParameters("01/15/24", "mmddyy_Slashed", '20240115')
				.WithParameters("01/15/99", "mmddyy_Slashed", '19990115')
				.WithParameters("1/5/24", "mdy_Slashed", '20240105')
				.WithParameters("1/5/2024", "", '20240105')
				.WithParameters("1/5/2024 10:30:00", "mdy_Slashed", '20240105')
			.AddServerTest("CheckDateFormatForAttribute_Wrong", "CheckDateFormatForAttribute(). Clears a value of another format")
				.WithParameters("2024-01-15", "mmddyyyy_Slashed")
				.WithParameters("13/45/2024", "mmddyyyy_Slashed")
				.WithParameters("01/15/24", "mmddyyyy_Slashed")
				.WithParameters("ABC", "mdy_Slashed")
				.WithParameters("", "mdy_Slashed")
			.AddServerTest("CheckDateFormatForAttribute_WrongShortYear", "CheckDateFormatForAttribute(). CURRENT BEHAVIOR: fails for a not existing date with a year of two digits")
		.AddTestSuite("Common module DataImportToolProceduresServer. Names and presentations")
			.AddServerTest("GetPrefixPostfixStructure", "GetPrefixPostfixStructure(). Attribute, prefix, postfix")
				.WithParameters("External_BillingAddressLine4", "Billing", "4")
				.WithParameters("External_ShippingCity", "Shipping", "")
				.WithParameters("External_BeginningBalanceDr", "", "Debit")
				.WithParameters("External_BeginningBalanceCr", "", "Credit")
				.WithParameters("External_OpenBalance", "", "OpenBalance")
				.WithParameters("External_Memo", "", "")
			.AddServerTest("GetCustomFieldKeyName", "GetCustomFieldKeyName(). Removes spaces, parentheses and slashes")
			.AddServerTest("BlankValuePresentation", "BlankValuePresentation(). Zero for a number, text for other types")
			.AddServerTest("GetMissingValueByCodeError", "GetMissingValueByCodeError(). Line number, text")
				.WithParameters(0, "Cannot find Company value by code: A1.")
				.WithParameters(3, "Line #3: Cannot find Company value by code: A1.")
			.AddServerTest("GetMissingValueByCodeError_Synonym", "GetMissingValueByCodeError(). Uses the synonym or the name of the attribute")
			.AddServerTest("FillDateFormatList", "FillDateFormatList(). Replaces the content of the list")
		.AddTestSuite("Common module DataImportToolProceduresServer. Data")
			.AddServerTest("GetInvertedNameMapping_CID", "GetInvertedNameMapping_CID(). Swaps keys and values")
			.AddServerTest("CutSourceFileExtraRows", "CutSourceFileExtraRows(). Rows of the file, rows left")
				.WithParameters("A,B,,", "A,B")
				.WithParameters("A,B,", "A,B")
				.WithParameters("A,B", "A,B")
				.WithParameters("A,,,", "A,")
				.WithParameters("A,,B", "A,B")
				.WithParameters(",A,B", ",A,B")
			.AddServerTest("CutSourceFileExtraRows_OneRow", "CutSourceFileExtraRows(). CURRENT BEHAVIOR: fails for a file of one row")
			.AddServerTest("ObjectRefFieldExists", "ObjectRefFieldExists(). Searches attributes of the object and of a tabular section")
	;

EndProcedure

#Region Typedescriptions

Procedure NumberType(NonNegative, ExpectedValue) Export

	Result = DataImportToolProceduresServer.NumberType(10, 2, NonNegative);

	YAxUnit.ExpectThat(Result.NumberQualifiers.Digits).Equal(10);
	YAxUnit.ExpectThat(Result.NumberQualifiers.FractionDigits).Equal(2);
	YAxUnit.ExpectThat(Result.AdjustValue(-5.126)).Equal(ExpectedValue);

EndProcedure

Procedure StringType() Export

	YAxUnit.ExpectThat(DataImportToolProceduresServer.StringType(3).AdjustValue("ABCDE")).Equal("ABC");
	YAxUnit.ExpectThat(DataImportToolProceduresServer.StringType().AdjustValue("ABCDE")).Equal("ABCDE");

EndProcedure

Procedure DateType(UseTime, ExpectedDate) Export

	YAxUnit.ExpectThat(DataImportToolProceduresServer.DateType(UseTime).AdjustValue('20240115103000')).Equal(ExpectedDate);

EndProcedure

Procedure MultiTypeDescription() Export

	Types = New Array;
	Types.Add(Type("String"));
	Types.Add(Type("Number"));

	Result = DataImportToolProceduresServer.MultiTypeDescription(Types, 50, 15, 3);
	YAxUnit.ExpectThat(Result.Types().Count()).Equal(2);
	YAxUnit.ExpectThat(Result.StringQualifiers.Length).Equal(50);
	YAxUnit.ExpectThat(Result.NumberQualifiers.FractionDigits).Equal(3);

	Result = DataImportToolProceduresServer.MultiTypeDescription(Type("Date"), , , , , False);
	YAxUnit.ExpectThat(Result.Types().Count()).Equal(1);
	YAxUnit.ExpectThat(Result.ContainsType(Type("Date"))).IsTrue();

EndProcedure

Procedure TypeDescriptionAutocreatableType() Export

	Result = DataImportToolProceduresServer.TypeDescriptionAutocreatableType("Companies");

	YAxUnit.ExpectThat(Result.ContainsType(Type("CatalogRef.Companies"))).IsTrue();
	YAxUnit.ExpectThat(Result.StringQualifiers.Length).Equal(Metadata.Catalogs.Companies.DescriptionLength);

EndProcedure

#EndRegion

#Region CheckDateFormatForAttribute

Procedure CheckDateFormatForAttribute(Text, DateFormat, ExpectedDate) Export

	Value = Text;

	DataImportToolProceduresServer.CheckDateFormatForAttribute(Value, DateFormat, "");

	YAxUnit.ExpectThat(Value).Equal(ExpectedDate);

EndProcedure

Procedure CheckDateFormatForAttribute_Wrong(Text, DateFormat) Export

	Value = Text;

	DataImportToolProceduresServer.CheckDateFormatForAttribute(Value, DateFormat, "");

	YAxUnit.ExpectThat(Value).Equal("");

EndProcedure

// For a year of four digits Date() is called in a Try block, for a year of two digits it is not.
Procedure CheckDateFormatForAttribute_WrongShortYear() Export

	YAxUnit.ExpectThat(DataImportToolProceduresServer)
		.Method("CheckDateFormatForAttribute")
		.Parameter("13/45/24").Parameter("mmddyy_Slashed").Parameter("")
		.ThrowsException("Date");

EndProcedure

#EndRegion

#Region Namesandpresentations

Procedure GetPrefixPostfixStructure(AttributeName, ExpectedPrefix, ExpectedPostfix) Export

	OpeningBalanceFields = New ValueList;
	OpeningBalanceFields.Add("OpenBalance");

	Result = DataImportToolProceduresServer.GetPrefixPostfixStructure(AttributeName, OpeningBalanceFields);

	YAxUnit.ExpectThat(Result.SynonymPrefix).Equal(ExpectedPrefix);
	YAxUnit.ExpectThat(Result.SynonymPostfix).Equal(ExpectedPostfix);

EndProcedure

Procedure GetCustomFieldKeyName() Export

	YAxUnit.ExpectThat(DataImportToolProceduresServer.GetCustomFieldKeyName("Net weight (kg/lb)")).Equal("CF_Netweightkglb");

EndProcedure

Procedure BlankValuePresentation() Export

	YAxUnit.ExpectThat(DataImportToolProceduresServer.BlankValuePresentation("Number")).Equal(0);
	YAxUnit.ExpectThat(DataImportToolProceduresServer.BlankValuePresentation()).Equal("< Empty >");

EndProcedure

Procedure GetMissingValueByCodeError(LineNo, ExpectedText) Export

	YAxUnit.ExpectThat(DataImportToolProceduresServer.GetMissingValueByCodeError("Company", "A1", LineNo)).Equal(ExpectedText);

EndProcedure

Procedure GetMissingValueByCodeError_Synonym() Export

	Result = DataImportToolProceduresServer.GetMissingValueByCodeError(New Structure("Name, Synonym", "PriceLevel", "Price level"), "A1");
	YAxUnit.ExpectThat(StrFind(Result, "Price level") > 0).IsTrue();

	Result = DataImportToolProceduresServer.GetMissingValueByCodeError(New Structure("Name, Synonym", "PriceLevel", ""), "A1");
	YAxUnit.ExpectThat(StrFind(Result, "PriceLevel") > 0).IsTrue();

EndProcedure

Procedure FillDateFormatList() Export

	List = New ValueList;
	List.Add("Old");

	DataImportToolProceduresServer.FillDateFormatList(List);

	YAxUnit.ExpectThat(List.Count()).Equal(13);
	YAxUnit.ExpectThat(List.FindByValue("Old") = Undefined).IsTrue();
	YAxUnit.ExpectThat(List.FindByValue("mdy_Slashed") = Undefined).IsFalse();

EndProcedure

#EndRegion

#Region Data

Procedure GetInvertedNameMapping_CID() Export

	Map = New Map;
	Map.Insert("Name", "Description");

	Result = DataImportToolProceduresServer.GetInvertedNameMapping_CID(Map);

	YAxUnit.ExpectThat(Result.Count()).Equal(1);
	YAxUnit.ExpectThat(Result["Description"]).Equal("Name");

EndProcedure

Procedure CutSourceFileExtraRows(Values, ExpectedValues) Export

	Table = NewSourceTable(Values);

	DataImportToolProceduresServer.CutSourceFileExtraRows(Table);

	YAxUnit.ExpectThat(StrConcat(Table.UnloadColumn("Value"), ",")).Equal(ExpectedValues);

EndProcedure

// The method always checks the last two rows.
Procedure CutSourceFileExtraRows_OneRow() Export

	YAxUnit.ExpectThat(DataImportToolProceduresServer)
		.Method("CutSourceFileExtraRows").Parameter(NewSourceTable("A"))
		.ThrowsException("Index");

EndProcedure

Procedure ObjectRefFieldExists() Export

	Object = Metadata.Documents.SalesInvoice;

	YAxUnit.ExpectThat(DataImportToolProceduresServer.ObjectRefFieldExists(Object, "Company")).IsTrue();
	YAxUnit.ExpectThat(DataImportToolProceduresServer.ObjectRefFieldExists(Object, "Missing")).IsFalse();
	YAxUnit.ExpectThat(DataImportToolProceduresServer.ObjectRefFieldExists(Object, "Product", "LineItems")).IsTrue();
	YAxUnit.ExpectThat(DataImportToolProceduresServer.ObjectRefFieldExists(Object, "Missing", "LineItems")).IsFalse();

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewSourceTable(Values)

	Result = New ValueTable;
	Result.Columns.Add("RowNumber");
	Result.Columns.Add("Value");
	RowNumber = 0;
	For Each Value In StrSplit(Values, ",") Do
		RowNumber = RowNumber + 1;
		Row = Result.Add();
		Row.RowNumber = RowNumber;
		Row.Value     = Value;
	EndDo;

	Return Result;

EndFunction

#EndRegion
