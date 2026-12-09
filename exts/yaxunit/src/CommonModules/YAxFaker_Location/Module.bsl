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

// Returns a random city.
//
// Returns:
//	String - Random city name.
//
// Example:
//  RandomCity = YAxFaker_Location.City();
Function City() Export
	
	DictionaryValues = CitiesDictionary();
	
	Return YAxFakerInternal.RandomValueFromDictionary(DictionaryValues);
	
EndFunction

// Returns a random street.
//
// Returns:
//	String - Random street name.
//
// Example:
//  RandomStreet = YAxFaker_Location.Street();
Function Street() Export
	
	DictionaryValues = StreetsDictionary();
	
	Return YAxFakerInternal.RandomValueFromDictionary(DictionaryValues);
	
EndFunction

// Returns a random country.
//
// Returns:
//	String - Random country name.
//
// Example:
//  RandomCountry = YAxFaker_Location.Country();
Function Country() Export
	
	DictionaryValues = CountriesDictionary();
	
	Return YAxFakerInternal.RandomValueFromDictionary(DictionaryValues);
	
EndFunction

// Returns a random region.
//
// Returns:
//	String - Random region name.
//
// Example:
//  RandomRegion = YAxFaker_Location.Region();
Function Region() Export
	
	DictionaryValues = RegionsDictionary();
	
	Return YAxFakerInternal.RandomValueFromDictionary(DictionaryValues);
	
EndFunction

// Returns a random postal code.
// For the English locale a 5-digit code is generated.
//
// Returns:
//	String - Random postal code.
//
// Example:
//  RandomPostalCode = YAxFaker_Location.PostalCode();
Function PostalCode() Export
	
	Return Format(YAxTestData.RandomNumber(10000, 99999), "NG=");
	
EndFunction

#EndRegion

#Region Private

Function ImplementationName()
	Return "Location";
EndFunction

Function CitiesDictionary()
	Return YAxFakerInternal.Dictionary(ImplementationName(), "Cities");
EndFunction

Function StreetsDictionary()
	Return YAxFakerInternal.Dictionary(ImplementationName(), "Streets");
EndFunction

Function CountriesDictionary()
	Return YAxFakerInternal.Dictionary(ImplementationName(), "Countries");
EndFunction

Function RegionsDictionary()
	Return YAxFakerInternal.Dictionary(ImplementationName(), "Regions");
EndFunction

#EndRegion
