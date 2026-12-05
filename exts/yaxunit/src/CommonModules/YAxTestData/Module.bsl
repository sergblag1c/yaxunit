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

#Region Public

// Creates a new item and returns its reference.
//  
// Parameters:
//  Manager - Arbitrary - Catalog/chart of characteristic types manager, etc.
//  Description - String, Undefined - Item description
//  Attributes - Structure, Undefined - Item attribute values
//  WriteParameters - see YAxCommon.WriteParameters
// 
// Returns:
//  AnyRef - Reference to the created object
Function CreateItem(Manager, Description = Undefined, Attributes = Undefined, Val WriteParameters = Undefined) Export
	
	If Attributes <> Undefined Then
		Data = Attributes;
	Else
		Data = New Structure;
	EndIf;
	
	If ValueIsFilled(Description) Then
		Data.Insert("Description", Description);
	EndIf;
	
	CreatedRef = YAxTestDataInternal.CreateRecord(Manager, Data, WriteParameters, False);
	
	Return CreatedRef;
	
EndFunction

// Creates a new document and returns its reference.
//  
// Parameters:
//  Manager - Arbitrary - Catalog/chart of characteristic types manager, etc.
//  Attributes - Structure, Undefined - Item attribute values
//  WriteParameters - see YAxCommon.WriteParameters
// 
// Returns:
//  DocumentRef - Reference to the created object
Function CreateDocument(Val Manager, Attributes = Undefined, Val WriteParameters = Undefined) Export
	
	If Attributes <> Undefined Then
		Data = Attributes;
	Else
		Data = New Structure;
	EndIf;
	
	If WriteParameters = Undefined And Data.Property("WriteMode") Then
		WriteParameters = YAxCommon.WriteParameters();
		WriteParameters.WriteMode = Data.WriteMode;
		Data.Delete("WriteMode");
	EndIf;
	
	If TypeOf(Manager) = Type("String") And StrFind(Manager, ".") = 0 Then
		Manager = "Document." + Manager;
	EndIf;
	CreatedRef = YAxTestDataInternal.CreateRecord(Manager, Data, WriteParameters, False);
	
	Return CreatedRef;
	
EndFunction

// Creates a new folder
//  
// Parameters:
//  Manager - Arbitrary - Catalog/chart of characteristic types manager, etc.
//  Description - String, Undefined - Item description
//  Attributes - Structure, Undefined - Item attribute values
//  WriteParameters - see YAxCommon.WriteParameters
// 
// Returns:
//  AnyRef - Reference to the created folder
Function CreateFolder(Manager, Description = Undefined, Attributes = Undefined, Val WriteParameters = Undefined) Export
	
	If Attributes <> Undefined Then
		Data = Attributes;
	Else
		Data = New Structure;
	EndIf;
	
	Data.Insert("IsFolder", True);
	
	Return CreateItem(Manager, Description, Data, WriteParameters);
	
EndFunction

#Region RandomValueGeneration

// Returns a random number within the specified range.
//
// Limitations:
// - The method is not available in the web client.
//
// Parameters:
// Minimum - Number - Minimum value of the range. Defaults to 0.
// Maximum - Number - Maximum value of the range. If not specified, the maximum value for integers is used.
// DecimalDigits - Number - Number of decimal digits of the random number. Defaults to 0.
//
// Returns:
// Number - Random number within the specified range.
//
// Example:
// Result = RandomNumber(); // Result contains a random integer from 0 to the maximum value for integers.
// Result = RandomNumber(1, 10); // Result contains a random integer from 1 to 10.
// Result = RandomNumber(1, 10, 2); // Result contains a random number from 1 to 10 with two decimal digits.
Function RandomNumber(Minimum = 0, Maximum = Undefined, DecimalDigits = 0) Export
	
#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("YAxTestData.RandomNumber");
#Else
	Generator = YAxTestDataInternal.RandomNumberGenerator();
	
	If Maximum = Undefined Then
		Result = Generator.RandomNumber(Minimum);
	Else
		Result = Generator.RandomNumber(Minimum, Maximum);
	EndIf;
	
	If DecimalDigits > 0 Then
		Multiplier = Pow(10, DecimalDigits);
		Result = Result + Round(Generator.RandomNumber(0, Multiplier) / Multiplier, DecimalDigits);
	EndIf;
	
	Return Result;
#EndIf
	
EndFunction

// Returns a random positive number within the specified range.
//
// Limitations:
// - The method is not available in the web client.
//
// Parameters:
// Maximum - Number - Maximum value of the range. If not specified, the maximum value for integers is used.
// DecimalDigits - Number - Number of decimal digits of the random number. Defaults to 0.
//
// Returns:
// Number - Random positive number within the specified range.
//
// Example:
// Result = RandomPositiveNumber(); // Result contains a random positive integer in the range [1, MAX]
// Result = RandomPositiveNumber(10); // Result contains a random positive integer in the range [1, 10].
// Result = RandomPositiveNumber(10, 2); // Result contains a random positive number in the range [1, 10]
//                                     // Precision - two decimal digits.
Function RandomPositiveNumber(Maximum = Undefined, DecimalDigits = 0) Export
	
	Return RandomNumber(1, Maximum, DecimalDigits);
	
EndFunction

// Returns a random negative number within the specified range.
//
// Limitations:
// - The method is not available in the web client.
//
// Parameters:
// Minimum - Number - Minimum value of the range. If not specified, the minimum value for integers is used.
// DecimalDigits - Number - Number of decimal digits of the random number. Defaults to 0.
//
// Returns:
// Number - Random negative number within the specified range.
//
// Example:
// Result = RandomNegativeNumber(); // Result contains a random negative integer in the range [MIN, -1]
// Result = RandomNegativeNumber(-10); // Result contains a random negative integer in the range [-10, -1].
// Result = RandomNegativeNumber(-10, 2); // Result contains a random negative number in the range [-10, -1]
//                                       // Precision - two decimal digits.
Function RandomNegativeNumber(Val Minimum = Undefined, DecimalDigits = 0) Export
	
	If Minimum <> Undefined Then
		Minimum = -Minimum;
	EndIf;
	
	Return -RandomNumber(1, Minimum, DecimalDigits);
	
