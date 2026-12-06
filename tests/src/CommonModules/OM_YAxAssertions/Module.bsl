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

Procedure ExecutableScenarios() Export
	
	YAxTests
		.AddTest("What")
		.AddTest("Method")
		.AddTest("Property")
		.AddTest("NoProperty")
		.AddTest("HasProperty")
		.AddTest("DoesNotHaveProperty")
		.AddTest("IsTrue")
		.AddTest("IsNotTrue")
		.AddTest("IsFalse")
		.AddTest("IsNotFalse")
		.AddTest("Equal")
		.AddTest("Equal_ErrorMessageText")
		.AddServerTest("Equal_ComparingComplexObjects")
		.AddTest("NotEqual")
		.AddTest("GreaterThan")
		.AddTest("GreaterOrEqual")
		.AddTest("LessThan")
		.AddTest("LessOrEqual")
		.AddTest("Filled")
		.AddTest("NotFilled")
		.AddTest("Exists")
		.AddTest("DoesNotExist")
		.AddTest("IsUndefined")
		.AddTest("IsNotUndefined")
		.AddTest("IsNull")
		.AddTest("IsNotNull")
		.AddTest("HasType")
		.AddTest("DoesNotHaveType")
		.AddTest("Contains")
		.AddTest("DoesNotContain")
		.AddTest("ContainsStringByPattern")
		.AddTest("DoesNotContainStringByPattern")
		.AddTest("HasLength")
		.AddTest("HasLength_ErrorMessageText")
		.AddTest("DoesNotHaveLength")
		.AddTest("DoesNotHaveLength_ErrorMessageText")
		.AddTest("ThrowsException")
		.AddTest("DoesNotThrowException")
		.AddTest("DefaultParametersSpecification")
		.AddTest("HasMethod")
		.AddServerTest("MethodCheckInTransaction").InTransaction(False)
		.AddTest("MethodCheckInTransactionOnClient", , , "ManagedApplicationClient").InTransaction(False)
		.AddTest("MessageFormation")
		.AddTest("StartsWith")
		.AddTest("EndsWith")
		.AddTest("BetweenInclusive")
		.AddTest("BetweenExclusive")
		.AddTest("BetweenIncludingStart")
		.AddTest("BetweenIncludingEnd")
		.AddTest("HasEqualProperties")
		.AddTest("EveryItemHasProperty")
		.AddTest("EveryItemHasPropertyWithValue")
		.AddTest("AnyItemHasProperty")
		.AddTest("AnyItemHasPropertyWithValue")
		
		.AddTest("MatchesPredicate")
		.AddTest("EveryItemMatchesPredicate")
		.AddTest("AnyItemMatchesPredicate")
		.AddTest("ContainsPredicate")
		.AddTest("DoesNotContainPredicate")
		.AddTest("FormattedStrings")
		.AddTest("InList")
			.WithParameters("Array")
			.WithParameters("ValueList");

EndProcedure

Procedure What() Export
	
	YAxAssertions.What(1, "Checked context");
	
	ContextData = YAxContextInternal.CheckContext();
	
	YAxAssertions.What(ContextData, "Assertion context")
		.Property("ErrorPrefix").Equal("Checked context")
		.Property("MethodName").Equal("");
	
EndProcedure

Procedure Property() Export
	
	// Positive tests
	Object = New Structure("Primitive, Object", 1, New Structure("First, Second", 1, 2));
	
	YAxAssertions.What(Object)
		.HasType("Structure");
	
	ContextData = YAxContextInternal.CheckContext();
	YAxAssertions.What(ContextData, "Property is not set")
		.Property("CheckedObject.PropertyName").Equal(Undefined);
	
	YAxAssertions.What(Object)
		.Property("Primitive");
	
	ContextData = YAxContextInternal.CheckContext();
	YAxAssertions.What(ContextData, "Property is set")
		.Property("CheckedObject.PropertyName").Equal("Primitive");
	
	YAxAssertions.What(Object)
		.Property("Object.First");
	
	ContextData = YAxContextInternal.CheckContext();
	YAxAssertions.What(ContextData, "Composite property")
		.Property("CheckedObject.PropertyName").Equal("Object.First");
	
	// Negative tests
	Try
		Error = Undefined;
		YAxAssertions.What(Object)
			.Property("ForeignProperty");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `Structure` has the property `ForeignProperty`, but it is not so");
	CheckComparisonErrorData(Object, "ForeignProperty");
	
	Try
		Error = Undefined;
		YAxAssertions.What(Object)
			.Property("Primitive").Equal(2);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `Structure` contains the property `Primitive`, which equal to `2`, but it is not so");
	CheckComparisonErrorData(1, 2);
	
	Try
		Error = Undefined;
		YAxAssertions.What(Object)
			.Property("Object.First").Equal(2);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `Structure` contains the property `Object.First`, which equal to `2`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What(Object)
			.Property("1+1").GreaterThan(2);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `Structure` has the property `1+1`, but it is not so.");
	
	Try
		Error = Undefined;
		YAxAssertions.What(Object, "Invalid composite identifier")
			.Property("Object.1").GreaterThan(2);
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(Error,
		"Invalid composite identifier: expected that checked value `Structure` has the property `Object.1`, but it is not so.");
	
	Try
		Error = Undefined;
		YAxAssertions.What(Object)
			.Property("Object.Null").GreaterThan(2);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `Structure` has the property `Object.Null`, but it is not so");
	
	Object = YAxCollections.ValueToArray("1", "2", "3");
	
	Try
		Error = Undefined;
		YAxAssertions.What(Object)
			.Item(0).Equal("2");
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(
		Error,
		"Expected that checked value `Array` contains the value at index `0`, which equal to `2`, but it is not so"
	);
	
	YAxAssertions.What(Object, "Array items check")
		.Item(0).Equal("1")
		.Item(1).Equal("2")
		.Item(-1).Equal("3")
		.Property("[00]").Equal("1")
		.Property("[1]").Equal("2")
		.Property("[-1]").Equal("3")
		.NoProperty(3)
		.NoProperty("[3]");
	
	Object.Add(New Structure("First, Second", 1, YAxCollections.ValueToArray(2)));
	YAxAssertions.What(Object, "Array item property check")
		.Property("[3].First").Equal(1)
		.Property("[3].Second[-1]").Equal(2)
		.Property("[3].Second[0]").Equal(2);
	
	Ref = YAxUnit.TestData().CreateItem("Catalogs.Products");
	Object = New Map();
	Object.Insert(Ref, 1);
	YAxAssertions.What(Object, "Map property check")
		.Property(Ref).Equal(1);
	
EndProcedure

Procedure NoProperty() Export
	
	NestedStructure = New Structure("String, Number", "String", 123);
	NestedMap = New Map();
	NestedMap.Insert("String", "String");
	NestedMap.Insert("Number", 234);
	NestedMap.Insert(123, 456);
	Object = New Structure("Structure, Map", NestedStructure, NestedMap);
	
	YAxUnit.ExpectThat(Object)
		.Property("Structure").Equal(NestedStructure)
		.NoProperty("Number")
		.Equal(Object);
	
	Try
		Error = Undefined;
		YAxUnit.ExpectThat(Object)
			.NoProperty("Map")
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `Structure` does not contain the property `Map`, but it is not so.");
	
EndProcedure

Procedure HasProperty() Export
	
	Object = New Structure("Primitive, Object", 1, New Structure("First, Second", 1, YAxCollections.ValueToArray(2, 3)));
	
	YAxAssertions.What(Object)
		.HasProperty("Primitive")
		.HasProperty("Object")
		.HasProperty("Object.First")
		.HasProperty("Object.Second[0]")
		.HasProperty("Object.Second[1]")
		.Property("Object")
			.HasProperty("First")
			.HasProperty("Second[0]")
			.HasProperty("Second[1]");
	
	Try
		Error = Undefined;
		YAxAssertions.What(Object)
			.HasProperty("Missing")
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `Structure` contains property `Missing`, but it is not so");
	
EndProcedure

Procedure DoesNotHaveProperty() Export
	
	Object = New Structure("Primitive, Object", 1, New Structure("First, Second", 1, YAxCollections.ValueToArray(2, 3)));
	
	YAxAssertions.What(Object)
		.DoesNotHaveProperty("First")
		.Property("Object").DoesNotHaveProperty("Primitive")
		.Property("Primitive").DoesNotHaveProperty("1");
	
	Try
		Error = Undefined;
		YAxAssertions.What(Object)
			.DoesNotHaveProperty("Primitive")
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `Structure` not contains property `Primitive`, but it is not so");
	
EndProcedure

Procedure Method() Export
	
	YAxAssertions.What(OM_YAxAssertions, "Method context")
		.Method("MethodWithoutException");
	
	Context = YAxContextInternal.CheckContext();
	YAxAssertions.What(Context)
		.Property("ErrorPrefix").Equal("Method context")
		.Property("MethodName").Equal("MethodWithoutException")
		.Property("MethodParameters").Equal(Undefined);
	
	YAxAssertions.What(OM_YAxAssertions, "Method context with parameters")
		.Method("MethodWithoutException", New Array(1));
	
	Context = YAxContextInternal.CheckContext();
	YAxAssertions.What(Context)
		.Property("ErrorPrefix").Equal("Method context with parameters")
		.Property("MethodName").Equal("MethodWithoutException")
		.Property("MethodParameters").HasType("Array")
		.Property("MethodParameters").HasLength(1);
	
