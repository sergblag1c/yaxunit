// Tests of CommonModule.StringFunctionsClientServerACS

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Common utilities")
		.AddTestSuite("Common module StringFunctionsClientServerACS. Splitting and joining")
			.AddServerTest("SplitStringIntoSubstringArray", "SplitStringIntoSubstringArray(). Text, separator, skip empty, quote, parts")
				.WithParameters("a,b,,c", ",", False, "", "a|b||c")
				.WithParameters("a,b,,c", ",", True, "", "a|b|c")
				.WithParameters("a::b", "::", False, "", "a|b")
				.WithParameters("'a,b',c", ",", False, "'", "a,b|c")
			.AddServerTest("SplitStringIntoSubstringArray_Empty", "SplitStringIntoSubstringArray(). Empty array for an empty string")
			.AddServerTest("SplitStringIntoWordArray", "SplitStringIntoWordArray(). Text, separators, words")
				.WithParameters("One, two_2  three", "", "One|two_2|three")
				.WithParameters("a-b c", "-", "a|b c")
			.AddServerTest("JoinStrings", "GetStringFromSubstringArray() and StringFromSubstringArray(). Join values of different types")
			.AddServerTest("GetParametersFromString", "GetParametersFromString(). Reads values with and without quotation marks")
		.AddTestSuite("Common module StringFunctionsClientServerACS. Parameter substitution")
			.AddServerTest("SubstituteParametersInString", "SubstituteParametersInString(). Substitutes parameters and the percent sign")
			.AddServerTest("SubstituteParametersInString_Edges", "SubstituteParametersInString(). Parameter signs in values are not processed again; empty template")
			.AddServerTest("SubstituteParametersInStringFromArray", "SubstituteParametersInStringFromArray(). Supports more than nine parameters")
			.AddServerTest("SubstituteParametersInStringByName", "SubstituteParametersInStringByName(). Substitutes by name, applies a format and optional parts")
		.AddTestSuite("Common module StringFunctionsClientServerACS. Checks")
			.AddServerTest("OnlyDigitsInString", "OnlyDigitsInString(). Text, leading zeros, spaces, result")
				.WithParameters("12345", True, True, True)
				.WithParameters("12 345", True, True, False)
				.WithParameters("12 345", True, False, True)
				.WithParameters("12a", True, True, False)
				.WithParameters("0012", False, True, True)
				.WithParameters("", True, True, True)
			.AddServerTest("OnlyLetters", "OnlyLatinInString() and OnlyRomanString(). Text, check separators, allowed characters, result")
				.WithParameters("Smith", True, "", True)
				.WithParameters("John Smith", True, "", False)
				.WithParameters("John Smith", False, "", True)
				.WithParameters("A1", True, "", False)
				.WithParameters("A1", True, "1", True)
			.AddServerTest("IsUUID", "IsUUID(). Text, result")
				.WithParameters("d3b07384-d9a0-4e9b-8f53-0123456789ab", True)
				.WithParameters("D3B07384-D9A0-4E9B-8F53-0123456789AB", False)
				.WithParameters("d3b07384-d9a0-4e9b-8f53-0123456789ag", False)
				.WithParameters("d3b07384", False)
			.AddServerTest("IsWordSeparator", "IsWordSeparator(). Character, separators, result")
				.WithParameters(" ", "", True)
				.WithParameters("a", "", False)
				.WithParameters("_", "", False)
				.WithParameters("a", "ab", True)
				.WithParameters(" ", "ab", False)
		.AddTestSuite("Common module StringFunctionsClientServerACS. Changing strings")
			.AddServerTest("SupplementString", "SupplementString(). Text, length, character, side, result")
				.WithParameters("15", 5, "0", "Left", "00015")
				.WithParameters("15", 5, "*", "Right", "15***")
				.WithParameters("12345", 3, "0", "Left", "12345")
			.AddServerTest("DeleteDuplicatedChars", "DeleteDuplicatedChars(). Side, result for 00150")
				.WithParameters("Left", "150")
				.WithParameters("Right", "0015")
			.AddServerTest("DeleteLastCharsInString", "DeleteLastCharsInString(). Cuts the end of the string")
			.AddServerTest("FindCharFromEnd", "FindCharFromEnd(). Character, last position in a.b.c")
				.WithParameters(".", 4)
				.WithParameters("a", 1)
				.WithParameters("x", 0)
			.AddServerTest("OtherReplacements", "Short methods. Replace, generate and remove characters")
			.AddServerTest("FieldNameConversion", "ConvertStringToFieldName() and ConvertFieldNameToString(). Restore the source string")
			.AddServerTest("ExtractTextFromHTML", "ExtractTextFromHTML(). Removes tags, scripts and styles")
		.AddTestSuite("Common module StringFunctionsClientServerACS. Roman numbers")
			.AddServerTest("RomanNumbers", "ConvertNumberIntoRomanNotation() and ConvertNumberIntoArabNotation(). Number, Roman notation")
				.WithParameters(1, "I")
				.WithParameters(4, "IV")
				.WithParameters(9, "IX")
				.WithParameters(49, "XLIX")
				.WithParameters(444, "CDXLIV")
				.WithParameters(999, "CMXCIX")
	;

