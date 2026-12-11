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

#Region Public

// Initializes the module for checking assertions.
//
// * Sets a new assertion context.
// * Remembers the checked value and the check description.
// * Resets the previous assertion context settings.
//
// Parameters:
//  ActualValue - Arbitrary - Actual value under test.
//  MessageText - String - Check description printed when an error occurs.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value, "Value check")
//    .IsTrue()
//  ;
//
Function What(Val ActualValue, Val MessageText = "") Export
	
	Context = NewAssertionContext(ActualValue);
	
	Context.CheckedObject.Value = ActualValue;
	Context.ErrorPrefix = MessageText;
	
	ResetContext();
	YAxContextInternal.SetAssertionsContext(Context);
	
	Return YAxAssertions;
	
EndFunction

// Remembers the method description (name and parameters) for a subsequent check.
// Used to check method execution together with the
// see ThrowsException and see DoesNotThrowException methods.
//
// Parameters:
//  MethodName - String - Name of the method of the object (or its property) specified on initialization.
//  MethodParameters - Array of Arbitrary - Parameters the method will be called with.
//    The parameter constructor can be used, see YAxMethods.ParameterArray.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Object)
//    .Method("Write", YAxMethods.ParameterArray(DocumentWriteMode.Posting))
//    .ThrowsException("Some posting error")
//  ;
Function Method(Val MethodName, Val MethodParameters = Undefined) Export
	
	Context = CurrentContext();
	
	CheckValueType(Context, MethodName, "String", "method name", True);
	CheckValueType(Context, MethodParameters, "Array", "method parameters", True);
	
	Context = CurrentContext();
	Context.MethodName = MethodName;
	Context.MethodParameters = MethodParameters;
	
	Return YAxAssertions;
	
EndFunction

// Adds a method parameter (see Method) for a subsequent method call and check.
//
// * Stores the passed value as a parameter for further use when calling the method.
// * Allows adding parameters one by one.
//
// Parameters:
//  ParameterValue - Arbitrary - Parameter of the called method.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Object)
//    .Method("Write").Parameter(DocumentWriteMode.Posting).Parameter(DocumentPostingMode.Operational)
//    .ThrowsException("Some posting error")
//  ;
Function Parameter(Val ParameterValue) Export
	
	Context = CurrentContext();
	
	If Not ValueIsFilled(Context.MethodName) Then
		YAxErrorRegistrationInternal.RaiseExecutionError("The method must be specified before setting parameters", Context);
	EndIf;
	
	If Context.MethodParameters = Undefined Then
		Context.MethodParameters = YAxCollections.ValueToArray(ParameterValue);
	Else
		Context.MethodParameters.Add(ParameterValue);
	EndIf;
	
	Return YAxAssertions;
	
EndFunction

// Remembers the passed object presentation to be used in error messages.
//
// Parameters:
//  Presentation - String - Text presentation of the checked object.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentMovements).HavingPresentation("Document movements")
//    .Filled();
Function HavingPresentation(Presentation) Export
	
	CurrentContext().CheckedObject.Presentation = Presentation;
	Return YAxAssertions;
	
EndFunction

// Checks that the property exists and remembers it for subsequent checks of the specified property.
//
// Note that the following checks will relate to this property.
// To switch back to checking the object, use the see Object method.
//
// Parameters:
//  PropertyName - String - Name of the object property.
//                         Nested properties can be accessed via a dot, and collection items by index `[0]`.
//  CheckDescription - String - Description of the particular check.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject.RegisterRecords)
//    .Property("Balances").Filled()
//    .Property("Balances[0].Product").Equal(Product)
//  ;
Function Property(Val PropertyName, Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	Context.CheckedObject.PropertyName = Undefined; // Cleared to build a correct error message
	
	Path = NormalizedPropertyPath(Context.CheckedObject.Value, PropertyName, True);
	
	Context.CheckedObject.PropertyName = PropertyName;
	Context.NormalizedPropertyPath = Path;
	
	Return YAxAssertions;
	
EndFunction

// Checks that the main object has no property.
// Also resets the previously set checked property (see Property).
//
// Parameters:
//  PropertyName - String - Name of the object property.
//                Nested properties can be accessed via a dot
//  CheckDescription - String - Description of the particular check
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject.RegisterRecords)
//    .NoProperty("Settlements")
//  ;
Function NoProperty(Val PropertyName, Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	Context.CheckedObject.PropertyName = Undefined; // Cleared to build a correct error message
	
	If ValueContainsProperty(Context.CheckedObject.Value, PropertyName) Then
		RaiseComparisonError(StrTemplate("does not contain the property `%1`", PropertyName), Undefined, PropertyName);
	EndIf;
	
	Return YAxAssertions;
	
EndFunction

// Checks that the item with the specified index exists and positions on it for subsequent checks.
//
// Note that the following checks will relate to this item.
// To switch back to checking the object, use the see Object method.
//
// This is an alias of the see Property method
//
// Parameters:
//  Index - Number - Index of the collection item.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject.RegisterRecords.Balances)
//    .Item(1).Equal(ExpectedMovementsRow)
//  ;
Function Item(Val Index, Val CheckDescription = Undefined) Export
	
	Return Property(Index, CheckDescription);
	
EndFunction

// Used after calling the see Property method to switch from the previously specified property back to the object.
//
// This method allows continuing checks at the object level after the properties of the object have been checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject.RegisterRecords)
//    .Property("[0]Counterparty").Equal(Counterparty")
//    .Object().HasLength(1)
//  ;
Function Object() Export
	
	Context = CurrentContext();
	Context.CheckedObject.PropertyName = Undefined;
	
	Return YAxAssertions;
	
EndFunction

#Region PredicateAssertions

// Checks that the set value (or its property) is equal to the expected one.
//
// The comparison also checks that the types of the checked and expected values match.
// Not only primitive values are compared, but also structures, arrays, tables and so on.
// For serializable objects equality is checked by the serialized form.
//
// Parameters:
//  ExpectedValue - Arbitrary - The value (or its property) is expected to be equal to this value.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value)
//    .Equal(5, "Check that the value equals the expected value 5")
//  ;
Function Equal(Val ExpectedValue, Val CheckDescription = Undefined) Export
	
	ComparisonParameters = New Structure("DeepAnalysis, Assertion", True, True);
	CheckPredicateAssertion(YAxPredicates.Expressions().Equal, ExpectedValue, CheckDescription, ComparisonParameters);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is NOT equal to the expected one.
//
// The comparison also checks that the types of the checked and expected values match.
// Not only primitive values are compared, but also structures, arrays, tables and so on.
// For serializable objects equality is checked by the serialized form
//
// Parameters:
//  ExpectedValue - Arbitrary - The set value (or its property) is expected to be NOT equal to this value.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value)
//    .NotEqual(10, "Check that the value is not equal to the expected value 10")
//  ;
Function NotEqual(Val ExpectedValue, Val CheckDescription = Undefined) Export
	
	ComparisonParameters = New Structure("DeepAnalysis", True);
	CheckPredicateAssertion(YAxPredicates.Expressions().NotEqual, ExpectedValue, CheckDescription, ComparisonParameters);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is greater than the expected one.
//
// Parameters:
//  ExpectedValue - Arbitrary - The set value (or its property) is expected to be greater than this value.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value)
//    .GreaterThan(0, "Check that the value is greater than 0")
//  ;
Function GreaterThan(Val ExpectedValue, Val CheckDescription = Undefined) Export
	
	CheckPredicateAssertion(YAxPredicates.Expressions().Greater, ExpectedValue, CheckDescription);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is greater than or equal to the expected one.
//
// Parameters:
//  ExpectedValue - Arbitrary - The set value (or its property) is expected to be greater than or equal to the specified one.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value)
//    .GreaterOrEqual(10, "Check that the value is greater than or equal to 10")
//  ;
Function GreaterOrEqual(Val ExpectedValue, Val CheckDescription = Undefined) Export
	
	CheckPredicateAssertion(YAxPredicates.Expressions().GreaterOrEqual, ExpectedValue, CheckDescription);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is less than the expected one.
//
// Parameters:
//  ExpectedValue - Arbitrary - The set value (or its property) is expected to be less than this value.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value)
//    .LessThan(100, "Check that the value is less than 100")
//  ;
Function LessThan(Val ExpectedValue, Val CheckDescription = Undefined) Export
	
	CheckPredicateAssertion(YAxPredicates.Expressions().Less, ExpectedValue, CheckDescription);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is less than or equal to the expected one.
//
// Parameters:
//  ExpectedValue - Arbitrary - The set value (or its property) is expected to be less than or equal to this value.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Context)
//    .LessOrEqual(50, "Check that the value is less than or equal to 50")
//  ;
Function LessOrEqual(Val ExpectedValue, Val CheckDescription = Undefined) Export
	
	CheckPredicateAssertion(YAxPredicates.Expressions().LessOrEqual, ExpectedValue, CheckDescription);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is "filled" (a wrapper around `ValueIsFilled`).
//
// Parameters:
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value)
//    .Filled("Check that the value is filled")
//  ;
Function Filled(Val CheckDescription = Undefined) Export
	
	CheckPredicateAssertion(YAxPredicates.Expressions().Filled, , CheckDescription);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is "not filled" (a wrapper around `ValueIsFilled`).