EndProcedure

Procedure IsTrue() Export
	
	// Positive tests
	YAxAssertions.What(True, "Basic check")
		.IsTrue();
	
	// Negative tests
	Try
		YAxAssertions.What(1)
			.IsTrue();
		Error = Undefined;
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `1` is true, but it is not so");
	CheckComparisonErrorData(1, True);
	
	Try
		YAxAssertions.What(2)
			.IsTrue();
		Error = Undefined;
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `2` is true, but it is not so");
	
	Try
		YAxAssertions.What("True")
			.IsTrue();
		Error = Undefined;
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `True` is true, but it is not so");
	
	Try
		YAxAssertions.What(New Array())
			.IsTrue();
		Error = Undefined;
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `Array` is true, but it is not so");
	
EndProcedure

Procedure IsNotTrue() Export
	
	// Positive tests
	YAxAssertions.What(False)
		.IsNotTrue();
	
	YAxAssertions.What(1)
		.IsNotTrue();
	
	YAxAssertions.What(0)
		.IsNotTrue();
	
	YAxAssertions.What("True")
		.IsNotTrue();
	
	YAxAssertions.What(OM_YAxAssertions)
		.IsNotTrue();
	
	// Negative tests
	Try
		YAxAssertions.What(True)
			.IsNotTrue();
		Error = Undefined;
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` not is true, but it is not so", True));
	CheckComparisonErrorData(True, True);
	
EndProcedure

Procedure IsFalse() Export
	
	// Positive tests
	YAxAssertions.What(False)
		.IsFalse();
	// Negative tests
	Try
		YAxAssertions.What(0)
			.IsFalse();
		Error = Undefined;
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `0` is false, but it is not so");
	CheckComparisonErrorData(0, False);
	
	Try
		YAxAssertions.What(True)
			.IsFalse();
		Error = Undefined;
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` is false, but it is not so", True));
	
	Try
		YAxAssertions.What(2)
			.IsFalse();
		Error = Undefined;
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `2` is false, but it is not so");
	
	Try
		YAxAssertions.What("False")
			.IsFalse();
		Error = Undefined;
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `False` is false, but it is not so");
	
	Try
		YAxAssertions.What(OM_YAxAssertions)
			.IsFalse();
		Error = Undefined;
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `CommonModule` is false, but it is not so");
	
EndProcedure

Procedure IsNotFalse() Export
	
	// Positive tests
	YAxAssertions.What(True)
		.IsNotFalse();
	
	YAxAssertions.What(1)
		.IsNotFalse();
	
	YAxAssertions.What(0)
		.IsNotFalse();
	
	YAxAssertions.What("True")
		.IsNotFalse();
	
	YAxAssertions.What(OM_YAxAssertions)
		.IsNotFalse();
	
	// Negative tests
	Try
		YAxAssertions.What(False)
			.IsNotFalse();
		Error = Undefined;
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` not is false, but it is not so", False));
	CheckComparisonErrorData(False, False);
	
EndProcedure

Procedure Equal() Export
	
	// Positive tests
	YAxAssertions.What(1)
		.Equal(1);
	YAxAssertions.What(Undefined)
		.Equal(Undefined);
	// Negative tests
	
EndProcedure

Procedure Equal_ErrorMessageText() Export
	
	Try
		YAxAssertions.What(1)
			.Equal("1");
		Error = Undefined;
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `1` equal to `1`, but it is not so");
	CheckComparisonErrorData(1, "1");
	
	Try
		YAxAssertions.What(1)
			.Equal("One");
		Error = Undefined;
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(Error, "Expected that checked value `1` equal to `One`, but it is not so");
	
	Try
		YAxAssertions.What(1)
			.Equal(Undefined);
		Error = Undefined;
	Except
		Error = ErrorInfo();
	EndTry;
	
	ExpectedMessage = StrTemplate("Expected that checked value `1` equal to `<Empty value, Type: %1>`, but it is not so", Type("Undefined"));
	CheckAssertionError(Error, ExpectedMessage);
	
EndProcedure

Procedure NotEqual() Export
	
	// Positive tests
	YAxAssertions.What(0)
		.NotEqual(1)
		.NotEqual(True)
		.NotEqual(False);
	YAxAssertions.What(Undefined)
		.NotEqual(Null);
	// Negative tests
	
	Try
		YAxAssertions.What(1 = 1)
			.NotEqual(True);
		Error = Undefined;
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` not equal to `%1`, but it is not so", True));
	CheckComparisonErrorData(True, True);
	
	Try
		YAxAssertions.What(Undefined)
			.NotEqual(Undefined);
		Error = Undefined;
	Except
		Error = ErrorInfo();
	EndTry;

	ValuePresentation = StrTemplate("<Empty value, Type: %1>", Type("Undefined"));
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` not equal to `%1`, but it is not so", ValuePresentation));
	
EndProcedure

Procedure GreaterThan() Export
	
	// Positive tests
	YAxAssertions.What(10)
		.GreaterThan(-0)
		.GreaterThan(False);
	YAxAssertions.What(True)
		.GreaterThan(False);
	YAxAssertions.What("Word")
		.GreaterThan("")
		.GreaterThan("Wor")
		.GreaterThan("A");
	
	YAxAssertions.What(CurrentDate())
		.GreaterThan('20200101')
		.GreaterThan('00010101');
	
	// Negative tests
	Try
		Error = Undefined;
		YAxAssertions.What(10)
			.GreaterThan(100)
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `10` greater than `100`, but it is not so");
	CheckComparisonErrorData(10, 100);
	
	Try
		Error = Undefined;
		YAxAssertions.What(True)
			.GreaterThan(1);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` greater than `1`, but it is not so", True));
	
	Try
		Error = Undefined;
		YAxAssertions.What(False)
			.GreaterThan(True);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` greater than `%2`, but it is not so", False, True));
	
	Try
		Error = Undefined;
		YAxAssertions.What("Word")
			.GreaterThan("Words");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `Word` greater than `Words`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What('20200101')
			.GreaterThan('20210101');
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` greater than `%2`, but it is not so", '20200101', '20210101'));
	
	Try
		Error = Undefined;
		YAxAssertions.What(100)
			.GreaterThan("")
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckGreaterLessComparisonError(Error);

	Try
		Error = Undefined;
		YAxAssertions.What(CurrentDate())
			.GreaterThan(0)
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckGreaterLessComparisonError(Error);
	
EndProcedure

Procedure GreaterOrEqual() Export
	
	// Positive tests
	YAxAssertions.What(10)
		.GreaterOrEqual(10)
		.GreaterOrEqual(-10)
		.GreaterOrEqual(False);
	YAxAssertions.What(True)
		.GreaterOrEqual(True)
		.GreaterOrEqual(False);
	YAxAssertions.What("Word")
		.GreaterOrEqual("")
		.GreaterOrEqual("Wor")
		.GreaterOrEqual("Word");
	
	YAxAssertions.What('20200102')
		.GreaterOrEqual('20200102')
		.GreaterOrEqual('20200101')
		.GreaterOrEqual('00010101');
	
	// Negative tests
	Try
		Error = Undefined;
		YAxAssertions.What(10)
			.GreaterOrEqual(100)
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `10` greater than or equal to `100`, but it is not so");
	CheckComparisonErrorData(10, 100);
	
	Try
		Error = Undefined;
		YAxAssertions.What(True)
			.GreaterOrEqual(2);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` greater than or equal to `2`, but it is not so", True));
	
	Try
		Error = Undefined;
		YAxAssertions.What(False)
			.GreaterOrEqual(True);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` greater than or equal to `%2`, but it is not so", False, True));
	
	Try
		Error = Undefined;
		YAxAssertions.What("Word0")
			.GreaterOrEqual("Word1");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `Word0` greater than or equal to `Word1`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What('20200101')
			.GreaterOrEqual('20210102');
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` greater than or equal to `%2`, but it is not so", '20200101', '20210102'));
	
	Try
		Error = Undefined;
		YAxAssertions.What(100)
			.GreaterOrEqual("")
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckGreaterLessComparisonError(Error);
	Try
		Error = Undefined;
		YAxAssertions.What(CurrentDate())
			.GreaterOrEqual(0)
	Except
		Error = ErrorInfo();
	EndTry;
	CheckGreaterLessComparisonError(Error);
	
EndProcedure

Procedure LessThan() Export
	
	// Positive tests
	YAxAssertions.What(1)
		.LessThan(2);
	YAxAssertions.What("A")
		.LessThan("B")
		.LessThan("AB");
	YAxAssertions.What('20200101')
		.LessThan('22220101');
	// Negative tests
	
	Try
		Error = Undefined;
		YAxAssertions.What(10)
			.LessThan(1);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `10` less than `1`, but it is not so");
	CheckComparisonErrorData(10, 1);
	
	Try
		Error = Undefined;
		YAxAssertions.What(1)
			.LessThan(1);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `1` less than `1`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What("B")
			.LessThan("B")
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `B` less than `B`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What("C")
			.LessThan("B")
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `C` less than `B`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What('20200101')
			.LessThan('20200101')
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` less than `%2`, but it is not so", '20200101', '20200101'));
	
	Try
		Error = Undefined;
		YAxAssertions.What('20200102')
			.LessThan('20200101')
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` less than `%2`, but it is not so", '20200102', '20200101'));
	
	Try
		Error = Undefined;
		YAxAssertions.What(CurrentDate())
			.LessThan(0)
	Except
		Error = ErrorInfo();
	EndTry;
	CheckGreaterLessComparisonError(Error);
	
EndProcedure

Procedure LessOrEqual() Export
	
	// Positive tests
	YAxAssertions.What(1)
		.LessOrEqual(1)
		.LessOrEqual(2);
	YAxAssertions.What("A")
		.LessOrEqual("B")
		.LessOrEqual("A");
	YAxAssertions.What('20200101')
		.LessOrEqual('20200101')
		.LessOrEqual('22220101');
	// Negative tests
	
	Try
		Error = Undefined;
		YAxAssertions.What(10)
			.LessOrEqual(1);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `10` less than or equal to `1`, but it is not so");
	CheckComparisonErrorData(10, 1);
	
	Try
		Error = Undefined;
		YAxAssertions.What("C")
			.LessOrEqual("B")
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `C` less than or equal to `B`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What('20200102')
			.LessOrEqual('20200101')
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` less than or equal to `%2`, but it is not so", '20200102', '20200101'));
	
	Try
		Error = Undefined;
		YAxAssertions.What(CurrentDate())
			.LessOrEqual(0)
	Except
		Error = ErrorInfo();
	EndTry;
	CheckGreaterLessComparisonError(Error);
	
