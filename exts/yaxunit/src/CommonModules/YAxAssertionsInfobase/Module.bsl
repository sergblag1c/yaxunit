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

// BSLLS:CommentedCode-off

///////////////////////////////////////////////////////////////////
// Provides methods for building assertions that check infobase data.
// 
// For example:
// 
// ```bsl
// YAxUnit.ExpectThatDatabaseTable("Catalog.Products")
//   .ContainsRecords();
// YAxUnit.ExpectThatDatabaseTable("InformationRegister.CurrencyRates")
//   .ContainsRecords(YAxUnit.Predicate()
//     .Attribute("Currency").Equal(RegisterData.Currency));
// ```
///////////////////////////////////////////////////////////////////

// BSLLS:CommentedCode-on

#Region Public

// Initializes the module for checking assertions.
// 
// * Remembers/sets the name of the table being checked
// * Remembers the description.
// 
// Parameters:
//  TableName - String - Name of the table being checked, for example, Catalog.Products, AccumulationRegister.Inventory
//  CheckDescription - String - Check description printed when an error occurs
// 
// Returns:
//  CommonModule.YAxAssertionsInfobase - This module for chaining
// Examples
//  YAxUnit.ExpectThatDatabaseTable("Catalog.Products").ContainsRecords();
//
Function ThatTable(TableName, CheckDescription = "") Export
	
	Context = NewContext(TableName);
	Context.ErrorPrefix = CheckDescription;
	
	YAxContextInternal.SetContextValue(ContextName(), Context);
	
	Return YAxAssertionsInfobase;
	
EndFunction

// Checks that the table contains records matching the conditions
// 
// Parameters:
//  Predicate - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate
//            - Array of see YAxFactory.PredicateExpression - Set of conditions, see YAxPredicates.Get
//            - see YAxFactory.PredicateExpression
//            - Undefined - Checks that the table is not empty
//  AssertionDescription - String - Description of the particular assertion
// 
// Returns:
//  CommonModule.YAxAssertionsInfobase - This module for chaining
Function ContainsRecords(Val Predicate = Undefined, Val AssertionDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, AssertionDescription);
	Result = YAxQueries.TableContainsRecords(Context.CheckedObject.Value, Predicate);
	
	If Not Result Then
		Context = CurrentContext();
		RaiseAssertionError(Context, Predicate, "contains records");
	EndIf;
	
	Return YAxAssertionsInfobase;
	
EndFunction

// Checks that the table has no records matching the conditions
// 
// Parameters:
//  Predicate - CommonModule.YAxPredicates - Conditions built with see YAxUnit.Predicate
//            - Array of see YAxFactory.PredicateExpression - Set of conditions, see YAxPredicates.Get
//            - see YAxFactory.PredicateExpression
//            - Undefined - Checks that the table is empty
//  AssertionDescription - String - Description of the particular assertion
// 
// Returns:
//  CommonModule.YAxAssertionsInfobase - This module for chaining
Function DoesNotContainRecords(Val Predicate = Undefined, Val AssertionDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, AssertionDescription);
	Result = Not YAxQueries.TableContainsRecords(Context.CheckedObject.Value, Predicate);
	
	If Not Result Then
		Context = CurrentContext();
		RaiseAssertionError(Context, Predicate, "does not contain records");
	EndIf;
	
	Return YAxAssertionsInfobase;
	
EndFunction

// Checks that the table contains records with the specified description
// 
// Parameters:
//  ExpectedName - String
//  CheckDeletionMark - Boolean - Whether to check the deletion mark.
//        + `True` - Only records not marked for deletion are selected.
//        + `False` - the deletion mark is ignored
//  
//  AssertionDescription - String - Description of the particular assertion
// 
// Returns:
//  CommonModule.YAxAssertionsInfobase - This module for chaining
Function ContainsRecordsWithName(ExpectedName, CheckDeletionMark = True, AssertionDescription = Undefined) Export
	
	Conditions = SearchPredicateByAttribute("Description", ExpectedName, CheckDeletionMark);
	Return ContainsRecords(Conditions, AssertionDescription);
	