//
// Parameters:
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value)
//    .NotFilled("Check that the value is not filled")
//  ;
Function NotFilled(Val CheckDescription = Undefined) Export
	
	CheckPredicateAssertion(YAxPredicates.Expressions().NotFilled, , CheckDescription);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) matches the passed type.
//
// Parameters:
//  ExpectedValue - String, Type, TypeDescription - The value (or its property) is expected to have this type.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value)
//    .HasType(Type("String"), "Check that the value has the 'String' type")
//  ;
Function HasType(Val ExpectedValue, Val CheckDescription = Undefined) Export
	
	CheckPredicateAssertion(YAxPredicates.Expressions().HasType, ExpectedValue, CheckDescription);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) does not match the passed type.
//
// Parameters:
//  ExpectedValue - String, Type, TypeDescription - The value (or its property) is expected NOT to have this type.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value)
//    .DoesNotHaveType(Type("Number"), "Check that the value does not have the 'Number' type")
//  ;
Function DoesNotHaveType(Val ExpectedValue, Val CheckDescription = Undefined) Export
	
	CheckPredicateAssertion(YAxPredicates.Expressions().NotHasType, ExpectedValue, CheckDescription);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) contains the sought one.
//
// The check is supported for the following types of the checked value:
//
// - String - by occurrence
// - Array - by presence of an equal item
// - Structure - by presence of an equal value
// - Map - by presence of an equal value
// - ValueList - by presence of an equal value
// - FixedArray - by presence of an equal value
// - FixedStructure - by presence of an equal value
// - FixedMap - by presence of an equal value
// - Arbitrary iterable object to check against a predicate
//
// The comparison also checks that the types match.
//
// Parameters:
//  ExpectedValue - Arbitrary - The value (or its property) is expected to contain the specified value.
//                - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat("Hello, world!")
//    .Contains(", ", "Check that the sought value is present")
//  ;
//  
//  Predicate = YAxUnit.Predicate().
//    Attribute("Product").Equal(Product)
//    .Get();
//  YAxUnit.ExpectThat(Document.RegisterRecords.Balances)
//    .Contains(Predicate, "Check that there is an entry with the required product")
//  ;
Function Contains(Val ExpectedValue, Val CheckDescription = Undefined) Export
	
	If YAxPredicatesInternalClientServer.IsPredicate(ExpectedValue) Then
		CheckPredicateContainment(ExpectedValue, CheckDescription, False);
	Else
		CheckPredicateAssertion(YAxPredicates.Expressions().Contains, ExpectedValue, CheckDescription);
	EndIf;
	
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) does not contain the sought one.
//
// The check is supported for the following types of the checked value:
//
//  - String - by absence of occurrence
//  - Array - by absence of an equal item
//  - Structure - by absence of an equal value
//  - Map - by absence of an equal value
//  - ValueList - by absence of an equal value
//  - FixedArray - by absence of an equal value
//  - FixedStructure - by absence of an equal value
//  - FixedMap - by absence of an equal value
//  - Arbitrary iterable object to check against a predicate
//
// The comparison also checks that the types match.
//
// Parameters:
//  ExpectedValue - Arbitrary - The value (or its property) is expected NOT to contain the specified value.
//                - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat("Hello word!")
//    .DoesNotContain("Hello", "Check that the sought value is absent")
//  ;
Function DoesNotContain(Val ExpectedValue, Val CheckDescription = Undefined) Export
	
	If YAxPredicatesInternalClientServer.IsPredicate(ExpectedValue) Then
		CheckPredicateContainment(ExpectedValue, CheckDescription, True);
	Else
		CheckPredicateAssertion(YAxPredicates.Expressions().NotContains, ExpectedValue, CheckDescription);
	EndIf;
	
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) contains a substring matching the regular expression.
//
// Parameters:
//  Pattern - String - Regular expression used to search for the substring.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value)
//    .ContainsStringByPattern("^[A-Z]+$", "Check that the value contains only uppercase English letters")
//  ;
Function ContainsStringByPattern(Val Pattern, Val CheckDescription = Undefined) Export
	
	CheckPredicateAssertion(YAxPredicates.Expressions().ContainsStringByPattern, Pattern, CheckDescription);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) has no substring matching the specified regular expression.
// 
// Parameters:
//  Pattern - String - Regular expression used to search for the substring.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value)
//    .DoesNotContainStringByPattern("[A-Z]", "Check that the value contains no uppercase letters")
//  ;
Function DoesNotContainStringByPattern(Val Pattern, Val CheckDescription = Undefined) Export
	
	CheckPredicateAssertion(YAxPredicates.Expressions().NotContainsStringByPattern, Pattern, CheckDescription);
	Return YAxAssertions;
	
EndFunction

// Checks that the object or its property has the property.
// Unlike the see Property method, does not position on the specified property.
//
// Parameters:
//  PropertyName - String - Name of the object property.
//                Nested properties can be accessed via a dot
//  CheckDescription - String - Description of the particular check
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject)
//    .HasProperty("RegisterRecords", "Movements must exist")
//  ;
Function HasProperty(Val PropertyName, Val CheckDescription = Undefined) Export
	
	CheckPredicateAssertion(YAxPredicates.Expressions().HasProperty, PropertyName, CheckDescription);
	Return YAxAssertions;
	
EndFunction

// Checks that the object or its property has no property.
// Unlike the see NoProperty method, does not reset the check positioning.
//
// Parameters:
//  PropertyName - String - Name of the object property.
//                Nested properties can be accessed via a dot
//  CheckDescription - String - Description of the particular check
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject)
//    .DoesNotHaveProperty("NonExistentProperty", "Check that the object has no such property")
//  ;
Function DoesNotHaveProperty(Val PropertyName, Val CheckDescription = Undefined) Export
	
	CheckPredicateAssertion(YAxPredicates.Expressions().NotHasProperty, PropertyName, CheckDescription);
	Return YAxAssertions;
	