EndProcedure

Procedure Filled() Export
	
	// Positive tests
	YAxAssertions.What(1)
		.Filled();
	YAxAssertions.What("1")
		.Filled();
	YAxAssertions.What(False)
		.Filled();
	YAxAssertions.What('00010102')
		.Filled();
	YAxAssertions.What(New Structure("Key"))
		.Filled();
	YAxAssertions.What(New Array(1))
		.Filled();
	YAxAssertions.What(New UUID())
		.Filled();
	// Negative tests
	
	Try
		Error = Undefined;
		YAxAssertions.What(Undefined)
			.Filled();
	Except
		Error = ErrorInfo();
	EndTry;
	
	EmptyValuePresentation = StrTemplate("<Empty value, Type: %1>", Type("Undefined"));
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` is filled, but it is not so", EmptyValuePresentation));
	CheckComparisonErrorData(Undefined, Undefined);
	
	Try
		Error = Undefined;
		YAxAssertions.What(0)
			.Filled();
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `0` is filled, but it is not so");
	CheckComparisonErrorData(0, Undefined);
	
	Try
		Error = Undefined;
		YAxAssertions.What(New Array())
			.Filled();
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckAssertionError(Error, "Expected that checked value `Array` is filled, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What(OM_YAxAssertions)
			.Filled()
	Except
		Error = ErrorInfo();
	EndTry;
	
	ExpectedMessage = YAxStrings.LocalizedPlatformMessage(
		"ru ='Проверка мутабельных значений на заполненность'; en='Mutable values filling check is unavailable'");
	CheckExecutionError(Error, ExpectedMessage);
	
EndProcedure

Procedure NotFilled() Export
	
	// Positive tests
	YAxAssertions.What(0, "Check 0")
		.NotFilled();
	YAxAssertions.What("", "Check empty string")
		.NotFilled();
	YAxAssertions.What(" ", "Check whitespace string")
		.NotFilled();
	YAxAssertions.What(Undefined, "Check undefined")
		.NotFilled();
	YAxAssertions.What(Null, "Check Null")
		.NotFilled();
	YAxAssertions.What('00010101')
		.NotFilled();
	YAxAssertions.What(New Structure(), "Check Structure")
		.NotFilled();
	YAxAssertions.What(New Array(), "Check Array")
		.NotFilled();
	YAxAssertions.What(New UUID("00000000-0000-0000-0000-000000000000"), "Check UUID")
		.NotFilled();
	// Negative tests
	
	Try
		Error = Undefined;
		YAxAssertions.What(False)
			.NotFilled();
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` not is filled, but it is not so", False));
	CheckComparisonErrorData(False, Undefined);
	
	Try
		Error = Undefined;
		YAxAssertions.What(1)
			.NotFilled();
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `1` not is filled, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What(OM_YAxAssertions)
			.NotFilled()
	Except
		Error = ErrorInfo();
	EndTry;
	ExpectedMessage = ?(YAxEnvironment.UsesEnglishPlatformLocale(),
					   "Mutable values filling check is unavailable",
					   "Проверка мутабельных значений на заполненность");
	CheckExecutionError(Error, ExpectedMessage);
	
EndProcedure

Procedure Exists() Export
	
	// Positive tests
	YAxAssertions.What("", "Empty string")
		.Exists();
	YAxAssertions.What(0, "Zero")
		.Exists();
	YAxAssertions.What(False, "False")
		.Exists();
	// Negative tests
	
	Try
		Error = Undefined;
		YAxAssertions.What(Undefined)
			.Exists();
	Except
		Error = ErrorInfo();
	EndTry;
	
	ValuePresentation = StrTemplate("<Empty value, Type: %1>", Type("Undefined"));
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` exists, but it is not so", ValuePresentation));
	CheckComparisonErrorData(Undefined, Undefined);
	
	Try
		Error = Undefined;
		YAxAssertions.What(Null)
			.Exists();
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `<Empty value, Type: Null>` exists, but it is not so");
	CheckComparisonErrorData(Null, Undefined);
	
EndProcedure

Procedure DoesNotExist() Export
	
	// Positive tests
	YAxAssertions.What(Undefined, "Check undefined")
		.DoesNotExist();
	YAxAssertions.What(Null, "Check Null")
		.DoesNotExist();
	
	// Negative tests
	Try
		Error = Undefined;
		YAxAssertions.What("", "Empty string")
			.DoesNotExist();
	Except
		Error = ErrorInfo();
	EndTry;
	
	ValuePresentation = StrTemplate("<Empty value, Type: %1>", Type("String"));
	CheckAssertionError(Error,
		StrTemplate("Empty string: expected that checked value `%1` not exists, but it is not so", ValuePresentation));
	CheckComparisonErrorData("", Undefined);
	
	Try
		Error = Undefined;
		YAxAssertions.What(0, "Zero")
			.DoesNotExist();
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Zero: expected that checked value `0` not exists, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What(False, "False")
			.DoesNotExist();
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("False: expected that checked value `%1` not exists, but it is not so", False));
	
EndProcedure

Procedure IsUndefined() Export
	
	// Positive tests
	YAxAssertions.What(Undefined)
		.IsUndefined();
	
	// Negative tests
	Try
		Error = Undefined;
		YAxAssertions.What(Null)
			.IsUndefined();
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `<Empty value, Type: Null>` is undefined, but it is not so");
	CheckComparisonErrorData(Null, Undefined);
	
	Try
		Error = Undefined;
		YAxAssertions.What("", "Empty string")
			.IsUndefined();
	Except
		Error = ErrorInfo();
	EndTry;
	
	ValuePresentation = StrTemplate("<Empty value, Type: %1>", Type("String"));
	CheckAssertionError(Error,
		StrTemplate("Empty string: expected that checked value `%1` is undefined, but it is not so", ValuePresentation));
	
	Try
		Error = Undefined;
		YAxAssertions.What(0, "Zero")
			.IsUndefined();
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Zero: expected that checked value `0` is undefined, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What(False, "False")
			.IsUndefined();
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("False: expected that checked value `%1` is undefined, but it is not so", False));
	
EndProcedure

Procedure IsNotUndefined() Export
	
	// Positive tests
	YAxAssertions.What("", "Empty string")
		.IsNotUndefined();
	YAxAssertions.What(0, "Zero")
		.IsNotUndefined();
	YAxAssertions.What(False, "False")
		.IsNotUndefined();
	// Negative tests
	
	Try
		Error = Undefined;
		YAxAssertions.What(Undefined)
			.IsNotUndefined();
	Except
		Error = ErrorInfo();
	EndTry;
	
	ValuePresentation = StrTemplate("<Empty value, Type: %1>", Type("Undefined"));
	CheckAssertionError(Error,
		StrTemplate("Expected that checked value `%1` not is undefined, but it is not so", ValuePresentation));
	CheckComparisonErrorData(Undefined, Undefined);
	
EndProcedure

Procedure IsNull() Export
	
	// Positive tests
	YAxAssertions.What(Null)
		.IsNull();
	
	// Negative tests
	Try
		Error = Undefined;
		YAxAssertions.What(Undefined)
			.IsNull();
	Except
		Error = ErrorInfo();
	EndTry;
	
	ValuePresentation = StrTemplate("<Empty value, Type: %1>", Type("Undefined"));
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` is null, but it is not so", ValuePresentation));
	CheckComparisonErrorData(Undefined, Null);
	
EndProcedure