EndFunction

// Checks that the table contains exactly one record matching the conditions
//
// Parameters:
//  Predicate - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate
//            - Array of see YAxFactory.PredicateExpression - Set of conditions, see YAxPredicates.Get
//            - see YAxFactory.PredicateExpression
//            - Undefined - Checks that the table is not empty
//  AssertionDescription - String - Description of the particular assertion
//
// Returns:
//  CommonModule.YAxAssertionsInfobase - This module for chaining
Function ContainsOnlyOneRecord(Val Predicate = Undefined, Val AssertionDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, AssertionDescription);
	ActualRecordCount = YAxQueries.RecordCount(Context.CheckedObject.Value, Predicate);
	
	If ActualRecordCount <> 1 Then
		Context = CurrentContext();
		RaiseAssertionError(Context, Predicate, "contains only one record");
	EndIf;
	
	Return YAxAssertionsInfobase;
	
EndFunction

// Checks that the table contains several records matching the conditions
//
// Parameters:
//  RecordCount - Number - Expected number of records in the table
//  Predicate - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate
//            - Array of see YAxFactory.PredicateExpression - Set of conditions, see YAxPredicates.Get
//            - see YAxFactory.PredicateExpression
//            - Undefined - Checks that the table is not empty
//  AssertionDescription - String - Description of the particular assertion
//
// Returns:
//  CommonModule.YAxAssertionsInfobase - This module for chaining
Function ContainsSeveralRecords(Val RecordCount, Val Predicate = Undefined, Val AssertionDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, AssertionDescription);
	ActualRecordCount = YAxQueries.RecordCount(Context.CheckedObject.Value, Predicate);
	
	If ActualRecordCount <> RecordCount Then
		Context = CurrentContext();
		MessageText = StrTemplate("contains several records (%1)", RecordCount);
		RaiseAssertionError(Context, Predicate, MessageText);
	EndIf;
	
	Return YAxAssertionsInfobase;
	
EndFunction

// Checks that the table contains records with the specified code
// 
// Parameters:
//  ExpectedCode - String
//  CheckDeletionMark - Boolean - Whether to check the deletion mark.
//        + `True` - Only records not marked for deletion are selected.
//        + `False` - the deletion mark is ignored
//  
//  AssertionDescription - String - Description of the particular assertion
// 
// Returns:
//  CommonModule.YAxAssertionsInfobase - This module for chaining
Function ContainsRecordsWithCode(ExpectedCode, CheckDeletionMark = True, AssertionDescription = Undefined) Export
	
	Conditions = SearchPredicateByAttribute("Code", ExpectedCode, CheckDeletionMark);
	Return ContainsRecords(Conditions, AssertionDescription);
	
EndFunction

// Checks that the table contains records with the specified number
// 
// Parameters:
//  ExpectedNumber - String
//  CheckDeletionMark - Boolean - Whether to check the deletion mark.
//        + `True` - Only records not marked for deletion are selected.
//        + `False` - the deletion mark is ignored
//  
//  AssertionDescription - String - Description of the particular assertion
// 
// Returns:
//  CommonModule.YAxAssertionsInfobase - This module for chaining
Function ContainsRecordsWithNumber(ExpectedNumber, CheckDeletionMark = True, AssertionDescription = Undefined) Export
	
	Conditions = SearchPredicateByAttribute("Number", ExpectedNumber, CheckDeletionMark);
	Return ContainsRecords(Conditions, AssertionDescription);
	
EndFunction

