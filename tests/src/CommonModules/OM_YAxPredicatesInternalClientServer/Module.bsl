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

/////////////////////////////////////////////////////////////////////////////////
// Exported procedures and functions intended for use by other
// configuration objects or other programs
/////////////////////////////////////////////////////////////////////////////////
#Region Internal

Procedure ExecutableScenarios() Export
	
	YAxTests
		.AddTest("CheckPredicates")
		.AddTest("IsPredicate")
		.AddTest("ErrorMessages");
	
EndProcedure

Procedure CheckPredicates() Export
	
	Result = YAxPredicatesInternalClientServer.CheckPredicates(1, YAxUnit.Predicate().HasType("Number").GreaterThan(0).LessThan(2).Equal(1));
	YAxUnit.ExpectThat(Result).Property("Success").IsTrue();
	
EndProcedure

Procedure IsPredicate() Export
	
	PredicateStructure = YAxFactory.PredicateExpression(YAxPredicates.Expressions().Equal);
	YAxCommon.SetStructureType(PredicateStructure, "Predicate");
	
	Variants = YAxUnit.Variants("Predicates, ExpectedValue")
		.Add(YAxPredicates, True)
		.Add(YAxCollections.ValueToArray(PredicateStructure), True)
		.Add(PredicateStructure, True)
		.Add(YAxCollections.ValueToArray(New Structure), False)
		.Add(YAxCollections.ValueToArray(New Structure("AnyParameter", 1)), False)
		.Add(YAxCollections.ValueToArray(1, 2, 3), False);
		
	For Each Variant In Variants.GetVariants() Do
		YAxUnit.ExpectThat(YAxPredicatesInternalClientServer.IsPredicate(Variant.Predicates)).Equal(Variant.ExpectedValue);
	EndDo;
		
EndProcedure

Procedure ErrorMessages() Export
	
	TestObject = New Structure("Number, Empty, String", 3, Undefined, "123");
	TestObject.Insert("NestedObject", New Structure("Number", 2));
	Expressions = YAxUnit.Predicate().Expressions();
	
	Variants = YAxUnit.Variants("ComparisonType, Value, Message, PropertyName")
		.Add(Expressions.Equal, 2, "equal to `2`")
		.Add(Expressions.NotEqual, 3, "not equal to `3`")
		.Add(Expressions.Filled, Undefined, "is filled", "Empty")
		.Add(Expressions.NotFilled, Undefined, "not is filled")
		.Add(Expressions.Greater, 3, "greater than `3`")
		.Add(Expressions.GreaterOrEqual, 5, "greater than or equal to `5`")
		.Add(Expressions.Less, 3, "less than `3`")
		.Add(Expressions.LessOrEqual, 2, "less than or equal to `2`")
		.Add(Expressions.HasType, "String", StrTemplate("has type `%1`", Type("String")))
		.Add(Expressions.NotHasType, "Number", StrTemplate("not has type `%1`", Type("Number")))
		.Add(Expressions.HasLength, 2, "has length (size) `2`", "String")
		.Add(Expressions.NotHasLength, 3, "not has length (size) `3`", "String")
		.Add(Expressions.HasProperty, "String", "contains property `String`", "NestedObject")
		.Add(Expressions.NotHasProperty, "Number", "not contains property `Number`", "NestedObject")
		.Add(Expressions.Contains, "4", "contains `4`", "String")
		.Add(Expressions.NotContains, "2", "not contains `2`", "String")
		.Add(Expressions.ContainsStringByPattern, "\D{3}", "contains a substring matching pattern `\D{3}`", "String")
		.Add(Expressions.NotContainsStringByPattern, "\d{3}", "not contains a substring matching pattern `\d{3}`", "String");
	
	For Each Variant In Variants.GetVariants() Do
		
		PropertyName = ?(Variant.PropertyName = Undefined, "Number", Variant.PropertyName);
		
		Predicate = YAxFactory.PredicateExpression(Variant.ComparisonType, Undefined, Variant.Value);
		CheckPredicateErrorMessage(TestObject[PropertyName], Predicate, Variant.Message);
		
		Predicate = YAxFactory.PredicateExpression(Variant.ComparisonType, PropertyName, Variant.Value);
		CheckPredicateErrorMessage(TestObject, Predicate, StrTemplate("contains the property `%1`, which %2", PropertyName, Variant.Message));
		
	EndDo;
	
EndProcedure

#EndRegion

#Region Private

Procedure CheckPredicateErrorMessage(CheckedValue, Predicate, Message)
	
	ErrorMessageParameters = YAxPredicatesInternalClientServer.ErrorMessageParameters();
	CheckResult = YAxPredicatesInternalClientServer.CheckPredicates(CheckedValue, Predicate, ErrorMessageParameters);
	
	Description = StrTemplate("Checking predicate %1 `%2` %3", Predicate.AttributeName, Predicate.ComparisonType, Predicate.Value);
	ExpectedMessage = StrTemplate("expected that actual value %1 %2, but it is not so.", YAxMessagesInternal.ValuePresentation(CheckedValue), Message);
	
	YAxUnit.ExpectThat(CheckResult, Description)
		.Property("Success").IsFalse()
		.Property("Messages").HasLength(1)
		.Property("Messages[0].Message").Equal(ExpectedMessage);
EndProcedure

#EndRegion
