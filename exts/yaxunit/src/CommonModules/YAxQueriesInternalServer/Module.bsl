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

// NOTE ON QUERY TEXTS.
// Query texts are written with English query-language keywords.

#Region Internal

Function QueryResult(QueryDescription, ForClient) Export
	
	Query = BuildQuery(QueryDescription);
	QueryResultValue = Query.Execute();
	
	Return UnloadQueryResult(QueryResultValue, ForClient);
	
EndFunction

// The result is empty.
// 
// Parameters:
//  QueryDescription - Structure - Query description
// 
// Returns:
//  Boolean - True when the result is empty
//
Function ResultIsEmpty(QueryDescription) Export
	
	Query = BuildQuery(QueryDescription);
	QueryResultValue = Query.Execute();
	
	Return QueryResultValue.IsEmpty();
	
EndFunction

// Returns the attribute values of a reference.
// 
// Parameters:
//  Ref - AnyRef - The reference
//  AttributeNames - String - Comma-separated attribute names
//  SingleAttribute - Boolean - Return the value of a single attribute
// 
// Returns:
//  Arbitrary - Attribute values: a structure when several attributes are requested, the value of
//              the single attribute otherwise, Undefined when the query returned an empty result
//
Function AttributeValues(Ref, AttributeNames, SingleAttribute) Export
	
	TableName = Ref.Metadata().FullName();
	
	QueryText = StrTemplate("SELECT TOP 1 %1 FROM %2 WHERE Ref = &Ref", AttributeNames, TableName); // BSLLS:QueryParseError-off
	Query = New Query(QueryText);
	Query.SetParameter("Ref", Ref);
	
	If SingleAttribute Then
		Return ValueFromQuery(Query, 0);
	Else
		Return ValuesFromQuery(Query, AttributeNames);
	EndIf;
	
EndFunction

// Returns the records of a query result.
// 
// Parameters:
//  QueryDescription - Structure - Query description
//  SingleRecord - Boolean - Return the first record
//  ForClient - Boolean - Return the records in a client-friendly form
// 
// Returns:
//  Arbitrary - Records: an array of structures or a structure for the client, a value table or a
//              value table row for the server, Undefined when a single record was requested and
//              there are none
//
Function Records(QueryDescription, SingleRecord, ForClient) Export
	
	If SingleRecord Then
		QueryDescription.RecordCount = 1;
	EndIf;
	
	Query = BuildQuery(QueryDescription);
	QueryResultValue = Query.Execute();
	
	RecordList = UnloadQueryResult(QueryResultValue, ForClient);
	
	If NOT SingleRecord Then
		Return RecordList;
	ElsIf RecordList.Count() Then
		Return RecordList[0];
	Else
		Return Undefined;
	EndIf;
	
EndFunction

// Returns the attribute values of a record.
// 
// Parameters:
//  QueryDescription - Structure - Query description
//  SingleAttribute - Boolean - Return the value of a single attribute
// 
// Returns:
//  Arbitrary - The attribute values of the record as a structure, the value of the single
//              attribute, or Undefined when the record was not found
//
Function RecordAttributeValues(QueryDescription, SingleAttribute) Export
	
	Record = Records(QueryDescription, True, True);
	
	If TypeOf(Record) <> Type("Structure") Then
		If SingleAttribute Then
			Return Undefined;
		Else
			Attributes = StrConcat(SelectedFieldAliases(QueryDescription), ",");
			Return New Structure(Attributes);
		EndIf;
	EndIf;
	
	If SingleAttribute Then
		For Each KeyValue In Record Do
			Return KeyValue.Value;
		EndDo;
	Else
		Return Record;
	EndIf;
	
EndFunction

// Returns the number of records in the query result.
//
// Parameters:
//  QueryDescription - Structure - Query description
//
// Returns:
//  Number
//
Function RecordCount(QueryDescription) Export
	
	RecordList = QueryResult(QueryDescription, False);
	Return RecordList.Count();
	
EndFunction

