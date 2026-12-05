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

#Region Internal

// Check the predicate.
//
// Parameters:
//  Value - Arbitrary
//  Predicates - Array of see YAxFactory.PredicateExpression
//  MessageParameters - see ErrorMessageParameters
//  ComparisonParameters - Undefined
//                       - Structure - Value comparison parameters, different expressions use their own parameters
//
// Returns:
//  see YAxFactoryInternal.CheckResultDescription
Function CheckPredicates(Val Value, Val Predicates, Val MessageParameters = Undefined, ComparisonParameters = Undefined) Export
	
	Result = YAxFactoryInternal.CheckResultDescription();
	
	If MessageParameters = Undefined Then
		MessageParameters = ErrorMessageParameters();
	EndIf;
	
	Predicates = PredicateSet(Predicates);
	For Each Expression In Predicates Do
		
		YAxComparisonInternalClientServer.CheckPredicateExpression(Value, Expression, Result, MessageParameters, ComparisonParameters);
		If Not Result.Success Then
			Break;
		EndIf;
		
	EndDo;
	
	Return Result;
	
EndFunction

// Predicate set.
//
// Parameters:
//  Predicates - Array of see YAxFactory.PredicateExpression - Set of assertions. see YAxUnit.Predicate
//             - see YAxFactory.PredicateExpression
//             - CommonModule.YAxPredicates - Predicate configuration module, see YAxUnit.Predicate
//
// Returns:
//  Array of see YAxFactory.PredicateExpression - Set of predicates
Function PredicateSet(Val Predicates) Export
	
	ParameterType = TypeOf(Predicates);
	
	If IsCommonModulePredicate(Predicates, ParameterType) Then
		Result = YAxPredicates.Get();
	ElsIf IsArrayPredicate(ParameterType, Predicates) Then
		Result = Predicates;
	ElsIf IsStructurePredicate(ParameterType, Predicates) Then
		Result = YAxCollections.ValueToArray(Predicates);
	Else
		Raise YAxExceptions.IncorrectMethodParameters("YAxPredicatesInternalClientServer.PredicateSet");
	EndIf;
	
	Return Result;
	
EndFunction

// This is a predicate
//
// Parameters:
//  Predicates - Arbitrary - value for which it will be determined whether it is a predicate or not
//
// Returns:
//  Boolean
Function IsPredicate(Predicates) Export
	
	ParameterType = TypeOf(Predicates);
	
	Return IsCommonModulePredicate(Predicates, ParameterType)
		Or IsArrayPredicate(ParameterType, Predicates)
		Or IsStructurePredicate(ParameterType, Predicates);
	
EndFunction

Function PredicatesPresentation(Val Predicates, Separator, PropertyTemplate = "contains property `%1`, which") Export
	
	Presentations = New Array();
	Predicates = PredicateSet(Predicates);
	AttributeName = Undefined;
	
	For Each Expression In Predicates Do
		SkipAttributeName = AttributeName = Expression.AttributeName;
		AttributeName = Expression.AttributeName;
		Presentations.Add(PredicatePresentation(Expression, PropertyTemplate, SkipAttributeName));
	EndDo;
	
	Return StrConcat(Presentations, Separator);
	
EndFunction

Function PredicatePresentation(PredicateExpression, PropertyTemplate, SkipAttributeName) Export
	
	If SkipAttributeName Or PredicateExpression.AttributeName = Undefined Then
		ActualValue = "";
	Else
		ActualValue = StrTemplate(PropertyTemplate, PredicateExpression.AttributeName) + " ";
	EndIf;
	
	Template = ExpressionTemplate(PredicateExpression.ComparisonType);
	If IsBetweenPredicate(PredicateExpression) Then
		Expression = StrTemplate(Template, PredicateExpression.Value, PredicateExpression.IntervalEnd);
	ElsIf StrFind(Template, "%1") Then
		Expression = StrTemplate(Template, YAxMessagesInternal.ValuePresentation(PredicateExpression.Value));
	Else
		Expression = Template;
	EndIf;
	
	Return StrTemplate("%1%2", ActualValue, Expression);
	
EndFunction

