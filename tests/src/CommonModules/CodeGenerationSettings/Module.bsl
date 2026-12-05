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

// Returns the correspondence of data types and the code for their Initialization when generating test data creation code.
// Used by the YAxCodeGeneratorInternalServer module to build object creation expressions
// for certain types instead of using fake values or looking objects up in the database.
//
// Returns:
//  Map of String - correspondence of data types and the code that sets them:
//    * Key - Type - variable value type
//    * Value - String - value assignment code; must contain the %1 placeholder for the string representation of the value
//
// Example:
//  InitializationCode = New Map;
//  InitializationCode.Insert(Type("CatalogRef.CounterpartyBankAccounts"), "TestData.CounterpartyAccount(""%1"", Counterparty)");
//
Function InitializationCodeByTypes() Export

	InitializationCode = New Map;
	InitializationCode.Insert(Type("CatalogRef.CounterpartyBankAccounts"), "TestData.CounterpartyAccount(""%1"", Counterparty)");

	Return InitializationCode;

EndFunction

// Returns a string with the expression that retrieves a value of a certain type when generating code.
// Used by the YAxCodeGeneratorInternalServer module to build object creation code
// when special value retrieval logic is required instead of the standard generation.
//
// Parameters:
//  Value - Arbitrary - the value the retrieval expression is built for
//  ValueType - Type - variable value type
//
// Returns:
//  String, Undefined - the value retrieval code string, or Undefined if no special expression
//                      is defined for this type
//
// Example:
//  If ValueType = Type("CatalogRef.Organizations") Then
//    Return "TestData.TestOrganization()";
//  EndIf;
//
Function ValueRetrievalExpression(Value, ValueType) Export

	If ValueType = Type("CatalogRef.Organizations") Then
		Return "TestData.TestOrganization()";
	EndIf;

EndFunction

// Returns the correspondence of data types and their sequence number used to sort variables when generating code.
// Used by the YAxCodeGeneratorInternalServer module to order variables in the generated code.
// Variables with a lower sequence number are placed earlier in the code than variables with a higher number.
//
// Returns:
//  Map of Number - correspondence of value types and their sort order:
//    * Key - Type - variable value type
//    * Value - Number - sequence number for sorting (a lower value means higher up in the code)
//
// Example:
//  SortOrder = New Map;
//  SortOrder.Insert(Type("CatalogRef.Organizations"), 0);
//
Function VariableSortOrder() Export

	SortOrder = New Map;
	Return SortOrder;

EndFunction

// Returns the correspondence of data types and their lookup methods for the constant data of the system.
// Used by the YAxCodeGeneratorInternalServer module to build code that looks objects up
// by constant identifiers (code or description) instead of creating new objects.
//
// Returns:
//  Map of String - correspondence of data types and their lookup methods:
//    * Key - Type - variable value type
//    * Value - String - catalog item lookup option:
//        + "Code" - lookup by the item code
//        + "Description" - lookup by the item description
//
// Example:
//  ConstantData = New Map;
//  ConstantData.Insert(Type("CatalogRef.Currencies"), "Code");
//
Function ConstantData() Export

	ConstantData = New Map;
	Return ConstantData;

EndFunction

// Returns the correspondence of attribute names and the code that sets them by default when generating code.
// Used by the YAxCodeGeneratorInternalServer module to replace attribute values
// with special expressions instead of using the actual values from the database.
//
// Returns:
//  Map of String - correspondence of attribute names and the code that sets them:
//    * Key - String - object attribute name
//    * Value - String - attribute value assignment code
//
// Example:
//  SubstitutedAttributes = New Map;
//  SubstitutedAttributes.Insert("Date", "CurrentSessionDate()");
//  SubstitutedAttributes.Insert("Number", "YAxUnit.TestData().RandomString(20,,""0123456789"")");
//
Function DefaultAttributeValueSubstitutions() Export

	SubstitutedAttributes = New Map;

	SubstitutedAttributes.Insert("Date", "CurrentSessionDate()");
	SubstitutedAttributes.Insert("Number", "YAxUnit.TestData().RandomString(20,,""0123456789"")");

	Return SubstitutedAttributes;

EndFunction

#EndRegion