EndFunction

// Returns a random string of the specified length consisting of allowed symbols.
//
// Limitations:
// - The method is not available in the web client.
//
// Parameters:
// Length - Number - Length of the returned string. Defaults to 10.
// Prefix - String - Prefix added to the beginning of the returned string. Defaults to an empty string.
// AllowedSymbols - String - String containing symbols allowed for string generation. 
//                  If not specified, all Russian and English letters in upper and lower case
//                  as well as digits are used.
//
// Returns:
// String - Random string of the specified length consisting of allowed symbols.
//
// Example:
// Result = RandomString(); // Result contains a random string of 10 symbols
// Result = RandomString(5, "Hello "); // Result contains the string "Hello " and a random string of 5 symbols
// Result = RandomString(10, "", "abcdefghijklmnopqrstuvwxyz"); // Result contains a random string of 10 symbols
Function RandomString(Val Length = 10, Prefix = "", Val AllowedSymbols = Undefined) Export
	
	If AllowedSymbols = Undefined Then
		AllowedSymbols = YAxStrings.RussianLetters(True, True) + YAxStrings.EnglishLetters(True, True) + YAxStrings.Digits();
	EndIf;
	
	Result = "";
	SymbolCount = StrLen(AllowedSymbols);
	
	Length = Length - StrLen(Prefix);
	
	For Idx = 1 To Length Do
		
		Result = Result + Mid(AllowedSymbols, RandomNumber(1, SymbolCount), 1);
		
	EndDo;
	
	Return Prefix + Result;
	
EndFunction

// Returns a random identifier of the specified length consisting of letters and digits.
//
// Limitations:
// - The method is not available in the web client.
//
// Parameters:
// Length - Number - Length of the returned identifier. Defaults to 10.
// Prefix - String - Prefix added to the beginning of the returned identifier. Defaults to an empty string.
//
// Returns:
// String - Random identifier of the specified length consisting of letters and digits.
//
// Example:
// Result = RandomIdentifier(); // Result contains a random identifier of 10 symbols
// Result = RandomIdentifier(5, "Hello "); // Result contains the string "Hello " and a random identifier of 5 symbols
// Result = RandomIdentifier(10, "ID_"); // Result contains the string "ID_" and a random identifier of 10 symbols
Function RandomIdentifier(Val Length = 10, Val Prefix = "") Export
	
	SymbolSet = "_" + YAxStrings.RussianLetters(True, True) + YAxStrings.EnglishLetters(True, True);
	
	If IsBlankString(Prefix) Then
		Prefix = RandomString(1, "", SymbolSet);
	EndIf;
	
	SymbolSet = SymbolSet + YAxStrings.Digits();
	
	Return RandomString(Length, Prefix, SymbolSet);
	
EndFunction

// Returns a random date within the specified range.
//
// Limitations:
// - The method is not available in the web client.
//
// Parameters:
// Minimum - Date - Minimum value of the range. Defaults to 01.01.0001.
// Maximum - Date - Maximum value of the range. Defaults to 31.12.3999.
//
// Returns:
// Date - Random date within the specified range.
//
// Example:
// Result = RandomDate(); // Result contains a random date from 01.01.0001 to 31.12.3999.
// Result = RandomDate('01.01.2022', '31.12.2022'); // Result contains a random date from 01.01.2022 to 31.12.2022.
// Result = RandomDate('01.01.2022', '01.01.2022'); // Result contains the date 01.01.2022.
// // Raises the exception "Incorrect parameters of method 'RandomDate': maximum value must be greater than minimum".
// Result = RandomDate('01.01.2022', '01.01.2021');
Function RandomDate(Val Minimum = '00010101', Val Maximum = '39991231') Export
	
	If Minimum = Maximum Then
		Return Minimum;
	ElsIf Maximum < Minimum Then
		Raise YAxExceptions.IncorrectMethodParameters("RandomDate", "maximum value must be greater than minimum");
	EndIf;
	
	DateDiff = Maximum - Minimum;
	
	If DateDiff <= GeneratorMaximum() Then
		Return Minimum + RandomNumber(0, DateDiff);
	EndIf;
	
	SecondsPerDay = 86400;
	DaysCount = Int((DateDiff) / SecondsPerDay);
	
	Return Minimum + RandomNumber(0, DaysCount) * SecondsPerDay + RandomNumber(0, SecondsPerDay);
	
EndFunction

// Returns a random time in the "Time" format.
//
// Limitations:
// - The method is not available in the web client.
//
// Returns:
//  Date - Random time
Function RandomTime() Export
	
	SecondsPerDay = 60 * 60 * 24;
	
	Return '00010101000000' + RandomNumber(0, SecondsPerDay - 1);
	
EndFunction

// Returns a random date in the future starting from the current date and taking the specified interval into account.
//
// Limitations:
// - The method is not available in the web client.
//
// Parameters:
// Interval - Number - Interval value used to generate the random date. Defaults to Undefined.
// IntervalType - String - Interval type used to generate the random date.
//                Possible values: second, seconds, minute, minutes, hour, hours,
//                day, days, week, weeks, month, months, quarter, quarters, year, years.
//
// Returns:
// Date - Random date in the future starting from the current date and taking the specified interval into account.
//
// Example:
// 
// // Result contains a random date in the future starting from the current date with an interval of 30 days.
// Result = RandomFutureDate(30, "days");
// 
// // Result contains a random date in the future starting from the current date with an interval of 1 month.
// Result = RandomFutureDate(1, "months");
// 
// // Result contains a random date in the future starting from the current date with an interval of 1 year.
// Result = RandomFutureDate(1, "years");
// 
// // Result contains a random date in the future starting from the current date.
// Result = RandomFutureDate();
Function RandomFutureDate(Interval = Undefined, IntervalType = Undefined) Export
	
	//@skip-check use-non-recommended-method
	Return RandomDateAfter(CurrentDate(), Interval, IntervalType); // BSLLS:DeprecatedCurrentDate-off
	
