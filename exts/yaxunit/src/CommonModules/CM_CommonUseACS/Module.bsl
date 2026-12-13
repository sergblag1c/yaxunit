// Tests of CommonModule.CommonUseACS

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Common utilities")
		.AddTestSuite("Common module CommonUseACS. Phone numbers and amounts")
			.AddServerTest("FormatPhoneNumber", "FormatPhoneNumber(). Number, formatted number")
				.WithParameters("1234567890", "123-456-7890")
				.WithParameters("+11234567890", "+1 123-456-7890")
				.WithParameters("5551234", "555-1234")
				.WithParameters("", "")
				.WithParameters("none", "none")
			.AddServerTest("StripeAmounts", "StripeAmount() and CurrencyAmountFromStripeAmount(). Currency, amount, Stripe amount")
				.WithParameters("USD", 10.25, 1025)
				.WithParameters("usd", 10.25, 1025)
				.WithParameters("JPY", 500, 500)
			.AddServerTest("DistributeAmountProportionallyCoefficients", "DistributeAmountProportionallyCoefficients(). The rounding difference goes to the greatest coefficient")
			.AddServerTest("DistributeAmountProportionallyCoefficients_Nothing", "DistributeAmountProportionallyCoefficients(). Undefined without an amount or coefficients")
		.AddTestSuite("Common module CommonUseACS. Collections")
			.AddServerTest("FillArrayWithUniqueValues", "FillArrayWithUniqueValues(). Adds only new values")
			.AddServerTest("DeleteAttributesNotToCheckFromArray", "DeleteAttributesNotToCheckFromArray(). Deletes the listed names")
			.AddServerTest("ValueTableConversion", "ValueTableToArray() and ValueTableRowToStructure(). Keep the values of columns")
			.AddServerTest("StructureKeys", "GetStructureKeysAsString() and StructureKeysToString(). Join the keys")
			.AddServerTest("UnloadColumn", "UnloadColumn(). Unique values only, result")
				.WithParameters(False, "A,B,A")
				.WithParameters(True, "A,B")
			.AddServerTest("IdenticalCollections", "IdenticalCollections(). Rows of two tables, compare the order, result")
				.WithParameters("A,1;B,2", "A,1;B,2", True, True)
				.WithParameters("A,1;B,2", "B,2;A,1", False, True)
				.WithParameters("A,1;B,2", "B,2;A,1", True, False)
				.WithParameters("A,1;A,1", "A,1", False, False)
				.WithParameters("A,1", "A,1;B,2", False, False)
				.WithParameters("A,1", "A,2", False, False)
			.AddServerTest("IdenticalCollections_Columns", "IdenticalCollections(). Compares only the specified columns")
			.AddServerTest("TypeDescriptions", "TypeDescriptionConsistOfType() and TypeDescriptionContainsType(). Types, result for a string")
				.WithParameters("String", True)
				.WithParameters("String,Number", False)
				.WithParameters("Number", False)
		.AddTestSuite("Common module CommonUseACS. CSV")
			.AddServerTest("CSV_GetValueTable", "CSV_GetValueTable(). Reads quoted values, skips empty lines")
			.AddServerTest("CSV_GetValueTable_ShortRow", "CSV_GetValueTable(). CURRENT BEHAVIOR: fails when a row has fewer values than the first one")
			.AddServerTest("CSV_GetNumber", "CSV_GetNumber(). Text, number")
				.WithParameters("1,234.50", 1234.5)
				.WithParameters("$ 15", 15)
				.WithParameters("-15.5", -15.5)
				.WithParameters("(15)", -15)
				.WithParameters("", 0)
				.WithParameters("1.2.3", 0)
			.AddServerTest("CSV_GetYear", "CSV_GetYear(). Year, result")
				.WithParameters("24", "2024")
				.WithParameters("50", "2050")
				.WithParameters("51", "1951")
				.WithParameters("5", "2005")
				.WithParameters("2024", "2024")
			.AddServerTest("CSV_ChangeValue", "CSV_ChangeValue(). Removes outer quotation marks")
		.AddTestSuite("Common module CommonUseACS. Strings and XML")
			.AddServerTest("XMLConversion", "ValueToXMLString() and ValueFromXMLString(). Restore the value")
			.AddServerTest("ControlSumInString", "ControlSumInString(). MD5 of a string without spaces")
			.AddServerTest("GenerateSearchQueryString", "GenerateSearchQueryString(). Escapes the special characters")
			.AddServerTest("GetCorrectFileName", "GetCorrectFileName(). Replaces prohibited characters with spaces")
	;