EndProcedure

#Region Splittingandjoining

Procedure SplitStringIntoSubstringArray(Text, Separator, SkipEmpty, Quote, ExpectedParts) Export

	Result = StringFunctionsClientServerACS.SplitStringIntoSubstringArray(Text, Separator, SkipEmpty, Quote);

	YAxUnit.ExpectThat(StrConcat(Result, "|")).Equal(ExpectedParts);

EndProcedure

Procedure SplitStringIntoSubstringArray_Empty() Export

	YAxUnit.ExpectThat(StringFunctionsClientServerACS.SplitStringIntoSubstringArray("").Count()).Equal(0);

EndProcedure

Procedure SplitStringIntoWordArray(Text, Separators, ExpectedWords) Export

	Result = StringFunctionsClientServerACS.SplitStringIntoWordArray(Text, Separators);

	YAxUnit.ExpectThat(StrConcat(Result, "|")).Equal(ExpectedWords);

EndProcedure

Procedure JoinStrings() Export

	Array = New Array;
	Array.Add("A");
	Array.Add(5);
	Array.Add(" B ");

	YAxUnit.ExpectThat(StringFunctionsClientServerACS.GetStringFromSubstringArray(Array, "; ")).Equal("A; 5;  B ");
	YAxUnit.ExpectThat(StringFunctionsClientServerACS.StringFromSubstringArray(Array, ",", True)).Equal("A,5,B");

EndProcedure

Procedure GetParametersFromString() Export

	YAxUnit.ExpectThat(StringFunctionsClientServerACS.GetParametersFromString("File=""C:\Base""; Usr = Admin;Empty="))
		.Property("File").Equal("C:\Base")
		.Property("Usr").Equal("Admin")
		.Property("Empty").Equal("");

EndProcedure

#EndRegion

#Region Parametersubstitution

Procedure SubstituteParametersInString() Export

	Result = StringFunctionsClientServerACS.SubstituteParametersInString("%2 is 10%% of %1", "A", "B");

	YAxUnit.ExpectThat(Result).Equal("B is 10% of A");

EndProcedure

Procedure SubstituteParametersInString_Edges() Export

	YAxUnit.ExpectThat(StringFunctionsClientServerACS.SubstituteParametersInString("%1-%2", "%2", "B")).Equal("%2-B");
	YAxUnit.ExpectThat(StringFunctionsClientServerACS.SubstituteParametersInString("", "A")).Equal("");

EndProcedure

Procedure SubstituteParametersInStringFromArray() Export

	Parameters = StrSplit("a,b,c,d,e,f,g,h,i,j", ",");

	YAxUnit.ExpectThat(StringFunctionsClientServerACS.SubstituteParametersInStringFromArray("%1-%10", Parameters)).Equal("a-j");

EndProcedure

Procedure SubstituteParametersInStringByName() Export

	Result = StringFunctionsClientServerACS.SubstituteParametersInStringByName(
		"{Name}: {Amount}", New Structure("Name, Amount", "Total", 5), New Structure("Amount", "NFD=2"));
	YAxUnit.ExpectThat(Result).Equal("Total: " + Format(5, "NFD=2"));

	Template = "{Name}?{City}|City="", {City}""";
	YAxUnit.ExpectThat(StringFunctionsClientServerACS.SubstituteParametersInStringByName(Template, New Structure("Name, City", "John", "Boston"))).Equal("John, Boston");
	YAxUnit.ExpectThat(StringFunctionsClientServerACS.SubstituteParametersInStringByName(Template, New Structure("Name, City", "John", ""))).Equal("John");