EndFunction

// Returns a random date in the past starting from the current date and taking the specified interval into account.
//
// Limitations:
// - The method is not available in the web client.
//
// Parameters:
// Interval - Number - Interval value used to generate the random date. Defaults to Undefined.
// IntervalType - String - Interval type used to generate the random date.
//                Possible values: second, seconds, minute, minutes, hour, hours,
//                day, days, week, weeks, month, months, quarter, quarters, year, years.
//
// Returns:
// Date - Random date in the past starting from the current date and taking the specified interval into account.
//
// Example:
// 
// // Result contains a random date in the past starting from the current date with an interval of 30 days.
// Result = RandomPastDate(30, "days");
// 
// // Result contains a random date in the past starting from the current date with an interval of 1 month.
// Result = RandomPastDate(1, "months");
// 
// // Result contains a random date in the past starting from the current date with an interval of 1 year.
// Result = RandomPastDate(1, "years");
// 
// // Result contains a random date in the past starting from the current date.
// Result = RandomPastDate();
Function RandomPastDate(Interval = Undefined, IntervalType = Undefined) Export
	
	//@skip-check use-non-recommended-method
	Return RandomDateBefore(CurrentDate(), Interval, IntervalType); // BSLLS:DeprecatedCurrentDate-off
	
EndFunction

// Returns a random date after the specified date and taking the specified interval into account.
//
// Limitations:
// - The method is not available in the web client.
//
// Parameters:
// Date - Date - Start date for the random date generation.
// Interval - Number - Interval value used to generate the random date. Defaults to Undefined.
// IntervalType - String - Interval type used to generate the random date.
//                Possible values: second, seconds, minute, minutes, hour, hours,
//                day, days, week, weeks, month, months, quarter, quarters, year, years.
//
// Returns:
// Date - Random date after the specified date taking the specified interval into account.
//
// Example:
// 
// // Result contains a random date after 01.01.2022 with an interval of 30 days.
// Result = RandomDateAfter('01.01.2022', 30, "days");
// 
// // Result contains a random date after 01.01.2022 with an interval of 1 month.
// Result = RandomDateAfter('01.01.2022', 1, "months");
// 
// // Result contains a random date after 01.01.2022 with an interval of 1 year.
// Result = RandomDateAfter('01.01.2022', 1, "years");
// 
// // Result contains a random date after 01.01.2022.
// Result = RandomDateAfter('01.01.2022');
Function RandomDateAfter(Date, Interval = Undefined, IntervalType = Undefined) Export
	
	IntervalNotSet = Interval = Undefined And IntervalType = Undefined;
	
	If IntervalNotSet Then
		Return RandomDate(Date + 1);
	Else
		Minimum = Date + 1;
		Maximum = YAxCommon.AddToDate(Date, Interval, IntervalType);
		Return RandomDate(Minimum, Maximum);
	EndIf;
	
EndFunction

// Returns a random date before the specified date and taking the specified interval into account.
//
// Limitations:
// - The method is not available in the web client.
//
// Parameters:
// Date - Date - End date for the random date generation.
// Interval - Number - Interval value used to generate the random date. Defaults to Undefined.
// IntervalType - String - Interval type used to generate the random date.
//                Possible values: second, seconds, minute, minutes, hour, hours,
//                day, days, week, weeks, month, months, quarter, quarters, year, years.
//
// Returns:
// Date - Random date before the specified date taking the specified interval into account.
//
// Example:
// Result = RandomDateBefore('01.01.2022', 30, "days"); // Result contains a random date before 01.01.2022 with an interval of 30 days.
// Result = RandomDateBefore('01.01.2022', 1, "months"); // Result contains a random date before 01.01.2022 with an interval of 1 month.
// Result = RandomDateBefore('01.01.2022', 1, "years"); // Result contains a random date before 01.01.2022 with an interval of 1 year.
// Result = RandomDateBefore('01.01.2022'); // Result contains a random date before 01.01.2022.
Function RandomDateBefore(Date, Interval = Undefined, IntervalType = Undefined) Export
	
	IntervalNotSet = Interval = Undefined And IntervalType = Undefined;
	
	If IntervalNotSet Then
		Return RandomDate(, Date - 1);
	Else
		Minimum = YAxCommon.AddToDate(Date, -Interval, IntervalType);
		Maximum = Date - 1;
		Return RandomDate(Minimum, Maximum);
	EndIf;
	
EndFunction

// Returns a random IP address.
//
// Limitations:
// - The method is not available in the web client.
//
// Returns:
// String - Random IP address in the "XXX.XXX.XXX.XXX" format.
//
// Example:
// Result = RandomIPAddress(); // Result contains a random IP address in the "XXX.XXX.XXX.XXX" format.
Function RandomIPAddress() Export
	
	Parts = New Array();
	Parts.Add(RandomNumber(1, 253));
	Parts.Add(RandomNumber(1, 253));
	Parts.Add(RandomNumber(1, 253));
	Parts.Add(RandomNumber(1, 253));
	
	Return StrConcat(Parts, ".");
	
EndFunction

// Returns a random value from the specified list.
//
// Limitations:
// - The method is not available in the web client.
//
// Parameters:
// List - Array of Arbitrary - List of values the random value is selected from.
//
// Returns:
// Arbitrary - Random value from the specified list.
//
// Example:
// List = New Array("Pharmacy", "Shop", "Cafe", "Restaurant");
// Result = RandomValueFromList(List); // Result contains one of the values from the list ("Pharmacy", "Shop", "Cafe", "Restaurant").
Function RandomValueFromList(List) Export
	
	Index = RandomNumber(0, List.UBound());
	
	Return List[Index];
	
