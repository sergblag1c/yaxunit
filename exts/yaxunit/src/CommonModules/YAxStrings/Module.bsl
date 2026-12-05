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

// Joins two strings using the specified delimiter.
//
// Limitations:
// - The method does not modify the source and additional strings, it creates a new string based on them.
//
// Parameters:
// SourceString - String - The string the additional string will be appended to.
// AdditionalString - String - The string to append to the source string.
// Delimiter - String - A character or a set of characters used to separate the source and additional strings. 
//                        The semicolon (";") is used by default.
//
// Returns:
// String - A new string formed by joining the source and additional strings with the specified delimiter. 
//          If the additional string is empty, the source string is returned. 
//          If the source string is empty and the additional one is not, the additional string is returned.
//
// Example:
// SourceString = "Hello";
// AdditionalString = "World";
// Delimiter = " ";
// Result = AppendString(SourceString, AdditionalString, Delimiter); // The result will be "Hello World".
Function AppendString(SourceString, AdditionalString, Delimiter = ";") Export
	
	If Not IsBlankString(AdditionalString) Then
		
		If Not IsBlankString(SourceString) Then
			Return String(SourceString) + Delimiter + String(AdditionalString);
		Else
			Return String(AdditionalString);
		EndIf;
		
	EndIf;
	
	Return String(SourceString);
	
EndFunction

// Splits a string into substrings using the specified delimiter.
//
// Limitations:
// - The method does not modify the source string, it creates a new array of strings based on it.
// - Unlike StrSplit, the whole passed string is used as a delimiter, not any of the characters it contains.
// - Trims insignificant characters to the left of the first significant character in the string,
//   and spaces to the right of the last significant character in the string.
//
// Parameters:
// Value - String - The string to split into substrings.
// Delimiter - String - A character or a set of characters used to split the string into substrings. The semicolon (";") is used by default.
//
// Returns:
// Array of String - An array of strings containing the substrings produced by splitting the source string. 
//                    If the source string is empty, an empty array is returned.
//
// Example:
// Value = "Hello; World; How are you?";
// Delimiter = "; ";
// Result = SplitString(Value, Delimiter); // The result will be ["Hello", "World", "How are you?"].
Function SplitString(Val Value, Delimiter = ";") Export
	
	UniversalDelimiterCode = 5855;
	UniversalDelimiter = Char(UniversalDelimiterCode);
	ModifiedString = StrReplace(Value, Delimiter, UniversalDelimiter);
	
	StringArray = ?(ModifiedString = "", New Array, StrSplit(ModifiedString, UniversalDelimiter));
	
	For Index = 0 To StringArray.UBound() Do
		StringArray[Index] = TrimAll(StringArray[Index]);
	EndDo;
		
	Return StringArray;
	
EndFunction

// Creates a string consisting of the specified number of identical characters.
//
// Parameters:
// Character - String - The character the string will be built from.
// Count - Number - The number of characters in the created string.
//
// Returns:
// String - A new string consisting of the specified number of identical characters.
//
// Example:
// Character = "a";
// Count = 5;
// Result = StringOfChars(Character, Count); // The result will be "aaaaa".
Function StringOfChars(Character, Count) Export
	
	Return StrConcat(New Array(Count + 1), Character);
	
EndFunction

// Pads the string on the right with the specified character up to the specified length.
//
// Limitations:
// - The method does not modify the source string, it creates a new string based on it.
// - If the source string is already longer than or equal to the expected length, no padding is performed.
//
// Parameters:
// SourceString - String - The string to pad.
// ExpectedLength - Number - The desired length of the resulting string.
// Character - String - The character the string will be padded with. A space (" ") is used by default.
//
// Returns:
// String - A new string padded on the right with the specified character up to the specified length. 
//          If the source string is already longer than or equal to the expected length, the source string is returned unchanged.
//
// Example:
// SourceString = "Test";
// ExpectedLength = 10;
// Character = " ";
// Result = YAxStrings.PadRight(SourceString, ExpectedLength, Character); // The result will be "Test      " (6 spaces on the right).
// Result = YAxStrings.PadRight("123", 5, "0"); // The result will be "12300".
Function PadRight(SourceString, ExpectedLength, Character = " ") Export
	
	If StrLen(Character) <> 1 Then
		Raise YAxExceptions.IncorrectMethodParameters("YAxStrings.PadRight", "The character must be 1 character long");
	EndIf;
	
	StringLength = StrLen(SourceString);
	
	If ExpectedLength > StringLength Then
		Return String(SourceString) + StringOfChars(Character, ExpectedLength - StringLength);
	Else
		Return SourceString;
	EndIf;
	
