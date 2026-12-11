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

// Compares data of a complex structure taking nesting into account.
//
// Parameters:
//  Data1 - Structure
//        - FixedStructure
//        - Map of Arbitrary
//        - FixedMap of Arbitrary
//        - Array of Arbitrary
//        - FixedArray of Arbitrary
//        - String
//        - Number
//        - Boolean
//        - ValueTable
//        - ValueStorage
//  Data2 - Arbitrary - the same types as for the Data1 parameter.
//  ComparisonParameters - Structure - Check parameters:
//                       * DeepAnalysis - Boolean - Use serialization and other comparison algorithms
// Returns:
//  Boolean - True if they are equal.
//
Function ValuesEqual(Data1, Data2, ComparisonParameters = Undefined) Export
	
	ValueType = TypeOf(Data1);
	If ValueType <> TypeOf(Data2) Then
		Return False;
	EndIf;
	
	If Data1 = Data2 Then
		Return True;
	EndIf;
	
	Result = Undefined;
	
	If YAxDataTypesInternal.IsStructure(ValueType) Then
		
		Result = StructuresEqual(Data1, Data2, ComparisonParameters);
		
	ElsIf YAxDataTypesInternal.IsMap(ValueType) Then
		
		Result = MapsEqual(Data1, Data2, ComparisonParameters);
		
	ElsIf YAxDataTypesInternal.IsArray(ValueType) Then
		
		Result = ArraysEqual(Data1, Data2, ComparisonParameters);
		
	ElsIf ValueType = Type("SpreadsheetDocument") Then
		
		Result = SpreadsheetDocumentsEqual(Data1, Data2, ComparisonParameters);
		
	ElsIf YAxDataTypesInternal.IsPrimitiveType(ValueType) Or YAxDataTypesInternal.IsRefType(ValueType) Then
		// Returning false, because for these types the ordinary equality must have worked
		Result = False;
		
	EndIf; // BSLLS:IfElseIfEndsWithElse-off
	
#If Server Or ThickClientOrdinaryApplication Then
	If ValueType = Type("ValueTable") Then
		
		Result = ValueTablesEqual(Data1, Data2, ComparisonParameters);
		
	ElsIf ValueType = Type("ValueStorage") Then
		
		Result = ValuesEqual(Data1.Get(), Data2.Get(), ComparisonParameters);
		
	EndIf; // BSLLS:IfElseIfEndsWithElse-off
#EndIf
	
	If Result = Undefined And ComparisonParameters <> Undefined And YAxCollections.StructureValue(ComparisonParameters, "DeepAnalysis", False) Then
		Result = CompareByValue(Data1, Data2);
	EndIf;
	
	If Result = Undefined Then
		Result = False;
	EndIf;
	
	Return Result;
	
EndFunction

Function CheckInequality(ActualValue, ExpectedValue, Greater = False, Less = False, Equal = False) Export
	
	Result = False;
	
	If Greater Then
		Result = ActualValue > ExpectedValue;
	EndIf;
	
	If Less Then
		Result = Result Or ActualValue < ExpectedValue;
	EndIf;
	
	If Equal Then
		Result = Result Or ActualValue = ExpectedValue;
	EndIf;
	
	Return Result;
	
EndFunction

// Check parameters.
// 
// Parameters:
//  ComparisonKind - String
//  ActualValue - Arbitrary
//  PropertyName - String
//  ExpectedValue - Arbitrary
//  Reverse - Boolean
// 
// Returns:
//  Structure - Check parameters:
// * CheckedObject - see YAxFactoryInternal.CheckedValueDescription
// * ErrorPrefix - String, Undefined -
// * CheckDescription - String, Undefined -
// * ComparisonKind - String
// * ExpectedValue - Arbitrary, Undefined - 
// * Reverse - Boolean
// * CheckedValueText - String
Function CheckParameters(ComparisonKind, ActualValue, PropertyName, ExpectedValue, Reverse = False) Export
	
	CheckParams = YAxFactoryInternal.CheckDescription(ActualValue);
	CheckParams.CheckedObject.PropertyName = PropertyName;
	CheckParams.Insert("ComparisonKind", ComparisonKind);
	CheckParams.Insert("ExpectedValue", ExpectedValue);
	CheckParams.Insert("Reverse", Reverse);
	
	CheckParams.Insert("CheckedValueText", "actual value");
	
	Return CheckParams;
	
