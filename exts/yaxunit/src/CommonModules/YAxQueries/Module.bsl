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

///////////////////////////////////////////////////////////////////
// Extends testing capabilities,
// allows retrieving data from the infobase in a simplified form
// both from the server and from the client.
///////////////////////////////////////////////////////////////////
#Region Public

// Returns the attribute values of a reference
// 
// Parameters:
//  ObjectRef - AnyRef
//  AttributeNames - String - Comma-separated names of the attributes to get.
//                            Important: dotted attribute paths are not allowed.
// 
// Returns:
//  Structure - Attribute values of the reference
Function AttributeValues(ObjectRef, AttributeNames) Export
	
	//@skip-check constructor-function-return-section
#If Server Then
	Return YAxQueriesInternalServer.AttributeValues(ObjectRef, AttributeNames, False);
#Else
	Return YAxQueriesInternalServerCall.AttributeValues(ObjectRef, AttributeNames, False);
#EndIf
	
EndFunction

// Returns the value of a reference attribute
// 
// Parameters:
//  ObjectRef - AnyRef
//  AttributeName - String - Name of the attribute to get; a dotted path to a nested attribute is allowed
// 
// Returns:
//  Arbitrary - Attribute value of the reference
Function AttributeValue(ObjectRef, AttributeName) Export
	
#If Server Then
	Return YAxQueriesInternalServer.AttributeValues(ObjectRef, AttributeName, True);
#Else
	Return YAxQueriesInternalServerCall.AttributeValues(ObjectRef, AttributeName, True);
#EndIf
	
EndFunction

// Returns the first table record matching the conditions
// 
// Parameters:
//  TableName - String - Infobase table name
//  Predicate - Array of see YAxFactory.PredicateExpression - Set of conditions, see YAxPredicates.Get
//            - see YAxFactory.PredicateExpression
//            - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate
//            - Undefined - Checks that the table is not empty
// Returns:
//  Structure, Undefined - Contains all record data including tabular sections
Function Record(TableName, Predicate) Export
	
	QueryDescriptor = YAxQueriesInternalClientServer.QueryDescription(TableName, Predicate, "*");
	//@skip-check constructor-function-return-section
#If Server Then
	Return YAxQueriesInternalServer.Records(QueryDescriptor, True, True);
#Else
	Return YAxQueriesInternalServerCall.Records(QueryDescriptor, True, True);
#EndIf
	
EndFunction

// Returns the first table object reference matching the conditions
// 
// Parameters:
//  TableName - String - Infobase table name
//  Predicate - Array of see YAxFactory.PredicateExpression - Set of conditions, see YAxPredicates.Get
//            - see YAxFactory.PredicateExpression
//            - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate
//            - Undefined - Checks that the table is not empty
// Returns:
//  AnyRef - Object reference
Function RefByConditions(TableName, Predicate) Export
	
	QueryDescriptor = YAxQueriesInternalClientServer.QueryDescription(TableName, Predicate, "Ref");
	//@skip-check constructor-function-return-section
#If Server Then
	Data = YAxQueriesInternalServer.Records(QueryDescriptor, True, True);
#Else
	Data = YAxQueriesInternalServerCall.Records(QueryDescriptor, True, True);
#EndIf
	
	If Data <> Undefined Then
		Return Data.Ref;
	Else
		Return Undefined;
	EndIf;
	
EndFunction

// Returns the table records matching the conditions
// 
// Parameters:
//  TableName - String - Infobase table name
//  Predicate - Array of see YAxFactory.PredicateExpression - Set of conditions, see YAxPredicates.Get
//            - see YAxFactory.PredicateExpression
//            - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate
//            - Undefined - Checks that the table is not empty
// Returns:
//  Array of Structure - Found records including tabular sections
Function Records(TableName, Predicate) Export
	
	QueryDescriptor = YAxQueriesInternalClientServer.QueryDescription(TableName, Predicate, "*");
#If Server Then
	Return YAxQueriesInternalServer.Records(QueryDescriptor, False, True);
#Else
	Return YAxQueriesInternalServerCall.Records(QueryDescriptor, False, True);
#EndIf
	
EndFunction