Procedure IsNotNull() Export
	
	// Positive tests
	YAxAssertions.What(Undefined)
		.IsNotNull();
	
	// Negative tests
	Try
		Error = Undefined;
		YAxAssertions.What(Null)
			.IsNotNull();
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `<Empty value, Type: Null>` not is null, but it is not so");
	CheckComparisonErrorData(Null, Null);
	
EndProcedure

Procedure HasType() Export
	
	// Positive tests
	YAxAssertions.What(Undefined)
		.HasType(Type("Undefined"));
	
	YAxAssertions.What(Undefined)
		.HasType("Undefined");
	
	// Negative tests
	Try
		Error = Undefined;
		YAxAssertions.What(Null)
			.HasType("Undefined");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `<Empty value, Type: Null>` has type `%1`, but it is not so", Type("Undefined")));
	
	Try
		Error = Undefined;
		YAxAssertions.What(1)
			.HasType("String");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `1` has type `%1`, but it is not so", Type("String")));
	CheckComparisonErrorData(Type("Number"), Type("String"));
	
	Try
		Error = Undefined;
		YAxAssertions.What(Undefined)
			.HasType(Undefined);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckExecutionError(Error, StrTemplate("Invalid type of expected value (`%1`), expected `%2, %3, %4`",
											Type("Undefined"),
											Type("String"),
											Type("Type"),
											Type("TypeDescription")));
	
	Try
		Error = Undefined;
		YAxAssertions.What(Undefined)
			.HasType("1+1");
	Except
		Error = ErrorInfo();
	EndTry;
	
	ExpectedMessage = ?(YAxEnvironment.UsesEnglishPlatformLocale(), "Type is not defined", "Тип не определен");
	CheckExecutionError(Error, ExpectedMessage);
	
EndProcedure

Procedure DoesNotHaveType() Export
	
	// Positive tests
	YAxAssertions.What(Undefined)
		.DoesNotHaveType(Type("Null"));
	
	YAxAssertions.What(Undefined)
		.DoesNotHaveType("Null");
	YAxAssertions.What(1)
		.DoesNotHaveType("Undefined");
	
	// Negative tests
	
	Try
		Error = Undefined;
		YAxAssertions.What(1)
			.DoesNotHaveType("Number");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `1` not has type `%1`, but it is not so", Type("Number")));
	CheckComparisonErrorData(Type("Number"), Type("Number"));
	
	Try
		Error = Undefined;
		YAxAssertions.What(Undefined)
			.DoesNotHaveType(Undefined);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckExecutionError(Error, StrTemplate("Invalid type of expected value (`%1`), expected `%2, %3, %4`",
			Type("Undefined"),
			Type("String"),
			Type("Type"),
			Type("TypeDescription")));
	
	Try
		Error = Undefined;
		YAxAssertions.What(Undefined)
			.DoesNotHaveType("1+1");
	Except
		Error = ErrorInfo();
	EndTry;
	ExpectedMessage = ?(YAxEnvironment.UsesEnglishPlatformLocale(), "Type is not defined", "Тип не определен");
	CheckExecutionError(Error, ExpectedMessage);
	
EndProcedure

Procedure Contains() Export
	
	// Positive tests
	YAxAssertions.What("123321")
		.Contains(1)
		.Contains(123)
		.Contains("1")
		.Contains("21");
	YAxAssertions.What(YAxCollections.ValueToArray("1", "2"))
		.Contains("1");
	YAxAssertions.What(New FixedArray(YAxCollections.ValueToArray("1", "2")))
		.Contains("1")
		.Contains("2");
	YAxAssertions.What(New Structure("Key", "1"))
		.Contains("1");
	YAxAssertions.What(New FixedStructure(New Structure("Key", "1")))
		.Contains("1");
	
	Map = New Map();
	Map.Insert(1, "1");
	YAxAssertions.What(Map)
		.Contains("1");
	YAxAssertions.What(New FixedMap(Map))
		.Contains("1");
	
	ValueList = New ValueList();
	ValueList.Add("1", "2");
	YAxAssertions.What(ValueList)
		.Contains("1");
	
	YAxAssertions.What("321Array")
		.Contains(New Array());
	// Negative tests
	Try
		Error = Undefined;
		YAxAssertions.What("123321")
			.Contains("1+1");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `123321` contains `1+1`, but it is not so");
	CheckComparisonErrorData("123321", "1+1");
	
	Try
		Error = Undefined;
		YAxAssertions.What(New FixedArray(YAxCollections.ValueToArray("1", "2")))
			.Contains("1+1");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `FixedArray` contains `1+1`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What(Undefined)
			.Contains("1+1");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckExecutionError(Error, StrTemplate("Value of type `%1` cannot be checked for containing the expected value",
											Type("Undefined")));
	
	Try
		Error = Undefined;
		YAxAssertions.What("321")
			.Contains(New Array());
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `321` contains `%1`, but it is not so", New Array));
	
	Try
		Error = Undefined;
		YAxAssertions.What(New Structure("Key", "1"))
			.Contains(1);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, StrTemplate("Expected that checked value `%1` contains `1`, but it is not so", New Structure));
	
EndProcedure

Procedure DoesNotContain() Export
	
	// Positive tests
	YAxAssertions.What("123321", "String")
		.DoesNotContain("0")
		.DoesNotContain(New Structure);
	YAxAssertions.What(YAxCollections.ValueToArray("1", "2"), "Array")
		.DoesNotContain(1)
		.DoesNotContain("3");
	YAxAssertions.What(New FixedArray(YAxCollections.ValueToArray("1", "2")), "FixedArray")
		.DoesNotContain(1)
		.DoesNotContain("3");
	YAxAssertions.What(New Structure("Key", "1"), "Structure")
		.DoesNotContain(1);
	YAxAssertions.What(New FixedStructure(New Structure("Key", "1")), "FixedStructure")
		.DoesNotContain("Key")
		.DoesNotContain(1)
		.DoesNotContain("2");
	
	Map = New Map();
	Map.Insert(1, "1");
	YAxAssertions.What(Map)
		.DoesNotContain(1)
		.DoesNotContain("2");
	YAxAssertions.What(New FixedMap(Map))
		.DoesNotContain(1)
		.DoesNotContain("2");
	
	ValueList = New ValueList();
	ValueList.Add("1", "2");
	YAxAssertions.What(ValueList)
		.DoesNotContain("2");
	
	// Negative tests
	
	Try
		Error = Undefined;
		YAxAssertions.What("123321", "String search check")
			.DoesNotContain("123");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "String search check: expected that checked value `123321` not contains `123`, but it is not so");
	CheckComparisonErrorData("123321", "123");
	
	Try
		Error = Undefined;
		YAxAssertions.What("123321", "Number search check")
			.DoesNotContain(123);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Number search check: expected that checked value `123321` not contains `123`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What(New FixedArray(YAxCollections.ValueToArray("1", "2")))
			.DoesNotContain("1");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `FixedArray` not contains `1`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What(Undefined)
			.DoesNotContain("1+1");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckExecutionError(Error, StrTemplate("Value of type `%1` cannot be checked for containing the expected value",
											Type("Undefined")));
	
EndProcedure

Procedure ContainsStringByPattern() Export
	
	// Positive tests
	YAxAssertions.What("123321")
		.ContainsStringByPattern("\d{3}")
		.ContainsStringByPattern(".{6}");
	
	// Negative tests
	Try
		Error = Undefined;
		YAxAssertions.What("123321")
			.ContainsStringByPattern(".{7}");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `123321` contains a substring matching pattern `.{7}`, but it is not so");
	CheckComparisonErrorData("123321", ".{7}");
	
EndProcedure

Procedure DoesNotContainStringByPattern() Export
	
	// Positive tests
	YAxAssertions.What("123321")
		.DoesNotContainStringByPattern("\D{3}")
		.DoesNotContainStringByPattern(".{7}");
	
	// Negative tests
	Try
		Error = Undefined;
		YAxAssertions.What("123321")
			.DoesNotContainStringByPattern(".{6}");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `123321` not contains a substring matching pattern `.{6}`, but it is not so");
	CheckComparisonErrorData("123321", ".{6}");
	
EndProcedure

Procedure HasLength() Export
	
	// Positive tests
	YAxAssertions.What("123", "String")
		.HasLength(3);
	YAxAssertions.What(New Array(50), "Array")
		.HasLength(50);
	YAxAssertions.What(New Structure("a, b, c"), "Structure")
		.HasLength(3);
	YAxAssertions.What(New FixedArray(New Array(50)), "FixedArray")
		.HasLength(50);
	YAxAssertions.What(New FixedStructure(New Structure("a, b, c")), "FixedStructure")
		.HasLength(3);
	Map = New Map();
	Map.Insert(1);
	Map.Insert(5);
	Map.Insert("5");
	Map.Insert("6");
	YAxAssertions.What(Map, "Map")
		.HasLength(4);
	YAxAssertions.What(New FixedMap(Map), "FixedMap")
		.HasLength(4);
	ValueList = New ValueList();
	ValueList.LoadValues(New Array(13));
	YAxAssertions.What(ValueList, "ValueList")
		.HasLength(13);
	
EndProcedure