EndFunction

#EndRegion

#Region Private

#Region Comparison

Function StructuresEqual(Data1, Data2, ComparisonParameters)
	
	If Data1.Count() <> Data2.Count() Then
		Return False;
	EndIf;
	
	For Each KeyValueItem In Data1 Do
		OldValue = Undefined;
		
		If Not Data2.Property(KeyValueItem.Key, OldValue)
			Or Not ValuesEqual(KeyValueItem.Value, OldValue, ComparisonParameters) Then
			Return False;
		EndIf;
	EndDo;
	
	Return True;
		
EndFunction

Function MapsEqual(Data1, Data2, ComparisonParameters)
	
	If Data1.Count() <> Data2.Count() Then
		Return False;
	EndIf;
	
	NewMapKeys = New Map;
	
	For Each KeyValueItem In Data1 Do
		NewMapKeys.Insert(KeyValueItem.Key, True);
		OldValue = Data2.Get(KeyValueItem.Key);
		
		If Not ValuesEqual(KeyValueItem.Value, OldValue, ComparisonParameters) Then
			Return False;
		EndIf;
	EndDo;
	
	For Each KeyValueItem In Data2 Do
		If NewMapKeys[KeyValueItem.Key] = Undefined Then
			Return False;
		EndIf;
	EndDo;
	
	Return True;
	
EndFunction

Function ArraysEqual(Data1, Data2, ComparisonParameters)
	
	If Data1.Count() <> Data2.Count() Then
		Return False;
	EndIf;
	
	For Index = 0 To Data1.UBound() Do
		If Not ValuesEqual(Data1[Index], Data2[Index], ComparisonParameters) Then
			Return False;
		EndIf;
	EndDo;
	
	Return True;
	
EndFunction

Function CheckValueType(CheckResult,
						Value,
						Val ExpectedType,
						Description = "expected value",
						IfSet = False,
						Suffix = Undefined)
	
	If IfSet And Value = Undefined Then
		Return True;
	EndIf;
	
	Matches = YAxChecksInternal.ValueTypeMatches(Value, ExpectedType);
	
	If Not Matches Then
		ErrorText = StrTemplate("Invalid type of %1 (`%2`), expected `%3`%4",
								Description,
								TypeOf(Value),
								ExpectedType,
								Suffix);
		YAxErrorRegistrationInternal.AddErrorToCheckResult(CheckResult, ErrorText);
	EndIf;
	
	Return Matches;
	
EndFunction

Function CompareByValue(Value1, Value2)
	
	Try
		ComparisonString1 = YAxCommon.JSONString(Value1);
		ComparisonString2 = YAxCommon.JSONString(Value2);
		Return ComparisonString1 = ComparisonString2;
	Except
		Return False;
	EndTry;
	
EndFunction

#EndRegion

Function ValueHasProperty(Value, PropertyName)
	
	Result = False;
	ValueType = TypeOf(Value);
	
	If YAxDataTypesInternal.IsStructure(ValueType) Then
		
		Result = Value.Property(PropertyName);
		
	ElsIf YAxDataTypesInternal.IsMap(ValueType) Then
		
		For Each KeyValueItem In Value Do
			
			If KeyValueItem.Key = PropertyName And TypeOf(KeyValueItem.Key) = TypeOf(PropertyName) Then
				Result = True;
				Break;
			EndIf;
			
		EndDo;
		
	ElsIf TypeOf(PropertyName) = Type("Number") Then
		
		If PropertyName < 0 Then
			PropertyName = Value.Count() + PropertyName;
		EndIf;
		Result = PropertyName >= 0 And Value.Count() > PropertyName;
		
	Else
		
		Result = YAxCommon.VariableContainsProperty(Value, PropertyName);
		
	EndIf;
	
	Return Result;
	
EndFunction

// Check parameters.
// 
// Parameters:
//  CheckParams - see CheckParameters
// 
// Returns:
//  Arbitrary
Function ResolveActualValue(CheckParams)
	
	If CheckParams.CheckedObject.PropertyName <> Undefined Then
		Value = YAxCommon.PropertyValue(CheckParams.CheckedObject.Value, CheckParams.CheckedObject.PropertyName);
	Else
		Value = CheckParams.CheckedObject.Value;
	EndIf;
	
	Return Value;
	
