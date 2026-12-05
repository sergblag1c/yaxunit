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

// Locale.
//
// Returns:
//  String - Returns the currently set locale
//
// Example:
//  CurrentLocale = YAxFaker.Locale(); // returns, for example, "en"
Function Locale() Export
	
	Return YAxFakerInternal.Locale();
	
EndFunction

// Sets the faker locale.
// Later used to get the list of dictionaries with the specified locale.
//
// Parameters:
//  LocaleCode - String - Language code
//
// Example:
//  YAxFaker.SetLocale("en");
Procedure SetLocale(LocaleCode) Export
	
	YAxFakerInternal.Context().Locale = LocaleCode;
	
EndProcedure

#Region Implementations

// Returns a faker for generating people data.
// 
// Returns:
//  CommonModule.YAxFaker_People - Module for generating people data.
//
// Example:
//  PeopleGenerator = YAxFaker.People();
//  RandomName = PeopleGenerator.Name();
Function People() Export
	
	Return YAxFaker_People;
	
EndFunction

// Returns a faker for generating company data.
// 
// Returns:
//  CommonModule.YAxFaker_Companies - Module for generating company data.
//
// Example:
//  CompaniesGenerator = YAxFaker.Companies();
//  RandomName = CompaniesGenerator.CompanyName();
Function Companies() Export
	
	Return YAxFaker_Companies;
	
EndFunction

// Returns a faker for generating Bank data.
// 
// Returns:
//  CommonModule.YAxFaker_Banks - Module for generating Bank data.
//
// Example:
//  BanksGenerator = YAxFaker.Banks();
//  RandomBIC = BanksGenerator.BIC();
Function Banks() Export
	
	Return YAxFaker_Banks;
	
EndFunction

#EndRegion

#EndRegion
