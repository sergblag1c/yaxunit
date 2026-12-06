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

Procedure ExecutableScenarios() Export
	
	YAxTests
		.AddTest("MatchesPredicate")
		.AddTest("MatchesPredicate_CheckDescription")
		.AddTest("MatchesPredicate_ComplexConditions")
		.AddTest("MatchesPredicate_EdgeCases")
		.AddTest("EveryItemMatchesPredicate")
		.AddTest("EveryItemMatchesPredicate_EmptyCollection")
		.AddTest("EveryItemMatchesPredicate_SingleItem")
		.AddTest("AnyItemMatchesPredicate")
		.AddTest("AnyItemMatchesPredicate_EmptyCollection")
		.AddTest("AnyItemMatchesPredicate_CheckDescription")
		.AddTest("ContainsPredicate")
		.AddTest("ContainsPredicate_DifferentCollectionTypes")
		.AddTest("ContainsPredicate_EmptyCollection")
		.AddTest("DoesNotContainPredicate")
		.AddTest("DoesNotContainPredicate_CheckDescription");
	
EndProcedure

Procedure MatchesPredicate() Export
	
	Date = YAxUnit.TestData().RandomDate();
	
	Object = New Structure;
	Object.Insert("Number", 1);
	Object.Insert("String", "1");
	Object.Insert("Date", Date);
	Object.Insert("Array", YAxCollections.ValueToArray(1, "1"));
	
	NumberCheck = YAxUnit.Predicate().Attribute("Number").HasType(Type("Number")).GreaterOrEqual(1).LessOrEqual(10).Get();
	DateCheck = YAxUnit.Predicate().Attribute("Date").HasType(New TypeDescription("Date")).Equal(Date).Get();
	
	YAxUnit.ExpectThat(Object)
		.MatchesPredicate(YAxUnit.Predicate()
			.Filled()
			.HasType("Structure"))
		.MatchesPredicate(NumberCheck)
		.MatchesPredicate(DateCheck);
	
	CheckMatchesPredicateError(8, YAxUnit.Predicate().Equal(10), "checked value `8` equal to `10`");
	
	Try
		Error = Undefined;
		YAxUnit.ExpectThat(Object).MatchesPredicate(YAxUnit.Predicate().Attribute("Number").Equal(10));
	Except
		Error = ErrorInfo();
	EndTry;
	
	Object.Number = -10;
	CheckMatchesPredicateError(Object, NumberCheck, "checked value `Structure` contains the property `Number`, which greater than or equal to `1`");
	
EndProcedure

Procedure MatchesPredicate_CheckDescription() Export
	
	Object = New Structure("Number, String", 5, "Test");
	
	YAxUnit.ExpectThat(Object, "Object check")
		.MatchesPredicate(YAxUnit.Predicate().Attribute("Number").Equal(5), "The number must be equal to 5")
		.MatchesPredicate(YAxUnit.Predicate().Attribute("String").Equal("Test"), "The string must be equal to 'Test'");
	
	CheckMatchesPredicateError(Object, YAxUnit.Predicate().Attribute("Number").Equal(10), "The number must be equal to 10", "The number must be equal to 10", "Check with a description");
	
EndProcedure

Procedure MatchesPredicate_ComplexConditions() Export
	
	Object = New Structure("Number, String, Date, Boolean", 5, "Test", CurrentDate(), True);
	
	// Predicate with several conditions on different properties
	Predicate = YAxUnit.Predicate()
		.Attribute("Number").GreaterThan(0)
		.Attribute("Number").LessThan(10)
		.Attribute("String").Equal("Test")
		.Attribute("Boolean").Equal(True)
		.Get();
	
	YAxUnit.ExpectThat(Object)
		.MatchesPredicate(Predicate);
	
	// Check with conditions on the object itself
	YAxUnit.ExpectThat(Object)
		.MatchesPredicate(YAxUnit.Predicate()
			.Filled()
			.HasType("Structure")
			.HasProperty("Number")
			.HasProperty("String")
			.HasProperty("Date")
			.HasProperty("Boolean"));
	
	// Negative test - the number is out of the range
	Object.Number = 15;
	CheckMatchesPredicateError(Object, Predicate, "checked value `Structure` contains the property `Number`, which less than `10`");
	
	// Negative test - the string does not match
	Object.Number = 5;
	Object.String = "Other";
	CheckMatchesPredicateError(Object, Predicate, "checked value `Structure` contains the property `String`, which equal to `Test`");
	