EndFunction

Function ValueLength(ActualValue)
	
	ActualValueType = TypeOf(ActualValue);
	
	If ActualValueType = Type("String") Or ActualValueType = Type("FormattedString") Then
		
		ActualLength = StrLen(ActualValue);
		
	Else
		
		Try
			ActualLength = ActualValue.Count();
		Except
			ActualLength = Undefined;
		EndTry;
		
	EndIf;
	
	Return ActualLength;
	
EndFunction

Function MatchesPattern(CheckedString, RegularExpression)
	
	Try
#If Server Or ThickClientOrdinaryApplication Then
		Result = YAxComparisonInternalServer.MatchesPattern(CheckedString, RegularExpression);
#Else
		Result = YAxComparisonInternalServerCall.MatchesPattern(CheckedString, RegularExpression);
#EndIf
	Except
		YAxErrorRegistration.AddErrorExplanation("String pattern check error " + RegularExpression);
		YAxErrorRegistration.AddErrorExplanation(ErrorInfo().Description);
		Raise;
	EndTry;
	
	Return Result;
	
EndFunction

Function FindValue(ActualValue, ExpectedValue)
	
	ActualValueType = TypeOf(ActualValue);
	
	If ActualValueType = Type("String") Or ActualValueType = Type("FormattedString") Then
		
		ValueFound = StrFind(ActualValue, ExpectedValue) > 0;
		
	ElsIf YAxDataTypesInternal.IsArray(ActualValueType) Then
		
		Index = ActualValue.Find(ExpectedValue);
		ValueFound = Index <> Undefined;
		
	ElsIf YAxDataTypesInternal.IsKeyValue(ActualValueType) Then
		
		ValueFound = False;
		ExpectedValueType = TypeOf(ExpectedValue);
		
		For Each KeyValueItem In ActualValue Do
			If KeyValueItem.Value = ExpectedValue And TypeOf(KeyValueItem.Value) = ExpectedValueType Then
				ValueFound = True;
				Break;
			EndIf;
		EndDo;
		
	ElsIf ActualValueType = Type("ValueList") Then
		
		ValueFound = ActualValue.FindByValue(ExpectedValue) <> Undefined;
		
	ElsIf ActualValue <> Undefined And YAxMethodsInternal.ObjectMethodExists(ActualValue, "Find") Then
		
		ValueFound = ActualValue.Find(ExpectedValue) <> Undefined;
		
	Else
		
		ValueFound = Undefined; // Handled by the calling method
		
	EndIf;
	
	Return ValueFound;
	
EndFunction

#Region PredicateImplementation

Procedure CheckPredicateExpression(Value, Expression, CheckStatus, ErrorMessageParameters, ComparisonParameters) Export
	
	Try
		CallPredicateHandler(Value, Expression, CheckStatus, ErrorMessageParameters, ComparisonParameters);
	Except
		YAxErrorRegistrationInternal.AddErrorToCheckResult(CheckStatus, ErrorInfo());
	EndTry;
	
EndProcedure

// Evaluate the predicate expression.
// 
// Parameters:
//  Value - Arbitrary - Value
//  Expression - see YAxFactory.PredicateExpression
//  CheckStatus - see YAxFactoryInternal.CheckResultDescription
//  ErrorMessageParameters - see ErrorMessageParameters
//  ComparisonParameters - Undefined
//                       - Structure - Value comparison parameters, different expressions use their own parameters
Procedure CallPredicateHandler(Value, Expression, CheckStatus, ErrorMessageParameters, ComparisonParameters)
	
