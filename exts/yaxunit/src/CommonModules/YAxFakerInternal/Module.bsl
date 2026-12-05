//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2024 BIA-Technologies Limited Liability Company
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

Function Locale() Export
	
	ContextData = Context();
	
	Return ?(ValueIsFilled(ContextData.Locale), ContextData.Locale, YAxEnvironment.InterfaceLocale());
	
EndFunction

// Gets a list from the dictionary taking the current locale into account
//
// Parameters:
//  ImplementationName - String - Implementation name
//  DictionaryName - String - Dictionary name
//  LocaleCode - String - Locale code, taken from the context by default
//
// Returns:
//	FixedArray of String
Function Dictionary(ImplementationName, DictionaryName, Val LocaleCode = Undefined) Export
	
	LocaleCode = ?(LocaleCode = Undefined, YAxFaker.Locale(), LocaleCode);
	Return YAxFakerInternalCached.Dictionary(ImplementationName, DictionaryName, LocaleCode);
	
EndFunction

// Random value from a dictionary.
//
// Parameters:
//  DictionaryValues - Array of String - Dictionary
//
// Returns:
// 	- String
Function RandomValueFromDictionary(DictionaryValues) Export
	
	Return DictionaryValues.Get(YAxTestData.RandomNumber(0, DictionaryValues.UBound()));
	
EndFunction

// "InitializeContext" event handler
// 
// Parameters:
//  ContextData - Structure
Procedure InitializeContext(ContextData) Export
	
	ContextData.Insert(ContextKey(), NewContext());
	
EndProcedure

// Context.
//
// Returns:
//  see NewContext
Function Context() Export
	
	//@skip-check constructor-function-return-section
	Return YAxContextInternal.ContextValue(ContextKey());
	
EndFunction

#EndRegion

#Region Private

Function ContextKey()
	
	Return "Faker";
	
EndFunction

// New context.
//
// Returns:
//  Structure - New context:
// * Localization - see YAxEnvironment.InterfaceLocale
Function NewContext()
	
	Description = New Structure;
	Description.Insert("Locale", "");
	
	Return Description;
	
EndFunction

#EndRegion