EndFunction

// Returns a string containing all Russian letters in the specified case.
//
// Parameters:
// LowerCase - Boolean - If the value is `True`, lowercase letters will be used in the created string. 
//                          `True` by default.
// UpperCase - Boolean - If the value is `True`, uppercase letters will be used in the created string. 
//                           `False` by default.
//
// Returns:
// String - A new string containing all Russian letters in the specified case. 
//          If both parameters LowerCase and UpperCase are `True`, letters in both cases will be used in the created string.
//
// Example:
// Result = RussianLetters(True, False); // The result will be "абвгдеёжзийклмнопрстуфхцчшщъыьэюя".
// Result = RussianLetters(False, True); // The result will be "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ".
// Result = RussianLetters(True, True); // The result will be "абвгдеёжзийклмнопрстуфхцчшщъыьэюяАБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ".
Function RussianLetters(LowerCase = True, UpperCase = False) Export
	
	Return Letters("абвгдеёжзийклмнопрстуфхцчшщъыьэюя", LowerCase, UpperCase);
	
EndFunction

// Returns a string containing all English letters in the specified case.
//
// Parameters:
// LowerCase - Boolean - If the value is `True`, lowercase letters will be used in the created string. 
//                          `True` by default.
// UpperCase - Boolean - If the value is `True`, uppercase letters will be used in the created string. 
//                           `False` by default.
//
// Returns:
// String - A new string containing all English letters in the specified case. 
//          If both parameters LowerCase and UpperCase are `True`, letters in both cases will be used in the created string.
//
// Example:
// Result = EnglishLetters(True, False); // The result will be "abcdefghijklmnopqrstuvwxyz".
// Result = EnglishLetters(False, True); // The result will be "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
// Result = EnglishLetters(True, True); // The result will be "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ".
Function EnglishLetters(LowerCase = True, UpperCase = False) Export
	
	Return Letters("abcdefghijklmnopqrstuvwxyz", LowerCase, UpperCase);
	
EndFunction

// Returns a string containing all digits.
//
// Returns:
// String - A new string containing all digits "1234567890".
//
// Example:
// Result = Digits(); // The result will be "1234567890".
Function Digits() Export
	
	Return "1234567890";
	
EndFunction

// Compares two software versions.
//
// Limitations:
// - Versions must be represented in the "X.X.X.X" format, where X is an integer.
//
// Parameters:
// Version1 - String - The first version to compare.
// Version2 - String - The second version to compare.
//
// Returns:
// Number - The result of the versions comparison: 1 if Version1 is greater than Version2,
//          0 if the versions are equal, -1 if Version1 is less than Version2.
//
// Example:
// Result = CompareVersions("1.0.0", "1.1.0"); // The result will be -1.
// Result = CompareVersions("1.1.0", "1.0.0"); // The result will be 1.
// Result = CompareVersions("1.0.0", "1.0.0"); // The result will be 0.
// Result = CompareVersions("1.2.3.4", "1.2.3"); // The result will be 1.
// Result = CompareVersions("1.2.3", "1.2.3.4"); // The result will be -1.
Function CompareVersions(Version1, Version2) Export
	
	Version1Parts = StrSplit(Version1, ".");
	Version2Parts = StrSplit(Version2, ".");
	
	Version1PartsCount = Version1Parts.Count();
	Version2PartsCount = Version2Parts.Count();
	
	PartsCount = Max(Version1PartsCount, Version2PartsCount);
	
	For Ind = Version1PartsCount To PartsCount - 1 Do
		Version1Parts.Add("0");
	EndDo;
	
	For Ind = Version2PartsCount To PartsCount - 1 Do
		Version2Parts.Add("0");
	EndDo;
	
	Result = 0;
	
	For Digit = 0 To PartsCount - 1 Do
		
		Result = Number(Version1Parts[Digit]) - Number(Version2Parts[Digit]);
		If Result <> 0 Then
			Break;
		EndIf;
		
	EndDo;
	
	Return Max(Min(Result, 1), -1);
	
EndFunction