EndFunction

// Returns a random boolean value (True or False).
//
// Limitations:
// - The method is not available in the web client.
//
// Returns:
// Boolean - Random boolean value (True or False).
//
// Example:
// Result = RandomBoolean(); // Result contains one of the values: True or False.
Function RandomBoolean() Export
	
	Return RandomNumber() % 2 = 0;
	
EndFunction

// Returns a random enumeration value.
//
// Limitations:
// - The method is not available in the web client.
//
// Parameters:
//  Enumeration - EnumManager - Enumeration manager.
//              - String - name of the enumeration metadata object.
// 
// Returns:
// EnumRef - Random enumeration value.
// 
// Example:
// Enumeration = Enums.Gender;
// Result = RandomEnumValue(Enumeration); // Result contains one of the values of the "Gender" enumeration (Male, Female).
Function RandomEnumValue(Enumeration) Export
	
#If Server Then
	Return YAxTestDataInternalServer.RandomEnumValue(Enumeration);
#Else
	Return YAxTestDataInternalServerCall.RandomEnumValue(Enumeration);
#EndIf
	
EndFunction

// Returns a random predefined value of a configuration object.
// 
// Parameters:
//  Manager - String - Manager name. Examples: "Catalogs.PriceTypes", "Catalog.PriceTypes"
//          - Arbitrary - Metadata object manager. Examples: Catalogs.PriceTypes
//  Filter - Structure, Map of Arbitrary - Filter of the predefined values search (equality comparison)
// 
// Returns:
//  CatalogRef - Random predefined value of the configuration object.
//
// Example:
// Manager = "Catalogs.PriceTypes";
// Filter = New Map;
// Filter.Insert("DeletionMark", "False");
// Result = RandomPredefinedValue(Manager, Filter); // Result contains one of the predefined values
//                                                  // of the "PriceTypes" configuration object not marked for deletion.
Function RandomPredefinedValue(Manager, Filter = Undefined) Export
	
#If Server Then
	Return YAxTestDataInternalServer.RandomPredefinedValue(Manager, Filter);
#Else
	Return YAxTestDataInternalServerCall.RandomPredefinedValue(Manager, Filter);
#EndIf
	
EndFunction

// Returns a random phone number in the "+CountryCode(XXX)XXX-XX-XX" format.
//
// Limitations:
// - The method is not available in the web client.
//
// Parameters:
// CountryCode - String - Country code, "7" by default.
//
// Returns:
// String - Random phone number in the "+CountryCode(XXX)XXX-XX-XX" format.
//
// Example:
// Result = RandomPhoneNumber(); // Result contains a random phone number in the "+7(XXX)XXX-XX-XX" format.
// Result = RandomPhoneNumber("666"); // Result contains a random phone number in the "+666(XXX)XXX-XX-XX" format.
Function RandomPhoneNumber(CountryCode = "7") Export
	ThreeDigits = 999;
	TwoDigits = 99;
	
	Result = StrTemplate("+%1(%2)%3-%4-%5",
						?(IsBlankString(CountryCode), "7", CountryCode),
						PadWithZeros(RandomNumber(0, ThreeDigits), 3),
						PadWithZeros(RandomNumber(0, ThreeDigits), 3),
						PadWithZeros(RandomNumber(0, TwoDigits), 2),
						PadWithZeros(RandomNumber(0, TwoDigits), 2));
	
	Return Result;
	
EndFunction

#EndRegion

// Returns a unique string based on the prefix and a unique identifier.
//
// Limitations:
// - The method is not available in the web client.
//
// Parameters:
// Prefix - String - Prefix of the unique string. Defaults to an empty string.
//
// Returns:
// String - Unique string based on the prefix and a unique identifier.
//
// Example:
// Result = UniqueString(); // Result contains a string based on a unique identifier.
// Result = UniqueString("Prefix_"); // Result contains a string based on the "Prefix_" prefix and a unique identifier.
Function UniqueString(Prefix = "") Export
	
	Return Prefix + New UUID();
	
EndFunction

#If Not WebClient Then

// Returns the path to a created temporary file with the specified content and extension.
//
// Parameters:
// Content - Undefined, String - File content.
// ReadOnly - Boolean - If True, the file is created in read-only mode. Defaults to False.
// Extension - Undefined, String - File extension.
//
// Returns:
// String - Path to the new temporary file with the specified content and extension.
//
// Example:
// Result = NewFile("File content"); // Result contains the path to the new temporary file with the content "File content".
Function NewFile(Content = Undefined, ReadOnly = False, Extension = Undefined) Export
	
	Result = NewTempFileName(Extension);
	
	DataWriter = New DataWriter(Result);
	
	If Content <> Undefined Then
		DataWriter.WriteChars(Content);
	EndIf;
	
	DataWriter.Close();
	
	If ReadOnly Then
		CreatedFile = New File(Result);
		CreatedFile.SetReadOnly(True);
	EndIf;
	
	Return Result;
	
EndFunction

// Returns a unique temporary file name with the specified extension.
//
// Parameters:
// Extension - Undefined, String - File extension.
//
// Returns:
// String - Unique temporary file name with the specified extension.
//
// Example:
// Result = NewTempFileName("txt"); // Result contains a unique temporary file name with the "txt" extension.
// Result = NewTempFileName(); // Result contains a unique temporary file name without an extension.
Function NewTempFileName(Extension = Undefined) Export
	
	Return YAxTestDataInternal.NewTempFileName(Extension);
	
EndFunction