EndFunction

// Checks that the value (or its property) is in the specified list.
//
// Parameters:
//  Values - Array of Arbitrary - Value to check.
//         - ValueList of Arbitrary - Values to check.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  ExpectedStatus = New Array;
//  ExpectedStatus.Add("Active");
//  ExpectedStatus.Add("Inactive");
//  
//  YAxUnit.ExpectThat(DocumentObject.Status)
//    .InList(ExpectedStatus), "The status must be in the list")
//  ;
Function InList(Val Values, Val CheckDescription = Undefined) Export
	
	CheckPredicateAssertion(YAxPredicates.Expressions().InList, Values, CheckDescription);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is within the specified interval.
//
// The checked value can be on the interval boundary.
//
// Parameters:
//  IntervalStart - Arbitrary - Left boundary of the interval. Can be of any type that allows comparing values.
//  IntervalEnd - Arbitrary - Right boundary. Can be of any type that allows comparing values.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject.Amount)
//    .BetweenInclusive(100, 200, "The amount must be between 100 and 200")
//  ;
Function BetweenInclusive(IntervalStart, IntervalEnd, CheckDescription = Undefined) Export
	
	CheckBetweenPredicate(YAxPredicates.Expressions().BetweenIncludingBounds, IntervalStart, IntervalEnd, CheckDescription);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is within the specified interval.
//
// The checked value cannot be on the interval boundary.
//
// Parameters:
//  IntervalStart - Arbitrary - Left boundary of the interval. Can be of any type that allows comparing values.
//  IntervalEnd - Arbitrary - Right boundary. Can be of any type that allows comparing values.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject.Price)
//    .BetweenExclusive(50, 100, "The price must be between 50 and 100, boundaries excluded")
//  ;
Function BetweenExclusive(IntervalStart, IntervalEnd, CheckDescription = Undefined) Export
	
	CheckBetweenPredicate(YAxPredicates.Expressions().BetweenExcludingBounds, IntervalStart, IntervalEnd, CheckDescription);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is within the specified interval.
//
// The checked value can be on the start boundary of the interval.
//
// Parameters:
//  IntervalStart - Arbitrary - Left boundary of the interval. Can be of any type that allows comparing values.
//  IntervalEnd - Arbitrary - Right boundary. Can be of any type that allows comparing values.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject.Quantity)
//    .BetweenIncludingStart(10, 50, "The quantity must be between 10 and 50, start boundary included")
//  ;
Function BetweenIncludingStart(IntervalStart, IntervalEnd, CheckDescription = Undefined) Export
	
	CheckBetweenPredicate(YAxPredicates.Expressions().BetweenIncludingStart, IntervalStart, IntervalEnd, CheckDescription);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is within the specified interval.
//
// The checked value can be on the end boundary of the interval.
//
// Parameters:
//  IntervalStart - Arbitrary - Left boundary of the interval. Can be of any type that allows comparing values.
//  IntervalEnd - Arbitrary - Right boundary. Can be of any type that allows comparing values.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject.Size)
//    .BetweenIncludingEnd(20, 100, "The size must be between 20 and 100, end boundary included")
//  ;
Function BetweenIncludingEnd(IntervalStart, IntervalEnd, CheckDescription = Undefined) Export
	
	CheckBetweenPredicate(YAxPredicates.Expressions().BetweenIncludingEnd, IntervalStart, IntervalEnd, CheckDescription);
	Return YAxAssertions;
	
EndFunction

#EndRegion