EndProcedure

Procedure MatchesPredicate_EdgeCases() Export
	
	// Check with Null and Undefined through object properties
	ObjectWithUndefined = New Structure("Value", Undefined);
	YAxUnit.ExpectThat(ObjectWithUndefined)
		.MatchesPredicate(YAxUnit.Predicate().Attribute("Value").NotFilled());
	
	// Check with an empty predicate (base conditions only)
	Object = New Structure();
	YAxUnit.ExpectThat(Object)
		.MatchesPredicate(YAxUnit.Predicate().HasType("Structure"));
	
	// Check with a predicate for a non-existent property
	Object = New Structure("Number", 1);
	CheckMatchesPredicateError(Object, YAxUnit.Predicate().Attribute("NonExistent").Equal(1), "checked value `Structure` contains the property `NonExistent`");
	
	// Check with numeric boundaries
	YAxUnit.ExpectThat(10)
		.MatchesPredicate(YAxUnit.Predicate().GreaterOrEqual(10).LessOrEqual(10));
	
	YAxUnit.ExpectThat(5)
		.MatchesPredicate(YAxUnit.Predicate().GreaterThan(0).LessThan(10));
	
EndProcedure

Procedure EveryItemMatchesPredicate() Export
	
	Date = YAxUnit.TestData().RandomDate();
	Object = New Structure;
	Object.Insert("Number", 1);
	Object.Insert("String", "1");
	Object.Insert("Date", Date);
	Object.Insert("Array", YAxCollections.ValueToArray(1, "1"));
	
	Object2 = TestingAssistantServerCall.CreateCopy(Object);
	
	Collection = YAxCollections.ValueToArray(Object, Object2);
	
	Predicates = YAxUnit.Predicate()
		.HasType("Structure")
		.HasProperty("Number")
		.HasProperty("String")
		.HasProperty("Date")
		.HasProperty("Array")
		.Attribute("Number").Equal(1)
		.Attribute("String").Equal("1")
		.Attribute("Date").Equal(Date)
		.Attribute("Array").HasType("Array")
		.Attribute("Array").HasLength(2);
	
	YAxUnit.ExpectThat(Collection).EveryItemMatchesPredicate(Predicates);
	
	Object2.Number = 5;
	Message = StrTemplate("every item of the checked value `%1` contains the property `Number`, which equal to `1`", Collection);
	CheckEveryItemMatchesPredicateError(Collection, Predicates, Message);
	
EndProcedure

Procedure AnyItemMatchesPredicate() Export
	
	Date = '20200220130001';
	Object = New Structure("Number, String, Date, Array", 1, "2", Date, YAxCollections.ValueToArray(3, "1"));
	Object2 = New Structure("Number, String, Date, Array", 2, "1", Date, YAxCollections.ValueToArray(1, "3"));
	Collection = YAxCollections.ValueToArray(Object, Object2);
	
	YAxUnit.ExpectThat(Collection).AnyItemMatchesPredicate(YAxUnit.Predicate().Attribute("Number").Equal(2));
	YAxUnit.ExpectThat(Collection).AnyItemMatchesPredicate(YAxUnit.Predicate().Attribute("Number").Equal(1));
	
	Message = StrTemplate("one of the items of the checked value `%1` is filled and has type `Array`", Collection);
	CheckAnyItemMatchesPredicateError(Collection, YAxUnit.Predicate().Filled().HasType("Array"), Message);
	
	Message = StrTemplate("one of the items of the checked value `%1` contains property `Number`, which equal to `3`", Collection);
	CheckAnyItemMatchesPredicateError(Collection, YAxUnit.Predicate().Attribute("Number").Equal(3), Message);
	
EndProcedure