// BSLLS:CognitiveComplexity-off
	ComparisonKinds = YAxPredicates.Expressions();
	
	CheckParams = CheckParameters(Expression.ComparisonType, Value, Expression.AttributeName, Expression.Value, False);
	
	CheckParams.CheckDescription = ErrorMessageParameters.CheckDescription;
	CheckParams.CheckedValueText = ErrorMessageParameters.CheckedValueText;
	CheckParams.CheckedObject.Presentation = ErrorMessageParameters.CheckedValuePresentation;
	
	If StrStartsWith(Expression.ComparisonType, "Not") And ComparisonKinds.Property(Mid(Expression.ComparisonType, 4)) Then
		CheckParams.Reverse = True;
		ExpressionComparisonKind = Mid(Expression.ComparisonType, 4);
	Else
		ExpressionComparisonKind = Expression.ComparisonType;
	EndIf;
	
	Result = Undefined;
	
	ExpectedValue = Expression.Value;
	ActualValue = ResolveActualValue(CheckParams);
	
	If ExpressionComparisonKind = ComparisonKinds.Equal Then
		
		Result = ValuesEqual(ActualValue, ExpectedValue, ComparisonParameters);
		
	ElsIf ExpressionComparisonKind = ComparisonKinds.Filled Then
		
		Result = ValueIsFilled(ActualValue);
		
	ElsIf ExpressionComparisonKind = ComparisonKinds.Greater Then
		
		Result = CheckInequality(ActualValue, ExpectedValue, True);
		
	ElsIf ExpressionComparisonKind = ComparisonKinds.GreaterOrEqual Then
		
		Result = CheckInequality(ActualValue, ExpectedValue, True, , True);
		
	ElsIf ExpressionComparisonKind = ComparisonKinds.Less Then
		
		Result = CheckInequality(ActualValue, ExpectedValue, , True);
		
	ElsIf ExpressionComparisonKind = ComparisonKinds.LessOrEqual Then
		
		Result = CheckInequality(ActualValue, ExpectedValue, , True, True);
		
	ElsIf ExpressionComparisonKind = ComparisonKinds.HasType Then
		
		CheckParameterType(CheckStatus, ActualValue, ExpectedValue, CheckParams);
		
	ElsIf ExpressionComparisonKind = ComparisonKinds.HasProperty Then
		
		Result = CheckPropertyPresence(CheckStatus, ActualValue, ExpectedValue);
		
	ElsIf ExpressionComparisonKind = ComparisonKinds.HasLength Then
		
		CheckLength(CheckStatus, ActualValue, ExpectedValue, CheckParams);
		
	ElsIf ExpressionComparisonKind = ComparisonKinds.Contains Then
		
		Result = CheckContains(CheckStatus, ActualValue, ExpectedValue, CheckParams);
		
	ElsIf ExpressionComparisonKind = ComparisonKinds.ContainsStringByPattern Then
		
		Result = CheckMatchesPattern(CheckStatus, ActualValue, ExpectedValue, CheckParams);
		
	ElsIf ExpressionComparisonKind = ComparisonKinds.InList Then
		
		Result = CheckInList(CheckStatus, ActualValue, ExpectedValue, CheckParams);
		
	ElsIf YAxPredicatesInternalClientServer.IsBetweenPredicate(Expression) Then
		
		Result = CheckBetween(CheckStatus, ActualValue, Expression, ExpressionComparisonKind, CheckParams);
		
	Else
		
		Raise StrTemplate("Unknown predicate expression `%1`", Expression.ComparisonType);
		
	EndIf;
// BSLLS:CognitiveComplexity-on
	
	If Result = Undefined Then
		Return;
	EndIf;
	
	If CheckParams.Reverse Then
		Result = Not Result;
	EndIf;
	
	ProcessPredicateCheckResult(Result, CheckStatus, Expression, CheckParams, ActualValue);
	
EndProcedure

Procedure ProcessPredicateCheckResult(Result, CheckStatus, Predicate, CheckParams, FactValue)
	
	If Result Then
		Return;
	EndIf;
	
	MessageText = YAxPredicatesInternalClientServer.PredicatePresentation(Predicate, Undefined, True);
	
	AddComparisonErrorToCheckResult(CheckStatus, MessageText, CheckParams, FactValue);
	
EndProcedure

Procedure ProcessComparisonResult(Result, CheckStatus, CheckParams, FactValue)
	
	If Result Then
		Return;
	EndIf;
	
	MessageTemplate = YAxPredicatesInternalClientServer.ExpressionTemplate(CheckParams.ComparisonKind);
	MessageText = YAxMessagesInternal.SubstituteValuePresentationInTemplate(MessageTemplate, CheckParams.ExpectedValue);
	
	AddComparisonErrorToCheckResult(CheckStatus, MessageText, CheckParams, FactValue);
	
EndProcedure