EndProcedure

#Region Phonenumbersandamounts

Procedure FormatPhoneNumber(PhoneNumber, ExpectedNumber) Export

	YAxUnit.ExpectThat(CommonUseACS.FormatPhoneNumber(PhoneNumber)).Equal(ExpectedNumber);

EndProcedure

Procedure StripeAmounts(CurrencyCode, Amount, ExpectedStripeAmount) Export

	YAxUnit.ExpectThat(CommonUseACS.StripeAmount(Amount, CurrencyCode)).Equal(ExpectedStripeAmount);
	YAxUnit.ExpectThat(CommonUseACS.CurrencyAmountFromStripeAmount(ExpectedStripeAmount, CurrencyCode)).Equal(Amount);

EndProcedure

Procedure DistributeAmountProportionallyCoefficients() Export

	Coefficients = New Array;
	Coefficients.Add(1);
	Coefficients.Add(1);
	Coefficients.Add(1.1);

	Result = CommonUseACS.DistributeAmountProportionallyCoefficients(10, Coefficients);

	YAxUnit.ExpectThat(Result[0]).Equal(3.23);
	YAxUnit.ExpectThat(Result[1]).Equal(3.23);
	YAxUnit.ExpectThat(Result[2]).Equal(3.54);

EndProcedure

Procedure DistributeAmountProportionallyCoefficients_Nothing() Export

	Zeros = New Array;
	Zeros.Add(0);

	YAxUnit.ExpectThat(CommonUseACS.DistributeAmountProportionallyCoefficients(10, New Array)).IsUndefined();
	YAxUnit.ExpectThat(CommonUseACS.DistributeAmountProportionallyCoefficients(10, Zeros)).IsUndefined();
	YAxUnit.ExpectThat(CommonUseACS.DistributeAmountProportionallyCoefficients(0, Zeros)).IsUndefined();

EndProcedure

#EndRegion

#Region Collections

Procedure FillArrayWithUniqueValues() Export

	Target = StrSplit("A,B", ",");

	CommonUseACS.FillArrayWithUniqueValues(Target, StrSplit("B,C,C", ","));

	YAxUnit.ExpectThat(StrConcat(Target, ",")).Equal("A,B,C");

EndProcedure

Procedure DeleteAttributesNotToCheckFromArray() Export

	Names = StrSplit("A,B,C", ",");

	CommonUseACS.DeleteAttributesNotToCheckFromArray(Names, StrSplit("B,Z", ","));

	YAxUnit.ExpectThat(StrConcat(Names, ",")).Equal("A,C");

EndProcedure

Procedure ValueTableConversion() Export

	Table = NewTable("A,1;B,2");

	Array = CommonUseACS.ValueTableToArray(Table);

	YAxUnit.ExpectThat(Array.Count()).Equal(2);
	YAxUnit.ExpectThat(Array[1]).Property("Code").Equal("B").Property("Quantity").Equal("2");
	YAxUnit.ExpectThat(CommonUseACS.ValueTableRowToStructure(Table[0])).Property("Code").Equal("A").Property("Quantity").Equal("1");

EndProcedure

Procedure StructureKeys() Export

	Structure = New Structure("First, Second", 1, 2);

	YAxUnit.ExpectThat(CommonUseACS.GetStructureKeysAsString(Structure)).Equal("First,Second");
	YAxUnit.ExpectThat(CommonUseACS.StructureKeysToString(Structure, "; ")).Equal("First; Second");

EndProcedure

Procedure UnloadColumn(UniqueValuesOnly, ExpectedValues) Export

	Result = CommonUseACS.UnloadColumn(NewTable("A,1;B,2;A,3"), "Code", UniqueValuesOnly);

	YAxUnit.ExpectThat(StrConcat(Result, ",")).Equal(ExpectedValues);

EndProcedure

Procedure IdenticalCollections(Rows1, Rows2, IncludingOrder, ExpectedResult) Export

	Result = CommonUseACS.IdenticalCollections(NewTable(Rows1), NewTable(Rows2), , , IncludingOrder);

	YAxUnit.ExpectThat(Result).Equal(ExpectedResult);