// Checks that the checked object (or its property) has the properties with the specified values.
//
// Parameters:
//  ExpectedValue - Structure - The checked object must have the properties specified in the parameter.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject)
//    .HasEqualProperties(New Structure("Amount, Status", 100, "Active"), "The object must have the specified properties with the given values")
//  ;
Function HasEqualProperties(Val ExpectedValue, Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	ActualValue = CheckedValue(Context);
	ObjectsEqual(ActualValue, ExpectedValue);
	
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is equal to `True`.
// The comparison also checks that the types of the checked and expected values match.
//
// Parameters:
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject.Posted)
//    .IsTrue("The document must be posted")
//  ;
Function IsTrue(Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	CompareValues(Context, True, False, "is true");
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is NOT equal to `True`.
// The comparison also checks that the types of the checked and expected values match.
//
// Parameters:
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject.Posted)
//    .IsNotTrue("The document must not be posted")
//  ;
Function IsNotTrue(Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	CompareValues(Context, True, True, "is true");
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is equal to `False`.
// The comparison also checks that the types of the checked and expected values match.
//
// Parameters:
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject.Posted)
//    .IsFalse("The document must not be posted")
//  ;
Function IsFalse(Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	CompareValues(Context, False, False, "is false");
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is NOT equal to `False`.
// The comparison also checks that the types of the checked and expected values match.
//
// Parameters:
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject.Check)
//    .IsNotFalse("The check must not be false")
//  ;
Function IsNotFalse(Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	CompareValues(Context, False, True, "is false");
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) "exists", i.e. differs from `Null` and `Undefined`.
//
// Parameters:
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Selection.Field)
//    .Exists("The field value must be specified")
//  ;
Function Exists(Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	CheckExistence(Context, False);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) "does not exist", i.e. it is `Null` or `Undefined`.
//
// Parameters:
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Selection.Field)
//    .DoesNotExist("The field value must not be specified")
//  ;
Function DoesNotExist(Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	CheckExistence(Context, True);
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is equal to `Undefined`.
//
// Parameters:
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(CatalogObject.Field)
//    .IsUndefined("The field must be undefined")
//  ;
Function IsUndefined(Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	CompareValues(Context, Undefined, False, "is undefined");
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is not equal to `Undefined`.
//
// Parameters:
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value.Field)
//    .IsNotUndefined("The field must not be undefined")
//  ;
Function IsNotUndefined(Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	CompareValues(Context, Undefined, True, "is undefined");
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is equal to `Null`.
//
// Parameters:
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject.Field)
//    .IsNull("The field must be Null")
//  ;
Function IsNull(Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	CompareValues(Context, Null, False, "is null");
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) is not equal to `Null`.
//
// Parameters:
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(DocumentObject.Field)
//    .IsNotNull("The field must not be Null")
//  ;
Function IsNotNull(Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	CompareValues(Context, Null, True, "is null");
	Return YAxAssertions;
	
EndFunction

// Checks the length or collection size of the set value (or its property).
//
// The check is supported for the following types of the checked value:
//  - String
//  - Array
//  - Structure
//  - Map
//  - ValueList
//  - FixedArray
//  - FixedStructure
//  - FixedMap
//  - ValueTable
//
// Parameters:
//  ExpectedValue - Number - The value (or its property) is expected to have the specified length or size.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//   StringToCheck = "Hello";
//   YAxUnit.ExpectThat(StringToCheck)
//     .HasLength(5, "Check that the string length is 5")
//   ;
//   ArrayToCheck = New Array(3);
//   YAxUnit.ExpectThat(ArrayToCheck)
//     .HasLength(3, "Check that the array length is 3")
//   ;
//   StructureToCheck = New Structure("Field1, Field2", 10, 20);
//   YAxUnit.ExpectThat(StructureToCheck)
//     .HasLength(2, "Check that the structure field count is 2")
//   ;
Function HasLength(Val ExpectedValue, Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	CheckValueType(Context, ExpectedValue, "Number");
	
	ActualLength = CheckedValueLength(Context);
	Result = ActualLength = ExpectedValue;
	
	MessageText = StrTemplate("with length (size) `%1` has length (size) `%2`", ActualLength, ExpectedValue);
	ProcessComparisonResult(Result, MessageText, False, ActualLength, ExpectedValue);
	Return YAxAssertions;
	
EndFunction

// Checks the length or collection size of the set value (or its property) and determines whether this length or size is greater than the specified value.
//
// The check is supported for the following types of the checked value:
//  - String
//  - Array
//  - Structure
//  - Map
//  - ValueList
//  - FixedArray
//  - FixedStructure
//  - FixedMap
//  - ValueTable
//
// Parameters:
//  ExpectedValue - Number - The value (or its property) is expected to have a length or size greater than this value.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//   StringToCheck = "Hello, World!";
//   YAxUnit.ExpectThat(StringToCheck)
//     .HasLengthGreaterThan(5, "Check that the string length is greater than 5")
//   ;
//   ArrayToCheck = New Array(4);
//   YAxUnit.ExpectThat(ArrayToCheck)
//     .HasLengthGreaterThan(3, "Check that the array length is greater than 3")
//   ;
//   MapToCheck = New Map;
//   MapToCheck.Insert("Key1", 1);
//   MapToCheck.Insert("Key2", 2);
//   YAxUnit.ExpectThat(MapToCheck)
//     .HasLengthGreaterThan(1, "Check that the map item count is greater than 1")
//   ;
Function HasLengthGreaterThan(Val ExpectedValue, Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	CheckValueType(Context, ExpectedValue, "Number");
	
	ActualLength = CheckedValueLength(Context);
	Result = ActualLength > ExpectedValue;
	
	MessageText = StrTemplate("with length (size) `%1` has length (size) greater than `%2`", ActualLength, ExpectedValue);
	ProcessComparisonResult(Result, MessageText, False, ActualLength, ExpectedValue);
	Return YAxAssertions;
	
EndFunction

// Checks the length or collection size of the set value (or its property) and determines whether this length or size is less than the specified value.
//
// The check is supported for the following types of the checked value:
//  - String
//  - Array
//  - Structure
//  - Map
//  - ValueList
//  - FixedArray
//  - FixedStructure
//  - FixedMap
//  - ValueTable
//
// Parameters:
//  ExpectedValue - Number - The value (or its property) is expected to have a length or size less than this value.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//   StringToCheck = "Hello";
//   YAxUnit.ExpectThat(StringToCheck)
//     .HasLengthLessThan(10, "Check that the string length is less than 10")
//   ;
//  
//   ArrayToCheck = New Array(2);
//   ArrayToCheck.Add(1);
//   ArrayToCheck.Add(2);
//   YAxUnit.ExpectThat(ArrayToCheck)
//     .HasLengthLessThan(3, "Check that the array length is less than 3")
//   ;
//  
//   StructureToCheck = New Structure("Field1", 10);
//   YAxUnit.ExpectThat(StructureToCheck)
//     .HasLengthLessThan(2, "Check that the structure field count is less than 2")
//   ;
Function HasLengthLessThan(Val ExpectedValue, Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	CheckValueType(Context, ExpectedValue, "Number");
	
	ActualLength = CheckedValueLength(Context);
	Result = ActualLength < ExpectedValue;
	
	MessageText = StrTemplate("with length (size) `%1` has length (size) less than `%2`", ActualLength, ExpectedValue);
	ProcessComparisonResult(Result, MessageText, False, ActualLength, ExpectedValue);
	Return YAxAssertions;
	
EndFunction

// Checks the length or collection size of the set value (or its property), which must not match the specified value.
//
// The check is supported for the following types of the checked value:
//  - String
//  - Array
//  - Structure
//  - Map
//  - ValueList
//  - FixedArray
//  - FixedStructure
//  - FixedMap
//  - ValueTable
//
// Parameters:
//  ExpectedValue - Number - The value (or its property) is expected not to have the specified length or size.
//  CheckDescription - String - Description of the particular check, making it clearer what exactly is being checked.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//   StringToCheck = "Hello";
//   YAxUnit.ExpectThat(StringToCheck)
//     .DoesNotHaveLength(15, "Check that the string length is not 15")
//   ;
//  
//   ArrayToCheck = New Array(3);
//   YAxUnit.ExpectThat(ArrayToCheck)
//     .DoesNotHaveLength(4, "Check that the array length is not 4")
//   ;
//  
//   StructureToCheck = New Structure("Field1, Field2", 10, 20);
//   YAxUnit.ExpectThat(StructureToCheck)
//     .DoesNotHaveLength(12, "Check that the structure field count is not 12")
//   ;
Function DoesNotHaveLength(Val ExpectedValue, Val CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	CheckValueType(Context, ExpectedValue, "Number");
	
	ActualLength = CheckedValueLength(Context);
	Result = ActualLength <> ExpectedValue;
	
	MessageText = StrTemplate("with length (size) `%1` does not have length (size) `%2`", ActualLength, ExpectedValue);
	ProcessComparisonResult(Result, MessageText, False, ActualLength, ExpectedValue);
	Return YAxAssertions;
	
EndFunction

#Region MethodChecks

// Calls the method (see Method) of the object and checks whether it throws an exception.
// Checks that the method throws an exception and that the exception text contains (includes) the specified text.
//
// Parameters:
//  ExpectedValue - String - The error message is expected to contain (include) this text.
//  CheckDescription - String - Description of the particular check.
//  InTransaction - Boolean - Indicates that the method call is executed in a transaction.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Object)
//    .Method("Write")
//    .ThrowsException("Error: Insufficient rights")
//  ;
Function ThrowsException(Val ExpectedValue, Val CheckDescription = Undefined, InTransaction = False) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	Try
		TargetModule = CheckedValue(Context);
		Result = CallMethod(TargetModule, Context.MethodName, Context.MethodParameters, InTransaction);
	Except
		YAxErrorRegistrationInternal.RaiseExecutionError(ErrorInfo(), Context);
	EndTry;
	
	If Not Result.ExceptionRaised Then
		ErrorText = StrTemplate("expected the method `%1` to throw the exception `%2`, but it did not.", Context.MethodName, ExpectedValue);
		YAxErrorRegistrationInternal.SetComparisonErrorData(Result.ExceptionText, ExpectedValue);
		YAxErrorRegistrationInternal.RaiseCheckError(ErrorText, Context);
	ElsIf StrFind(Result.ExceptionText, ExpectedValue) = 0 Then
		ErrorText = StrTemplate("expected the method `%1` to throw the exception `%2`, but got `%3`.",
								Context.MethodName,
								ExpectedValue,
								Result.ExceptionText);
		YAxErrorRegistrationInternal.SetComparisonErrorData(Result.ExceptionText, ExpectedValue);
		YAxErrorRegistrationInternal.RaiseCheckError(ErrorText, Context);
	EndIf;
	
	Return YAxAssertions;
	
EndFunction

// Calls the method (see Method) of the object and checks whether it throws an exception.
// Checks that the method does not throw an exception,
// or that when it is called, an exception is thrown whose text does not contain the specified text.
//
// Parameters:
//  ExpectedValue - String - The method is expected to throw an exception whose text does NOT contain (include) this text.
//                - Undefined - The method is expected to run without throwing an exception.
//  CheckDescription - String - Description of the particular check.
//  InTransaction - Boolean - Indicates that the method call is executed in a transaction.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Object)
//    .Method("Write")
//    .DoesNotThrowException("Error: Insufficient rights")
//  ;
Function DoesNotThrowException(Val ExpectedValue = Undefined, Val CheckDescription = Undefined, InTransaction = False) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	Try
		TargetModule = CheckedValue(Context);
		Result = CallMethod(TargetModule, Context.MethodName, Context.MethodParameters, InTransaction);
	Except
		YAxErrorRegistrationInternal.RaiseExecutionError(ErrorInfo(), Context);
	EndTry;
	
	If Result.ExceptionRaised Then
		YAxErrorRegistrationInternal.SetComparisonErrorData(Result.ExceptionText, ExpectedValue);
		
		If Not ValueIsFilled(ExpectedValue) Then
			ErrorText = StrTemplate("expected the method `%1` not to throw an exception, but it did.", Context.MethodName);
			YAxErrorRegistrationInternal.RaiseCheckError(ErrorText, Context);
		ElsIf StrFind(Result.ExceptionText, ExpectedValue) <> 0 Then
			ErrorText = StrTemplate("expected the method `%1` not to throw the exception `%2`, but it did.", Context.MethodName, ExpectedValue);
			YAxErrorRegistrationInternal.RaiseCheckError(ErrorText, Context);
		EndIf;
	EndIf;
	
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) has the specified exported method.
//
// Parameters:
//  MethodName - String - Name of the method whose presence must be checked.
//  CheckDescription - String - Description of the particular check.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value)
//    .HasMethod("Method1", "Check that the exported method Method1 exists")
//  ;
Function HasMethod(MethodName, CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	
	TargetModule = CheckedValue(Context);
	Result = YAxMethodsInternal.ObjectMethodExists(TargetModule, MethodName);
	If Not Result Then
		MessageText = StrTemplate("has the method `%1`", MethodName);
		RaiseComparisonError(MessageText, TargetModule, MethodName);
	EndIf;
	
	Return YAxAssertions;
	
EndFunction

#EndRegion

// Checks that the set value (or its property) starts with the specified value.
//
// The checked value must be a string.
//
// Parameters:
//  SearchString - String - The value is expected to start with this search string.
//  CheckDescription - String - Description of the particular check.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value)
//    .StartsWith("Hello", "Check that the value starts with 'Hello'")
//  ;
Function StartsWith(SearchString, CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	ActualValue = CheckedValue(Context);
	CheckValueType(Context, ActualValue, "String, FormattedString", "checked value");
	CheckValueType(Context, SearchString, "String", "expected value");
	CheckValueFilling(Context, SearchString, "expected value");
	
	Result = StrStartsWith(ActualValue, SearchString);
	
	If Not Result Then
		MessageText = StrTemplate("starts with `%1`", SearchString);
		RaiseComparisonError(MessageText, ActualValue, SearchString);
	EndIf;
	
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its property) ends with the specified value.
//
// The checked value must be a string.
//
// Parameters:
//  SearchString - String - The value is expected to end with this search string.
//  CheckDescription - String - Description of the particular check.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value)
//    .EndsWith("world", "Check that the value ends with 'world'")
//  ;
Function EndsWith(SearchString, CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	ActualValue = CheckedValue(Context);
	CheckValueType(Context, ActualValue, "String, FormattedString", "checked value");
	CheckValueType(Context, SearchString, "String", "expected value");
	CheckValueFilling(Context, SearchString, "expected value");
	
	Result = StrEndsWith(ActualValue, SearchString);
	
	If Not Result Then
		MessageText = StrTemplate("ends with `%1`", SearchString);
		RaiseComparisonError(MessageText, ActualValue, SearchString);
	EndIf;
	
	Return YAxAssertions;
	
EndFunction

// Checks every item of the set value (or its property); all items must have the specified property.
//
// Parameters:
//  PropertyName - String - Name of the property that must be present in every item.
//  CheckDescription - String - Description of the particular check.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Collection)
//    .EveryItemHasProperty("Property1", "Check that every item has the 'Property1' property")
//  ;
Function EveryItemHasProperty(PropertyName, CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	ActualValue = CheckedValue(Context);
	CheckTargetText = "every item of the checked value";
	
	For Each Element In ActualValue Do
		
		If Not ValueContainsProperty(Element, PropertyName) Then
			MessageText = StrTemplate("has the property `%1`", PropertyName);
			RaiseComparisonError(MessageText, ActualValue, PropertyName, CheckTargetText);
		EndIf;
		
	EndDo;
	
	Return YAxAssertions;
	
EndFunction

// Checks every item of the set value (or its property);
// all items must have the specified property equal to the expected value.
//
// Parameters:
//  PropertyName - String - Name of the property that must be present in every item.
//  ExpectedValue - Arbitrary - Expected property value to check.
//  CheckDescription - String - Description of the particular check.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Movements)
//    .EveryItemHasPropertyWithValue("MovementType", Receipt, "Check that the 'MovementType' property equals Receipt for every item")
//  ;
Function EveryItemHasPropertyWithValue(PropertyName, ExpectedValue, CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	ActualValue = CheckedValue(Context);
	CheckTargetText = "every item of the checked value";
	ExpectationDescription = New Structure(PropertyName, ExpectedValue);
	
	For Each Element In ActualValue Do
		
		Path = NormalizedPropertyPath(Element, PropertyName, False);
		If Path = Undefined Then
			MessageText = StrTemplate("has the property `%1`", PropertyName);
			RaiseComparisonError(MessageText, ActualValue, ExpectationDescription, CheckTargetText);
		EndIf;
		
		PropertyValue = PropertyValue(Element, Path);
		
		If Not ValuesEqual(PropertyValue, ExpectedValue) Then
			MessageText = StrTemplate("has the property `%1` equal to `%2`", PropertyName, ExpectedValue);
			RaiseComparisonError(MessageText, ActualValue, ExpectationDescription, CheckTargetText);
		EndIf;
		
	EndDo;
	
	Return YAxAssertions;
	
EndFunction

// Checks the items of the set value (or its property);
// at least one of them must have the specified property.
//
// Parameters:
//  PropertyName - String - Name of the property that must be present in the items.
//  CheckDescription - String - Description of the particular check.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Value)
//    .AnyItemHasProperty("Property1", "Check that at least one item has the 'Property1' property")
//  ;
Function AnyItemHasProperty(PropertyName, CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	ActualValue = CheckedValue(Context);
	CheckTargetText = "at least one item of the checked value";
	
	Found = False;
	For Each Element In ActualValue Do
		
		If ValueContainsProperty(Element, PropertyName) Then
			Found = True;
			Break;
		EndIf;
		
	EndDo;
	
	If Not Found Then
		MessageText = StrTemplate("has the property `%1`", PropertyName);
		RaiseComparisonError(MessageText, ActualValue, PropertyName, CheckTargetText);
	EndIf;
	
	Return YAxAssertions;
	
EndFunction

// Checks the items of the set value (or its property);
// at least one of them must have the specified property equal to the expected value.
//
// Parameters:
//  PropertyName - String - Name of the property that must be present in the items.
//  ExpectedValue - Arbitrary - Expected property value to check.
//  CheckDescription - String - Description of the particular check.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  YAxUnit.ExpectThat(Movements)
//    .AnyItemHasPropertyWithValue("Product", Product, "Check that there is a row with the required product")
//  ;
Function AnyItemHasPropertyWithValue(PropertyName, ExpectedValue, CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	ActualValue = CheckedValue(Context);
	CheckTargetText = "at least one item of the checked value";
	
	PropertyFound = False;
	ValueFound = False;
	For Each Element In ActualValue Do
		
		Path = NormalizedPropertyPath(Element, PropertyName, False);
		If Path = Undefined Then
			Continue;
		EndIf;
		
		PropertyFound = True;
		PropertyValue = PropertyValue(Element, Path);
		
		If ValuesEqual(PropertyValue, ExpectedValue) Then
			ValueFound = True;
			Break;
		EndIf;
		
	EndDo;
	
	ExpectationDescription = New Structure(PropertyName, ExpectedValue);
	If Not PropertyFound Then
		MessageText = StrTemplate("has the property `%1`", PropertyName);
		RaiseComparisonError(MessageText, ActualValue, ExpectationDescription, CheckTargetText);
	ElsIf Not ValueFound Then
		MessageText = StrTemplate("has the property `%1` equal to `%2`", PropertyName, ExpectedValue);
		RaiseComparisonError(MessageText, ActualValue, ExpectationDescription, CheckTargetText);
	EndIf;
	
	Return YAxAssertions;
	
EndFunction

// Checks that the set value (or its properties) matches the predicate assertions.
// See YAxUnit.Predicate.
//
// Parameters:
//  Predicate - Array of see YAxFactory.PredicateExpression - Set of assertions, see YAxPredicates.Get.
//            - See YAxFactory.PredicateExpression.
//            - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate.
//  CheckDescription - String, Undefined - Description of the particular check.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  Predicate = YAxUnit.Predicate().
//    Attribute("Product").Equal(Product)
//    .Get();
//  
//  YAxUnit.ExpectThat(TableRow)
//    .MatchesPredicate(Predicate, "Check that the value matches the predicate assertions")
//  ;
Function MatchesPredicate(Predicate, CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	ActualValue = CheckedValue(Context);
	
	ErrorMessageParameters = ErrorMessageParameters(ActualValue, CheckDescription);
	
	CheckResult = YAxPredicatesInternalClientServer.CheckPredicates(ActualValue, Predicate, ErrorMessageParameters);
	
	If Not CheckResult.Success Then
		ProcessCheckResult(Context, CheckResult);
	EndIf;
	
	Return YAxAssertions;
	
EndFunction

// Checks every item of the set value (or its property);
// all items must match the predicate assertions.
// See YAxUnit.Predicate.
//
// Parameters:
//  Predicate - Array of see YAxFactory.PredicateExpression - Set of assertions, see YAxPredicates.Get.
//            - See YAxFactory.PredicateExpression.
//            - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate.
//  CheckDescription - String, Undefined - Description of the particular check.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  Predicate = YAxUnit.Predicate().
//    Attribute("Product").Equal(Product)
//    .Get();
//  
//  YAxUnit.ExpectThat(Value)
//    .EveryItemMatchesPredicate(Predicate, "Check that all items match the predicate assertions")
//  ;
Function EveryItemMatchesPredicate(Predicate, CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	ActualValue = CheckedValue(Context);
	
	ErrorMessageParameters = ErrorMessageParameters(ActualValue, CheckDescription, "every item of the checked value");
	
	For Each Element In ActualValue Do
		
		CheckResult = YAxPredicatesInternalClientServer.CheckPredicates(Element, Predicate, ErrorMessageParameters);
		If Not CheckResult.Success Then
			ProcessCheckResult(Context, CheckResult);
		EndIf;
		
	EndDo;
	
	Return YAxAssertions;
	
EndFunction

// Checks the items of the set value (or its property);
// at least one of them must match the predicate assertions.
// See YAxUnit.Predicate.
//
// Parameters:
//  Predicate - Array of see YAxFactory.PredicateExpression - Set of assertions, see YAxPredicates.Get.
//            - See YAxFactory.PredicateExpression.
//            - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate.
//  CheckDescription - String, Undefined - Description of the particular check.
//
// Returns:
//  CommonModule.YAxAssertions - This module to continue building assertions.
//
// Example:
//  Predicate = YAxUnit.Predicate().
//    Attribute("Product").Equal(Product)
//    .Get();
//  
//  YAxUnit.ExpectThat(Value)
//    .AnyItemMatchesPredicate(Predicate, "Check that at least one item matches the predicate assertions")
//  ;
Function AnyItemMatchesPredicate(Predicate, CheckDescription = Undefined) Export
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	ActualValue = CheckedValue(Context);
	
	ErrorMessageParameters = ErrorMessageParameters(ActualValue, CheckDescription);
	
	Success = False;
	
	For Each Element In ActualValue Do
		
		CheckResult = YAxPredicatesInternalClientServer.CheckPredicates(Element, Predicate, ErrorMessageParameters);
		If CheckResult.Success Then
			Success = True;
			Break;
		EndIf;
		
	EndDo;
	
	If Not Success Then
		MessageText = YAxPredicatesInternalClientServer.PredicatesPresentation(Predicate, " and ");
		RaiseAssertionError(MessageText, ActualValue, "one of the items of the checked value");
	EndIf;
	
	Return YAxAssertions;
	
EndFunction

#EndRegion

#Region Internal

// Resets the context.
// Used to forcibly reset the assertion context.
// This allows clearing the state of the current checks and starting a new series of assertions.
//
// Note: After this procedure is called, all previous assertions are reset,
// and new checks can be performed from a clean state.
Procedure ResetContext() Export
	
	YAxContextInternal.SetAssertionsContext(Undefined);
	YAxErrorRegistrationInternal.SetErrorContext();
	YAxErrorRegistrationInternal.ClearErrorDetails();
	
EndProcedure

// "BeforeEachTest" event handler
//
// Parameters:
//  EventDescription - see YAxFactoryInternal.TestExecutionEventDescription
Procedure BeforeEachTest(EventDescription) Export
	
	ResetContext();
	
EndProcedure

#EndRegion

#Region Private

#Region Context

// Context.
//
// Returns:
//  see NewAssertionContext
Function CurrentContext() Export
	
	//@skip-check constructor-function-return-section
	Return YAxContextInternal.CheckContext();
	
EndFunction

// Initializes the assertion context
//
// Parameters:
//  ActualValue - Arbitrary - Value under test
//
// Returns:
//  Structure - assertion context:
// * CheckedObject - see YAxFactoryInternal.CheckedValueDescription
// * MethodName - String
// * NormalizedPropertyPath - Undefined - No property specified
//                                - Array of String, Number
// * MethodParameters - Undefined - Not set
//                   - Array of Arbitrary
Function NewAssertionContext(ActualValue)
	
	Context = YAxFactoryInternal.CheckDescription(ActualValue);
	
	Context.Insert("MethodName", "");
	Context.Insert("NormalizedPropertyPath", Undefined);
	Context.Insert("MethodParameters", Undefined);
	
	Return Context;
	
EndFunction

#EndRegion

Function CheckedValue(Context)
	
	If Context.CheckedObject.PropertyName <> Undefined Then
		Value = PropertyValue(Context.CheckedObject.Value, Context.NormalizedPropertyPath);
	Else
		Value = Context.CheckedObject.Value;
	EndIf;
	
	Return Value;
	
EndFunction

Function PropertyValue(TargetObject, NormalizedPath)
	
	Value = TargetObject;
	For Each Part In NormalizedPath Do
		
		If TypeOf(Value) = Type("ValueStorage") Then
#If WebClient Or ThinClient Then
			Value = YAxCommonInternalServerCall.ValueFromStorage(Value);
#Else
			Value = Value.Get();
#EndIf
		EndIf;
		
		If TypeOf(Part) = Type("Number") And Part < 0 And TypeOf(Value) <> Type("Map") Then
			Part = Value.Count() + Part;
		EndIf;
		
		Value = Value[Part];
		
	EndDo;
	
	Return Value;
	
EndFunction

Function ValuesEqual(Value1, Value2)
	
	Return TypeOf(Value1) = TypeOf(Value2)
		And (Value1 = Value2 Or CompareByValue(Value1, Value2));
	
EndFunction

Function NormalizedPropertyPath(Val Value, Chain, RaiseError = True)
	
	PropertyPath = New Array();
	
	PathType = TypeOf(Chain);
	
	If PathType = Type("String") Then
		
		Parts = StrSplit(Chain, ".");
		
		TraversedPath = New Array();
		
		For Each Part In Parts Do
			
			TraversedPath.Add(Part);
			
			IndexPosition = StrFind(Part, "[");
			
			If IndexPosition > 0 And StrEndsWith(Part, "]") Then
				
				If IndexPosition > 1 Then
					PropertyPath.Add(Left(Part, IndexPosition - 1));
				EndIf;
				
				While IndexPosition > 0 Do
					
					ClosingPosition = StrFind(Part, "]", , IndexPosition);
					IndexString = Mid(Part, IndexPosition + 1, ClosingPosition - IndexPosition - 1);
					Index = Number(IndexString);
					PropertyPath.Add(Index);
					
					IndexPosition = StrFind(Part, "[", , ClosingPosition);
					
				EndDo;
				
			Else
				
				PropertyPath.Add(Part);
				
			EndIf;
			
		EndDo;
		
	Else
		
		PropertyPath.Add(Chain);
		
	EndIf;
	
	TraversedPath = New Array();
	
	For Each Part In PropertyPath Do
		
		TraversedPath.Add(Part);
		
		If TypeOf(Value) = Type("ValueStorage") Then
			//@skip-check bsl-legacy-check-dynamic-feature-access
			Value = Value.Get();
		EndIf;
		
		Try
			PropertyExists = ValueHasProperty(Value, Part);
		Except
			PropertyExists = False;
		EndTry;
		
		If PropertyExists Then
			Value = Value[Part];
		ElsIf RaiseError Then
			PropertyPathText = StrConcat(TraversedPath, ".");
			RaiseComparisonError(StrTemplate("has the property `%1`", PropertyPathText), Value, Chain);
		Else
			Return Undefined;
		EndIf;
		
	EndDo;
	
	Return PropertyPath;
	
EndFunction

Function ValueContainsProperty(Val Value, Val PropertyName)
	
	Return NormalizedPropertyPath(Value, PropertyName, False) <> Undefined;
	
EndFunction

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

Function CallMethod(TargetModule, MethodName, MethodParameters, InTransaction)
	
#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("YAxAssertions.CallMethod");
#Else
	If Not ValueIsFilled(MethodName) Then
		Raise "MethodName is not set in the context. Use the interface method `Method(MethodName)` first";
	EndIf;
	
#If Not Server Then
	If InTransaction Then
		Raise "Transactions can be used only on the server (thick client)";
	EndIf;
#EndIf
	
	Result = New Structure("ExceptionRaised, ExceptionText", False);
	
#If Server Then
	If InTransaction Then
		If TransactionActive() Then
			Raise "Using a transaction inside a transaction is not allowed when checking a method";
		EndIf;
		
		BeginTransaction(); // BSLLS:PairingBrokenTransaction-off BSLLS:BeginTransactionBeforeTryCatch-off
		OccurredError = ExecuteModuleMethod(TargetModule, MethodName, MethodParameters);
		RollbackTransaction(); // BSLLS:WrongUseOfRollbackTransactionMethod-off
	Else
		OccurredError = ExecuteModuleMethod(TargetModule, MethodName, MethodParameters);
	EndIf;
#Else
	OccurredError = ExecuteModuleMethod(TargetModule, MethodName, MethodParameters);
#EndIf
	
	If OccurredError <> Undefined Then
		Result.ExceptionText = BriefErrorDescription(OccurredError);
		Result.ExceptionRaised = True;
	EndIf;
	
	Return Result;
#EndIf
	
EndFunction

Function ExecuteModuleMethod(TargetModule, MethodName, MethodParameters)
	
	IsObjectMethodCall = TargetModule <> Undefined And TypeOf(TargetModule) <> Type("String");
	
	If IsObjectMethodCall Then
		OccurredError = YAxMethodsInternal.ExecuteObjectMethodWithErrorHandling(TargetModule, MethodName, MethodParameters);
	Else
		OccurredError = YAxMethodsInternal.ExecuteConfigurationMethodWithErrorHandling(TargetModule, MethodName, MethodParameters);
	EndIf;
	
	Return OccurredError;
	
EndFunction

#Region TypeChecks

Procedure CheckValueType(Context,
					   Value,
					   Val ExpectedType,
					   TypeDescription = "expected value",
					   IfSet = False,
					   Suffix = Undefined)
	
	If IfSet And Value = Undefined Then
		Return;
	EndIf;
	
	Matches = YAxChecksInternal.ValueTypeMatches(Value, ExpectedType);
	
	If Not Matches Then
		ErrorText = StrTemplate("Invalid type of %1 (`%2`), expected `%3`%4",
								TypeDescription,
								TypeOf(Value),
								ExpectedType,
								Suffix);
		YAxErrorRegistrationInternal.RaiseExecutionError(ErrorText, Context);
	EndIf;
	
EndProcedure

#EndRegion

Function CompareByValue(Value1, Value2)
	
	Try
		ComparisonString1 = YAxCommon.JSONString(Value1);
		ComparisonString2 = YAxCommon.JSONString(Value2);
		Return ComparisonString1 = ComparisonString2;
	Except
		Return False;
	EndTry;
	
EndFunction

Procedure SetCheckDescription(Context, CheckDescription)
	
	Context.CheckDescription = CheckDescription;
	
EndProcedure

Procedure CompareValues(Context, ExpectedValue, Reverse, MessageText)
	
	Try
		ActualValue = CheckedValue(Context);
		Result = ValuesEqual(ActualValue, ExpectedValue);
	Except
		YAxErrorRegistrationInternal.RaiseExecutionError(ErrorInfo(), Context);
	EndTry;
	
	ProcessComparisonResult(Result, MessageText, Reverse, ActualValue, ExpectedValue);
	
EndProcedure

Procedure CheckExistence(Context, Reverse)
	Try
		ActualValue = CheckedValue(Context);
		Result = ActualValue <> Null And ActualValue <> Undefined;
	Except
		YAxErrorRegistrationInternal.RaiseExecutionError(ErrorInfo(), Context);
	EndTry;
	
	ProcessComparisonResult(Result, "exists", Reverse, ActualValue, Undefined);
	
EndProcedure

Function CheckedValueLength(Context)
	
	Try
		ActualValue = CheckedValue(Context);
		ActualLength = ValueLength(ActualValue);
	Except
		YAxErrorRegistrationInternal.RaiseExecutionError(ErrorInfo(), Context);
	EndTry;
	
	If ActualLength = Undefined Then
		ErrorText = StrTemplate("The checked value type `%1` cannot be checked for length", TypeOf(ActualValue));
		YAxErrorRegistrationInternal.RaiseExecutionError(ErrorText, Context);
	EndIf;
	
	Return ActualLength;
	
EndFunction

Procedure ProcessComparisonResult(Val Result, Val MessageText, Reverse, ActualValue, ExpectedValue)
	
	If Reverse Then
		Result = Not Result;
		MessageText = "not " + MessageText;
	EndIf;
	
	If Not Result Then
		RaiseComparisonError(MessageText, ActualValue, ExpectedValue);
	EndIf;
	
EndProcedure

Procedure CheckValueFilling(Context, Value, TypeDescription)
	
	If Not ValueIsFilled(Value) Then
		ErrorText = StrTemplate("Expected %1 to be filled, but it is not", TypeDescription);
		YAxErrorRegistrationInternal.RaiseExecutionError(ErrorText, Context);
	EndIf;
EndProcedure

Procedure ObjectsEqual(TargetObject, ReferenceObject)
	
	Keys = YAxCollections.UnloadValues(ReferenceObject, "Key");
	ValueType = TypeOf(TargetObject);
	
	IsMapValue = YAxDataTypesInternal.IsMap(ValueType);
	IsStructureValue = YAxDataTypesInternal.IsStructure(ValueType);
	
	MissingPropertyValue = New UUID();
	
	If Not IsStructureValue And Not IsMapValue Then
		ObjectStructure = New Structure(StrConcat(Keys, ","));
		For Each CacheKey In Keys Do
			ObjectStructure[CacheKey] = MissingPropertyValue;
		EndDo;
		FillPropertyValues(ObjectStructure, TargetObject);
	Else
		ObjectStructure = TargetObject;
	EndIf;
	
	For Each CacheKey In Keys Do
		
		If Not IsMapValue And (Not ObjectStructure.Property(CacheKey) Or ObjectStructure[CacheKey] = MissingPropertyValue) Then
			MessageText = StrTemplate("do not contain the property '%1'", CacheKey);
			RaiseComparisonError(MessageText, ObjectStructure, ReferenceObject);
		EndIf;
		
		If Not ValuesEqual(TargetObject[CacheKey], ReferenceObject[CacheKey]) Then
			MessageText = StrTemplate("has the property '%1' equal to `%2`", CacheKey, ReferenceObject[CacheKey]);
			RaiseComparisonError(MessageText, ObjectStructure, ReferenceObject);
		EndIf;
		
	EndDo;
	
EndProcedure

Procedure ProcessCheckResult(Context, Result)
	
	If Not Result.Success Then
		
		For Each MessageTextItem In Result.Messages Do
			
			If TypeOf(MessageTextItem) = Type("Structure") Then
				YAxErrorRegistrationInternal.SetComparisonErrorData(MessageTextItem.CheckedValue, MessageTextItem.ExpectedValue);
				
				ExceptionText = StrTemplate("%1 <%2>", YAxErrorRegistrationInternal.AssertionErrorPrefix(), MessageTextItem.Message);
				Raise ExceptionText;
			Else
				YAxErrorRegistrationInternal.RaiseExecutionError(MessageTextItem, Context);
			EndIf;
			
		EndDo;
		
		Raise "A failed check result contains no messages";
		
	EndIf;
	
EndProcedure

Function ErrorMessageParameters(ActualValue, CheckDescription, CheckTargetText = "checked value")
	
	Context = CurrentContext();
	FullCheckDescription = YAxStrings.AppendString(Context.ErrorPrefix, CheckDescription, " ");
	ValuePresentation = StrTemplate("`%1`", ActualValue);
	
	Return YAxPredicatesInternalClientServer.ErrorMessageParameters(FullCheckDescription, CheckTargetText, ValuePresentation);
	
EndFunction

// Raises an assertion check error
// In doing so, saves the state in the context for further processing
//
// Parameters:
//  MessageText - String
//  ActualValue - Arbitrary
//  CheckTargetText - String - Human readable description of the checked value
Procedure RaiseAssertionError(MessageText, ActualValue, CheckTargetText = "checked value")
	
	Context = CurrentContext();
	YAxErrorRegistrationInternal.RaiseAssertionError(Context, MessageText, ActualValue, CheckTargetText);
	
EndProcedure

Procedure RaiseComparisonError(MessageText, FactValue, ExpectedValue, CheckTargetText = "checked value")
	
	Context = CurrentContext();
	YAxErrorRegistrationInternal.RaiseComparisonError(Context, MessageText, FactValue, ExpectedValue, CheckTargetText);
	
EndProcedure

#Region Predicates

Procedure CheckPredicateAssertion(Expression, ExpectedValue, CheckDescription, ComparisonParameters = Undefined)
	
	Context = CurrentContext();
	Predicate = YAxFactory.PredicateExpression(Expression, Context.CheckedObject.PropertyName, ExpectedValue);
	
	CheckPredicate(Context, Predicate, CheckDescription, ComparisonParameters);
	
EndProcedure

Procedure CheckBetweenPredicate(Expression, IntervalStart, IntervalEnd, CheckDescription)
	
	Context = CurrentContext();
	Predicate = YAxFactory.PredicateExpression(Expression, Context.CheckedObject.PropertyName, IntervalStart);
	Predicate.Insert("IntervalEnd", IntervalEnd);
	CheckPredicate(Context, Predicate, CheckDescription, Undefined);
	
EndProcedure

Procedure CheckPredicate(Context, Predicate, CheckDescription, ComparisonParameters = Undefined)
	
	FullCheckDescription = YAxStrings.AppendString(Context.ErrorPrefix, CheckDescription, " ");
	
	ErrorMessageParameters = YAxPredicatesInternalClientServer.ErrorMessageParameters(FullCheckDescription,
																							"checked value",
																							Context.CheckedObject.Presentation);
	Result = YAxPredicatesInternalClientServer.CheckPredicates(Context.CheckedObject.Value,
																	Predicate,
																	ErrorMessageParameters,
																	ComparisonParameters);
	
	ProcessPredicateCheckResult(Result);
	
EndProcedure

Procedure ProcessPredicateCheckResult(Result)
	
	If Not Result.Success Then
		
		For Each MessageTextItem In Result.Messages Do
			
			If TypeOf(MessageTextItem) = Type("Structure") Then
				YAxErrorRegistrationInternal.SetComparisonErrorData(MessageTextItem.CheckedValue, MessageTextItem.ExpectedValue);
				
				ExceptionText = StrTemplate("%1 <%2>", YAxErrorRegistrationInternal.AssertionErrorPrefix(), MessageTextItem.Message);
				Raise ExceptionText;
			Else
				YAxErrorRegistrationInternal.RaiseExecutionError(MessageTextItem);
			EndIf;
			
		EndDo;
		
		Raise "A failed check result contains no messages";
		
	EndIf;
	
EndProcedure

Procedure CheckPredicateContainment(Predicate, CheckDescription, Reverse)
	
	Context = CurrentContext();
	SetCheckDescription(Context, CheckDescription);
	ActualValue = CheckedValue(Context);
	
	ErrorMessageParameters = ErrorMessageParameters(ActualValue, CheckDescription);
	
	Success = False;
	
	For Each Element In ActualValue Do
		
		CheckResult = YAxPredicatesInternalClientServer.CheckPredicates(Element, Predicate, ErrorMessageParameters);
		If CheckResult.Success Then
			Success = True;
			Break;
		EndIf;
		
	EndDo;
	
	If Reverse Then
		Success = Not Success;
	EndIf;
	
	If Not Success Then
		MessageText = "contains an item whose value " + YAxPredicatesInternalClientServer.PredicatesPresentation(Predicate, " and ");
		
		If Reverse Then
			MessageText = "not " + MessageText;
		EndIf;
		
		RaiseAssertionError(MessageText, ActualValue);
	EndIf;
	
EndProcedure

#EndRegion

#EndRegion

