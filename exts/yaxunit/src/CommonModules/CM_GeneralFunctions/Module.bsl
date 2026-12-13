// Tests of CommonModule.GeneralFunctions

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Common utilities")
		.AddTestSuite("Common module GeneralFunctions. Numbers and strings")
			.AddServerTest("Increment", "Increment(). Number, next number")
				.WithParameters("0009", "0010")
				.WithParameters("INV-015-A", "INV-016-A")
				.WithParameters("999", "1000")
				.WithParameters("1999", "2000")
				.WithParameters("ABC", "")
			.AddServerTest("EncodeToPercentStr", "EncodeToPercentStr(). Text, characters not to encode, result")
				.WithParameters("a b&c", "", "a%20b%26c")
				.WithParameters("a b&c", "&", "a%20b&c")
				.WithParameters("A-_.~9", "", "A-_.~9")
			.AddServerTest("EncodeToPercentStr_UTF8", "EncodeToPercentStr(). Encodes a character outside ASCII as UTF-8")
			.AddServerTest("EncodeToPercentStr_ExcludeCharacters", "EncodeToPercentStr(). CURRENT BEHAVIOR: ignores the characters to exclude")
			.AddServerTest("RandomString", "RandomString(). Letters and digits of the requested length")
			.AddServerTest("DeleteNotAllowedCharacters", "DeleteNotAllowedCharacters(). Restores the dollar sign and spaces")
			.AddServerTest("JSON", "EncodeJSON() and DecodeJSON(). Restore the value")
		.AddTestSuite("Common module GeneralFunctions. Dates")
			.AddServerTest("GetDiscountDate", "GetDiscountDate(). Invoice of January 15: days, payment date, discount date")
				.WithParameters(10, Undefined, '20240125235959')
				.WithParameters(10, '20240125', '20240125235959')
				.WithParameters(10, '20240126', '00010101')
				.WithParameters(0, Undefined, '00010101')
			.AddServerTest("GetBeginOfFiscalYear", "GetBeginOfFiscalYear(). First month, date, beginning of the year")
				.WithParameters(1, '20240615', '20240101')
				.WithParameters(4, '20240331', '20230401')
				.WithParameters(4, '20240401', '20240401')
			.AddServerTest("GetStandardPeriodList", "GetStandardPeriodList(). Nine periods")
		.AddTestSuite("Common module GeneralFunctions. Collections")
			.AddServerTest("InvertCollectionFilter", "InvertCollectionFilter(). Returns the elements that are not in the filter")
			.AddServerTest("ComparePropertyValues", "ComparePropertyValues(). Compared properties, result")
				.WithParameters("First", True)
				.WithParameters("First, Second", False)
			.AddServerTest("FilledPropertyValues", "FilledPropertyValues(). Checked properties, result")
				.WithParameters("Empty", False)
				.WithParameters("Empty, Filled", True)
			.AddServerTest("ValueTableCopyFrom", "ValueTableCopyFrom(). Fields, number of columns")
				.WithParameters("Code", 1)
				.WithParameters("", 2)
			.AddServerTest("InventoryType", "InventoryType(). Type, result")
				.WithParameters("Inventory", True)
				.WithParameters("NonInventory", False)
	;

EndProcedure

#Region Numbersandstrings

Procedure Increment(Number, ExpectedNumber) Export

	YAxUnit.ExpectThat(GeneralFunctions.Increment(Number)).Equal(ExpectedNumber);

EndProcedure

Procedure EncodeToPercentStr(Text, AdditionalCharacters, ExpectedText) Export

	YAxUnit.ExpectThat(GeneralFunctions.EncodeToPercentStr(Text, AdditionalCharacters)).Equal(ExpectedText);

EndProcedure

Procedure EncodeToPercentStr_UTF8() Export

	YAxUnit.ExpectThat(GeneralFunctions.EncodeToPercentStr(Char(233))).Equal("%C3%A9");