Procedure HasLength_ErrorMessageText() Export
	
	Try
		Error = Undefined;
		YAxAssertions.What("123")
			.HasLength(123);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error,
		"Expected that checked value `123` with length (size) `3` has length (size) `123`, but it is not so");
	CheckComparisonErrorData(3, 123);
	
	Try
		Error = Undefined;
		YAxAssertions.What(New Array(16), "Array")
			.HasLength(1);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error,
		"Array: expected that checked value `Array` with length (size) `16` has length (size) `1`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What(CurrentDate(), "Date")
			.HasLength(1);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckExecutionError(Error, StrTemplate("Date: The checked value type `%1` cannot be checked for length", Type("Date")));
	
	Try
		Error = Undefined;
		YAxAssertions.What("Date")
			.HasLength(CurrentDate());
	Except
		Error = ErrorInfo();
	EndTry;
	CheckExecutionError(Error, StrTemplate("Invalid type of expected value (`%1`), expected `%2`", Type("Date"), Type("Number")));
	
EndProcedure

Procedure DoesNotHaveLength() Export
	
	// Positive tests
	YAxAssertions.What("123", "String")
		.DoesNotHaveLength(1);
	YAxAssertions.What(New Array(50), "Array")
		.DoesNotHaveLength(1);
	YAxAssertions.What(New Structure("a, b, c"), "Structure")
		.DoesNotHaveLength(1);
	YAxAssertions.What(New FixedArray(New Array(50)), "FixedArray")
		.DoesNotHaveLength(1);
	YAxAssertions.What(New FixedStructure(New Structure("a, b, c")), "FixedStructure")
		.DoesNotHaveLength(4);
	Map = New Map();
	Map.Insert(1);
	Map.Insert(5);
	Map.Insert("6");
	YAxAssertions.What(Map, "Map")
		.DoesNotHaveLength(4);
	YAxAssertions.What(New FixedMap(Map), "FixedMap")
		.DoesNotHaveLength(6);
	ValueList = New ValueList();
	ValueList.LoadValues(New Array(13));
	YAxAssertions.What(ValueList, "ValueList")
		.DoesNotHaveLength(3);
	
EndProcedure

Procedure DoesNotHaveLength_ErrorMessageText() Export
	
	Try
		Error = Undefined;
		YAxAssertions.What("123")
			.DoesNotHaveLength(3);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error,
		"Expected that checked value `123` with length (size) `3` does not have length (size) `3`, but it is not so");
	CheckComparisonErrorData(3, 3);
	
	Try
		Error = Undefined;
		YAxAssertions.What(New Array(16), "Array")
			.DoesNotHaveLength(16);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error,
		"Array: expected that checked value `Array` with length (size) `16` does not have length (size) `16`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What(CurrentDate(), "Date")
			.DoesNotHaveLength(1);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckExecutionError(Error, StrTemplate("Date: The checked value type `%1` cannot be checked for length", Type("Date")));
	
	Try
		Error = Undefined;
		YAxAssertions.What("Date")
			.DoesNotHaveLength(CurrentDate());
	Except
		Error = ErrorInfo();
	EndTry;
	CheckExecutionError(Error, StrTemplate("Invalid type of expected value (`%1`), expected `%2`", Type("Date"), Type("Number")));
	
EndProcedure

Procedure ThrowsException() Export
	
	MethodNotFound = ?(YAxEnvironment.UsesEnglishPlatformLocale(), "Object method not found (NonExistentMethod)", "Метод объекта не обнаружен (НесуществующийМетод)");
	TooManyParameters = ?(YAxEnvironment.UsesEnglishPlatformLocale(), "Too many actual parameters", "Слишком много фактических параметров");
	NotEnoughParameters = ?(YAxEnvironment.UsesEnglishPlatformLocale(), "Not enough actual parameters", "Недостаточно фактических параметров");
	
	YAxAssertions.What(OM_YAxAssertions)
		.Method("MethodWithException", YAxCollections.ValueToArray("Exception", 2))
		.ThrowsException(TooManyParameters);
	
	YAxAssertions.What(OM_YAxAssertions)
		.Method("AdditionMethod", New Array(1, 2))
		.ThrowsException(NotEnoughParameters);
	
	YAxAssertions.What(OM_YAxAssertions)
		.Method("NonExistentMethod", New Array)
		.ThrowsException(MethodNotFound);
	
	YAxAssertions.What(OM_YAxAssertions)
		.Method("MethodWithException", YAxCollections.ValueToArray("Exception"))
		.ThrowsException("Exception");
	
	YAxAssertions.What(OM_YAxAssertions)
		.Method("MethodWithoutException")
		.ThrowsException(NotEnoughParameters);
	YAxAssertions.What(OM_YAxAssertions)
		.Method("CheckAssertionError")
		.ThrowsException("CheckAssertionError");
	
	Try
		Error = Undefined;
		YAxAssertions.What(OM_YAxAssertions)
			.Method("MethodWithoutException", New Array(1))
			.ThrowsException("Exception");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected the method `MethodWithoutException` to throw the exception `Exception`, but it did not.");
	CheckComparisonErrorData(Undefined, "Exception");
	
	Try
		Error = Undefined;
		YAxAssertions.What(OM_YAxAssertions)
			.Method("MethodWithoutException")
			.ThrowsException("Exception");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected the method `MethodWithoutException` to throw the exception `Exception`, but got");
	CheckAssertionError(Error, NotEnoughParameters);
	
	Try
		Error = Undefined;
		YAxAssertions.What(OM_YAxAssertions)
			.Method("MethodWithoutException", 1)
			.ThrowsException("Exception");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckExecutionError(Error, StrTemplate("Invalid type of method parameters (`%1`), expected `%2`", Type("Number"), Type("Array")));
	
	Try
		Error = Undefined;
		YAxAssertions.What(OM_YAxAssertions)
			.ThrowsException("Exception");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckExecutionError(Error, "MethodName is not set in the context. Use the interface method `Method(MethodName)` first");
	
EndProcedure

Procedure DoesNotThrowException() Export
	
	// Positive tests
	YAxAssertions.What(OM_YAxAssertions)
		.Method("MethodWithoutException", YAxCollections.ValueToArray("Exception"))
		.DoesNotThrowException()
		.DoesNotThrowException("Expected exception");
	
	YAxAssertions.What(OM_YAxAssertions)
		.Method("MethodWithException", YAxCollections.ValueToArray("Exception"))
		.DoesNotThrowException("Expected exception");
	
	// Negative tests
	Try
		Error = Undefined;
		YAxAssertions.What(OM_YAxAssertions)
			.Method("MethodWithException", YAxCollections.ValueToArray("Expected exception"))
			.DoesNotThrowException("exception");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected the method `MethodWithException` not to throw the exception `exception`, but it did.");
	
	Try
		Error = Undefined;
		YAxAssertions.What(OM_YAxAssertions)
			.Method("MethodWithoutException")
			.DoesNotThrowException();
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected the method `MethodWithoutException` not to throw an exception, but it did.");
	
	Try
		Error = Undefined;
		YAxAssertions.What(OM_YAxAssertions)
			.Method("MethodWithoutException", 1)
			.DoesNotThrowException("Exception");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckExecutionError(Error, StrTemplate("Invalid type of method parameters (`%1`), expected `%2`", Type("Number"), Type("Array")));
	
	Try
		Error = Undefined;
		YAxAssertions.What(OM_YAxAssertions)
			.DoesNotThrowException("Exception");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckExecutionError(Error, "MethodName is not set in the context. Use the interface method `Method(MethodName)` first");
	
EndProcedure

Procedure DefaultParametersSpecification() Export
	
	YAxAssertions.What(OM_YAxAssertions)
		.Method("MethodWithDefaultValue", YAxMethods.ParameterArray(, "Exception"))
		.DoesNotThrowException("The value differs from the default value")
		.DoesNotThrowException();
	
EndProcedure

Procedure HasMethod() Export
	
	YAxUnit.ExpectThat(OM_YAxAssertions)
		.HasMethod("MethodWithException");
	
	Try
		Error = Undefined;
		YAxAssertions.What(OM_YAxAssertions)
			.HasMethod("NonExistentMethod")
	Except
		Error = ErrorInfo();
	EndTry;
	
	ExpectedError = StrTemplate("Expected that checked value `%1` has the method `NonExistentMethod`, but it is not so", OM_YAxAssertions);
	CheckAssertionError(Error, ExpectedError);
	
EndProcedure

#If Server Then

Procedure MethodCheckInTransaction() Export
	
	Object = YAxUnit.TestData().ObjectBuilder(Catalogs.Banks)
		.FakeRequiredFields()
		.NewObject();
	
	YAxAssertions.What(OM_YAxAssertions)
		.Method("WriteObject").Parameter(Object)
		.DoesNotThrowException(, , True);
	
	YAxUnit.ExpectThat(Object)
		.Property("Ref").NotFilled();
	
	BeginTransaction();
	Try
		YAxAssertions.What(OM_YAxAssertions)
			.Method("WriteObject").Parameter(Object)
			.DoesNotThrowException();
		
		YAxUnit.ExpectThat(Object)
			.Property("Ref").Filled();
		RollbackTransaction();
	Except
		RollbackTransaction();
		Raise;
	EndTry;
	
	Object = YAxUnit.TestData().ObjectBuilder(Catalogs.Banks)
		.FakeRequiredFields()
		.NewObject();
	
	Error = Undefined;
	
	BeginTransaction();
	Try
		YAxAssertions.What(OM_YAxAssertions)
			.Method("WriteObject").Parameter(Object)
			.ThrowsException("Failed", , True);
		RollbackTransaction();
	Except
		RollbackTransaction();
		Error = ErrorInfo();
	EndTry;
	CheckExecutionError(Error, "Using a transaction inside a transaction is not allowed when checking a method");
	
	Error = Undefined;
	Try
		YAxAssertions.What(OM_YAxAssertions)
			.Method("WriteObject").Parameter(Object)
			.ThrowsException("Failed", , True);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "to throw the exception");
	YAxUnit.ExpectThat(Object)
		.Property("Ref").NotFilled();
	