// see YAxQueries.RandomRecord
//
// Parameters:
//  ObjectMetadata - Arbitrary - Metadata object whose record is picked
//  Filters - Arbitrary - Optional predicates restricting the candidate records
//
// Returns:
//  Arbitrary - The picked record, Undefined when there are no records
//
Function RandomRecord(ObjectMetadata, Filters = Undefined) Export
	ObjectDescription = YAxMetadata.MetadataObjectDescription(ObjectMetadata, True);
	OrderAttr = OrderAttribute(ObjectDescription);
	Fields = SelectedFields(ObjectDescription, OrderAttr);
	Attributes = StrConcat(Fields, ", ");
	TableName = StrTemplate("%1.%2", ObjectDescription.TypeDescription.Name, ObjectDescription.Name);
	MaxRecordCount = 10000;
	
	Query = New Query;
	Conditions = "";
	If Filters <> Undefined Then
		Predicate = YAxUnit.Predicate(Filters).Get();
		If ValueIsFilled(Predicate) Then
			Conditions = "WHERE " + BuildConditions(Predicate, TableName, Query);
		EndIf;
	EndIf;
	
	Query.Text = StrTemplate(
	"SELECT ALLOWED
	|	COUNT(*)
	|FROM
	|	%1 AS Table %2", TableName, Conditions);
	RecordCountValue = Min(MaxRecordCount, ValueFromQuery(Query, 0, 0));
	
	If RecordCountValue = 0 Then
		Return Undefined;
	EndIf;
	
	RecordNumber = YAxTestData.RandomNumber(1, RecordCountValue);
	
	Query.Text = StrTemplate(
	"SELECT ALLOWED TOP %1
	|	*
	|FROM
	|	(SELECT TOP %1
	|		%2
	|	FROM
	|		%3 AS Sample
	|	%4
	|	ORDER BY
	|		%5 DESC) AS SAMPLE
	|
	|ORDER BY
	|	%5", YAxCommon.NumberToString(RecordNumber), Attributes, TableName, Conditions, OrderAttr);
	
	AttributeValuesMap = ValuesFromQuery(Query, Attributes);
	
	If ObjectDescription.TypeDescription.IsRef Then
		Return AttributeValuesMap[RefAttributeName()];
	Else
		Return AttributeValuesMap;
	EndIf;
	
EndFunction

#EndRegion

#Region Private

// Query.
// 
// Parameters:
//  QueryDescription - Structure - Query description
// 
// Returns:
//  Query
//
Function BuildQuery(QueryDescription)
	
	Query = New Query;
	
	Lines = New Array();
	Lines.Add("SELECT ");
	
	If QueryDescription.RecordCount <> Undefined Then
		Lines.Add("TOP " + YAxCommon.NumberToString(QueryDescription.RecordCount));
	EndIf;
	
	If QueryDescription.SelectedFields.Count() Then
		Fields = QueryDescription.SelectedFields;
	Else
		Fields = YAxCollections.ValueToArray("1 AS Field");
	EndIf;
	
	Lines.Add(StrConcat(Fields, "," + Chars.LF));
	Lines.Add("FROM " + QueryDescription.TableName);
	
	Conditions = BuildConditions(QueryDescription.Conditions, QueryDescription.TableName, Query);
	
	If ValueIsFilled(Conditions) Then
		Lines.Add("WHERE");
		Lines.Add(Conditions);
	EndIf;
	
	If QueryDescription.Order.Count() Then
		Lines.Add("ORDER BY ");
		Lines.Add(StrConcat(QueryDescription.Order, ","));
	EndIf;
	
	Query.Text = StrConcat(Lines, Chars.LF);
	YAxCollections.AppendStructure(Query.Parameters, QueryDescription.ParameterValues);
	
	Return Query;
	
EndFunction

Function ValuesFromQuery(Query, Attributes) Export
	
	Result = New Structure(Attributes);
	Selection = Query.Execute().Select();
	
	If Selection.Next() Then
		FillPropertyValues(Result, Selection);
	EndIf;
	
	Return Result;
	
EndFunction

Function ValueFromQuery(Query, Attribute, DefaultValue = Undefined) Export
	
	Selection = Query.Execute().Select();
	
	If Selection.Next() Then
		Return Selection[Attribute];
	Else
		Return DefaultValue;
	EndIf;
	
EndFunction

Function UnloadQueryResult(QueryResultValue, ToArray)
	
	If NOT ToArray Then
		Return QueryResultValue.Unload();
	Else
		Result = New Array();
	EndIf;
	
	If QueryResultValue.IsEmpty() Then
		Return Result;
	EndIf;
	
	Attributes = New Array();
	TabularSections = New Array();
	
	QueryResultType = Type("QueryResult");
	For Each Column In QueryResultValue.Columns Do
		
		Attributes.Add(Column.Name);
		
		If Column.ValueType.ContainsType(QueryResultType) Then
			TabularSections.Add(Column.Name);
		EndIf;
		
	EndDo;
	
	ConstructorParameters = StrConcat(Attributes, ",");
	
	Selection = QueryResultValue.Select();
	
	While Selection.Next() Do
		
		Record = New Structure(ConstructorParameters);
		FillPropertyValues(Record, Selection);
		
		For Each TabularSection In TabularSections Do
			Record[TabularSection] = UnloadQueryResult(Selection[TabularSection], ToArray);
		EndDo;
		
		Result.Add(Record);
		
	EndDo;
	
	Return Result;
	
EndFunction

Function SelectedFieldAliases(QueryDescription)
	
	Aliases = New Array;
	
	Query = BuildQuery(QueryDescription);
	
	QuerySchema = New QuerySchema();
	QuerySchema.SetQueryText(Query.Text);
	
	For Each QueryInSchema In QuerySchema.QueryBatches Do
		For Each ColumnInSchema In QueryInSchema.Columns Do
			Aliases.Add(ColumnInSchema.Alias);
		EndDo;
	EndDo;
	
	Return Aliases;
	
EndFunction

Function ConditionTemplate(PredicateExpression, PredicateExpressions, AttributeType) // BSLLS:CognitiveComplexity-off
	Expression = PredicateExpression.ComparisonType;
	
	Negation = YAxPredicatesInternalClientServer.IsNegationExpression(Expression);
	If Negation Then
		Expression = YAxPredicatesInternalClientServer.ExpressionWithoutNegation(Expression);
	EndIf;
	
	If Expression = PredicateExpressions.Equal Then
		If IsUnlimitedString(AttributeType) Then
			Template = StrTemplate("CAST(%%1 AS String(%1)) = &%%2", XMLString(StrLen(PredicateExpression.Value) + 1));
		Else
			Template = "%1 = &%2";
		EndIf;
	ElsIf Expression = PredicateExpressions.Greater Then
		Template = "%1 > &%2";
	ElsIf Expression = PredicateExpressions.GreaterOrEqual Then
		Template = "%1 >= &%2";
	ElsIf Expression = PredicateExpressions.Less Then
		Template = "%1 < &%2";
	ElsIf Expression = PredicateExpressions.LessOrEqual Then
		Template = "%1 <= &%2";
	ElsIf Expression = PredicateExpressions.HasType Then
		Template = "VALUETYPE(%1) = &%2";
	ElsIf Expression = PredicateExpressions.Contains Then
		Template = "%1 LIKE ""%%"" + &%2 + ""%%""";
	ElsIf Expression = PredicateExpressions.InList Then
		Template = "%1 IN (&%2)";
	ElsIf Expression = PredicateExpressions.BetweenIncludingBounds Then
		Template = "%1 BETWEEN &%2 AND &%3";
	ElsIf Expression = PredicateExpressions.BetweenExcludingBounds Then
		Template = "%1 > &%2 AND %1 < &%3";
	ElsIf Expression = PredicateExpressions.BetweenIncludingStart Then
		Template = "%1 >= &%2 AND %1 < &%3";
	ElsIf Expression = PredicateExpressions.BetweenIncludingEnd Then
		Template = "%1 > &%2 AND %1 <= &%3";
	ElsIf Expression = PredicateExpressions.Filled Then
		// TODO Implement
		Raise "The Filled check is not supported yet";
	Else
		Raise "Unsupported predicate expression " + Expression;
	EndIf;
	
	If Negation Then
		Template = StrTemplate("NOT (%1)", Template);
	EndIf;
	
	Return Template;
	
EndFunction

Function AttributeTypes(TableName, Predicates)
	
	Result = New Map();
	Attributes = New Array();
	
	TableAlias = YAxTestData.RandomIdentifier() + StrReplace(TableName, ".", "");
	AliasLength = StrLen(TableAlias);
	
	For Each PredicateExpression In Predicates Do
		If YAxPredicatesInternalClientServer.IsPredicate(PredicateExpression) And ValueIsFilled(PredicateExpression.AttributeName) Then
			Attributes.Add(StrTemplate("%1.%2 AS _%3", TableAlias, PredicateExpression.AttributeName, Attributes.Count()));
		EndIf;
	EndDo;
	
	If NOT ValueIsFilled(Attributes) Then
		Return Result;
	EndIf;
	
	Schema = New QuerySchema();
	
	Try
		Schema.SetQueryText(StrTemplate("SELECT %1 FROM %2 AS %3", StrConcat(Attributes, ","), TableName, TableAlias));
	Except
		YAxErrorRegistration.AddErrorExplanation("Failed to get the types of the filter attributes.
		|The attribute names may be specified incorrectly");
		Raise;
	EndTry;
	
	For Each Column In Schema.QueryBatches[0].Columns Do
		Expression = String(Column.Fields[0]);
		Result.Insert(Mid(Expression, AliasLength + 2), New TypeDescription(Column.ValueType, , "Null"));
	EndDo;
	
	Return Result;
	
EndFunction

Function IsUnlimitedString(AttributeType)
	
	Return AttributeType <> Undefined
		And AttributeType.ContainsType(Type("String"))
		And AttributeType.StringQualifiers.Length = 0;
	
EndFunction

Function BuildConditions(Conditions, TableName, Query) Export
	
	Result = New Array();
	
	If NOT ValueIsFilled(Conditions) Then
		Return Result;
	EndIf;
	
	AttributeTypesMap = AttributeTypes(TableName, Conditions);
	ComparisonKinds = YAxPredicates.Expressions();
	
	For Each Condition In Conditions Do
		
		If NOT YAxPredicatesInternalClientServer.IsPredicate(Condition) Then
			Result.Add(Condition);
			Continue;
		EndIf;
		
		ConditionText = ConditionByPredicate(Condition, Query, ComparisonKinds, AttributeTypesMap);
		
		Result.Add(ConditionText);
		
	EndDo;
	
	If ValueIsFilled(Result) Then
		Return "(" + StrConcat(Result, ") AND (") + ")";
	Else
		Return "";
	EndIf;
	
EndFunction

Function ConditionByPredicate(Condition, Query, ComparisonKinds, AttributeTypesMap)
	
	AttributeType = AttributeTypesMap[Condition.AttributeName];
	Template = ConditionTemplate(Condition, ComparisonKinds, AttributeType);
	
	ParameterName = "Parameter_" + YAxCommon.NumberToString(Query.Parameters.Count() + 1);
	Query.Parameters.Insert(ParameterName, Condition.Value);
	
	If YAxPredicatesInternalClientServer.IsBetweenPredicate(Condition) Then
		ParameterName2 = "Parameter_" + YAxCommon.NumberToString(Query.Parameters.Count() + 1);
		Query.Parameters.Insert(ParameterName2, Condition.IntervalEnd);
		
		ConditionText = StrTemplate(Template, Condition.AttributeName, ParameterName, ParameterName2);
	Else
		ConditionText = StrTemplate(Template, Condition.AttributeName, ParameterName);
	EndIf;
	
	Return ConditionText;
	
EndFunction

Function OrderAttribute(MetadataObjectDescription)
	
	If YAxMetadata.IsDocument(MetadataObjectDescription) Then
		Return "Date";
	ElsIf MetadataObjectDescription.TypeDescription.IsRef Then
		Return RefAttributeName();
	Else
		Return Undefined;
	EndIf;
	
EndFunction

// The name of the standard `Ref` attribute in the configuration language.
// Attribute names in the metadata object description and in the query result match the metadata names.
//
// Returns:
//  String
//
Function RefAttributeName()
	
	Return "Ref";
	
EndFunction

Function SelectedFields(MetadataObjectDescription, OrderAttribute)
	
	Fields = New Array;
	For Each Attribute In MetadataObjectDescription.Attributes Do
		
		If Attribute.Value.IsKey Then
			Fields.Add(Attribute.Key);
		EndIf;
		
	EndDo;
	
	If OrderAttribute <> Undefined And Fields.Find(OrderAttribute) = Undefined Then
		Fields.Add(OrderAttribute);
	EndIf;
	
	Return Fields;
	
EndFunction

#EndRegion