Procedure ContainsPredicate() Export
	
	Structure = New Structure("Property, Property2", 1, 2);
	Collection = YAxCollections.ValueToArray("1", 1, Structure);
	
	YAxUnit.ExpectThat(Collection)
		.Contains(YAxUnit.Predicate().Equal(1), "Predicate from the common module")
		.Contains(YAxUnit.Predicate().Equal(1).Get(), "Saved predicate")
		.Contains(YAxUnit.Predicate().Attribute("Property").Equal(1), "Property check");
	
	CheckContainsError(Collection, YAxUnit.Predicate().Equal(2), "checked value `Array` contains an item whose value equal to `2`");
	
	CheckContainsError(Collection, YAxUnit.Predicate().Attribute("Property").Equal(2), "an item whose value contains property `Property`, which equal to `2`");
	
	CheckContainsError(Collection, YAxUnit.Predicate().Attribute("Property").Equal(1).HasType("String"), "an item whose value contains property `Property`, which equal to `1` and has type `String`");
	
	YAxUnit.ExpectThat(Structure)
		.Contains(YAxUnit.Predicate().Attribute("Key").Equal("Property2"), "Structure check");
	
EndProcedure

Procedure DoesNotContainPredicate() Export
	
	Structure = New Structure("Property, Property2", 1, 2);
	Collection = YAxCollections.ValueToArray("1", 1, Structure);
	
	YAxUnit.ExpectThat(Collection)
		.DoesNotContain(YAxUnit.Predicate().Equal(2), "Predicate from the common module")
		.DoesNotContain(YAxUnit.Predicate().Equal(2).Get(), "Saved predicate")
		.DoesNotContain(YAxUnit.Predicate().Attribute("Property").Equal(2), "Property check");
	
	CheckDoesNotContainError(Collection, YAxUnit.Predicate().Equal(1), "checked value `Array` not contains an item whose value equal to `1`");
	
EndProcedure

Procedure EveryItemMatchesPredicate_EmptyCollection() Export
	
	EmptyCollection = New Array;
	
	// An empty collection always passes the "every item" check
	YAxUnit.ExpectThat(EmptyCollection)
		.EveryItemMatchesPredicate(YAxUnit.Predicate().Equal(1));
	
	YAxUnit.ExpectThat(EmptyCollection)
		.EveryItemMatchesPredicate(YAxUnit.Predicate()
			.HasType("Structure")
			.Attribute("Number").Equal(5));
	
EndProcedure

Procedure EveryItemMatchesPredicate_SingleItem() Export
	
	Object = New Structure("Number, String", 5, "Test");
	Collection = YAxCollections.ValueToArray(Object);
	
	// Positive test - the single item matches
	YAxUnit.ExpectThat(Collection)
		.EveryItemMatchesPredicate(YAxUnit.Predicate()
			.HasType("Structure")
			.Attribute("Number").Equal(5)
			.Attribute("String").Equal("Test"));
	
	// Negative test - the single item does not match
	CheckEveryItemMatchesPredicateError(Collection, YAxUnit.Predicate().Attribute("Number").Equal(10), "every item of the checked value `Array` contains the property `Number`, which equal to `10`");
	
EndProcedure

Procedure AnyItemMatchesPredicate_EmptyCollection() Export
	
	EmptyCollection = New Array;
	
	// An empty collection contains no item matching the predicate
	CheckAnyItemMatchesPredicateError(EmptyCollection, YAxUnit.Predicate().Equal(1), "one of the items of the checked value `Array` equal to `1`");
	
EndProcedure

Procedure AnyItemMatchesPredicate_CheckDescription() Export
	
	Object = New Structure("Number", 1);
	Object2 = New Structure("Number", 2);
	Collection = YAxCollections.ValueToArray(Object, Object2);
	
	// Positive test with a description
	YAxUnit.ExpectThat(Collection, "Collection check")
		.AnyItemMatchesPredicate(YAxUnit.Predicate().Attribute("Number").Equal(1), "There must be an item with the number 1")
		.AnyItemMatchesPredicate(YAxUnit.Predicate().Attribute("Number").Equal(2), "There must be an item with the number 2");
	
	// Negative test with a description
	CheckAnyItemMatchesPredicateError(Collection, YAxUnit.Predicate().Attribute("Number").Equal(5), "There must be an item with the number 5", "There must be an item with the number 5", "Check with a description");
	