EndProcedure

Procedure Equal_ComparingComplexObjects() Export
	
	Variants = New Array();
	ValuesArray = YAxCollections.ValueToArray(1, "2");
	Variants.Add(New Structure("Value, Description", New Structure("Field1, Field2, Collection", 1, "2", ValuesArray), "Structure with an array"));
	Variants.Add(New Structure("Value, Description", New Structure("Field1, Field2", 1, "2"), "Structure of primitives"));
	Variants.Add(New Structure("Value, Description", ValuesArray, "Array of primitives"));
	Variants.Add(New Structure("Value, Description", AccountingRecordType.Debit, "System enumeration"));
	
	For Each Variant In Variants Do
		
		Checked = ValueFromStringInternal(ValueToStringInternal(Variant.Value));
		YAxAssertions.What(Variant.Value, Variant.Description)
			.Equal(Checked);
		
	EndDo;
	
EndProcedure

#EndIf

Procedure MethodCheckInTransactionOnClient() Export
	
#If Not ThinClient Then
	YAxUnit.Skip("Thin client only");
#EndIf
	TransactionUsageError = "Transactions can be used only on the server (thick client)";
	
	Try
		YAxAssertions.What(OM_YAxAssertions)
			.Method("MethodWithoutException", YAxCollections.ValueToArray("Exception"))
			.DoesNotThrowException(, , True)
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckExecutionError(Error, TransactionUsageError);
	
	Try
		YAxAssertions.What(OM_YAxAssertions)
			.Method("MethodWithoutException", YAxCollections.ValueToArray("Exception"))
			.ThrowsException(, , True)
	Except
		Error = ErrorInfo();
	EndTry;
	
	CheckExecutionError(Error, TransactionUsageError);
	
EndProcedure

Procedure MessageFormation() Export
	
	Try
		Error = Undefined;
		YAxAssertions.What(1, "Number")
			.Equal(2, "equal to two");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Number equal to two: expected that checked value `1` equal to `2`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What(1)
			.Equal(2, "Number equal to two");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Number equal to two: expected that checked value `1` equal to `2`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What(1, "Number equal to two")
			.Equal(2);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Number equal to two: expected that checked value `1` equal to `2`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What(1)
			.Equal(2);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "Expected that checked value `1` equal to `2`, but it is not so");
	
EndProcedure

Procedure StartsWith() Export
	
	YAxAssertions.What("Rizovatovsky village council").StartsWith("Rizovatovsky");
	
	Try
		Error = Undefined;
		YAxAssertions.What("Rizovatovsky village council").StartsWith("rizovatovsky");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error,
		"Expected that checked value `Rizovatovsky village council` starts with `rizovatovsky`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What("").StartsWith("rizovatovsky");
	Except
		Error = ErrorInfo();
	EndTry;
	
	ValuePresentation = StrTemplate("<Empty value, Type: %1>", Type("String"));
	CheckAssertionError(Error,
		StrTemplate("Expected that checked value `%1` starts with `rizovatovsky`, but it is not so", ValuePresentation));
	
	Variants = YAxUnit.Variants("CheckedValue, SearchString, ExpectedError")
		.Add("Rizovatovsky village council", "", "Expected expected value to be filled, but it is not")
		.Add(111, "1", StrTemplate("Invalid type of checked value (`%1`), expected `%2, %3`", Type("Number"), Type("FormattedString"), Type("String")))
		.Add("111", 1, StrTemplate("Invalid type of expected value (`%1`), expected `%2`", Type("Number"), Type("String")))
		.GetVariants();
	
	For Each Variant In Variants Do
		Try
			Error = Undefined;
			YAxAssertions.What(Variant.CheckedValue).StartsWith(Variant.SearchString);
		Except
			Error = ErrorInfo();
		EndTry;
		CheckExecutionError(Error, Variant.ExpectedError);
	EndDo;
	
EndProcedure

Procedure EndsWith() Export
	
	YAxAssertions.What("Rizovatovsky village council").EndsWith("village council");
	
	Try
		Error = Undefined;
		YAxAssertions.What("Rizovatovsky village council").EndsWith("Village council");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error,
		"Expected that checked value `Rizovatovsky village council` ends with `Village council`, but it is not so");
	
	Try
		Error = Undefined;
		YAxAssertions.What("").EndsWith("village council");
	Except
		Error = ErrorInfo();
	EndTry;
	
	ValuePresentation = StrTemplate("<Empty value, Type: %1>", Type("String"));
	CheckAssertionError(Error,
		StrTemplate("Expected that checked value `%1` ends with `village council`, but it is not so", ValuePresentation));
	
	Variants = YAxUnit.Variants("CheckedValue, SearchString, ExpectedError")
		.Add("Rizovatovsky village council", "", "Expected expected value to be filled, but it is not")
		.Add(111, "1", StrTemplate("Invalid type of checked value (`%1`), expected `%2, %3`", Type("Number"), Type("FormattedString"), Type("String")))
		.Add("111", 1, StrTemplate("Invalid type of expected value (`%1`), expected `%2`", Type("Number"), Type("String")))
		.GetVariants();
	
	For Each Variant In Variants Do
		Try
			Error = Undefined;
			YAxAssertions.What(Variant.CheckedValue).EndsWith(Variant.SearchString);
		Except
			Error = ErrorInfo();
		EndTry;
		CheckExecutionError(Error, Variant.ExpectedError);
	EndDo;
	
EndProcedure

Procedure BetweenInclusive() Export
	
	Variants = YAxUnit.Variants("CheckedValue, IntervalStart, IntervalEnd")
		.Add(10, 0, 20)
		.Add(10, 10, 20)
		.Add(10, 10, 10)
		.Add("10", "10", "20")
		.Add('20200101', '20200101', '20200101')
		.GetVariants();
	
	For Each Variant In Variants Do
		
		YAxAssertions.What(Variant.CheckedValue).BetweenInclusive(Variant.IntervalStart, Variant.IntervalEnd);
		
	EndDo;
	
	Try
		Error = Undefined;
		YAxAssertions.What(10).BetweenInclusive(5, 9);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error,
		"Expected that checked value `10` is within the interval [5; 9], but it is not so");
	
	Variants = YAxUnit.Variants("CheckedValue, IntervalStart, IntervalEnd, ExpectedError")
		.Add(10, "0", 10, StrTemplate("Invalid type of left interval bound (`%1`), expected `%2`. It must match the type of the actual value", Type("String"), Type("Number")))
		.Add(10, 0, "10", StrTemplate("Invalid type of right interval bound (`%1`), expected `%2`. It must match the type of the actual value", Type("String"), Type("Number")))
		.Add(10, 20, 0, "Invalid interval: the left bound (20) must not be greater than the right one (0)")
		.GetVariants();
	
	For Each Variant In Variants Do
		Try
			Error = Undefined;
			YAxAssertions.What(Variant.CheckedValue)
				.BetweenInclusive(Variant.IntervalStart, Variant.IntervalEnd);
		Except
			Error = ErrorInfo();
		EndTry;
		CheckExecutionError(Error, Variant.ExpectedError);
	EndDo;
	
EndProcedure

Procedure BetweenExclusive() Export
	
	Variants = YAxUnit.Variants("CheckedValue, IntervalStart, IntervalEnd")
		.Add(10, 0, 20)
		.Add("11", "10", "20")
		.Add('20200102', '20200101', '20200103')
		.GetVariants();
	
	For Each Variant In Variants Do
		
		YAxAssertions.What(Variant.CheckedValue).BetweenExclusive(Variant.IntervalStart, Variant.IntervalEnd);
		
	EndDo;
	
	Variants = YAxUnit.Variants("CheckedValue, IntervalStart, IntervalEnd, ExpectedError")
		.Add(10, 5, 9, "Expected that checked value `10` is within the interval (5; 9), but it is not so")
		.Add(10, 10, 20, "Expected that checked value `10` is within the interval (10; 20), but it is not so")
		.Add(10, 0, 10, "Expected that checked value `10` is within the interval (0; 10), but it is not so")
		.GetVariants();
	
	For Each Variant In Variants Do
		Try
			Error = Undefined;
			YAxAssertions.What(Variant.CheckedValue)
				.BetweenExclusive(Variant.IntervalStart, Variant.IntervalEnd);
		Except
			Error = ErrorInfo();
		EndTry;
		CheckAssertionError(Error, Variant.ExpectedError);
	EndDo;
	