// Checks that the table has no records with the specified description
// 
// Parameters:
//  ExpectedName - String
//  CheckDeletionMark - Boolean - Whether to check the deletion mark.
//        + `True` - Only records not marked for deletion are selected.
//        + `False` - the deletion mark is ignored
//  
//  AssertionDescription - String - Description of the particular assertion
// 
// Returns:
//  CommonModule.YAxAssertionsInfobase - This module for chaining
Function DoesNotContainRecordsWithName(ExpectedName, CheckDeletionMark = True, AssertionDescription = Undefined) Export
	
	Conditions = SearchPredicateByAttribute("Description", ExpectedName, CheckDeletionMark);
	Return DoesNotContainRecords(Conditions, AssertionDescription);
	
EndFunction

// Checks that the table has no records with the specified code
// 
// Parameters:
//  ExpectedCode - String
//  CheckDeletionMark - Boolean - Whether to check the deletion mark.
//        + `True` - Only records not marked for deletion are selected.
//        + `False` - the deletion mark is ignored
//  
//  AssertionDescription - String - Description of the particular assertion
// 
// Returns:
//  CommonModule.YAxAssertionsInfobase - This module for chaining
Function DoesNotContainRecordsWithCode(ExpectedCode, CheckDeletionMark = True, AssertionDescription = Undefined) Export
	
	Conditions = SearchPredicateByAttribute("Code", ExpectedCode, CheckDeletionMark);
	Return DoesNotContainRecords(Conditions, AssertionDescription);
	
EndFunction

// Checks that the table has no records with the specified number
// 
// Parameters:
//  ExpectedNumber - String
//  CheckDeletionMark - Boolean - Whether to check the deletion mark.
//        + `True` - Only records not marked for deletion are selected.
//        + `False` - the deletion mark is ignored
//  
//  AssertionDescription - String - Description of the particular assertion
// 
// Returns:
//  CommonModule.YAxAssertionsInfobase - This module for chaining
Function DoesNotContainRecordsWithNumber(ExpectedNumber, CheckDeletionMark = True, AssertionDescription = Undefined) Export
	
	Conditions = SearchPredicateByAttribute("Number", ExpectedNumber, CheckDeletionMark);
	Return DoesNotContainRecords(Conditions, AssertionDescription);
	
EndFunction

#EndRegion

#Region Private

#Region Context

// Context.
// 
// Returns:
//  see NewContext
Function CurrentContext()
	
	//@skip-check constructor-function-return-section
	Return YAxContextInternal.ContextValue(ContextName());
	
EndFunction

// Initializes the context
// 
// Parameters:
//  TableName - String
//  
// Returns:
//  see YAxFactoryInternal.CheckDescription
Function NewContext(TableName)
	
	Context = YAxFactoryInternal.CheckDescription(TableName);
	
	Return Context;
	
EndFunction

Function ContextName()
	
	Return "InfobaseAssertionContext";
	
EndFunction

#EndRegion

Procedure RaiseAssertionError(Context, Predicate, MessageText)
	
	If Predicate <> Undefined Then
		PredicatePresentation = YAxPredicatesInternalClientServer.PredicatesPresentation(Predicate, ", ", "`%1`");
	EndIf;
	
	If ValueIsFilled(PredicatePresentation) Then
		ErrorMessage = StrTemplate("%1 with %2", MessageText, PredicatePresentation);
	Else
		ErrorMessage = MessageText;
	EndIf;
	
	YAxErrorRegistrationInternal.RaiseAssertionError(Context, ErrorMessage, Undefined, "checked table");
	
EndProcedure

Procedure SetCheckDescription(Context, CheckDescription)
	
	Context.CheckDescription = CheckDescription;
	
EndProcedure

Function SearchPredicateByAttribute(AttributeName, AttributeValue, CheckDeletionMark)
	
	Conditions = YAxPredicates.Initialize()
		.Attribute(AttributeName).Equal(AttributeValue);
		
	If CheckDeletionMark Then
		Conditions.Attribute("DeletionMark").Equal(False);
	EndIf;
	
	Return Conditions;
	
EndFunction

#EndRegion