EndProcedure

Procedure ContainsPredicate_DifferentCollectionTypes() Export
	
	// Array test
	Array = YAxCollections.ValueToArray(1, 2, 3);
	YAxUnit.ExpectThat(Array)
		.Contains(YAxUnit.Predicate().Equal(2));
	
	// Structure test
	Structure = New Structure("Key1, Key2, Key3", 1, 2, 3);
	YAxUnit.ExpectThat(Structure)
		.Contains(YAxUnit.Predicate().Attribute("Key").Equal("Key2"));
	
	// Map test
	Map = New Map;
	Map.Insert("Key1", 1);
	Map.Insert("Key2", 2);
	Map.Insert("Key3", 3);
	YAxUnit.ExpectThat(Map)
		.Contains(YAxUnit.Predicate().Attribute("Key").Equal("Key2"));
	
	// Array of structures test
	Structure1 = New Structure("Number", 1);
	Structure2 = New Structure("Number", 2);
	Structure3 = New Structure("Number", 3);
	ArrayOfStructures = YAxCollections.ValueToArray(Structure1, Structure2, Structure3);
	YAxUnit.ExpectThat(ArrayOfStructures)
		.Contains(YAxUnit.Predicate().Attribute("Number").Equal(2));
	
EndProcedure

Procedure ContainsPredicate_EmptyCollection() Export
	
	EmptyCollection = New Array;
	
	// An empty collection contains no items
	CheckContainsError(EmptyCollection, YAxUnit.Predicate().Equal(1), "checked value `Array` contains an item whose value equal to `1`");
	
	// An empty structure contains no keys
	EmptyStructure = New Structure;
	CheckContainsError(EmptyStructure, YAxUnit.Predicate().Attribute("Key").Equal("NonExistent"), "an item whose value contains property `Key`, which equal to `NonExistent`");
	
EndProcedure

Procedure DoesNotContainPredicate_CheckDescription() Export
	
	Collection = YAxCollections.ValueToArray(1, 2, 3);
	
	// Positive test with a description
	YAxUnit.ExpectThat(Collection, "Check that the item is absent")
		.DoesNotContain(YAxUnit.Predicate().Equal(5), "Item 5 must not be present")
		.DoesNotContain(YAxUnit.Predicate().Equal(10), "Item 10 must not be present");
	
	// Negative test with a description
	CheckDoesNotContainError(Collection, YAxUnit.Predicate().Equal(2), "Item 2 must not be present", "Item 2 must not be present", "Check with a description");
	
EndProcedure

#EndRegion

#Region Private

Function AssertionError(CheckedValue, Assertion, Parameter)
	
	Parameters = YAxCollections.ValueToArray(Parameter);
	YAxUnit.ExpectThat(CheckedValue);
	Error = YAxMethodsInternal.ExecuteConfigurationMethodWithErrorHandling("YAxAssertions", Assertion, Parameters);
	
	Return Error;
	
EndFunction

// Checks the error for the MatchesPredicate method
// Parameters:
//   CheckedValue - Arbitrary - the value to check
//   Predicate - Arbitrary - the predicate to check
//   ExpectedDescription - String - the expected error description
//   CheckDescription - String, Undefined - an optional check description
//   ValueDescription - String, Undefined - an optional description of the checked value
Procedure CheckMatchesPredicateError(CheckedValue, Predicate, ExpectedDescription, CheckDescription = Undefined, ValueDescription = Undefined)
	
	Error = Undefined;
	
	Try
		YAxUnit.ExpectThat(CheckedValue, ValueDescription)
			.MatchesPredicate(Predicate, CheckDescription);
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(Error, ExpectedDescription);
	
EndProcedure