EndProcedure

// The parameter changes another variable, not the list of characters the function uses.
Procedure EncodeToPercentStr_ExcludeCharacters() Export

	YAxUnit.ExpectThat(GeneralFunctions.EncodeToPercentStr("a.b", "", ".")).Equal("a.b");

EndProcedure

Procedure RandomString() Export

	Result = GeneralFunctions.RandomString(40);

	YAxUnit.ExpectThat(StrLen(Result)).Equal(40);
	YAxUnit.ExpectThat(StringFunctionsClientServerACS.OnlyLatinInString(Result, True, "0123456789")).IsTrue();

EndProcedure

Procedure DeleteNotAllowedCharacters() Export

	YAxUnit.ExpectThat(GeneralFunctions.DeleteNotAllowedCharacters("dollar_sign_5" + Chars.NBSp + "x")).Equal("$5 x");

EndProcedure

Procedure JSON() Export

	Result = GeneralFunctions.DecodeJSON(GeneralFunctions.EncodeJSON(New Structure("Number, Text", 5, "A")));
	YAxUnit.ExpectThat(Result).Property("Number").Equal(5).Property("Text").Equal("A");

	Result = GeneralFunctions.DecodeJSON("{""a-b"":1}", True);
	YAxUnit.ExpectThat(Result["a-b"]).Equal(1);

EndProcedure

#EndRegion

#Region Dates

Procedure GetDiscountDate(Days, PaymentDate, ExpectedDate) Export

	YAxUnit.ExpectThat(GeneralFunctions.GetDiscountDate('20240115', Days, PaymentDate)).Equal(ExpectedDate);

EndProcedure

Procedure GetBeginOfFiscalYear(FirstMonth, Date, ExpectedDate) Export

	CBK_TestData.SetConstant("FirstMonthOfFiscalYear", FirstMonth);

	YAxUnit.ExpectThat(GeneralFunctions.GetBeginOfFiscalYear(Date)).Equal(ExpectedDate);

EndProcedure

Procedure GetStandardPeriodList() Export

	YAxUnit.ExpectThat(GeneralFunctions.GetStandardPeriodList().Count()).Equal(9);

EndProcedure

#EndRegion

#Region Collections

Procedure InvertCollectionFilter() Export

	Result = GeneralFunctions.InvertCollectionFilter(StrSplit("A,B,C", ","), StrSplit("B", ","));

	YAxUnit.ExpectThat(StrConcat(Result, ",")).Equal("A,C");

EndProcedure

Procedure ComparePropertyValues(Properties, ExpectedResult) Export

	Result = GeneralFunctions.ComparePropertyValues(
		New Structure("First, Second", 1, 2), New Structure("First, Second", 1, 3), Properties);

	YAxUnit.ExpectThat(Result).Equal(ExpectedResult);

EndProcedure

Procedure FilledPropertyValues(Properties, ExpectedResult) Export

	Source = New Structure("Empty, Filled", Undefined, 1);

	YAxUnit.ExpectThat(GeneralFunctions.FilledPropertyValues(Source, Properties)).Equal(ExpectedResult);

EndProcedure

Procedure ValueTableCopyFrom(Fields, ExpectedColumns) Export

	Result = GeneralFunctions.ValueTableCopyFrom(New Structure("Code, Quantity", "A", 5), Fields);

	YAxUnit.ExpectThat(Result.Count()).Equal(1);
	YAxUnit.ExpectThat(Result.Columns.Count()).Equal(ExpectedColumns);
	YAxUnit.ExpectThat(Result[0].Code).Equal("A");

EndProcedure

Procedure InventoryType(TypeName, ExpectedResult) Export

	YAxUnit.ExpectThat(GeneralFunctions.InventoryType(Enums.InventoryTypes[TypeName])).Equal(ExpectedResult);

EndProcedure

#EndRegion

#EndRegion
