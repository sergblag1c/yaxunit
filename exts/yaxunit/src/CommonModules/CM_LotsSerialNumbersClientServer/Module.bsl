// Tests of CommonModule.LotsSerialNumbersClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Inventory")
		.AddTestSuite("Common module LotsSerialNumbersClientServer. Strings of serial numbers")
			.AddServerTest("GetSerialNumbersArrayFromStr", "GetSerialNumbersArrayFromStr(). String, serial numbers")
				.WithParameters("A1, A2,A3", "A1|A2|A3")
				.WithParameters("A1;A2;;A1", "A1|A2")
				.WithParameters("A1", "A1")
				.WithParameters("", "")
				.WithParameters("A#1,B$2", "A1|B2")
			.AddServerTest("GetSerialNumbersArrayFromStr_LineBreaks", "GetSerialNumbersArrayFromStr(). CURRENT BEHAVIOR: numbers on separate lines are joined into one")
			.AddServerTest("FormatSerialNumbersStr", "FormatSerialNumbersStr(). Removes empty and repeated numbers")
			.AddServerTest("RemoveOldSerialNumbersFromStr", "RemoveOldSerialNumbersFromStr(). Returns only new numbers and their count")
			.AddServerTest("SerialNumberRemoveRestrictedCharacters", "SerialNumberRemoveRestrictedCharacters(). Text, additional characters, result")
				.WithParameters(" A-1_2.3~4 ", "", "A-1_2.3~4")
				.WithParameters("A/1#", "", "A1")
				.WithParameters("A/1#", "/", "A/1")
		.AddTestSuite("Common module LotsSerialNumbersClientServer. Serial numbers of a document")
			.AddServerTest("GetSerialNumbersStrFromObj", "GetSerialNumbersStrFromObj(). Returns numbers of the line and their count")
			.AddServerTest("ClearSerialNumbers", "ClearSerialNumbers(). Deletes numbers of the line only")
			.AddServerTest("UpdateSerialNumberTable", "UpdateSerialNumberTable(). Replaces numbers of the line")
			.AddServerTest("SetSerialNumbersStrToObj", "SetSerialNumbersStrToObj(). Deletes missing numbers and adds new ones")
	;

EndProcedure

#Region Stringsofserialnumbers

Procedure GetSerialNumbersArrayFromStr(SerialNumbers, ExpectedNumbers) Export

	Result = LotsSerialNumbersClientServer.GetSerialNumbersArrayFromStr(SerialNumbers);

	YAxUnit.ExpectThat(StrConcat(Result, "|")).Equal(ExpectedNumbers);

EndProcedure

// CR, LF and Tab are in the list of delimiters, but they are removed as restricted characters before the split.
Procedure GetSerialNumbersArrayFromStr_LineBreaks() Export

	Result = LotsSerialNumbersClientServer.GetSerialNumbersArrayFromStr("A1" + Chars.LF + "A2");

	YAxUnit.ExpectThat(StrConcat(Result, "|")).Equal("A1A2");

EndProcedure

Procedure FormatSerialNumbersStr() Export

	Result = LotsSerialNumbersClientServer.FormatSerialNumbersStr(StrSplit("A1, A2 ,,A1", ","));

	YAxUnit.ExpectThat(Result).Equal("A1, A2");

EndProcedure

Procedure RemoveOldSerialNumbersFromStr() Export

	Count = 0;

	Result = LotsSerialNumbersClientServer.RemoveOldSerialNumbersFromStr("A1,A2,A3", "A2,A9", Count);

	YAxUnit.ExpectThat(Result).Equal("A1, A3");
	YAxUnit.ExpectThat(Count).Equal(2);

EndProcedure

Procedure SerialNumberRemoveRestrictedCharacters(Text, AdditionalChars, ExpectedText) Export

	Result = LotsSerialNumbersClientServer.SerialNumberRemoveRestrictedCharacters(Text, AdditionalChars);

	YAxUnit.ExpectThat(Result).Equal(ExpectedText);

EndProcedure

#EndRegion

#Region Serialnumbersofadocument

Procedure GetSerialNumbersStrFromObj() Export

	Object = NewObject();
	Count  = 0;

	Result = LotsSerialNumbersClientServer.GetSerialNumbersStrFromObj(Object, New Structure("LineID", "1"), Count);

	YAxUnit.ExpectThat(Result).Equal("A1, A2");
	YAxUnit.ExpectThat(Count).Equal(2);

EndProcedure

Procedure ClearSerialNumbers() Export

	Object = NewObject();

	LotsSerialNumbersClientServer.ClearSerialNumbers(Object, New Structure("LineID", "1"));

	YAxUnit.ExpectThat(NumbersOf(Object)).Equal("2:B1");

EndProcedure

Procedure UpdateSerialNumberTable() Export

	Object = NewObject();

	LotsSerialNumbersClientServer.UpdateSerialNumberTable(Object, New Structure("LineID", "1"), StrSplit("C1,C2", ","));

	YAxUnit.ExpectThat(NumbersOf(Object)).Equal("2:B1,1:C1,1:C2");

EndProcedure

Procedure SetSerialNumbersStrToObj() Export

	Object = NewObject();

	LotsSerialNumbersClientServer.SetSerialNumbersStrToObj(Object, New Structure("LineID, SerialNumbers", "1", "A2, A3"));

	YAxUnit.ExpectThat(NumbersOf(Object)).Equal("1:A2,2:B1,1:A3");

EndProcedure

#EndRegion

#EndRegion

#Region Private

// Line 1 has the numbers A1 and A2, line 2 has B1.
Function NewObject()

	Table = New ValueTable;
	Table.Columns.Add("LineItemsLineID");
	Table.Columns.Add("SerialNumber");
	For Each Item In StrSplit("1:A1,1:A2,2:B1", ",") Do
		Parts = StrSplit(Item, ":");
		Row = Table.Add();
		Row.LineItemsLineID = Parts[0];
		Row.SerialNumber    = Parts[1];
	EndDo;

	Return New Structure("SerialNumbers", Table);

EndFunction

Function NumbersOf(Object)

	Result = New Array;
	For Each Row In Object.SerialNumbers Do
		Result.Add(Row.LineItemsLineID + ":" + Row.SerialNumber);
	EndDo;

	Return StrConcat(Result, ",");

EndFunction

#EndRegion
