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

Function QueryDescription(TableName, ConditionPredicates, SelectedFields = Undefined) Export
	
	Description = YAxQueries.QueryDescription();
	Description.TableName = TableName;
	If SelectedFields = Undefined Then
		Description.SelectedFields.Add("1 AS Check");
	Else
		FillSelectedFields(Description, SelectedFields);
	EndIf;
	
	If ConditionPredicates <> Undefined Then
		Description.Conditions = YAxPredicatesInternalClientServer.PredicateSet(ConditionPredicates);
	EndIf;
	
	Return Description;
	
EndFunction

#EndRegion

#Region Private

Procedure FillSelectedFields(QueryDescription, Val SelectedFields)
	
	ParameterType = TypeOf(SelectedFields);
	
	If ParameterType = Type("String") Then
		SelectedFields = YAxStrings.SplitString(SelectedFields, ",");
		ParameterType = Type("Array");
	EndIf;
	
	If ParameterType = Type("Array") Then
		
		QueryDescription.SelectedFields = SelectedFields;
		
	ElsIf ParameterType = Type("Structure") Then
		
		For Each Field In SelectedFields Do
			Expression = StrTemplate("%1 AS %2", Field.Value, Field.Key);
			QueryDescription.SelectedFields.Add(Expression);
		EndDo;
		
	Else
		
		Raise YAxExceptions.UnsupportedMethodParameter("YAxQueriesInternalClientServer.FillSelectedFields", SelectedFields);
		
	EndIf;
	
EndProcedure

#EndRegion