// Returns the attribute values of the first table record matching the conditions
// 
// Parameters:
//  TableName - String
//  Predicate - Array of see YAxFactory.PredicateExpression - Set of conditions, see YAxPredicates.Get
//            - see YAxFactory.PredicateExpression
//            - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate
//  AttributeNames - String - Names of the attributes to get
// 
// Returns:
//  Arbitrary - Attribute value of the record
// 
Function RecordAttributeValues(TableName, Predicate, AttributeNames) Export
	
	QueryDescriptor = YAxQueriesInternalClientServer.QueryDescription(TableName, Predicate, AttributeNames);
#If Server Then
	Return YAxQueriesInternalServer.RecordAttributeValues(QueryDescriptor, False);
#Else
	Return YAxQueriesInternalServerCall.RecordAttributeValues(QueryDescriptor, False);
#EndIf
	
EndFunction

// Returns the attribute value of the first table record matching the conditions
// 
// Parameters:
//  TableName - String
//  Predicate - Array of see YAxFactory.PredicateExpression - Set of conditions, see YAxPredicates.Get
//            - see YAxFactory.PredicateExpression
//            - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate
//  AttributeName - String - Name of the attribute to get
// 
// Returns:
//  Structure - Attribute values of the record
// 
Function RecordAttributeValue(TableName, Predicate, AttributeName) Export
	
	QueryDescriptor = YAxQueriesInternalClientServer.QueryDescription(TableName, Predicate, AttributeName);
	//@skip-check constructor-function-return-section
#If Server Then
	Return YAxQueriesInternalServer.RecordAttributeValues(QueryDescriptor, True);
#Else
	Return YAxQueriesInternalServerCall.RecordAttributeValues(QueryDescriptor, True);
#EndIf
	
EndFunction

// Returns whether the table contains records satisfying the passed conditions
// 
// Parameters:
//  TableName - String - Infobase table name
//  Predicate - Array of see YAxFactory.PredicateExpression - Set of conditions, see YAxPredicates.Get
//            - see YAxFactory.PredicateExpression
//            - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate
//            - Undefined - Checks that the table is not empty
// Returns:
//  Boolean - The table contains records
Function TableContainsRecords(TableName, Predicate = Undefined) Export
	
	QueryDescriptor = YAxQueriesInternalClientServer.QueryDescription(TableName, Predicate);
	Return Not ResultIsEmpty(QueryDescriptor);
	
EndFunction

// Returns the number of table records satisfying the passed conditions
//
// Parameters:
//  TableName - String - Infobase table name
//  Predicate - Array of see YAxFactory.PredicateExpression - Set of conditions, see YAxPredicates.Get
//            - see YAxFactory.PredicateExpression
//            - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate
//            - Undefined - Checks that the table is not empty
//
// Returns:
//  Number - Record count
//
Function RecordCount(TableName, Predicate = Undefined) Export
	
	QueryDescriptor = YAxQueriesInternalClientServer.QueryDescription(TableName, Predicate);
#If Server Then
	Return YAxQueriesInternalServer.RecordCount(QueryDescriptor);
#Else
	Return YAxQueriesInternalServerCall.RecordCount(QueryDescriptor);
#EndIf
	
EndFunction

// Returns the result of a simple query execution.
// 
// Parameters:
//  QueryDescriptor - see QueryDescription
// 
// Returns:
//  - ValueTable - Query result for the server
//  - Array of Structure - Query result for the client
Function QueryResult(QueryDescriptor) Export
	
#If Server Then
	Return YAxQueriesInternalServer.QueryResult(QueryDescriptor, False);
#Else
	Return YAxQueriesInternalServerCall.QueryResult(QueryDescriptor, True);
#EndIf
	
EndFunction

// Determines whether the result contains records
// 
// Parameters:
//  QueryDescriptor - see QueryDescription
// 
// Returns:
//  Boolean - The result is empty
Function ResultIsEmpty(QueryDescriptor) Export
	
#If Server Then
	Return YAxQueriesInternalServer.ResultIsEmpty(QueryDescriptor);
#Else
	Return YAxQueriesInternalServerCall.ResultIsEmpty(QueryDescriptor);