Function ExpressionTemplate(Val Expression) Export // BSLLS:CognitiveComplexity-off
	
	Negation = StrStartsWith(Expression, "Not");
	If Negation Then
		Expression = Mid(Expression, 4);
	EndIf;
	
	Expressions = YAxPredicates.Expressions();
	
	Template = Undefined;
	If Expression = Expressions.Equal Then
		Template = "equal to %1";
	ElsIf Expression = Expressions.Filled Then
		Template = "is filled";
	ElsIf Expression = Expressions.Greater Then
		Template = "greater than %1";
	ElsIf Expression = Expressions.GreaterOrEqual Then
		Template = "greater than or equal to %1";
	ElsIf Expression = Expressions.Less Then
		Template = "less than %1";
	ElsIf Expression = Expressions.LessOrEqual Then
		Template = "less than or equal to %1";
	ElsIf Expression = Expressions.HasType Then
		Template = "has type %1";
	ElsIf Expression = Expressions.HasLength Then
		Template = "has length (size) %1";
	ElsIf Expression = Expressions.HasProperty Then
		Template = "contains property %1";
	ElsIf Expression = Expressions.Contains Then
		Template = "contains %1";
	ElsIf Expression = Expressions.ContainsStringByPattern Then
		Template = "contains a substring matching pattern %1";
	ElsIf Expression = Expressions.InList Then
		Template = "in list %1";
	ElsIf Expression = Expressions.BetweenIncludingBounds Then
		Template = "is within the interval [%1; %2]";
	ElsIf Expression = Expressions.BetweenExcludingBounds Then
		Template = "is within the interval (%1; %2)";
	ElsIf Expression = Expressions.BetweenIncludingStart Then
		Template = "is within the interval [%1; %2)";
	ElsIf Expression = Expressions.BetweenIncludingEnd Then
		Template = "is within the interval (%1; %2]";
	Else
		Raise "No message template is defined for predicate expression " + Expression;
	EndIf;
	
	If Negation Then
		Template = "not " + Template;
	EndIf;
	
	Return Template;
	
EndFunction

Function IsNegationExpression(Expression) Export
	
	Return StrStartsWith(Expression, "Not");
	
EndFunction

Function ExpressionWithoutNegation(Expression) Export
	
	Return Mid(Expression, 4);
	
EndFunction

// Error message parameters.
//
// Parameters:
//  CheckDescription - String - Description of the specific check
//  ActualValueText - String - Human-readable description of the value being checked
//  ActualValuePresentation - Undefined - Presentation of the value being checked
//
// Returns:
//  Structure - Error message parameters:
// * CheckDescription - Undefined, String - Description of the specific check
// * CheckedValueText - Undefined, String - Human-readable description of the value being checked
// * CheckedValuePresentation - Undefined, String -
Function ErrorMessageParameters(CheckDescription = Undefined,
								ActualValueText = "actual value",
								ActualValuePresentation = Undefined) Export
	
	Parameters = New Structure;
	Parameters.Insert("CheckDescription", CheckDescription);
	Parameters.Insert("CheckedValueText", ActualValueText);
	Parameters.Insert("CheckedValuePresentation", ActualValuePresentation);
	
	Return Parameters;
	
EndFunction

Function IsBetweenPredicate(PredicateExpression) Export
	
	Return StrStartsWith(PredicateExpression.ComparisonType, "Between") Or StrStartsWith(PredicateExpression.ComparisonType, "NotBetween");
	
EndFunction

#EndRegion

#Region Private

Function IsCommonModulePredicate(Predicates, Val PredicatesType = Undefined) Export
	
	If PredicatesType = Undefined Then
		PredicatesType = TypeOf(Predicates);
	EndIf;
	
	Return PredicatesType = Type("CommonModule") And Predicates = YAxPredicates;
	
EndFunction

Function IsArrayPredicate(PredicatesType, Predicates)
	
	Return PredicatesType = Type("Array")
			And Predicates.Count()
			And IsStructurePredicate(TypeOf(Predicates[0]), Predicates[0]);
	
EndFunction

Function IsStructurePredicate(PredicatesType, Predicates)
	
	Return PredicatesType = Type("Structure") And YAxCommon.StructureType(Predicates) = "Predicate";
	
EndFunction

#EndRegion