// Compares versions
// 
// Limitations:
// - Versions must be represented in the "X.X.X.X" format, where X is an integer.
// 
// Parameters:
//  TestedVersion - String - The version under test
//  BaseVersion - String - The base version to compare with
// 
// Returns:
//  Boolean - The tested version is greater than the base one
//
// Example:
// Result = IsVersionGreater("1.1.0", "1.0.0"); // The result will be True
// Result = IsVersionGreater("1.0.0", "1.1.0"); // The result will be False
// Result = IsVersionGreater("1.0.0", "1.0.0"); // The result will be False
Function IsVersionGreater(TestedVersion, BaseVersion) Export
	
	Return CompareVersions(TestedVersion, BaseVersion) > 0;
	
EndFunction

// Checks that the passed value is a string representation of a universally unique identifier
//
// Limitations:
// - Only the string format is checked, not its content
// - The string must be in the "XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX" format, where X is a hexadecimal digit
//
// Parameters:
//  Value - String - The string to check
//
// Returns:
//  Boolean - True if the string matches the UUID format
//
// Example:
// Result = IsUuidString("123e4567-e89b-12d3-a456-426614174000"); // The result will be True
// Result = IsUuidString("123e4567-e89b-12d3-a456"); // The result will be False
// Result = IsUuidString(""); // The result will be False
Function IsUuidString(Value) Export
	
	If TypeOf(Value) <> Type("String") Then
		Return False;
	EndIf;
	
	Template = "XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX";
	
	If StrLen(Template) <> StrLen(Value) Then
		Return False;
	EndIf;
	
	For Position = 1 To StrLen(Value) Do
		TemplateCharCode = CharCode(Template, Position);
		ValueCharCode = CharCode(Value, Position);
		
		If TemplateCharCode = 88 // X
			And ((ValueCharCode < 48 Or ValueCharCode > 57) // 0..9
			And (ValueCharCode < 97 Or ValueCharCode > 102) // a..f
			And (ValueCharCode < 65 Or ValueCharCode > 70)) // A..F
			Or TemplateCharCode = 45 And ValueCharCode <> 45 Then // -
				Return False;
		EndIf;
	EndDo;
	
	Return True;
	
EndFunction

// Builds a set of unique strings from a set of strings.
// Comparison is case-insensitive.
// 
// Parameters:
//  NonUniqueStrings - Array Of String
// 
// Returns:
//  Array Of String - Unique strings
//
// Example:
//  NonUniqueStrings = New Array;
//  NonUniqueStrings.Add("String1");
//  NonUniqueStrings.Add("String2");
//  NonUniqueStrings.Add("String1");
//  Result = YAxStrings.UniqueStrings(NonUniqueStrings); // The result will be ["String1", "String2"]
Function UniqueStrings(NonUniqueStrings) Export
	
	If Not ValueIsFilled(NonUniqueStrings) Then
		Return NonUniqueStrings;
	EndIf;
	
	Hash = New Map();
	
	Result = New Array;
	
	For Each Item In NonUniqueStrings Do
		CacheKey = Lower(Item);
		If Hash[CacheKey] = Undefined Then
			Result.Add(Item);
			Hash.Insert(CacheKey, 1);
		EndIf;
	EndDo;
	
	Return Result;
	
EndFunction

// Checks whether the passed string is a suitable variable name - it must meet the variable naming requirements
// 
// Parameters:
//  VariableName - String
// 
// Returns:
//  Boolean - This is a valid variable name
//
// Example:
//  Result = YAxStrings.IsValidVariableName("MyVariable1"); // The result will be True
//  Result = YAxStrings.IsValidVariableName("1MyVariable"); // The result will be False
//  Result = YAxStrings.IsValidVariableName("My Variable"); // The result will be False
Function IsValidVariableName(VariableName) Export
	
	Try
		Check = New Structure;
		Check.Insert(VariableName);
		Return True;
	Except
		Return False;
	EndTry;
	
EndFunction

// Gets a string in the platform language from a set of strings in different platform languages.
// 
// Parameters:
//  MultilingualString - String - Strings in different languages separated by ";" (semicolon). 
//    A string in one language consists of the language code specified in the metadata, an "=" (equals) character and the text of the string itself in that language
//    in single quotes, double quotes or without quotes (when only one language is specified).
// 
// Returns:
//  String - The localized platform message
//
// Example:
//  MultilingualString = "ru = ""Привет""" + ";" + "en = ""Hello""" ;
//  // The result depends on the current platform locale (see YAxEnvironment.PlatformLocale)
//  Result = YAxStrings.LocalizedPlatformMessage(MultilingualString); // "Привет" for ru
//  Result = YAxStrings.LocalizedPlatformMessage(MultilingualString); // "Hello" for en
Function LocalizedPlatformMessage(MultilingualString) Export
	
	//@skip-check bsl-nstr-string-literal-format
	Return NStr(MultilingualString, YAxEnvironment.PlatformLocale());
	