#EndIf
	
EndFunction

// Simple query description
// 
// Returns:
//  Structure - Query description:
// * TableName - String - Name of the table to get data from
// * SelectedFields - Array of String - Selected field expressions
// * RecordCount - Number, Undefined - Limit of the selected record count
// * Conditions - Array of String - Collection of condition expressions combined with `AND`
// * ParameterValues - Structure - Set of query parameters
// * Order - Array of String - Sort fields
//
// Example:
// QueryDescriptor = YAxQueries.QueryDescription();
// QueryDescriptor.TableName = "Catalog.Products";
// QueryDescriptor.SelectedFields.Add("Ref");
// QueryDescriptor.SelectedFields.Add("Description");
// QueryDescriptor.Conditions.Add("Description = &Description");
// QueryDescriptor.ParameterValues.Insert("Description", "Product1");
// QueryDescriptor.Order.Add("Description");
//
// Result = YAxQueries.QueryResult(QueryDescriptor);
// // Result contains product records with the description "Product1"
// // sorted by description
//
Function QueryDescription() Export
	
	Descriptor = New Structure();
	Descriptor.Insert("TableName", "");
	Descriptor.Insert("SelectedFields", New Array);
	Descriptor.Insert("RecordCount", Undefined);
	Descriptor.Insert("Conditions", New Array());
	Descriptor.Insert("Order", New Array());
	Descriptor.Insert("ParameterValues", New Structure());
	
	//@skip-check constructor-function-return-section
	Return Descriptor;
	
EndFunction

// The function gets the list of movements for the specified document and register. 
// If the document does not make movements for the specified register, the function raises an exception. 
// The function result is a list of register records sorted by line number.
// 
// Parameters:
//  Document - DocumentRef
//  RegisterName - String - Short or full name of the movements register
// 
// Returns:
//  - Array of Structure - Document movements for the client
//  - ValueTable - Document movements for the server
Function DocumentMovements(Document, Val RegisterName) Export
	
	If StrFind(RegisterName, ".") = 0 Then
		MovementRegisters = YAxMetadata.DocumentMovementRegisters(Document);
		
		If Not MovementRegisters.Property(RegisterName) Then
			Raise "The document does not make movements for the register " + RegisterName;
		EndIf;
		
		RegisterName = MovementRegisters[RegisterName];
	EndIf;
	
	Predicate = YAxUnit.Predicate().Attribute("Recorder").Equal(Document);
	QueryDescriptor = YAxQueriesInternalClientServer.QueryDescription(RegisterName, Predicate, "*");
	QueryDescriptor.Order.Add("LineNumber");
	
#If Client Then
	Return YAxQueriesInternalServerCall.Records(QueryDescriptor, False, True);
#Else
	Return YAxQueriesInternalServer.Records(QueryDescriptor, False, False);
#EndIf
	
EndFunction

// Returns a random reference to an object from the infobase
// satisfying the specified filter conditions.
// 
// Parameters:
//  MetadataObject - MetadataObject - Explicit specification of the metadata object.
//                 - Arbitrary - manager, for example, Catalogs.Products.
//                 - String - Full name of the metadata object or manager, for example, "Catalog.Products".
//                 - Type, TypeDescription - Type of the object to find
//  Filters - Array of see YAxFactory.PredicateExpression - Set of conditions, see YAxPredicates.Get
//          - see YAxFactory.PredicateExpression
//          - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate
//          - Structure, Map of Arbitrary - Simple filter by "key-value" fields.
//          - Undefined - The filter is not used.
// 
// Returns:
//  AnyRef - Random reference
//  Structure - Set of keys for the register
Function RandomRecord(MetadataObject, Val Filters = Undefined) Export
	
#If Server Then
	Return YAxQueriesInternalServer.RandomRecord(MetadataObject, Filters);
#Else
	If YAxPredicatesInternalClientServer.IsCommonModulePredicate(Filters) Then
		Filters = Filters.Get();
	EndIf;
	
	Return YAxQueriesInternalServerCall.RandomRecord(MetadataObject, Filters);
#EndIf
	
EndFunction
#EndRegion
