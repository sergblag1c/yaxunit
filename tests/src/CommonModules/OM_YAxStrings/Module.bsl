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
		.AddTest("AppendString")
		.AddTest("StringOfChars")
		.AddTest("PadRight")
		.AddTest("CompareVersions")
		.AddTest("UniqueStrings")
		.AddTest("MatchesPattern")
		.AddTest("SplitString")
		.AddTest("RussianLetters")
		.AddTest("EnglishLetters")
		.AddTest("Digits")
		.AddTest("IsVersionGreater")
		.AddTest("IsUuidString")
		.AddTest("IsValidVariableName")
		.AddTest("LocalizedPlatformMessage");

EndProcedure

Procedure AppendString() Export
	
	Variants = YAxUnit.Variants("Source, Addition, Separator, Result")
		.Add("1", "2", "+", "1+2")
		.Add("", "2", "+", "2")
		.Add("1", "", "+", "1")
		.Add(Undefined, "2", "+", "2")
		.Add("1", "2", Undefined, "12")
		.GetVariants();

	For Each Variant In Variants Do
		
		Result = YAxStrings.AppendString(Variant.Source, Variant.Addition, Variant.Separator);
		
		Message = StrTemplate("AppendString(%1, %2, %3)", Variant.Source, Variant.Addition, Variant.Separator);
		YAxUnit.ExpectThat(Result, Message).Equal(Variant.Result);
		
	EndDo;

EndProcedure

Procedure StringOfChars() Export
	
	Variants = YAxUnit.Variants("Char, Count, Result")
		.Add("1", 1, "1")
		.Add("12", 0, "")
		.Add("12", 2, "1212")
		.GetVariants();
		
	For Each Variant In Variants Do
		
		Result = YAxStrings.StringOfChars(Variant.Char, Variant.Count);
		YAxUnit.ExpectThat(Result, StrTemplate("%1 * %2", Variant.Char, Variant.Count))
			.Equal(Variant.Result);
		
	EndDo;

EndProcedure

Procedure PadRight() Export
	
	// Padding with spaces (by default)
	YAxUnit.ExpectThat(YAxStrings.PadRight("Test", 10)).Equal("Test      ");
	YAxUnit.ExpectThat(YAxStrings.PadRight("123", 5)).Equal("123  ");

	// Padding with another character
	YAxUnit.ExpectThat(YAxStrings.PadRight("123", 5, "0")).Equal("12300");
	YAxUnit.ExpectThat(YAxStrings.PadRight("Test", 10, "-")).Equal("Test------");

	// The string is already of the required length - must not be padded
	YAxUnit.ExpectThat(YAxStrings.PadRight("Test", 4)).Equal("Test");
	YAxUnit.ExpectThat(YAxStrings.PadRight("123", 3, "0")).Equal("123");

	// The string is longer than expected - must not be padded
	YAxUnit.ExpectThat(YAxStrings.PadRight("TestString", 4)).Equal("TestString");
	YAxUnit.ExpectThat(YAxStrings.PadRight("12345", 3, "0")).Equal("12345");

	// Empty string
	YAxUnit.ExpectThat(YAxStrings.PadRight("", 5)).Equal("     ");
	YAxUnit.ExpectThat(YAxStrings.PadRight("", 3, "0")).Equal("000");

	// Padding to length 1
	YAxUnit.ExpectThat(YAxStrings.PadRight("", 1)).Equal(" ");
	YAxUnit.ExpectThat(YAxStrings.PadRight("", 1, "X")).Equal("X");

	// Error when a character of length other than 1 is passed
	YAxUnit.ExpectThat(YAxStrings)
		.Method("PadRight", YAxCollections.ValueToArray("Test", 10, "12"))
		.ThrowsException("The character must be 1 character long");
	YAxUnit.ExpectThat(YAxStrings)
		.Method("PadRight", YAxCollections.ValueToArray("Test", 10, ""))
		.ThrowsException("The character must be 1 character long");

EndProcedure

Procedure CompareVersions() Export
	
	Variants = YAxUnit.Variants("Version1, Version2, Result")
		.Add("1", "1", 0)
		.Add("1.2.3.4", "1.3", -1)
		.Add("1.2.3", "1.2", 1)
		.Add("1.2.3.999", "1.2.3.1", 1)
		.Add("1.2.3.1", "1.2.3.999", -1)
		.GetVariants();
		
	For Each Variant In Variants Do
		
		Result = YAxStrings.CompareVersions(Variant.Version1, Variant.Version2);
		YAxUnit.ExpectThat(Result, StrTemplate("%1 and %2", Variant.Version1, Variant.Version2))
			.Equal(Variant.Result);
		
	EndDo;

EndProcedure

Procedure UniqueStrings() Export
	
	Input = StrSplit("One,one, one,check", ",");

	YAxUnit.ExpectThat(YAxStrings.UniqueStrings(Input))
		.Contains("One")
		.DoesNotContain("one")
		.Contains(" one")
		.Contains("check")
		.HasLength(3);

EndProcedure