EndProcedure

Procedure IdenticalCollections_Columns() Export

	Table1 = NewTable("A,1");
	Table2 = NewTable("A,2");

	YAxUnit.ExpectThat(CommonUseACS.IdenticalCollections(Table1, Table2, "Code")).IsTrue();
	YAxUnit.ExpectThat(CommonUseACS.IdenticalCollections(Table1, Table2, , "Quantity")).IsTrue();

EndProcedure

Procedure TypeDescriptions(TypeNames, ExpectedResult) Export

	Description = New TypeDescription(TypeNames);

	YAxUnit.ExpectThat(CommonUseACS.TypeDescriptionConsistOfType(Description, Type("String"))).Equal(ExpectedResult);
	YAxUnit.ExpectThat(CommonUseACS.TypeDescriptionContainsType(Description, Type("String"))).Equal(ExpectedResult);

EndProcedure

#EndRegion

#Region CSV

Procedure CSV_GetValueTable() Export

	Text = "Name,Note" + Chars.LF + """Smith, John"",""Say """"hi""""""" + Chars.LF + Chars.LF + "Mary,";

	Result = CommonUseACS.CSV_GetValueTable(Text, ",");

	YAxUnit.ExpectThat(Result.Count()).Equal(3);
	YAxUnit.ExpectThat(Result.Columns.Count()).Equal(2);
	YAxUnit.ExpectThat(Result[0]._1).Equal("Name");
	YAxUnit.ExpectThat(Result[1]._1).Equal("Smith, John");
	YAxUnit.ExpectThat(Result[1]._2).Equal("Say ""hi""");
	YAxUnit.ExpectThat(Result[2]._2).Equal("");

EndProcedure

// The number of columns is taken from the first row, and a shorter row is read past its end.
Procedure CSV_GetValueTable_ShortRow() Export

	YAxUnit.ExpectThat(CommonUseACS)
		.Method("CSV_GetValueTable").Parameter("A,B" + Chars.LF + "C" + Chars.LF).Parameter(",")
		.ThrowsException("Index");

EndProcedure

Procedure CSV_GetNumber(Text, ExpectedNumber) Export

	YAxUnit.ExpectThat(CommonUseACS.CSV_GetNumber(Text)).Equal(ExpectedNumber);

EndProcedure

Procedure CSV_GetYear(Year, ExpectedYear) Export

	YAxUnit.ExpectThat(CommonUseACS.CSV_GetYear(Year)).Equal(ExpectedYear);

EndProcedure

Procedure CSV_ChangeValue() Export

	Value = """a""""b""";

	YAxUnit.ExpectThat(CommonUseACS.CSV_ChangeValue(Value)).Equal("a""b");

EndProcedure

#EndRegion

#Region StringsandXML

Procedure XMLConversion() Export

	Source = New Structure("Number, Text", 5, "A & B");

	Result = CommonUseACS.ValueFromXMLString(CommonUseACS.ValueToXMLString(Source));

	YAxUnit.ExpectThat(Result).Property("Number").Equal(5).Property("Text").Equal("A & B");

EndProcedure

Procedure ControlSumInString() Export

	YAxUnit.ExpectThat(CommonUseACS.ControlSumInString("abc")).Equal("900150983CD24FB0D6963F7D28E17F72");

EndProcedure

Procedure GenerateSearchQueryString() Export

	YAxUnit.ExpectThat(CommonUseACS.GenerateSearchQueryString("10%_a[b-c~")).Equal("10~%~_a~[b~-c~~");

EndProcedure

Procedure GetCorrectFileName() Export

	YAxUnit.ExpectThat(CommonUseACS.GetCorrectFileName("a/b:c.txt")).Equal("a b c txt");

EndProcedure

#EndRegion

#EndRegion

#Region Private

// Rows are separated with a semicolon, the code and the quantity with a comma.
Function NewTable(Rows)

	Result = New ValueTable;
	Result.Columns.Add("Code");
	Result.Columns.Add("Quantity");
	For Each RowText In StrSplit(Rows, ";") Do
		Values = StrSplit(RowText, ",");
		Row = Result.Add();
		Row.Code     = Values[0];
		Row.Quantity = Values[1];
	EndDo;

	Return Result;

EndFunction

#EndRegion