EndProcedure

#EndRegion

#Region Checks

Procedure OnlyDigitsInString(Text, WithLeadingZeros, WithSpaces, ExpectedResult) Export

	YAxUnit.ExpectThat(StringFunctionsClientServerACS.OnlyDigitsInString(Text, WithLeadingZeros, WithSpaces)).Equal(ExpectedResult);

EndProcedure

Procedure OnlyLetters(Text, WithSeparators, AllowedChars, ExpectedResult) Export

	YAxUnit.ExpectThat(StringFunctionsClientServerACS.OnlyLatinInString(Text, WithSeparators, AllowedChars)).Equal(ExpectedResult);
	YAxUnit.ExpectThat(StringFunctionsClientServerACS.OnlyRomanString(Text, WithSeparators, AllowedChars)).Equal(ExpectedResult);

EndProcedure

Procedure IsUUID(Text, ExpectedResult) Export

	YAxUnit.ExpectThat(StringFunctionsClientServerACS.IsUUID(Text)).Equal(ExpectedResult);

EndProcedure

Procedure IsWordSeparator(Symbol, Separators, ExpectedResult) Export

	YAxUnit.ExpectThat(StringFunctionsClientServerACS.IsWordSeparator(CharCode(Symbol), Separators)).Equal(ExpectedResult);

EndProcedure

#EndRegion

#Region Changingstrings

Procedure SupplementString(Text, Length, Symbol, Mode, ExpectedText) Export

	YAxUnit.ExpectThat(StringFunctionsClientServerACS.SupplementString(Text, Length, Symbol, Mode)).Equal(ExpectedText);

EndProcedure

Procedure DeleteDuplicatedChars(Mode, ExpectedText) Export

	YAxUnit.ExpectThat(StringFunctionsClientServerACS.DeleteDuplicatedChars("00150", "0", Mode)).Equal(ExpectedText);

EndProcedure

Procedure DeleteLastCharsInString() Export

	Text = "abcde";

	StringFunctionsClientServerACS.DeleteLastCharsInString(Text, 2);

	YAxUnit.ExpectThat(Text).Equal("abc");

EndProcedure

Procedure FindCharFromEnd(Symbol, ExpectedPosition) Export

	YAxUnit.ExpectThat(StringFunctionsClientServerACS.FindCharFromEnd("a.b.c", Symbol)).Equal(ExpectedPosition);

EndProcedure

Procedure OtherReplacements() Export

	YAxUnit.ExpectThat(StringFunctionsClientServerACS.ReplaceCharsWithAnother("ab", "aabbc", "xy")).Equal("xxyyc");
	YAxUnit.ExpectThat(StringFunctionsClientServerACS.GenerateCharacterString("-", 3)).Equal("---");
	YAxUnit.ExpectThat(StringFunctionsClientServerACS.RemoveDoubleQuotationMarks("""text""")).Equal("text");
	YAxUnit.ExpectThat(StringFunctionsClientServerACS.RemoveSpecialCharactersFromString("a-b#c")).Equal("a b c");

EndProcedure

Procedure FieldNameConversion() Export

	Source = "Net amount (a_b), [x.y]";

	FieldName = StringFunctionsClientServerACS.ConvertStringToFieldName(Source);
	Structure = New Structure(FieldName);

	YAxUnit.ExpectThat(Structure.Count()).Equal(1);
	YAxUnit.ExpectThat(StringFunctionsClientServerACS.ConvertFieldNameToString(FieldName)).Equal(Source);

EndProcedure

Procedure ExtractTextFromHTML() Export

	HTML = "<html><head><title>T</title></head><body class='x'><style>p{}</style><p>Hello <b>World</b></p>"
		+ "<script>alert(1)</script></body></html>";

	YAxUnit.ExpectThat(StringFunctionsClientServerACS.ExtractTextFromHTML(HTML)).Equal("Hello World");

EndProcedure

#EndRegion

#Region Romannumbers

Procedure RomanNumbers(ArabicNumber, RomanNumber) Export

	YAxUnit.ExpectThat(StringFunctionsClientServerACS.ConvertNumberIntoRomanNotation(String(ArabicNumber))).Equal(RomanNumber);
	YAxUnit.ExpectThat(StringFunctionsClientServerACS.ConvertNumberIntoArabNotation(RomanNumber)).Equal(ArabicNumber);

EndProcedure

#EndRegion

#EndRegion