Procedure MatchesPattern() Export
	
	Text = "123321";
	YAxUnit.ExpectThat(YAxStrings.MatchesPattern(Text, "*"))
		.IsTrue();
	YAxUnit.ExpectThat(YAxStrings.MatchesPattern(Text, "*23321"))
		.IsTrue();
	YAxUnit.ExpectThat(YAxStrings.MatchesPattern(Text, "12332*"))
		.IsTrue();
	YAxUnit.ExpectThat(YAxStrings.MatchesPattern(Text, "1*32*"))
		.IsTrue();
	YAxUnit.ExpectThat(YAxStrings.MatchesPattern(Text, "1*"))
		.IsTrue();
	YAxUnit.ExpectThat(YAxStrings.MatchesPattern(Text, "*1"))
		.IsTrue();
	YAxUnit.ExpectThat(YAxStrings.MatchesPattern(Text, "1*1"))
		.IsTrue();
	YAxUnit.ExpectThat(YAxStrings.MatchesPattern(Text, "2*"))
		.IsFalse();
	YAxUnit.ExpectThat(YAxStrings.MatchesPattern(Text, "*2"))
		.IsFalse();
	YAxUnit.ExpectThat(YAxStrings.MatchesPattern(Text, "*21*"))
		.IsFalse();
	YAxUnit.ExpectThat(YAxStrings.MatchesPattern(Text, "*33*"))
		.IsTrue();
	YAxUnit.ExpectThat(YAxStrings.MatchesPattern(Text, "*3*3*"))
		.IsFalse();

EndProcedure

Procedure SplitString() Export
	Variants = YAxUnit.Variants("String, Separator, ExpectedArray")
		.Add("a;b;c", ";", YAxCollections.ValueToArray("a", "b", "c"))
		.Add("a; b; c", "; ", YAxCollections.ValueToArray("a", "b", "c"))
		.Add("", ";", New Array)
		.Add(" a ; b ; c ", ";", YAxCollections.ValueToArray("a", "b", "c"))
		.GetVariants();
	For Each Variant In Variants Do
		Result = YAxStrings.SplitString(Variant.String, Variant.Separator);
		YAxUnit.ExpectThat(Result, StrTemplate("SplitString(%1, %2)", Variant.String, Variant.Separator))
			.Equal(Variant.ExpectedArray);
	EndDo;
EndProcedure

Procedure RussianLetters() Export
	YAxUnit.ExpectThat(YAxStrings.RussianLetters(True, False)).Equal("абвгдеёжзийклмнопрстуфхцчшщъыьэюя");
	YAxUnit.ExpectThat(YAxStrings.RussianLetters(False, True)).Equal("АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ");
	YAxUnit.ExpectThat(YAxStrings.RussianLetters(True, True)).Equal("абвгдеёжзийклмнопрстуфхцчшщъыьэюяАБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ");
EndProcedure

Procedure EnglishLetters() Export
	YAxUnit.ExpectThat(YAxStrings.EnglishLetters(True, False)).Equal("abcdefghijklmnopqrstuvwxyz");
	YAxUnit.ExpectThat(YAxStrings.EnglishLetters(False, True)).Equal("ABCDEFGHIJKLMNOPQRSTUVWXYZ");
	YAxUnit.ExpectThat(YAxStrings.EnglishLetters(True, True)).Equal("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ");
EndProcedure

Procedure Digits() Export
	YAxUnit.ExpectThat(YAxStrings.Digits()).Equal("1234567890");
EndProcedure

Procedure IsVersionGreater() Export
	YAxUnit.ExpectThat(YAxStrings.IsVersionGreater("2.0.0", "1.9.9")).IsTrue();
	YAxUnit.ExpectThat(YAxStrings.IsVersionGreater("1.0.0", "1.0.0")).IsFalse();
	YAxUnit.ExpectThat(YAxStrings.IsVersionGreater("1.0.0", "2.0.0")).IsFalse();
EndProcedure

Procedure IsUuidString() Export
	YAxUnit.ExpectThat(YAxStrings.IsUuidString("123e4567-e89b-12d3-a456-426614174000")).IsTrue();
	YAxUnit.ExpectThat(YAxStrings.IsUuidString("not-a-guid")).IsFalse();
	YAxUnit.ExpectThat(YAxStrings.IsUuidString(123)).IsFalse();
EndProcedure

Procedure IsValidVariableName() Export
	YAxUnit.ExpectThat(YAxStrings.IsValidVariableName("VariableName")).IsTrue();
	YAxUnit.ExpectThat(YAxStrings.IsValidVariableName("1Name")).IsFalse();
	YAxUnit.ExpectThat(YAxStrings.IsValidVariableName("")).IsFalse();
EndProcedure

Procedure LocalizedPlatformMessage() Export
	ExpectedValue = ?(YAxEnvironment.UsesEnglishPlatformLocale(), "Hello", "Привет");
	YAxUnit.ExpectThat(YAxStrings.LocalizedPlatformMessage("ru='Привет';en='Hello'")).Equal(ExpectedValue);
EndProcedure

Procedure IsNumericString() Export
	// Valid numeric strings
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("123")).IsTrue();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("123.45")).IsTrue();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("-123")).IsTrue();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("-123.45")).IsTrue();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("0")).IsTrue();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("0.0")).IsTrue();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString(".5")).IsTrue();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("-.5")).IsTrue();

	// Strings with spaces (must be trimmed)
	YAxUnit.ExpectThat(YAxStrings.IsNumericString(" 123 ")).IsTrue();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString(" -123.45 ")).IsTrue();

	// Invalid strings - without digits
	YAxUnit.ExpectThat(YAxStrings.IsNumericString(".")).IsFalse();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("-")).IsFalse();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("-.")).IsFalse();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("")).IsFalse();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("   ")).IsFalse();

	// Invalid strings - with not allowed characters
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("abc")).IsFalse();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("12a")).IsFalse();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("12.34.56")).IsFalse();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("12-34")).IsFalse();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("--123")).IsFalse();
	YAxUnit.ExpectThat(YAxStrings.IsNumericString("12-")).IsFalse();
EndProcedure

#EndRegion
