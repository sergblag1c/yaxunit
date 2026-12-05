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

// Initialization code by data types.
//
// Parameters:
//  InitializationCode - Map of String, Arbitrary - data types and the code that initializes them. The key is the type
//                        of the variable value, the value is the assignment code string.
//
// Code example:
//  InitializationCode.Insert(Type("CatalogRef.OrganizationDivisions"),
//      "TestData.OrganizationDivision(""%1"", Organization); // %1");
Procedure InitializationCodeByTypes(InitializationCode) Export

	// Override this procedure to define the initialization code by types for your configuration.

EndProcedure

// Variable sort order.
//
// Returns:
//  Map of String, Arbitrary - value types and their sort order. The key is the type of the variable value,
//                            the value is the ordinal number.
//
// Code example:
//  Order.Insert(Type("CatalogRef.Organizations"), 0);
Function VariableSortOrder() Export

	Order = New Map;

	Return Order;

EndFunction

// Constant data.
//
// Returns:
//  Map of String, Arbitrary - data that is constant for the system and can be looked up by the identifier given
//                            in the value. The key is the type of the variable value, the value is the catalog item
//                            lookup variant (supported: "Code", "Description").
//
// Code example:
//  ConstantData.Insert(Type("CatalogRef.Currencies"), "Code");
Function ConstantData() Export

	ConstantData = New Map;

	Return ConstantData;

EndFunction

// Replacement of default attribute values.
//
// Returns:
//  Map of String, String - data that is constant for the system, for which the formation string is defined.
//                         The key is the attribute name, the value is the assignment code string.
//
// Code example:
//  ReplacedAttributes.Insert("Date", "CurrentSessionDate()");
Function DefaultAttributeValueReplacement() Export

	ReplacedAttributes = New Map;

	ReplacedAttributes.Insert("Date", "CurrentSessionDate()");
	ReplacedAttributes.Insert("Number", "YAxUnit.TestData().RandomString(20,,""0123456789"")");

	Return ReplacedAttributes;

EndFunction

#EndRegion