// Checks the error for the Contains method
// Parameters:
//   CheckedValue - Arbitrary - the value to check
//   Predicate - Arbitrary - the predicate to check
//   ExpectedDescription - String - the expected error description
//   CheckDescription - String, Undefined - an optional check description
//   ValueDescription - String, Undefined - an optional description of the checked value
Procedure CheckContainsError(CheckedValue, Predicate, ExpectedDescription, CheckDescription = Undefined, ValueDescription = Undefined)
	
	Error = Undefined;
	
	Try
		YAxUnit.ExpectThat(CheckedValue, ValueDescription)
			.Contains(Predicate, CheckDescription);
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(Error, ExpectedDescription);
	
EndProcedure

// Checks the error for the DoesNotContain method
// Parameters:
//   CheckedValue - Arbitrary - the value to check
//   Predicate - Arbitrary - the predicate to check
//   ExpectedDescription - String - the expected error description
//   CheckDescription - String, Undefined - an optional check description
//   ValueDescription - String, Undefined - an optional description of the checked value
Procedure CheckDoesNotContainError(CheckedValue, Predicate, ExpectedDescription, CheckDescription = Undefined, ValueDescription = Undefined)
	
	Error = Undefined;
	
	Try
		YAxUnit.ExpectThat(CheckedValue, ValueDescription)
			.DoesNotContain(Predicate, CheckDescription);
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(Error, ExpectedDescription);
	
EndProcedure

// Checks the error for the EveryItemMatchesPredicate method
// Parameters:
//   CheckedValue - Arbitrary - the value to check
//   Predicate - Arbitrary - the predicate to check
//   ExpectedDescription - String - the expected error description
//   CheckDescription - String, Undefined - an optional check description
//   ValueDescription - String, Undefined - an optional description of the checked value
Procedure CheckEveryItemMatchesPredicateError(CheckedValue, Predicate, ExpectedDescription, CheckDescription = Undefined, ValueDescription = Undefined)
	
	Error = Undefined;
	
	Try
		YAxUnit.ExpectThat(CheckedValue, ValueDescription)
			.EveryItemMatchesPredicate(Predicate, CheckDescription);
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(Error, ExpectedDescription);
	
EndProcedure

// Checks the error for the AnyItemMatchesPredicate method
// Parameters:
//   CheckedValue - Arbitrary - the value to check
//   Predicate - Arbitrary - the predicate to check
//   ExpectedDescription - String - the expected error description
//   CheckDescription - String, Undefined - an optional check description
//   ValueDescription - String, Undefined - an optional description of the checked value
Procedure CheckAnyItemMatchesPredicateError(CheckedValue, Predicate, ExpectedDescription, CheckDescription = Undefined, ValueDescription = Undefined)
	
	Error = Undefined;
	
	Try
		YAxUnit.ExpectThat(CheckedValue, ValueDescription)
			.AnyItemMatchesPredicate(Predicate, CheckDescription);
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(Error, ExpectedDescription);
	
EndProcedure

Procedure CheckAssertionError(ErrorInfo, ExpectedDescription)
	
	If ErrorInfo = Undefined Then
		
		Message = StrTemplate("Expected an assertion error [%1] to occur", ExpectedDescription);
		YAxErrorRegistrationInternal.SetComparisonErrorData("", ExpectedDescription);
		
	ElsIf NOT StrStartsWith(ErrorInfo.Description, "[Failed]") Then
		
		Message = StrTemplate("Expected to catch an assertion error [%1], but got an execution error [%2]", ExpectedDescription, ErrorInfo.Description);
		YAxErrorRegistrationInternal.SetComparisonErrorData(ErrorInfo.Description, ExpectedDescription);
		
	ElsIf StrFind(ErrorInfo.Description, ExpectedDescription) = 0 Then
		
		Message = StrTemplate("Expected to catch the error [%1], but got [%2]", ExpectedDescription, ErrorInfo.Description);
		YAxErrorRegistrationInternal.SetComparisonErrorData(ErrorInfo.Description, ExpectedDescription);
		
	EndIf;
	
	If ValueIsFilled(Message) Then
		YAxErrorRegistrationInternal.RaiseCheckError(Message);
	EndIf;
	
EndProcedure

#EndRegion