Procedure AddComparisonErrorToCheckResult(CheckStatus, MessageText, CheckParams, FactValue)
	
	ErrorText = YAxMessagesInternal.FormattedAssertionErrorText(CheckParams, MessageText, CheckParams.CheckedValueText);
	ErrorText = YAxErrorRegistrationInternal.AddDescriptions(ErrorText, CheckParams);
	
	YAxErrorRegistrationInternal.AddComparisonErrorToCheckResult(CheckStatus,
																ErrorText,
																FactValue,
																CheckParams.ExpectedValue);
	
EndProcedure

Procedure CheckParameterType(CheckResult, ActualValue, ExpectedValue, CheckParams)
	
	If Not CheckValueType(CheckResult, ExpectedValue, New TypeDescription("TypeDescription, Type, String")) Then
		Return;
	EndIf;
	
	Result = YAxChecksInternal.ValueTypeMatches(ActualValue, CheckParams.ExpectedValue);
	
	If CheckParams.Reverse Then
		Result = Not Result;
	EndIf;
	
	ProcessComparisonResult(Result, CheckResult, CheckParams, TypeOf(ActualValue));
	
EndProcedure

Function CheckPropertyPresence(CheckResult, ActualValue, ExpectedValue)
	
	Value = ActualValue;
	
	PropertyPath = YAxCommon.PathParts(ExpectedValue);
	
	TraversedPath = New Array();
	
	For Each PathPart In PropertyPath Do
		
		TraversedPath.Add(PathPart);

		If TypeOf(Value) = Type("ValueStorage") Then
#If WebClient Or ThinClient Then
			Value = YAxCommonInternalServerCall.ValueFromStorage(Value);
#Else
			Value = Value.Get();
#EndIf
		EndIf;
	
		Try
			HasProperty = ValueHasProperty(Value, PathPart);
		Except
			HasProperty = False;
		EndTry;
		
		If HasProperty Then
			Value = Value[PathPart];
		Else
			Break;
		EndIf;
		
	EndDo;
	
	Return HasProperty;
	
EndFunction

Procedure CheckLength(CheckResult, ActualValue, ExpectedValue, CheckParams)
	
	If Not CheckValueType(CheckResult, ExpectedValue, "Number") Then
		Return;
	EndIf;
	
	ActualLength = ValueLength(ActualValue);
	
	If ActualLength = Undefined Then
		ErrorText = StrTemplate("value of type `%1` cannot be checked for length", TypeOf(ActualValue));
		YAxErrorRegistrationInternal.AddErrorToCheckResult(CheckResult, ErrorText, CheckParams);
		Return;
	EndIf;
	
	Result = ActualLength = CheckParams.ExpectedValue;
	
	If CheckParams.Reverse Then
		Result = Not Result;
	EndIf;
	
	ProcessComparisonResult(Result, CheckResult, CheckParams, ActualLength);
	
EndProcedure

Function CheckContains(CheckResult, ActualValue, ExpectedValue, CheckParams)
	
	Result = FindValue(ActualValue, ExpectedValue);
	
	If Result = Undefined Then
		ErrorText = StrTemplate("value of type `%1` cannot be checked for containing the expected value", TypeOf(ActualValue));
		YAxErrorRegistrationInternal.AddErrorToCheckResult(CheckResult, ErrorText, CheckParams);
	EndIf;
	
	Return Result;
	
EndFunction

Function CheckMatchesPattern(CheckResult, ActualValue, ExpectedValue, CheckParams)
	
	ParameterTypesMatch = CheckValueType(CheckResult, ExpectedValue, "String")
		And CheckValueType(CheckResult, ActualValue, "String, FormattedString", "actual value");
	
	If Not ParameterTypesMatch Then
		Return Undefined;
	EndIf;
	
	PatternMatches = MatchesPattern(ActualValue, ExpectedValue);
	
	If PatternMatches = Undefined Then
		ErrorText = StrTemplate("value of type `%1` cannot be checked against a pattern", TypeOf(ActualValue));
		YAxErrorRegistrationInternal.AddErrorToCheckResult(CheckResult, ErrorText, CheckParams);
	EndIf;
	
	Return PatternMatches;
	
EndFunction

