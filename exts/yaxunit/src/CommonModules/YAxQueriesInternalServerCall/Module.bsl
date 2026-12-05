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

// NOTE ON DEFERRED CALL NAMES.
// The calls into YAxQueriesInternalServer keep the Russian method names until that module is
// translated; they are renamed together with it, in the same step.

#Region Internal

// see YAxQueries.QueryResult
//
// Parameters:
//  QueryDescription - Arbitrary - Query description
//  ForClient - Boolean - Return the records in a client-friendly form
//
// Returns:
//  Arbitrary - Query result
//
Function QueryResult(Val QueryDescription, Val ForClient) Export
	
	Return YAxQueriesInternalServer.QueryResult(QueryDescription, ForClient);
	
EndFunction

// see YAxQueries.ResultIsEmpty
//
// Parameters:
//  QueryDescription - Arbitrary - Query description
//
// Returns:
//  Boolean - True when the query returned no records
//
Function ResultIsEmpty(Val QueryDescription) Export
	
	Return YAxQueriesInternalServer.ResultIsEmpty(QueryDescription);
	
EndFunction

// see YAxQueries.AttributeValues
//
// Parameters:
//  Ref - Arbitrary - Reference whose attribute values are requested
//  AttributeNames - String - Comma-separated attribute names
//  SingleAttribute - Boolean - Return the value of a single attribute instead of a structure
//
// Returns:
//  Arbitrary - Attribute values
//
Function AttributeValues(Val Ref, Val AttributeNames, Val SingleAttribute) Export
	
	Return YAxQueriesInternalServer.AttributeValues(Ref, AttributeNames, SingleAttribute);
	
EndFunction

Function Records(Val QueryDescription, Val SingleRecord, Val ForClient) Export
	
	Return YAxQueriesInternalServer.Records(QueryDescription, SingleRecord, ForClient);
	
EndFunction

Function RecordAttributeValues(Val QueryDescription, Val SingleAttribute) Export
	
	Return YAxQueriesInternalServer.RecordAttributeValues(QueryDescription, SingleAttribute);
	
EndFunction

Function RecordCount(Val QueryDescription) Export
	
	Return YAxQueriesInternalServer.RecordCount(QueryDescription);
	
EndFunction

// see YAxQueries.RandomRecord
//
// Parameters:
//  ObjectMetadata - Arbitrary - Metadata object whose record is picked
//  Filters - Arbitrary - Optional predicates restricting the candidate records
//
// Returns:
//  Arbitrary - The picked record
//
Function RandomRecord(Val ObjectMetadata, Val Filters) Export
	
	Return YAxQueriesInternalServer.RandomRecord(ObjectMetadata, Filters);
	
EndFunction
#EndRegion