EndProcedure

Procedure BetweenIncludingStart() Export
	
	Variants = YAxUnit.Variants("CheckedValue, IntervalStart, IntervalEnd")
		.Add(10, 0, 20)
		.Add(10, 10, 20)
		.Add("11", "10", "20")
		.Add('20200102', '20200101', '20200103')
		.GetVariants();
	
	For Each Variant In Variants Do
		YAxAssertions.What(Variant.CheckedValue).BetweenIncludingStart(Variant.IntervalStart, Variant.IntervalEnd);
	EndDo;
	
	Variants = YAxUnit.Variants("CheckedValue, IntervalStart, IntervalEnd, ExpectedError")
		.Add(10, 5, 9, "Expected that checked value `10` is within the interval [5; 9), but it is not so")
		.Add(10, 0, 10, "Expected that checked value `10` is within the interval [0; 10), but it is not so")
		.GetVariants();
	
	For Each Variant In Variants Do
		Try
			Error = Undefined;
			YAxAssertions.What(Variant.CheckedValue)
				.BetweenIncludingStart(Variant.IntervalStart, Variant.IntervalEnd);
		Except
			Error = ErrorInfo();
		EndTry;
		CheckAssertionError(Error, Variant.ExpectedError);
	EndDo;
	
EndProcedure

Procedure BetweenIncludingEnd() Export
	
	Variants = YAxUnit.Variants("CheckedValue, IntervalStart, IntervalEnd")
		.Add(10, 0, 20)
		.Add(10, 0, 10)
		.Add("11", "10", "20")
		.Add('20200102', '20200101', '20200103')
		.GetVariants();
	
	For Each Variant In Variants Do
		YAxAssertions.What(Variant.CheckedValue).BetweenIncludingEnd(Variant.IntervalStart, Variant.IntervalEnd);
	EndDo;
	
	Variants = YAxUnit.Variants("CheckedValue, IntervalStart, IntervalEnd, ExpectedError")
		.Add(10, 5, 9, "Expected that checked value `10` is within the interval (5; 9], but it is not so")
		.Add(10, 10, 20, "Expected that checked value `10` is within the interval (10; 20], but it is not so")
		.GetVariants();
	
	For Each Variant In Variants Do
		Try
			Error = Undefined;
			YAxAssertions.What(Variant.CheckedValue)
				.BetweenIncludingEnd(Variant.IntervalStart, Variant.IntervalEnd);
		Except
			Error = ErrorInfo();
		EndTry;
		CheckAssertionError(Error, Variant.ExpectedError);
	EndDo;
	
EndProcedure

Procedure HasEqualProperties() Export
	
	Keys = "String, Number, Date, Collection";
	Reference = New Structure(Keys, YAxUnit.TestData().RandomString(), YAxUnit.TestData().RandomNumber(), YAxUnit.TestData().RandomDate());
	Reference.Collection = YAxCollections.ValueToArray(1, 2, 3);
	
	Object = New Structure(Keys);
	FillPropertyValues(Object, Reference);
	YAxAssertions.What(Object).HasEqualProperties(Reference, "Copy");
	
	Object.Collection = YAxCollections.ValueToArray(1, 2, 3);
	YAxAssertions.What(Object).HasEqualProperties(Reference, "Array overridden");
	
	Object.Collection.Add(4);
	Try
		Error = Undefined;
		YAxAssertions.What(Object).HasEqualProperties(Reference, "Nested array changed");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "has the property 'Collection' equal to `Array`");
	
	Try
		Error = Undefined;
		YAxAssertions.What(Object).HasEqualProperties(New Structure("Boolean", True), "Another structure");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "checked value `Structure` do not contain the property 'Boolean'");
	
#If Server Then
	Query = New Query;
	Query.Text = "SELECT &Parameter1 AS Parameter";
	Query.Parameters.Insert("Parameter1", 1);
	Reference = New Structure("Text, Parameters", Query.Text, New Structure("Parameter1", 1));
	YAxAssertions.What(Query).HasEqualProperties(Reference, "Query check");
	
	Reference.Insert("Result", New Array());
	Try
		Error = Undefined;
		YAxAssertions.What(Query).HasEqualProperties(Reference, "Query check. Missing attribute");
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "checked value `Query` do not contain the property 'Result'");
#EndIf
	
EndProcedure

Procedure EveryItemHasProperty() Export
	
	Collection = CollectionCheckData();
	
	YAxAssertions.What(Collection).EveryItemHasProperty("LineNumber");
	YAxAssertions.What(Collection).EveryItemHasProperty("Mark");
	
	Try
		Error = Undefined;
		YAxAssertions.What(Collection).EveryItemHasProperty("Value");
	Except
		Error = ErrorInfo();
	EndTry;
	Message = StrTemplate("every item of the checked value `%1` has the property `Value`", Collection);
	CheckAssertionError(Error, Message);
	
EndProcedure

Procedure EveryItemHasPropertyWithValue() Export
	
	Collection = CollectionCheckData();
	
	YAxAssertions.What(Collection).EveryItemHasPropertyWithValue("Mark", True);
	
	Try
		Error = Undefined;
		YAxAssertions.What(Collection).EveryItemHasPropertyWithValue("LineNumber", 1);
	Except
		Error = ErrorInfo();
	EndTry;
	Message = StrTemplate("every item of the checked value `%1` has the property `LineNumber` equal to `1`", Collection);
	CheckAssertionError(Error, Message);
	
EndProcedure

Procedure AnyItemHasProperty() Export
	
	Collection = CollectionCheckData(True);
	YAxAssertions.What(Collection).AnyItemHasProperty("LineNumber");
	YAxAssertions.What(Collection).AnyItemHasProperty("Mark");
	
	Collection[1].Insert("Value", 5);
	YAxAssertions.What(Collection).AnyItemHasProperty("Value");
	
	Try
		Error = Undefined;
		YAxAssertions.What(Collection).AnyItemHasProperty("Value2");
	Except
		Error = ErrorInfo();
	EndTry;
	Message = StrTemplate("at least one item of the checked value `%1` has the property `Value2`", Collection);
	CheckAssertionError(Error, Message);
	
EndProcedure

Procedure AnyItemHasPropertyWithValue() Export
	
	Collection = CollectionCheckData(True);
	YAxAssertions.What(Collection).AnyItemHasPropertyWithValue("Mark", True);
	YAxAssertions.What(Collection).AnyItemHasPropertyWithValue("LineNumber", 2);
	
	Collection[1].Insert("Value", 5);
	YAxAssertions.What(Collection).AnyItemHasPropertyWithValue("Value", 5);
	
	Try
		Error = Undefined;
		YAxAssertions.What(Collection).AnyItemHasPropertyWithValue("Value2", 5);
	Except
		Error = ErrorInfo();
	EndTry;
	Message = StrTemplate("at least one item of the checked value `%1` has the property `Value2`", Collection);
	CheckAssertionError(Error, Message);
	
	Try
		Error = Undefined;
		YAxAssertions.What(Collection).AnyItemHasPropertyWithValue("LineNumber", 3);
	Except
		Error = ErrorInfo();
	EndTry;
	Message = StrTemplate("at least one item of the checked value `%1` has the property `LineNumber` equal to `3`", Collection);
	CheckAssertionError(Error, Message);
	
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
	
	Try
		Error = Undefined;
		YAxUnit.ExpectThat(8).MatchesPredicate(YAxUnit.Predicate().Equal(10));
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "checked value `8` equal to `10`");
	
	Try
		Error = Undefined;
		YAxUnit.ExpectThat(Object).MatchesPredicate(YAxUnit.Predicate().Attribute("Number").Equal(10));
	Except
		Error = ErrorInfo();
	EndTry;
	
	Try
		Error = Undefined;
		Object.Number = -10;
		YAxUnit.ExpectThat(Object).MatchesPredicate(NumberCheck);
	Except
		Error = ErrorInfo();
	EndTry;
	CheckAssertionError(Error, "checked value `Structure` contains the property `Number`, which greater than or equal to `1`");
	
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
	
	Try
		Object2.Number = 5;
		Error = Undefined;
		YAxUnit.ExpectThat(Collection).EveryItemMatchesPredicate(Predicates);
	Except
		Error = ErrorInfo();
	EndTry;
	Message = StrTemplate("every item of the checked value `%1` contains the property `Number`, which equal to `1`", Collection);
	CheckAssertionError(Error, Message);

EndProcedure

Procedure AnyItemMatchesPredicate() Export
	
	Date = '20200220130001';
	Object = New Structure("Number, String, Date, Array", 1, "2", Date, YAxCollections.ValueToArray(3, "1"));
	Object2 = New Structure("Number, String, Date, Array", 2, "1", Date, YAxCollections.ValueToArray(1, "3"));
	Collection = YAxCollections.ValueToArray(Object, Object2);
	
	YAxUnit.ExpectThat(Collection).AnyItemMatchesPredicate(YAxUnit.Predicate().Attribute("Number").Equal(2));
	YAxUnit.ExpectThat(Collection).AnyItemMatchesPredicate(YAxUnit.Predicate().Attribute("Number").Equal(1));
	
	Try
		Error = Undefined;
		YAxUnit.ExpectThat(Collection).AnyItemMatchesPredicate(YAxUnit.Predicate().Filled().HasType("Array"));
	Except
		Error = ErrorInfo();
	EndTry;
	Message = StrTemplate("one of the items of the checked value `%1` is filled and has type `Array`", Collection);
	CheckAssertionError(Error, Message);
	
	Try
		Error = Undefined;
		YAxUnit.ExpectThat(Collection).AnyItemMatchesPredicate(YAxUnit.Predicate().Attribute("Number").Equal(3));
	Except
		Error = ErrorInfo();
	EndTry;
	Message = StrTemplate("one of the items of the checked value `%1` contains property `Number`, which equal to `3`", Collection);
	CheckAssertionError(Error, Message);
	
