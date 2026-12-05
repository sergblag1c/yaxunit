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

// Gets a list from the dictionary taking the current locale into account
//
// Parameters:
//  ImplementationName - String - Implementation name
//  DictionaryName - String - Dictionary name
//  LocaleCode - String - Locale code
//
// Returns:
//	FixedArray of String
Function Dictionary(ImplementationName, DictionaryName, LocaleCode) Export
	Codifier = DictionaryCodifier(ImplementationName, DictionaryName, LocaleCode);
	Return New FixedArray(YAxFakerInternalServerCall.DictionaryData(Codifier));
EndFunction

#EndRegion

#Region Private

Function DictionaryCodifier(ImplementationName, DictionaryName, LocaleCode)
	Return StrTemplate(
		"YAx_FakerDictionary_%1_%2_%3",
		ImplementationName,
		DictionaryName,
		LocaleCode);
EndFunction

#EndRegion
