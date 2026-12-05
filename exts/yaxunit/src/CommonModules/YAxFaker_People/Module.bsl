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

// Returns a random first name.
//
// Parameters:
//  Sex - String - see YAxFaker_People.PersonSex
//
// Returns:
//	String - Random name matching the specified sex (or a random one if the sex is not specified).
//
// Example:
//  RandomMaleName = YAxFaker_People.Name(YAxFaker_People.PersonSex().Male);
//  SomeName = YAxFaker_People.Name();
Function Name(Sex = Undefined) Export
	
	PersonSexValue = DeterminePersonSexFromParameter(Sex);
	
	If PersonSexValue = PersonSex().Male  Then
		DictionaryValues = MaleFirstNamesDictionary();
	ElsIf PersonSexValue = PersonSex().Female Then
		DictionaryValues = FemaleFirstNamesDictionary();
	EndIf;
	
	Return YAxFakerInternal.RandomValueFromDictionary(DictionaryValues);
	
EndFunction

// Returns a random last name.
//
// Parameters:
//  Sex - String - see YAxFaker_People.PersonSex
//
// Returns:
//	String - Random last name matching the specified sex (or a random one if the sex is not specified).
//
// Example:
//  RandomFemaleLastName = YAxFaker_People.LastName(YAxFaker_People.PersonSex().Female);
//  SomeLastName = YAxFaker_People.LastName();
Function LastName(Sex = Undefined) Export
	
	PersonSexValue = DeterminePersonSexFromParameter(Sex);
	
	If PersonSexValue = PersonSex().Male  Then
		DictionaryValues = MaleLastNamesDictionary();
	ElsIf PersonSexValue = PersonSex().Female Then
		DictionaryValues = FemaleLastNamesDictionary();
	EndIf;
	
	Return YAxFakerInternal.RandomValueFromDictionary(DictionaryValues);
	
EndFunction

// Returns a random middle name (patronymic).
//
// Parameters:
//  Sex - String - see YAxFaker_People.PersonSex
//
// Returns:
//	String - Random middle name matching the specified sex (or a random one if the sex is not specified).
//
// Example:
//  RandomMaleMiddleName = YAxFaker_People.MiddleName(YAxFaker_People.PersonSex().Male);
//  SomeMiddleName = YAxFaker_People.MiddleName();
Function MiddleName(Sex = Undefined) Export
	
	PersonSexValue = DeterminePersonSexFromParameter(Sex);
	
	If PersonSexValue = PersonSex().Male  Then
		DictionaryValues = MaleMiddleNamesDictionary();
	ElsIf PersonSexValue = PersonSex().Female Then
		DictionaryValues = FemaleMiddleNamesDictionary();
	EndIf;
	
	Return YAxFakerInternal.RandomValueFromDictionary(DictionaryValues);
	
EndFunction

// Returns a random last name, first name and middle name as a single string.
//
// Parameters:
//  Sex - String - see YAxFaker_People.PersonSex
//
// Returns:
//	String - Random last name, first name and middle name matching the specified sex (or a random one if the sex is not specified), separated by spaces.
//
// Example:
//  RandomFemaleFullName = YAxFaker_People.FullName(YAxFaker_People.PersonSex().Female);
//  SomeFullName = YAxFaker_People.FullName();
Function FullName(Sex = Undefined) Export
	
	PersonSexValue = DeterminePersonSexFromParameter(Sex);
	
	Return StrTemplate(
		"%1 %2 %3",
		LastName(PersonSexValue),
		Name(PersonSexValue),
		MiddleName(PersonSexValue));
	
EndFunction

// Generates a random INN of a natural person.
//
// Returns:
// 	String - Random valid INN of a natural person (12 digits).
//
// Example:
//  RandomINN = YAxFaker_People.INN();
Function INN() Export
	Return YAxTestData.Faker().Companies().INN(, True);
EndFunction

// Generates a random SNILS.
// The check number algorithm is taken from open sources.
//
// Returns:
//  String - Random valid SNILS in the format "XXX-XXX-XXX XX".
//
// Example:
//  RandomSNILS = YAxFaker_People.SNILS();
Function SNILS() Export
	// https://en.wikipedia.org/wiki/Check_digit
	SnilsParts = New Array();
	SnilsParts.Add(ZeroPad(YAxTestData.RandomNumber(100, 999), 3));
	SnilsParts.Add(ZeroPad(YAxTestData.RandomNumber(0, 999), 3));
	SnilsParts.Add(ZeroPad(YAxTestData.RandomNumber(0, 999), 3));
	
	JoinedString = StrConcat(SnilsParts, "");
	MainPartLength = StrLen(JoinedString);
	Total = 0;
	For Iterator = 0 To 8 Do
		Total = Total + (Number(Mid(JoinedString, MainPartLength - Iterator, 1)) * (Iterator + 1));
	EndDo;
	
	Remainder = Total % 101;
	CheckNumber = ?(Remainder = 100, 0, Remainder);
	
	Return StrTemplate(
		"%1-%2-%3 %4",
		SnilsParts[0],
		SnilsParts[1],
		SnilsParts[2],
		ZeroPad(CheckNumber, 2));
	
EndFunction

#Region EnumFactory

// Returns a fixed structure with variants of a person's biological sex (not to be confused with gender).
// 
// Returns:
//  FixedStructure - Person sex:
//    * Male - String - String representation of the male sex ("Male")
//    * Female - String - String representation of the female sex ("Female")
//
// Example:
//  Sexes = YAxFaker_People.PersonSex();
//  If MySex = Sexes.Male Then
//    // ...
//  EndIf;
Function PersonSex() Export
	
	Result = New Structure();
	Result.Insert("Male", "Male");
	Result.Insert("Female", "Female");
	Return New FixedStructure(Result);
	
EndFunction

#EndRegion

#EndRegion

#Region Private

Function ImplementationName()
	Return "People";
EndFunction

Function FemaleFirstNamesDictionary()
	Return YAxFakerInternal.Dictionary(ImplementationName(), "FemaleFirstNames");
EndFunction

Function FemaleLastNamesDictionary()
	Return YAxFakerInternal.Dictionary(ImplementationName(), "FemaleLastNames");
EndFunction

Function MaleFirstNamesDictionary()
	Return YAxFakerInternal.Dictionary(ImplementationName(), "MaleFirstNames");
EndFunction

Function MaleLastNamesDictionary()
	Return YAxFakerInternal.Dictionary(ImplementationName(), "MaleLastNames");
EndFunction

Function DeterminePersonSexFromParameter(Sex)
	
	If Sex <> Undefined Then
		If Not PersonSex().Property(Sex) Then
			Raise StrTemplate("No dictionary implementation for sex: %1", Sex);
		EndIf;
		Return Sex;
	EndIf;
	
	Variants = YAxCollections.UnloadValues(PersonSex(), "Value");
	
	Return YAxTestData.RandomValueFromList(Variants);
	
EndFunction

Function ZeroPad(Value, Width)
	
	Padded = String(Value);
	While StrLen(Padded) < Width Do
		Padded = "0" + Padded;
	EndDo;
	
	Return Padded;
	
EndFunction

#EndRegion