Function CheckInList(CheckResult, ActualValue, ExpectedValue, CheckParams)
	
	ParameterTypesMatch = CheckValueType(CheckResult, ExpectedValue, "Array, FixedArray, ValueList");
	
	If Not ParameterTypesMatch Then
		Return Undefined;
	EndIf;
	
	ListType = TypeOf(ExpectedValue);
	
	If YAxDataTypesInternal.IsArray(ListType) Then
		Return ExpectedValue.Find(ActualValue) <> Undefined;
	Else
		Return ExpectedValue.FindByValue(ActualValue) <> Undefined;
	EndIf;
	
EndFunction

Function CheckBetween(CheckStatus, ActualValue, Expression, ExpressionComparisonKind, CheckParams)
	
	IntervalStart = Expression.Value;
	IntervalEnd = Expression.IntervalEnd;
	
	ValueType = TypeOf(ActualValue);
	
	Suffix = ". It must match the type of the actual value";
	CheckValueType(CheckStatus, IntervalStart, ValueType, "left interval bound", , Suffix);
	CheckValueType(CheckStatus, IntervalEnd, ValueType, "right interval bound", , Suffix);
	
	If IntervalStart > IntervalEnd Then
		ErrorText = StrTemplate("Invalid interval: the left bound (%1) must not be greater than the right one (%2)",
								IntervalStart,
								IntervalEnd);
		YAxErrorRegistrationInternal.RaiseExecutionError(ErrorText, CheckParams);
	EndIf;
	
	Expressions = YAxPredicates.Expressions();
	IncludeStart = ExpressionComparisonKind = Expressions.BetweenIncludingBounds Or ExpressionComparisonKind = Expressions.BetweenIncludingStart;
	IncludeEnd = ExpressionComparisonKind = Expressions.BetweenIncludingBounds Or ExpressionComparisonKind = Expressions.BetweenIncludingEnd;
	
	Result = True;
	
	If IncludeStart Then
		Result = IntervalStart <= ActualValue;
	Else
		Result = IntervalStart < ActualValue;
	EndIf;
	
	If IncludeEnd Then
		Result = Result And ActualValue <= IntervalEnd;
	Else
		Result = Result And ActualValue < IntervalEnd;
	EndIf;
	
	Return Result;
	
EndFunction

#EndRegion

#If Server Or ThickClientOrdinaryApplication Then
Function ValueTablesEqual(ActualValue, ExpectedValue, ComparisonParameters)
	
	IsAssertion = ComparisonParameters = Undefined Or Not YAxCollections.StructureValue(ComparisonParameters, "Assertion", False);
	If IsAssertion Then
		Return YAxComparisonInternalServer.ValueTablesEqual(ActualValue, ExpectedValue, ComparisonParameters);
	EndIf;
	
	Differences = YAxComparisonInternalServer.ValueTableDifferences(ActualValue, ExpectedValue, ComparisonParameters);
	
	RecordDifferences(Differences);
	Return Not ValueIsFilled(Differences);
	
EndFunction
#EndIf

Function SpreadsheetDocumentsEqual(ActualValue, ExpectedValue, ComparisonParameters)
	
	IsAssertion = ComparisonParameters = Undefined Or Not YAxCollections.StructureValue(ComparisonParameters, "Assertion", False);
	
	If Not IsAssertion Then
#If Server Or ThickClientOrdinaryApplication Then
		Return YAxComparisonInternalServer.SpreadsheetDocumentsEqual(ActualValue, ExpectedValue, ComparisonParameters);
#Else
		//@skip-check bsl-legacy-check-expression-type
		Return YAxComparisonInternalServerCall.SpreadsheetDocumentsEqual(ActualValue, ExpectedValue, ComparisonParameters);
#EndIf
	EndIf;
	
#If Server Or ThickClientOrdinaryApplication Then
	Differences = YAxComparisonInternalServer.SpreadsheetDocumentDifferences(ActualValue, ExpectedValue, ComparisonParameters);
#Else
	//@skip-check bsl-legacy-check-expression-type
	Differences = YAxComparisonInternalServerCall.SpreadsheetDocumentDifferences(ActualValue, ExpectedValue, ComparisonParameters);
#EndIf
	
	RecordDifferences(Differences);
	Return Not ValueIsFilled(Differences);
	
EndFunction

Procedure RecordDifferences(Differences)
	
	For Each Difference In Differences Do
		YAxErrorRegistration.AddErrorExplanation(Difference);
	EndDo;
	
EndProcedure
#EndRegion
