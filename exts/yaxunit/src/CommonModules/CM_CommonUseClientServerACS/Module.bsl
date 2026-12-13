// Tests of CommonModule.CommonUseClientServerACS

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Common utilities")
		.AddTestSuite("Common module CommonUseClientServerACS. Arrays")
			.AddServerTest("SupplementArray", "SupplementArray(). Unique values only, result")
				.WithParameters(False, "A,B,B,C,C")
				.WithParameters(True, "A,B,C")
			.AddServerTest("DeleteAllValueOccurrencesFromArray", "DeleteAllValueOccurrencesFromArray(). Deletes every occurrence")
			.AddServerTest("DeleteAllTypeOccurrencesFromArray", "DeleteAllTypeOccurrencesFromArray(). Deletes all values of the type")
			.AddServerTest("DeleteValueFromArray", "DeleteValueFromArray(). Deletes the first occurrence, ignores a missing value")
			.AddServerTest("ReduceArray", "ReduceArray(). Returns the difference and keeps the source")
			.AddServerTest("ValueInArray", "ValueInArray(). Array of one element")
			.AddServerTest("MaxAndMinValue", "MaxValue() and MinValue(). Work with an array and with a column of a table")
		.AddTestSuite("Common module CommonUseClientServerACS. Tables, lists and structures")
			.AddServerTest("SupplementTable", "SupplementTable() and SupplementTableFromArray(). Add rows")
			.AddServerTest("SupplementStructure", "SupplementStructure(). Replace existing keys, value of the common key")
				.WithParameters(True, 2)
				.WithParameters(False, 1)
			.AddServerTest("SupplementStructure_Conflict", "SupplementStructure(). Raises an exception for a common key by default")
			.AddServerTest("StructureProperty", "StructureProperty(). Value, default value, no structure")
			.AddServerTest("CopyRecursive", "CopyRecursive(). Changes of the copy do not affect nested collections of the source")
			.AddServerTest("GetMarkedListItemArray", "GetMarkedListItemArray(). Values of the marked items")
			.AddServerTest("ValueListsEqual", "ValueListsEqual(). Values of two lists, result")
				.WithParameters("A,B", "B,A", True)
				.WithParameters("A,B", "A", False)
				.WithParameters("A", "A,B", False)
			.AddServerTest("MatchPropertyValues", "MatchPropertyValues(). Compared properties, result")
				.WithParameters("First", True)
				.WithParameters("First, Second", False)
			.AddServerTest("ObjectHasField", "ObjectHasField(). Finds an existing field, also an empty one")
			.AddServerTest("AddUserError", "AddUserError(). Creates the collection and marks a repeated group")
			.AddServerTest("PathToTabularSection", "PathToTabularSection(). Uses a zero-based index without digit grouping")
		.AddTestSuite("Common module CommonUseClientServerACS. Schedules")
			.AddServerTest("ScheduleToStructure", "ScheduleToStructure(). CURRENT BEHAVIOR: fails for any schedule")
			.AddServerTest("SchedulesAreEqual", "SchedulesAreEqual(). CURRENT BEHAVIOR: fails for any schedules")
			.AddServerTest("StructureToSchedule_Undefined", "StructureToSchedule(). Empty schedule for Undefined")
		.AddTestSuite("Common module CommonUseClientServerACS. Versions and numbers")
			.AddServerTest("CompareVersions", "CompareVersions(). Versions, sign of the result")
				.WithParameters("1.2.3.4", "1.2.3.4", 0)
				.WithParameters("1.10.0.0", "1.9.0.0", 1)
				.WithParameters("1.2.3.4", "1.2.3.5", -1)
				.WithParameters("", "0.0.0.1", -1)
			.AddServerTest("CompareVersions_WrongFormat", "CompareVersions(). Raises an exception for a version of three parts")
			.AddServerTest("ConfigurationVersionWithoutAssemblyNumber", "ConfigurationVersionWithoutAssemblyNumber(). Version, result")
				.WithParameters("1.6.04.15", "1.6.04")
				.WithParameters("1.6", "1.6")
			.AddServerTest("Abs", "Abs(). Value, result")
				.WithParameters(-5, 5)
				.WithParameters(5, 5)
				.WithParameters("-5", 5)
			.AddServerTest("IncrementNumber", "IncrementNumber(). Number, increment, result")
				.WithParameters("0009", 1, "0010")
				.WithParameters("999", 1, "1000")
				.WithParameters("INV-0015-A", 5, "INV-0020-A")
				.WithParameters("2024-01", 1, "2024-02")
				.WithParameters("ABC", 1, "")
				.WithParameters("", 1, "")
		.AddTestSuite("Common module CommonUseClientServerACS. File names")
			.AddServerTest("AddFinalPathSeparator", "AddFinalPathSeparator(). Path, result")
				.WithParameters("C:\Temp", "C:\Temp\")
				.WithParameters("C:\Temp\", "C:\Temp\")
				.WithParameters("/tmp", "/tmp/")
				.WithParameters("", "")
			.AddServerTest("AddFinalPathSeparator_Linux", "AddFinalPathSeparator(). Uses the separator of the passed platform")
			.AddServerTest("AddSlashIfNeeded", "AddSlashIfNeeded(). Adds the separator of the platform")
			.AddServerTest("GetFullFileName", "GetFullFileName(). Directory, file, result")
				.WithParameters("C:\Temp", "a.txt", "C:\Temp\a.txt")
				.WithParameters("C:\Temp\", "a.txt", "C:\Temp\a.txt")
				.WithParameters("/tmp", "a.txt", "/tmp/a.txt")
				.WithParameters("/tmp", "", "/tmp")
			.AddServerTest("SplitFullFileName", "SplitFullFileName(). Full name, path, name, extension, base name")
				.WithParameters("C:\Temp\a.b.txt", "C:\Temp\", "a.b.txt", ".txt", "a.b")
				.WithParameters("/tmp/file", "/tmp/", "file", "", "file")
				.WithParameters("a.txt", "", "a.txt", ".txt", "a")
				.WithParameters("", "", "", "", "")
			.AddServerTest("SplitFullFileName_Folder", "SplitFullFileName(). Ignores the last separator and the extension of a folder")
			.AddServerTest("ProhibitedCharsInFileName", "FindProhibitedCharsInFileName() and ReplaceProhibitedCharsInFileName(). Find and replace")
			.AddServerTest("ExtensionWithoutDot", "ExtensionWithoutDot(). Extension, result")
				.WithParameters(".TXT", "txt")
				.WithParameters(" pdf ", "pdf")
				.WithParameters("", "")
		.AddTestSuite("Common module CommonUseClientServerACS. Email addresses")
			.AddServerTest("EmailAddressMeetsRequirements", "EmailAddressMeetsRequirements(). Address, result")
				.WithParameters("john.smith@example.com", True)
				.WithParameters("JOHN@EXAMPLE.COM", True)
				.WithParameters("john_s-1@sub.example.org", True)
				.WithParameters("john", False)
				.WithParameters("john@example", False)
				.WithParameters("john@@example.com", False)
				.WithParameters("john..smith@example.com", False)
				.WithParameters(".john@example.com", False)
				.WithParameters("john@example.c", False)
				.WithParameters("john@exam_ple.com", False)
				.WithParameters("john smith@example.com", False)
			.AddServerTest("EmailAddressMeetsRequirements_Local", "EmailAddressMeetsRequirements(). Accepts a local address when it is allowed")
			.AddServerTest("EmailsFromString", "EmailsFromString(). Separates addresses and names, describes errors")
			.AddServerTest("SplitStringWithEmailAddresses", "SplitStringWithEmailAddresses(). Splits by a semicolon or by a comma")
				.WithParameters("John Smith john@example.com; <mary@example.com>")
				.WithParameters("John Smith john@example.com, <mary@example.com>")
			.AddServerTest("SplitStringWithEmailAddresses_MixedSeparators", "SplitStringWithEmailAddresses(). CURRENT BEHAVIOR: fails when both separators are used")
			.AddServerTest("SplitStringWithEmailAddresses_Wrong", "SplitStringWithEmailAddresses(). Wrong string, error")
				.WithParameters("john", "Incorrect email address")
				.WithParameters("jo#hn@example.com", "prohibited character")
		.AddTestSuite("Common module CommonUseClientServerACS. Connection strings and URI")
			.AddServerTest("GetConnectionParametersFromInfoBaseConnectionString_File", "GetConnectionParametersFromInfoBaseConnectionString(). File mode")
			.AddServerTest("GetConnectionParametersFromInfoBaseConnectionString_Server", "GetConnectionParametersFromInfoBaseConnectionString(). Client/server mode")
			.AddServerTest("URIStructure_Full", "URIStructure(). All parts of an address")
			.AddServerTest("URIStructure_Short", "URIStructure(). Domain only")
			.AddServerTest("DisallowedXMLCharacters", "ReplaceDisallowedXMLCharacters() and DeleteDisallowedXMLCharacters(). Process control characters")
			.AddServerTest("DeleteDisallowedXMLCharacters_LastCharacter", "DeleteDisallowedXMLCharacters(). CURRENT BEHAVIOR: fails when the text ends with a prohibited character")
		.AddTestSuite("Common module CommonUseClientServerACS. Filters")
			.AddServerTest("SetFilterItem", "SetFilterItem(). Adds a filter item and then changes the same item")
			.AddServerTest("DeleteFilterItems", "DeleteFilterItems() and FindFilterItemsAndGroups(). Delete items of the field, also in groups")
	;

EndProcedure

#Region Arrays

Procedure SupplementArray(UniqueValuesOnly, ExpectedValues) Export

	Target = StrSplit("A,B", ",");

	CommonUseClientServerACS.SupplementArray(Target, StrSplit("B,C,C", ","), UniqueValuesOnly);

	YAxUnit.ExpectThat(StrConcat(Target, ",")).Equal(ExpectedValues);

EndProcedure

Procedure DeleteAllValueOccurrencesFromArray() Export

	Array = StrSplit("A,B,A,A", ",");

	CommonUseClientServerACS.DeleteAllValueOccurrencesFromArray(Array, "A");

	YAxUnit.ExpectThat(StrConcat(Array, ",")).Equal("B");

EndProcedure

Procedure DeleteAllTypeOccurrencesFromArray() Export

	Array = New Array;
	Array.Add(1);
	Array.Add("A");
	Array.Add(2);

	CommonUseClientServerACS.DeleteAllTypeOccurrencesFromArray(Array, Type("Number"));

	YAxUnit.ExpectThat(Array.Count()).Equal(1);
	YAxUnit.ExpectThat(Array[0]).Equal("A");

EndProcedure

Procedure DeleteValueFromArray() Export

	Array = StrSplit("A,B,A", ",");

	CommonUseClientServerACS.DeleteValueFromArray(Array, "A");
	CommonUseClientServerACS.DeleteValueFromArray(Array, "Z");

	YAxUnit.ExpectThat(StrConcat(Array, ",")).Equal("B,A");

EndProcedure

Procedure ReduceArray() Export

	Source = StrSplit("A,B,C", ",");

	Result = CommonUseClientServerACS.ReduceArray(Source, StrSplit("B,D", ","));

	YAxUnit.ExpectThat(StrConcat(Result, ",")).Equal("A,C");
	YAxUnit.ExpectThat(Source.Count()).Equal(3);

EndProcedure

Procedure ValueInArray() Export

	Result = CommonUseClientServerACS.ValueInArray(5);

	YAxUnit.ExpectThat(Result.Count()).Equal(1);
	YAxUnit.ExpectThat(Result[0]).Equal(5);

EndProcedure

Procedure MaxAndMinValue() Export

	Array = New Array;
	Array.Add(5);
	Array.Add(-3);
	Array.Add(2);
	Table = NewTable("Amount", "7,1");

	YAxUnit.ExpectThat(CommonUseClientServerACS.MaxValue(Array)).Equal(5);
	YAxUnit.ExpectThat(CommonUseClientServerACS.MinValue(Array)).Equal(-3);
	YAxUnit.ExpectThat(CommonUseClientServerACS.MaxValue(Table, "Amount")).Equal("7");
	YAxUnit.ExpectThat(CommonUseClientServerACS.MinValue(Table, "Amount")).Equal("1");
	YAxUnit.ExpectThat(CommonUseClientServerACS.MaxValue(New Array)).IsUndefined();

EndProcedure

#EndRegion

#Region Tableslistsandstructures

Procedure SupplementTable() Export

	Table = NewTable("Code", "A");

	CommonUseClientServerACS.SupplementTable(NewTable("Code", "B,C"), Table);
	CommonUseClientServerACS.SupplementTableFromArray(Table, StrSplit("D,E", ","), "Code");

	YAxUnit.ExpectThat(StrConcat(Table.UnloadColumn("Code"), ",")).Equal("A,B,C,D,E");

EndProcedure

Procedure SupplementStructure(WithReplacement, ExpectedValue) Export

	Target = New Structure("Common", 1);

	CommonUseClientServerACS.SupplementStructure(Target, New Structure("Common, New", 2, 3), WithReplacement);

	YAxUnit.ExpectThat(Target.Common).Equal(ExpectedValue);
	YAxUnit.ExpectThat(Target.New).Equal(3);

EndProcedure

Procedure SupplementStructure_Conflict() Export

	YAxUnit.ExpectThat(CommonUseClientServerACS)
		.Method("SupplementStructure")
		.Parameter(New Structure("Common", 1))
		.Parameter(New Structure("Common", 2))
		.ThrowsException("Common");

EndProcedure

Procedure StructureProperty() Export

	Structure = New Structure("Key", 1);

	YAxUnit.ExpectThat(CommonUseClientServerACS.StructureProperty(Structure, "Key", 5)).Equal(1);
	YAxUnit.ExpectThat(CommonUseClientServerACS.StructureProperty(Structure, "Missing", 5)).Equal(5);
	YAxUnit.ExpectThat(CommonUseClientServerACS.StructureProperty(Undefined, "Key", 5)).Equal(5);

EndProcedure

Procedure CopyRecursive() Export

	Source = New Structure("Array, Map, List", New Array, New Map, New ValueList);
	Source.Array.Add(New Structure("Key", 1));
	Source.Map.Insert("A", StrSplit("1,2", ","));
	Source.List.Add(1, "One", True);

	Result = CommonUseClientServerACS.CopyRecursive(Source);
	Result.Array[0].Key = 2;
	Result.Map["A"].Clear();
	Result.List[0].Value = 5;

	YAxUnit.ExpectThat(Source.Array[0].Key).Equal(1);
	YAxUnit.ExpectThat(Source.Map["A"].Count()).Equal(2);
	YAxUnit.ExpectThat(Source.List[0].Value).Equal(1);
	YAxUnit.ExpectThat(Result.List[0].Presentation).Equal("One");
	YAxUnit.ExpectThat(Result.List[0].Check).IsTrue();

EndProcedure

Procedure GetMarkedListItemArray() Export

	List = New ValueList;
	List.Add("A", , True);
	List.Add("B", , False);
	List.Add("C", , True);

	YAxUnit.ExpectThat(StrConcat(CommonUseClientServerACS.GetMarkedListItemArray(List), ",")).Equal("A,C");

EndProcedure

Procedure ValueListsEqual(Values1, Values2, ExpectedResult) Export

	List1 = New ValueList;
	List1.LoadValues(StrSplit(Values1, ","));
	List2 = New ValueList;
	List2.LoadValues(StrSplit(Values2, ","));

	YAxUnit.ExpectThat(CommonUseClientServerACS.ValueListsEqual(List1, List2)).Equal(ExpectedResult);

EndProcedure

Procedure MatchPropertyValues(Properties, ExpectedResult) Export

	Result = CommonUseClientServerACS.MatchPropertyValues(
		New Structure("First, Second", 1, 2), New Structure("First, Second", 1, 3), Properties);

	YAxUnit.ExpectThat(Result).Equal(ExpectedResult);

EndProcedure

Procedure ObjectHasField() Export

	Object = New Structure("First", Undefined);

	YAxUnit.ExpectThat(CommonUseClientServerACS.ObjectHasField(Object, "First")).IsTrue();
	YAxUnit.ExpectThat(CommonUseClientServerACS.ObjectHasField(Object, "Second")).IsFalse();

EndProcedure

Procedure AddUserError() Export

	Errors = Undefined;

	CommonUseClientServerACS.AddUserError(Errors, "Object.Field", "One", "Group", 1, "Several");
	YAxUnit.ExpectThat(Errors.ErrorGroups["Group"]).IsFalse();

	CommonUseClientServerACS.AddUserError(Errors, "Object.Field", "One", "Group", 2, "Several");
	YAxUnit.ExpectThat(Errors.ErrorGroups["Group"]).IsTrue();
	YAxUnit.ExpectThat(Errors.ErrorList.Count()).Equal(2);

EndProcedure

Procedure PathToTabularSection() Export

	YAxUnit.ExpectThat(CommonUseClientServerACS.PathToTabularSection("Object.Lines", 1, "Unit")).Equal("Object.Lines[0].Unit");
	YAxUnit.ExpectThat(CommonUseClientServerACS.PathToTabularSection("Object.Lines", 1235, "Unit")).Equal("Object.Lines[1234].Unit");

EndProcedure

#EndRegion

#Region Schedules

// The list of fields has StartDate, but a JobSchedule has no such property (it is BeginDate).
// CommonUseClientServer has the same methods, they are not tested here because it is a vendor module.
Procedure ScheduleToStructure() Export

	YAxUnit.ExpectThat(CommonUseClientServerACS)
		.Method("ScheduleToStructure").Parameter(New JobSchedule)
		.ThrowsException("StartDate");

EndProcedure

// Compares the structures from ScheduleToStructure(), so it fails too.
Procedure SchedulesAreEqual() Export

	YAxUnit.ExpectThat(CommonUseClientServerACS)
		.Method("SchedulesAreEqual").Parameter(New JobSchedule).Parameter(New JobSchedule)
		.ThrowsException("StartDate");

EndProcedure

Procedure StructureToSchedule_Undefined() Export

	YAxUnit.ExpectThat(TypeOf(CommonUseClientServerACS.StructureToSchedule(Undefined)) = Type("JobSchedule")).IsTrue();

EndProcedure

#EndRegion

#Region Versionsandnumbers

Procedure CompareVersions(Version1, Version2, ExpectedSign) Export

	Result = CommonUseClientServerACS.CompareVersions(Version1, Version2);

	YAxUnit.ExpectThat(?(Result > 0, 1, ?(Result < 0, -1, 0))).Equal(ExpectedSign);

EndProcedure

Procedure CompareVersions_WrongFormat() Export

	YAxUnit.ExpectThat(CommonUseClientServerACS)
		.Method("CompareVersions").Parameter("1.2.3").Parameter("1.2.3.4")
		.ThrowsException("Invalid version string format");

EndProcedure

Procedure ConfigurationVersionWithoutAssemblyNumber(Version, ExpectedVersion) Export

	YAxUnit.ExpectThat(CommonUseClientServerACS.ConfigurationVersionWithoutAssemblyNumber(Version)).Equal(ExpectedVersion);

EndProcedure

Procedure Abs(Value, ExpectedValue) Export

	YAxUnit.ExpectThat(CommonUseClientServerACS.Abs(Value)).Equal(ExpectedValue);

EndProcedure

Procedure IncrementNumber(Number, Increment, ExpectedNumber) Export

	YAxUnit.ExpectThat(CommonUseClientServerACS.IncrementNumber(Number, Increment)).Equal(ExpectedNumber);

EndProcedure

#EndRegion

#Region Filenames

Procedure AddFinalPathSeparator(Path, ExpectedPath) Export

	YAxUnit.ExpectThat(CommonUseClientServerACS.AddFinalPathSeparator(Path)).Equal(ExpectedPath);

EndProcedure

Procedure AddFinalPathSeparator_Linux() Export

	YAxUnit.ExpectThat(CommonUseClientServerACS.AddFinalPathSeparator("temp", PlatformType.Linux_x86_64)).Equal("temp/");

EndProcedure

Procedure AddSlashIfNeeded() Export

	WindowsPath = "C:\Temp";
	LinuxPath   = "/tmp";

	CommonUseClientServerACS.AddSlashIfNeeded(WindowsPath, PlatformType.Windows_x86_64);
	CommonUseClientServerACS.AddSlashIfNeeded(LinuxPath, PlatformType.Linux_x86_64);

	YAxUnit.ExpectThat(WindowsPath).Equal("C:\Temp\");
	YAxUnit.ExpectThat(LinuxPath).Equal("/tmp/");

EndProcedure

Procedure GetFullFileName(Directory, FileName, ExpectedName) Export

	YAxUnit.ExpectThat(CommonUseClientServerACS.GetFullFileName(Directory, FileName)).Equal(ExpectedName);

EndProcedure

Procedure SplitFullFileName(FullName, Path, Name, Extension, BaseName) Export

	YAxUnit.ExpectThat(CommonUseClientServerACS.SplitFullFileName(FullName))
		.Property("Path").Equal(Path)
		.Property("Name").Equal(Name)
		.Property("Extension").Equal(Extension)
		.Property("BaseName").Equal(BaseName);

EndProcedure

Procedure SplitFullFileName_Folder() Export

	YAxUnit.ExpectThat(CommonUseClientServerACS.SplitFullFileName("C:\Temp\v1.5\", True))
		.Property("Path").Equal("C:\Temp\")
		.Property("Name").Equal("v1.5")
		.Property("Extension").Equal("");

EndProcedure

Procedure ProhibitedCharsInFileName() Export

	FileName = "a:b/c.txt";

	YAxUnit.ExpectThat(CommonUseClientServerACS.FindProhibitedCharsInFileName(FileName).Count()).Equal(2);
	YAxUnit.ExpectThat(CommonUseClientServerACS.ReplaceProhibitedCharsInFileName(FileName, "_")).Equal("a_b_c.txt");
	YAxUnit.ExpectThat(CommonUseClientServerACS.FindProhibitedCharsInFileName("abc.txt").Count()).Equal(0);

EndProcedure

Procedure ExtensionWithoutDot(Extension, ExpectedExtension) Export

	YAxUnit.ExpectThat(CommonUseClientServerACS.ExtensionWithoutDot(Extension)).Equal(ExpectedExtension);

EndProcedure

#EndRegion

#Region Emailaddresses

Procedure EmailAddressMeetsRequirements(Address, ExpectedResult) Export

	YAxUnit.ExpectThat(CommonUseClientServerACS.EmailAddressMeetsRequirements(Address)).Equal(ExpectedResult);

EndProcedure

Procedure EmailAddressMeetsRequirements_Local() Export

	YAxUnit.ExpectThat(CommonUseClientServerACS.EmailAddressMeetsRequirements("john@localhost", True)).IsTrue();

EndProcedure

Procedure EmailsFromString() Export

	Result = CommonUseClientServerACS.EmailsFromString("John Smith <john@example.com>; mary@example.com, nobody");

	YAxUnit.ExpectThat(Result.Count()).Equal(3);
	YAxUnit.ExpectThat(Result[0]).Property("Address").Equal("john@example.com").Property("Alias").Equal("John Smith");
	YAxUnit.ExpectThat(Result[1]).Property("Address").Equal("mary@example.com").Property("Alias").Equal("");
	YAxUnit.ExpectThat(Result[2]).Property("Address").Equal("").Property("Alias").Equal("nobody");
	YAxUnit.ExpectThat(Result[2].ErrorDescription).Filled();

EndProcedure

Procedure SplitStringWithEmailAddresses(Addresses) Export

	Result = CommonUseClientServerACS.SplitStringWithEmailAddresses(Addresses);

	YAxUnit.ExpectThat(Result.Count()).Equal(2);
	YAxUnit.ExpectThat(Result[0]).Property("Address").Equal("john@example.com").Property("Presentation").Equal("John Smith");
	YAxUnit.ExpectThat(Result[1].Address).Equal("mary@example.com");

EndProcedure

// A part with commas is replaced with the whole string, so the semicolon stays inside an address.
Procedure SplitStringWithEmailAddresses_MixedSeparators() Export

	YAxUnit.ExpectThat(CommonUseClientServerACS)
		.Method("SplitStringWithEmailAddresses")
		.Parameter("a@example.com,b@example.com;c@example.com")
		.ThrowsException("Incorrect email address");

EndProcedure

Procedure SplitStringWithEmailAddresses_Wrong(Addresses, ExpectedError) Export

	YAxUnit.ExpectThat(CommonUseClientServerACS)
		.Method("SplitStringWithEmailAddresses").Parameter(Addresses).ThrowsException(ExpectedError);

EndProcedure

#EndRegion

#Region ConnectionstringsandURI

Procedure GetConnectionParametersFromInfoBaseConnectionString_File() Export

	Result = CommonUseClientServerACS.GetConnectionParametersFromInfoBaseConnectionString("File=""C:\Base"";");

	YAxUnit.ExpectThat(Result.InfoBaseOperationMode).Equal(0);
	YAxUnit.ExpectThat(Result.InfoBaseDirectory).Equal("C:\Base");

EndProcedure

Procedure GetConnectionParametersFromInfoBaseConnectionString_Server() Export

	Result = CommonUseClientServerACS.GetConnectionParametersFromInfoBaseConnectionString("Srvr=""host"";Ref=""base"";");

	YAxUnit.ExpectThat(Result.InfoBaseOperationMode).Equal(1);
	YAxUnit.ExpectThat(Result.PlatformServerName).Equal("host");
	YAxUnit.ExpectThat(Result.InfoBaseNameAtPlatformServer).Equal("base");

EndProcedure

Procedure URIStructure_Full() Export

	YAxUnit.ExpectThat(CommonUseClientServerACS.URIStructure(" HTTPS://user:secret@example.com:8080/path/file?x=1 "))
		.Property("Schema").Equal("https")
		.Property("Login").Equal("user")
		.Property("Password").Equal("secret")
		.Property("Domain").Equal("example.com")
		.Property("ServerName").Equal("example.com:8080")
		.Property("Port").Equal(8080)
		.Property("PathAtServer").Equal("path/file?x=1");

EndProcedure

Procedure URIStructure_Short() Export

	YAxUnit.ExpectThat(CommonUseClientServerACS.URIStructure("example.com"))
		.Property("Schema").Equal("")
		.Property("Domain").Equal("example.com")
		.Property("Port").IsUndefined()
		.Property("PathAtServer").Equal("");

EndProcedure

Procedure DisallowedXMLCharacters() Export

	Text = "A" + Char(1) + "B" + Char(2) + "CDE";

	YAxUnit.ExpectThat(CommonUseClientServerACS.ReplaceDisallowedXMLCharacters(Text, "_")).Equal("A_B_CDE");
	YAxUnit.ExpectThat(CommonUseClientServerACS.DeleteDisallowedXMLCharacters(Text)).Equal("ABCDE");

EndProcedure

// After the deletion the search starts behind the end of the shortened text.
Procedure DeleteDisallowedXMLCharacters_LastCharacter() Export

	YAxUnit.ExpectThat(CommonUseClientServerACS)
		.Method("DeleteDisallowedXMLCharacters").Parameter("ABC" + Char(1))
		.ThrowsException("Invalid parameter value");

EndProcedure

#EndRegion

#Region Filters

Procedure SetFilterItem() Export

	Settings = New DataCompositionSettings;

	CommonUseClientServerACS.SetFilterItem(Settings.Filter, "Company", 1);
	CommonUseClientServerACS.SetFilterItem(Settings.Filter, "Company", 2);

	YAxUnit.ExpectThat(Settings.Filter.Items.Count()).Equal(1);
	YAxUnit.ExpectThat(Settings.Filter.Items[0].RightValue).Equal(2);

EndProcedure

Procedure DeleteFilterItems() Export

	Settings = New DataCompositionSettings;
	Group = CommonUseClientServerACS.CreateFilterItemGroup(
		Settings.Filter.Items, "Test group", DataCompositionFilterItemsGroupType.OrGroup);
	CommonUseClientServerACS.AddCompositionItem(Group, "Company", DataCompositionComparisonType.Equal, 1);
	CommonUseClientServerACS.AddCompositionItem(Settings.Filter, "Project", DataCompositionComparisonType.Equal, 1);

	YAxUnit.ExpectThat(CommonUseClientServerACS.FindFilterItemsAndGroups(Settings.Filter, "Company").Count()).Equal(1);

	CommonUseClientServerACS.DeleteFilterItems(Settings.Filter, "Company");

	YAxUnit.ExpectThat(CommonUseClientServerACS.FindFilterItemsAndGroups(Settings.Filter, "Company").Count()).Equal(0);
	YAxUnit.ExpectThat(CommonUseClientServerACS.FindFilterItemsAndGroups(Settings.Filter, "Project").Count()).Equal(1);

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewTable(ColumnName, Values)

	Result = New ValueTable;
	Result.Columns.Add(ColumnName);
	For Each Value In StrSplit(Values, ",") Do
		Result.Add()[ColumnName] = Value;
	EndDo;

	Return Result;

EndFunction

#EndRegion