EndProcedure

Procedure ContainsPredicate() Export
	
	Structure = New Structure("Property, Property2", 1, 2);
	Collection = YAxCollections.ValueToArray("1", 1, Structure);
	
	YAxUnit.ExpectThat(Collection)
		.Contains(YAxUnit.Predicate().Equal(1), "Predicate from the common module")
		.Contains(YAxUnit.Predicate().Equal(1).Get(), "Saved predicate")
		.Contains(YAxUnit.Predicate().Attribute("Property").Equal(1), "Property check");
	
	Error = AssertionError(Collection, "Contains", YAxUnit.Predicate().Equal(2));
	CheckAssertionError(Error, "checked value `Array` contains an item whose value equal to `2`");
	
	Error = AssertionError(Collection, "Contains", YAxUnit.Predicate().Attribute("Property").Equal(2));
	CheckAssertionError(Error, "an item whose value contains property `Property`, which equal to `2`");
	
	Error = AssertionError(Collection, "Contains", YAxUnit.Predicate().Attribute("Property").Equal(1).HasType("String"));
	CheckAssertionError(Error, "an item whose value contains property `Property`, which equal to `1` and has type `String`");
	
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
	
	Error = AssertionError(Collection, "DoesNotContain", YAxUnit.Predicate().Equal(1));
	CheckAssertionError(Error, "checked value `Array` not contains an item whose value equal to `1`");
	
EndProcedure

Procedure InList(CollectionType) Export
	
	Array = YAxCollections.ValueToArray(0, 1, "2");
	
	If CollectionType = "Array" Then
		Collection = Array;
	Else
		Collection = New ValueList();
		Collection.LoadValues(Array);
	EndIf;
	
	YAxUnit.ExpectThat(0)
		.InList(Collection);
	
	Error = AssertionError(-1, "InList", Collection);
	CheckAssertionError(Error, StrTemplate("checked value `-1` in list `%1`, but it is not so.", Collection));
	
EndProcedure

Procedure FormattedStrings() Export
	
	FormattedString = New FormattedString("Test string abc");
	
	YAxUnit.ExpectThat(FormattedString)
		.HasType("FormattedString")
		.HasLength(15)
		.StartsWith("Te")
		.EndsWith("abc")
		.Contains("tri")
		.DoesNotContain("456")
		.ContainsStringByPattern("[\w\W]+")
		.DoesNotContainStringByPattern("\d+");
	
EndProcedure

#EndRegion

#Region Private

Function AssertionError(CheckedValue, Assertion, Parameter)
	
	Parameters = YAxCollections.ValueToArray(Parameter);
	YAxUnit.ExpectThat(CheckedValue);
	Error = YAxMethodsInternal.ExecuteConfigurationMethodWithErrorHandling("YAxAssertions", Assertion, Parameters);
	
	Return Error;
	
EndFunction

Procedure CheckAssertionError(ErrorInfo, ExpectedDescription)
	
	If ErrorInfo = Undefined Then
		
		Message = StrTemplate("Expected an assertion error to be raised [%1]", ExpectedDescription);
		YAxErrorRegistrationInternal.SetComparisonErrorData("", ExpectedDescription);
		
	ElsIf Not StrStartsWith(ErrorInfo.Description, "[Failed]") Then
		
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

Procedure CheckExecutionError(ErrorInfo, ExpectedDescription)
	
	If ErrorInfo = Undefined Then
		
		Message = StrTemplate("Expected an execution error to be raised [%1]", ExpectedDescription);
		YAxErrorRegistrationInternal.SetComparisonErrorData("", ExpectedDescription);
		
	ElsIf Not StrStartsWith(ErrorInfo.Description, "[Broken]") Then
		
		Message = StrTemplate("Expected to catch an execution error [%1], but got an error without the modifier [%2]", ExpectedDescription, ErrorInfo.Description);
		YAxErrorRegistrationInternal.SetComparisonErrorData(ErrorInfo.Description, ExpectedDescription);
		
	ElsIf StrFind(ErrorInfo.Description, ExpectedDescription) = 0 Then
		
		Message = StrTemplate("Expected to catch the error [%1], but got [%2]", ExpectedDescription, ErrorInfo.Description);
		YAxErrorRegistrationInternal.SetComparisonErrorData(ErrorInfo.Description, ExpectedDescription);
		
	EndIf;
	
	If ValueIsFilled(Message) Then
		YAxErrorRegistrationInternal.RaiseCheckError(Message);
	EndIf;
	
EndProcedure

Procedure CheckGreaterLessComparisonError(ErrorInfo)
	
	ExpectedMessage = ?(YAxEnvironment.UsesEnglishPlatformLocale(), "Greater than/Less than compare operations", "Операции сравнения на больше-меньше");
	CheckExecutionError(ErrorInfo, ExpectedMessage);
	
EndProcedure

Procedure CheckComparisonErrorData(Val CheckedValue, Val ExpectedValue)
	
	ExpectedValue = YAxCommon.ValuePresentation(ExpectedValue);
	CheckedValue = YAxCommon.ValuePresentation(CheckedValue);
	ErrorData = YAxErrorRegistrationInternal.ErrorContext();
	
	Message = Undefined;
	
	If Not ErrorData.AssertionError Then
		Message = "Expected the `ComparisonError` flag to be set";
	ElsIf ErrorData.ExpectedValue <> ExpectedValue Then
		Message = StrTemplate("`ErrorData.ExpectedValue` does not match the expected one. Expected: `%1`, actual: `%2`",
							  ExpectedValue,
							  ErrorData.ExpectedValue);
	ElsIf ErrorData.CheckedValue <> CheckedValue Then
		Message = StrTemplate("`ErrorData.CheckedValue` does not match the expected one. Expected: `%1`, actual: `%2`",
							  CheckedValue,
							  ErrorData.CheckedValue);
	EndIf;
	
	If ValueIsFilled(Message) Then
		YAxErrorRegistrationInternal.RaiseCheckError(Message);
	EndIf;
	
EndProcedure

Procedure CheckAssertionErrorData(Val CheckedValue)
	
	CheckedValue = YAxCommon.ValuePresentation(CheckedValue);
	ErrorData = YAxErrorRegistrationInternal.ErrorContext();
	
	Message = Undefined;
	
	If Not ErrorData.AssertionError Then
		Message = "Expected the `ComparisonError` flag to be set";
	ElsIf ErrorData.ExpectedValue <> Undefined Then
		Message = StrTemplate("`ErrorData.ExpectedValue` must be empty, actual: `%1`", ErrorData.ExpectedValue);
	ElsIf ErrorData.CheckedValue <> CheckedValue Then
		Message = StrTemplate("`ErrorData.CheckedValue` does not match the expected one. Expected: `%1`, actual: `%2`",
							  CheckedValue,
							  ErrorData.CheckedValue);
	EndIf;
	
	If ValueIsFilled(Message) Then
		YAxErrorRegistrationInternal.RaiseCheckError(Message);
	EndIf;
	
EndProcedure

Function MethodWithException(ExceptionText) Export
	
	Raise ExceptionText;
	
EndFunction

Function MethodWithoutException(ExceptionText) Export
	
	Return ExceptionText;
	
EndFunction

Function AdditionMethod(Value1, Value2, Value3) Export
	
	Return Value1 + Value2 + Value3;
	
EndFunction

Function MethodWithDefaultValue(Value = 999, RequiredValue) Export
	
	If Value <> 999 Then
		Raise "The value differs from the default value";
	EndIf;
	
	Return RequiredValue;
	
EndFunction

Function WriteObject(Object) Export
	
	Object.Write();
	Return Object;
	
EndFunction

Function CollectionCheckData(Val ReturnStructure = Undefined)
	
	If ReturnStructure = Undefined Then
#If Client Then
		ReturnStructure = True;
#Else
		ReturnStructure = False;
#EndIf
	EndIf;
	
	If ReturnStructure Then
		Collection = New Array();
		Collection.Add(New Structure("LineNumber, Mark", 1, True));
		Collection.Add(New Structure("LineNumber, Mark", 2, True));
	Else
#If Server Then
		Collection = New ValueTable();
		Collection.Columns.Add("LineNumber");
		Collection.Columns.Add("Mark");
		
		Row = Collection.Add();
		Row.LineNumber = 1;
		Row.Mark = True;
		
		Row = Collection.Add();
		Row.LineNumber = 2;
		Row.Mark = True;
#EndIf
	EndIf;
	
	Return Collection;
	
EndFunction

#EndRegion