EndFunction

// Checks whether the string is numeric
// 
// Parameters:
//  Text - String - The string to check
// 
// Returns:
//  Boolean - True if the string is numeric
//
// Example:
//  Result = YAxStrings.IsNumericString("123.45"); // The result will be True
//  Result = YAxStrings.IsNumericString("-123"); // The result will be True
//  Result = YAxStrings.IsNumericString("abc"); // The result will be False
//  Result = YAxStrings.IsNumericString(""); // The result will be False
Function IsNumericString(Val Text) Export
	
	Text = TrimAll(Text);
	If IsBlankString(Text) Then
		Return False;
	EndIf;
	
	MinusSignMet = False;
	DotMet = False;
	HadDigits = False;
	
	For Index = 1 To StrLen(Text) Do
		Character = Mid(Text, Index, 1);
		
		If StrFind(Digits(), Character) <> 0 Then
			HadDigits = True;
		ElsIf Character = "-" Then
			If Index <> 1 Or MinusSignMet Then
				Return False; // The minus sign may only appear at the beginning
			EndIf;
			MinusSignMet = True;
		ElsIf Character = "." Then
			If DotMet Then
				Return False; // There may be only one dot
			EndIf;
			DotMet = True;
		Else
			Return False; // Invalid character
		EndIf;
	EndDo;
	
	Return HadDigits;
	
EndFunction

// Checks that the string matches a "simple" pattern - text with asterisks.
// 
// Parameters:
//  Text - String - The string to check
//  Pattern - String - The pattern
// 
// Returns:
//  Boolean - Matches the pattern
//
// Example:
//  Result = YAxStrings.MatchesPattern("TestString", "Test*"); // The result will be True
//  Result = YAxStrings.MatchesPattern("TestString", "*String"); // The result will be True
//  Result = YAxStrings.MatchesPattern("TestString", "Test*ing"); // The result will be True
//  Result = YAxStrings.MatchesPattern("TestString", "NotTest*"); // The result will be False
Function MatchesPattern(Text, Pattern) Export
	
	Result = Undefined;
	
	If IsSimplePattern(Text, Pattern, Result) Then
		Return Result;
	EndIf;
	
	Length = StrLen(Text);
	Blocks = StrSplit(Pattern, "*", True);
	
	Position = -1;
	FirstBlock = 0;
	LastBlock = Blocks.UBound();
	
	If Blocks[0] <> "" Then
		If Not StrStartsWith(Text, Blocks[0]) Then
			Return False;
		Else
			FirstBlock = 1;
			Position = Position + StrLen(Blocks[0]);
		EndIf;
	EndIf;
	
	For Ind = FirstBlock To LastBlock Do
		
		Position = Position + 1;
		Block = Blocks[Ind];
		If Block <> "" Then
			Position = StrFind(Text, Block, , Position + 1);
			If Position = 0 Then
				Return False;
			Else
				Position = Position + StrLen(Block) - 1;
			EndIf;
		EndIf;
		
	EndDo;
	
	If Block <> "" Then
		Return StrEndsWith(Text, Block);
	Else
		Return Position <= Length;
	EndIf;
	
EndFunction

#EndRegion

#Region Private

Function Letters(Letters, LowerCase, UpperCase)
	
	If LowerCase And UpperCase Then
		Return Letters + Upper(Letters);
	ElsIf LowerCase Then
		Return Letters;
	ElsIf UpperCase Then
		Return Upper(Letters);
	Else
		Return "";
	EndIf;
	
EndFunction

Function IsSimplePattern(Text, Pattern, Result)
	
	If Pattern = "" Then
		Result = False;
	ElsIf Pattern = "*" Then
		Result = ValueIsFilled(Text);
	ElsIf Not StrFind(Pattern, "*") Then
		Result = StrCompare(Text, Pattern) = 0;
	Else
		Return False;
	EndIf;
	
	Return True;
	
EndFunction

#EndRegion