// Returns an array of structures containing the data of a Markdown table.
//
// Parameters:
// Rows - String - String in the Markdown format containing a table.
//
// Returns:
// Array of Structure - Array of structures containing the data of a Markdown table.
//
// Example:
// Rows = "| Header1 | Header2 |
//        || --- | --- |
//        || Value 1 | Value 2 |
//        || Value 3 | Value 4 |";
// Result = MarkdownTable(Rows); // Result contains an array of structures (Header1, Header2) with the Markdown table data.
Function MarkdownTable(Rows) Export
	
	HeaderLoaded = False;
	Result = New Array();
	Keys = "";
	
	Delimiter = "|";
	
	Lines = StrSplit(Rows, Chars.LF);
	SkipRow = False;
	
	For Each Line In Lines Do
		
		Line = TrimAll(Line);
		
		If IsBlankString(Line) Then
			Continue;
		ElsIf SkipRow Then
			SkipRow = False;
			Continue;
		ElsIf Not StrStartsWith(Line, Delimiter) Then
			If HeaderLoaded Then
				Break;
			Else
				Continue;
			EndIf;
		EndIf;
		
		Blocks = StrSplit(Line, Delimiter);
		
		If HeaderLoaded Then
			
			If Blocks.Count() <> Keys.Count() Then
				Raise StrTemplate("Number of values in the Markdown row (%1) does not match the number of headers (%2):
								|%3", Blocks.Count(), Keys.Count(), Line);
			EndIf;
			
			ResultRow = New Structure();
			For Idx = 1 To Blocks.UBound() - 1 Do
				ResultRow.Insert(Keys[Idx], TrimAll(Blocks[Idx]));
			EndDo;
			Result.Add(ResultRow);
			
		Else
			
			Keys = New Array();
			For Idx = 0 To Blocks.UBound() Do
				Keys.Add(TrimAll(Blocks[Idx]));
			EndDo;
			
			SkipRow = True; // Skipping the delimiter row
			HeaderLoaded = True;
			
		EndIf;
		
	EndDo;
	
	Return Result;
	
EndFunction

// Returns a structure containing the data of a Markdown table where the key is the value of the specified column.
//
// Limitations:
// - The method is not available in the web client.
//
// Parameters:
// KeyColumn - String - Name of the column whose value is used as a key in the returned structure.
// Rows - String - String in the Markdown format containing a table.
//
// Returns:
// Structure - Structure containing the data of a Markdown table where the key is the value of the specified column.
//
// Example:
// Rows = "| Header1 | Header2 |
//        || --- | --- |
//        || Value 1 | Value 2 |
//        || Value 3 | Value 4 |";
// // Result contains a structure with the Markdown table data where the key is the value of the "Header1" column.
// Result = MarkdownStructure("Header1", Rows);
Function MarkdownStructure(KeyColumn, Rows) Export
	
	Table = MarkdownTable(Rows);
	
	Result = New Structure();
	
	For Each Row In Table Do
		Result.Insert(Row[KeyColumn], Row);
	EndDo;
	
	Return Result;
	
EndFunction

#EndIf

// Builds an array of distinct parameter combinations
// 
// Intended for building a table of possible parameter values for a method crash test.
// 
// Parameters:
//  DefaultValues - Structure - Default parameter values.
//  ParameterValues - Structure - Arrays of values for each parameter.
// 
// Returns:
//  Array of Structure - Parameter variants.
Function ParameterVariants(DefaultValues, ParameterValues) Export
	
	Variants = New Array;
	Variants.Add(DefaultValues);
	
	Keys = YAxCollections.UnloadValues(ParameterValues, "Key");
	
	AddVariants(Variants, DefaultValues, ParameterValues, Keys, 0);
	
	Return Variants;
	
EndFunction

// Returns a test data builder for the specified metadata object.
//
// The builder has several specifics:
// 
// * The object is created when the `Write` and `Post` methods are called, while attributes are set when the setter methods are called.
// * When used on the client, all values must be serializable.
// 
// Parameters:
//  Manager - String - Metadata object manager name. Examples: "Catalogs.Products", "Documents.GoodsReceipt".
//          - Arbitrary - Metadata object manager. Examples: Catalogs.Products, Documents.GoodsReceipt
// 
// Returns:
// DataProcessorObject.YAxTestDataBuilder - Test data builder for the specified metadata object.
//
// Example:
// Builder = YAxUnit.TestData().ObjectBuilder("Catalogs.Products") // Using the fluent expression format
//   .Set("Description", "Product 1")
//   .Set("Price", 100)
//   .Write(); // Creates a product with the description "Product 1" and the price 100.
//
// Builder = YAxUnit.TestData().ObjectBuilder(Documents.GoodsReceipt); // Without using fluent expressions
// Builder.Set("Organization", Catalogs.Organizations.EmptyRef());
// Builder.Set("Warehouse", Catalogs.Warehouses.EmptyRef());
// Builder.Set("Product", Catalogs.Products.EmptyRef());
// Builder.Set("Quantity", 10);
// Builder.Post(); // Creates a goods receipt document with the specified attributes and posts it.
Function ObjectBuilder(Manager) Export
	
	Return YAxTestDataBuilderInternal.Initialize(Manager);
	
EndFunction

// Returns a builder of movements for the specified document and register.
//
// The builder has several specifics:
//
// * Movements are created when the `Write` method is called, while movement attributes are filled through the setter methods.
// * When used on the client, all values must be serializable.
//
// Parameters:
//  Document - DocumentObject, DocumentRef - Document the movements are created for.
//  RegisterName - String - Name of the register whose movements are to be created.
//
// Returns:
// DataProcessorObject.YAxTestDataBuilder - Builder of movements for the specified document and register.
//
// Example:
// Builder = MovementsBuilder(Documents.GoodsSales.CreateDocument(), "Sales")
//   .AddRow()
//   .Set("Product", Catalogs.Products.FindByDescription("Product 1"))
//   .Fake("Warehouse")
//   .Set("Quantity", 10)
//   .Write(); // Creates goods sales movements.
Function MovementsBuilder(Document, RegisterName) Export
	
	Return YAxTestDataBuilderInternal.InitializeMovementsBuilder(Document, RegisterName);
	
EndFunction

#If Server Or ThickClientOrdinaryApplication Then
// Returns a builder for creating an XDTO object.
//
// Parameters:
// TypeName - String - XDTO object type name.
// Namespace - String - XDTO object type namespace.
// Factory - XDTOFactory - Factory used to create XDTO objects. The standard XDTO factory is used by default.
//
// Returns:
// DataProcessorObject.YAxXDTOObjectBuilder - XDTO object builder.
//
// Example:
// Builder = XDTOObjectBuilder("Product", "http://example.com/namespace", New XDTOFactory());
// Builder.Set("Description", "Product 1");
// Builder.Set("Price", 100);
// Object = Builder.GetObject(); // Creates an XDTO object with the specified attributes.
//
// Builder = XDTOObjectBuilder("GoodsReceiptDocument", "http://example.com/namespace");
// Builder.Set("Organization", Catalogs.Organizations.EmptyRef());
// Builder.Set("Warehouse", Catalogs.Warehouses.EmptyRef());
// Builder.Set("Product", Catalogs.Products.EmptyRef());
// Builder.Set("Quantity", 10);
// Object = Builder.GetObject(); // Creates an XDTO object with the specified attributes.
Function XDTOObjectBuilder(TypeName, Namespace, Factory = Undefined) Export
	
	Processor = DataProcessors.YAxXDTOObjectBuilder.Create();
	Processor.Initialize(TypeName, Namespace, Factory);
	
	Return Processor;
	
EndFunction
#EndIf

// Deletes the passed objects
// 
// Parameters:
// Refs - Array of AnyRef - Array of references to the objects to be deleted.
// Privileged - Boolean - Perform the deletion in privileged mode (ignoring object rights)
Procedure Delete(Refs, Privileged = False) Export
	
	If Not ValueIsFilled(Refs) Then
		Return;
	EndIf;
	
#If Server Then
	YAxTestDataInternalServer.Delete(Refs, Privileged);
#Else
	YAxTestDataInternalServerCall.Delete(Refs, Privileged);
#EndIf
	
EndProcedure

// Marks the passed objects for deletion.
//
// Parameters:
//  Refs - Array of AnyRef - Array of references to the objects to be marked for deletion
Procedure MarkForDeletion(Refs) Export
	
	If Not ValueIsFilled(Refs) Then
		Return;
	EndIf;
	
	If TypeOf(Refs) <> Type("Array") Then
		Refs = YAxCollections.ValueToArray(Refs);
	EndIf;
	
	For Each ObjectRef In Refs Do
		YAxTestDataInternal.AddTestRecord(ObjectRef);
	EndDo;
	
EndProcedure

// Returns the faker object for generating meaningful test data
//
// Returns:
//  CommonModule.YAxFaker - see YAxFaker
Function Faker() Export
	
	Return YAxFaker;
	
EndFunction

// Returns a value table from a spreadsheet document
// 
// Parameters:
//  Template - SpreadsheetDocument, TextDocument - Source spreadsheet document
//           - String - Template name or data in the Markdown format. Possible template name variants:
//              + CommonTemplate.Template - Common template "Template"
//              + CommonTemplate.Template.Area1 - Area "Area1" of the common template "Template"
//              + DataProcessor.TestData.DataTemplate - Data processor template (the area name may also be specified) 
//  TypeDescriptions - Map of TypeDescription - Map of table column names to value types
//  ValueCache - Map of Arbitrary - Map used to store the created values
//  ReplacementValues - Map of Arbitrary - Values used for replacement
//  ObjectCreationParameters - see YAxFactory.ObjectCreationParameters
// Returns:
//  - ValueTable - For the server, data loaded from the template
//  - Array of Structure - For the client, data loaded from the template
Function LoadFromTemplate(Template,
						TypeDescriptions,
						ValueCache = Undefined,
						ReplacementValues = Undefined,
						ObjectCreationParameters = Undefined) Export
	
#If Server Then
	UseValueTable = True;
#Else
	UseValueTable = False;
#EndIf
	
	If Template = Undefined Then
		Raise "Specify the data source (Template)";
	EndIf;
	
	If Not ValueIsFilled(TypeDescriptions) Then
		Raise "Specify the description of loaded columns (TypeDescriptions)";
	EndIf;
	
	YAxChecksInternal.CheckParameterType(TypeDescriptions, "Structure, Map", "YAxTestData.LoadFromTemplate", "TypeDescriptions");
	
	FillParameters = YAxFactoryInternal.ValueTableFillParameters(ObjectCreationParameters);
	
#If Server Or ThickClientOrdinaryApplication Then
	Return YAxTestDataInternalServer.LoadFromTemplate(Template,
														TypeDescriptions,
														ValueCache,
														ReplacementValues,
														FillParameters,
														UseValueTable);
#Else
	Return YAxTestDataInternalServerCall.LoadFromTemplate(Template,
															TypeDescriptions,
															ValueCache,
															ReplacementValues,
															FillParameters,
															UseValueTable);
#EndIf
	
EndFunction

// Template load parameters.
// 
// Returns:
//  Structure - Template load parameters:
// * ValueCache - Map of Arbitrary - Map used to store the created values
// * ReplacementValues - Map of Arbitrary - Values used for replacement
// * ObjectCreationParameters - see YAxFactory.ObjectCreationParameters
// * RecordParameters - see YAxCommon.WriteParameters
Function TemplateLoadParameters() Export
	
	Parameters = New Structure;
	Parameters.Insert("ValueCache", New Map);
	Parameters.Insert("ReplacementValues", New Map);
	Parameters.Insert("ObjectCreationParameters", YAxFactory.ObjectCreationParameters());
	Parameters.Insert("RecordParameters", YAxCommon.WriteParameters());
	
	Return Parameters;
	
EndFunction

// Loads data from a template into the document movements by reference.
// 
// Parameters:
//  Document - DocumentRef
//  RegisterName - String - Short or full name of the movements register
//  Template - SpreadsheetDocument, TextDocument - Source spreadsheet document
//           - String - Template name or data in the Markdown format. Possible template name variants:
//              + CommonTemplate.Template - Common template "Template"
//              + CommonTemplate.Template.Area1 - Area "Area1" of the common template "Template"
//              + DataProcessor.TestData.DataTemplate - Data processor template (the area name may also be specified) 
//  CommonAttributes - Structure - Common attributes of the movement records
//  LoadParameters - see TemplateLoadParameters
Procedure LoadMovementsFromTemplate(Document,
									RegisterName,
									Template,
									CommonAttributes = Undefined,
									LoadParameters = Undefined) Export
	
#If Server Or ThickClientOrdinaryApplication Then
	YAxTestDataInternalServer.LoadMovementsFromTemplate(Document,
														RegisterName,
														Template,
														CommonAttributes,
														LoadParameters);
#Else
	YAxTestDataInternalServerCall.LoadMovementsFromTemplate(Document,
															RegisterName,
															Template,
															CommonAttributes,
															LoadParameters);
#EndIf
	
EndProcedure

// Loads data from a template into the infobase
// 
// Parameters:
//  TableName - String - Name of the metadata object the data is imported into
//  Template - SpreadsheetDocument, TextDocument - Source spreadsheet document
//           - String - Template name or data in the Markdown format. Possible template name variants:
//              + CommonTemplate.Template - Common template "Template"
//              + CommonTemplate.Template.Area1 - Area "Area1" of the common template "Template"
//              + DataProcessor.TestData.DataTemplate - Data processor template (the area name may also be specified) 
//  CommonAttributes - Structure - Common attributes of the movement records
//  LoadParameters - see TemplateLoadParameters
Procedure LoadFromTemplateToTable(TableName,
									Template,
									CommonAttributes = Undefined,
									LoadParameters = Undefined) Export
	
#If Server Or ThickClientOrdinaryApplication Then
	YAxTestDataInternalServer.LoadFromTemplateIntoTable(TableName,
														Template,
														CommonAttributes,
														LoadParameters);
#Else
	YAxTestDataInternalServerCall.LoadFromTemplateIntoTable(TableName,
															Template,
															CommonAttributes,
															LoadParameters);
#EndIf
	
EndProcedure

#If Server Then
// Returns a mock for `HTTPServiceRequest`.
// 
// Returns:
//  DataProcessorObject.YAxHTTPRequest - Mock
Function HTTPServiceRequest() Export
	
	Return DataProcessors.YAxHTTPServiceRequest.Create();
	
EndFunction

// Returns a mock for `HTTPConnection`.
// 
// Returns:
//  DataProcessorObject.YAxHTTPConnection - Mock
Function HTTPConnection() Export
	
	Return DataProcessors.YAxHTTPConnection.Create();
	
EndFunction

// Returns a mock for `HTTPResponse`.
// 
// Returns:
//  DataProcessorObject.YAxHTTPResponse - Mock
Function HTTPResponse() Export
	
	Return DataProcessors.YAxHTTPResponse.Create();
	
EndFunction
#EndIf

#If Server Or ThickClientOrdinaryApplication Then
// Returns a mock for ADO.RecordSet.
// 
// Parameters:
//  Columns - String - Comma-separated names of the data set columns
//  Description - String - Description, useful for debugging and checks
// 
// Returns:
//  DataProcessorObject.YAxRecordSet - ADO.RecordSet mock
Function ADORecordSet(Columns, Description = Undefined) Export
	
	Processor = DataProcessors.YAxRecordSet.Create();
	Processor.Description = Description;
	Processor.Initialize(Columns);
	
	Return Processor;
	
EndFunction

// Sets a background lock.
// 
// Parameters:
//  Lock - DataLock
//  Duration - Number - Lock duration in seconds
Procedure SetBackgroundLock(Lock, Duration = 30) Export
	
#If Server Then
	YAxTestDataInternalServer.SetBackgroundLock(Lock, Duration);
#Else
	YAxTestDataInternalServerCall.SetBackgroundLock(Lock, Duration);
#EndIf
	
EndProcedure

#EndIf

// Sets the value of a reference attribute
// 
// Parameters:
//  ObjectRef - AnyRef
//  AttributeName - String
//  AttributeValue - Arbitrary
//  WriteParameters - see YAxCommon.WriteParameters
Procedure SetAttributeValue(ObjectRef, AttributeName, AttributeValue, WriteParameters = Undefined) Export
	
	Values = New Map();
	Values.Insert(AttributeName, AttributeValue);
	SetAttributeValues(ObjectRef, Values, WriteParameters);
	
EndProcedure

// Sets the values of reference attributes.
// 
// Parameters:
//  ObjectRef - AnyRef - Reference
//  AttributeValues - Structure, Map of Arbitrary - Attribute values
//  WriteParameters - see YAxCommon.WriteParameters
Procedure SetAttributeValues(ObjectRef, AttributeValues, WriteParameters = Undefined) Export
	
#If Server Then
	YAxTestDataInternalServer.SetAttributeValues(ObjectRef, AttributeValues, WriteParameters);
#Else
	YAxTestDataInternalServerCall.SetAttributeValues(ObjectRef, AttributeValues, WriteParameters);
#EndIf
	
EndProcedure

// Generates a new value of the specified type.
//  If `TypeDescription` contains several types, a random one is selected.
// Parameters:
//  TypeDescription - TypeDescription, Type - Type of the generated value
//  FillAttributes - Structure - Attribute values used to fill the created infobase object
//                 - Undefined
// 
// Returns:
//  Arbitrary - Generated value of the specified type
Function Fake(TypeDescription, FillAttributes = Undefined) Export
	
	Return YAxTestDataInternal.Fake(TypeDescription, FillAttributes);
	
EndFunction

#If Server Then
// Returns a mock for `IntegrationServiceMessage`.
// 
// Returns:
//  DataProcessorObject.YAxIntegrationServiceMessage - Mock
Function IntegrationServiceMessage() Export
	Return DataProcessors.YAxIntegrationServiceMessage.Create();
EndFunction
#EndIf

// Finds and returns a reference to an object by the value of its attribute.
//
// Parameters:
//  MetadataObject - MetadataObject - Explicit specification of the metadata object.
//                 - Arbitrary - manager, for example, Catalogs.Products.
//                 - String - Full name of the metadata object or manager, for example, "Catalog.Products".
//                 - Type, TypeDescription - Type of the object to find
//  AttributeName   - String       - Name of the attribute the search is performed by.
//  AttributeValue  - Arbitrary    - Attribute value to search for.
//
// Returns:
//  AnyRef, Undefined - Reference to the found object or Undefined if the object is not found.
//
// Example:
//  // Searching a counterparty by INN
//  INN = "1234567890";
//  CounterpartyRef = YAxUnit.TestData().RefByAttribute("Catalog.Counterparties", "INN", INN);
//
//  If CounterpartyRef <> Undefined Then
//      Message("Found counterparty: " + CounterpartyRef);
//  Else
//      Message("Counterparty with INN " + INN + " not found.");
//  EndIf;
//
Function RefByAttribute(MetadataObject, AttributeName, AttributeValue) Export
#If Server Then
	Return YAxTestDataInternalServer.RefByAttribute(MetadataObject, AttributeName, AttributeValue);
#Else
	Return YAxTestDataInternalServerCall.RefByAttribute(MetadataObject, AttributeName, AttributeValue);
#EndIf
EndFunction

// Returns a random reference to an object from the infobase
// satisfying the specified filter conditions.
//
// Parameters:
//  MetadataObject - MetadataObject - Explicit specification of the metadata object.
//                 - Arbitrary - manager, for example, Catalogs.Products.
//                 - String - Full name of the metadata object or manager, for example, "Catalog.Products".
//                 - Type, TypeDescription - Type of the object to find
//  Filters - Array of see YAxFactory.PredicateExpression - Set of conditions, see YAxPredicates.Get
//          - see YAxFactory.PredicateExpression
//          - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate
//          - Structure, Map of Arbitrary - Simple filter by "key-value" fields.
//          - Undefined - The filter is not used.
//
// Returns:
//  AnyRef, Undefined - Random reference to the found object or Undefined if nothing is found.
//
// Example:
//  // Searching a random contract with the "WithBuyer" type
//  Filter = New Structure;
//  Filter.Insert("ContractType", Enums.CounterpartyContractTypes.WithBuyer);
//
//  RandomContract = YAxUnit.TestData().RandomRef("Catalog.CounterpartyContracts", Filter);
//
//  If RandomContract <> Undefined Then
//      Message("Found random contract: " + RandomContract);
//  EndIf;
//
Function RandomRef(MetadataObject, Filters = Undefined) Export
	
	Return YAxQueries.RandomRecord(MetadataObject, Filters);
	
EndFunction

// Finds and returns a reference to an object by a value
// checked against the standard attributes (Code, Description) and the main presentation.
//
// Parameters:
//  MetadataObject - MetadataObject - Explicit specification of the metadata object.
//                 - Arbitrary - manager, for example, Catalogs.Products.
//                 - String - Full name of the metadata object or manager, for example, "Catalog.Products".
//                 - Type, TypeDescription - Type of the object to find
//  Value           - String, Number, UUID - Value to search for.
//  Filters - Array of see YAxFactory.PredicateExpression - Set of conditions, see YAxPredicates.Get
//          - see YAxFactory.PredicateExpression
//          - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate
//          - Structure, Map of Arbitrary - Simple filter by "key-value" fields.
//          - Undefined - The filter is not used.
//
// Returns:
//  AnyRef, Undefined - Reference to the found object or Undefined if the object is not found.
//
// Example:
//  // Searching an organization by description
//  OrganizationName = "Main organization";
//  OrganizationRef = YAxUnit.TestData().Ref("Catalog.Organizations", OrganizationName);
//
//  If OrganizationRef <> Undefined Then
//      Message("Found organization: " + OrganizationRef);
//  EndIf;
//
//  // Searching a user by code with an additional filter
//  UserCode = "00-000001";
//  Filter = New Structure("IsInvalid", False);
//  UserRef = YAxUnit.TestData().Ref(Catalogs.Users, UserCode, Filter);
//
//  If UserRef <> Undefined Then
//      Message("Found active user: " + UserRef);
//  EndIf;
//
Function Ref(MetadataObject, Value, Val Filters = Undefined) Export
#If Server Then
	Return YAxTestDataInternalServer.Ref(MetadataObject, Value, Filters);
#Else
	If YAxPredicatesInternalClientServer.IsCommonModulePredicate(Filters) Then
		Filters = Filters.Get();
	EndIf;
	Return YAxTestDataInternalServerCall.Ref(MetadataObject, Value, Filters);
#EndIf
EndFunction

#EndRegion

#Region Private

Procedure AddVariants(Variants, BaseStructure, ParameterValues, Keys, Idx)
	
	If Idx > Keys.UBound() Then
		Return;
	EndIf;
	
	ParameterName = Keys[Idx];
	For Each Value In ParameterValues[ParameterName] Do
		
		Variant = YAxCollections.CopyStructure(BaseStructure);
		Variant[ParameterName] = Value;
		Variants.Add(Variant);
		
		AddVariants(Variants, Variant, ParameterValues, Keys, Idx + 1);
		
	EndDo;

EndProcedure

Function GeneratorMaximum()
	
	Return 4294967295;
	
EndFunction

// Pads a number with leading zeros up to the specified width.
//
// Parameters:
//  Value - Number - Number to pad
//  Width - Number - Required width
//
// Returns:
//  String - Number padded with leading zeros
Function PadWithZeros(Value, Width)
	
	Result = String(Value);
	While StrLen(Result) < Width Do
		Result = "0" + Result;
	EndDo;
	
	Return Result;
	
EndFunction

#EndRegion
