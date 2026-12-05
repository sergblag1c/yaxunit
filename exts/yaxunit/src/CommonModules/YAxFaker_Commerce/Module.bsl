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

// Returns a random product.
//
// Returns:
//	String - Random product name.
//
// Example:
//  RandomProduct = YAxFaker_Commerce.Product();
Function Product() Export
	
	DictionaryValues = ProductsDictionary();
	
	Return YAxFakerInternal.RandomValueFromDictionary(DictionaryValues);
	
EndFunction

// Returns a random product category.
//
// Returns:
//	String - Random category name.
//
// Example:
//  RandomCategory = YAxFaker_Commerce.Category();
Function Category() Export
	
	DictionaryValues = CategoriesDictionary();
	
	Return YAxFakerInternal.RandomValueFromDictionary(DictionaryValues);
	
EndFunction

#EndRegion

#Region Private

Function ImplementationName()
	Return "Commerce";
EndFunction

Function ProductsDictionary()
	Return YAxFakerInternal.Dictionary(ImplementationName(), "Products");
EndFunction

Function CategoriesDictionary()
	Return YAxFakerInternal.Dictionary(ImplementationName(), "Categories");
EndFunction

#EndRegion
