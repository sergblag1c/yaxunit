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

/////////////////////////////////////////////////////////////////////////////////
// The predicate mechanism allows:
// 
// * Building sets of assertions and passing them to check methods
// * Predicate building methods have the same syntax as test assertions, see YAxUnit.ExpectThat
// * Checking that collection items match the assertions
/////////////////////////////////////////////////////////////////////////////////
#Region Public

// Sets the attribute name; all subsequent checks relate to it.
// 
// Parameters:
//  AttributeName - String - Attribute name
//                - Number - Collection index
//                - Arbitrary - Map key
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the "Code" attribute equals "123"
// YAxUnit.Predicate().Attribute("Code").Equal("123");
//
// // Check an array item by index
// YAxUnit.Predicate().Attribute(0).Equal("First");
Function Attribute(AttributeName) Export
	
	CurrentContext().AttributeName = AttributeName;
	Return YAxPredicates;
	
EndFunction

// Sets the property name; all subsequent checks relate to it.
// This is an alias of see Attribute
// 
// Parameters:
//  PropertyName - String - Attribute name
//               - Number - Collection index
//               - Arbitrary - Map key
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
Function Property(PropertyName) Export
	
	Return Attribute(PropertyName);
	
EndFunction

// Adds a predicate checking that the object (property) is equal to the specified value
// 
// Parameters:
//  Value - Arbitrary - Value to compare with
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check string equality
// YAxUnit.Predicate().Attribute("Description").Equal("Product");
//
// // Check number equality
// YAxUnit.Predicate().Attribute("Quantity").Equal(10);
//
// // Check date equality
// YAxUnit.Predicate().Attribute("Date").Equal(CurrentDate());
Function Equal(Value) Export
	
	AddPredicate(Expressions().Equal, Value);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking that the object (property) is not equal to the specified value
// 
// Parameters:
//  Value - Arbitrary - Value to compare with
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check string inequality
// YAxUnit.Predicate().Attribute("Description").NotEqual("Product");
//
// // Check number inequality
// YAxUnit.Predicate().Attribute("Quantity").NotEqual(0);
Function NotEqual(Value) Export
	
	AddPredicate(Expressions().NotEqual, Value);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking that the object (property) is filled
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the attribute is filled
// YAxUnit.Predicate().Attribute("Description").Filled();
//
// // Check that an array item is filled
// YAxUnit.Predicate().Attribute(0).Filled();
Function Filled() Export
	
	AddPredicate(Expressions().Filled, Undefined);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking that the object (property) is not filled
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the attribute is empty
// YAxUnit.Predicate().Attribute("Comment").NotFilled();
//
// // Check that an array item is empty
// YAxUnit.Predicate().Attribute(0).NotFilled();
Function NotFilled() Export
	
	AddPredicate(Expressions().NotFilled, Undefined);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking that the object (property) is not filled
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the attribute is empty
// YAxUnit.Predicate().Attribute("Comment").Empty();
//
// // Check that an array item is empty
// YAxUnit.Predicate().Attribute(0).Empty();
Function Empty() Export
	
	Return NotFilled();

EndFunction

// Adds a predicate checking that the object (property) value is greater than the specified one
// 
// Parameters:
//  Value - Arbitrary - Value to compare with
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the number is greater
// YAxUnit.Predicate().Attribute("Quantity").GreaterThan(0);
//
// // Check that the date is greater
// YAxUnit.Predicate().Attribute("Date").GreaterThan(DateAdd(CurrentDate(), "DAY", -1));
Function GreaterThan(Value) Export
	
	AddPredicate(Expressions().Greater, Value);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking that the object (property) value is greater than or equal to the specified one
// 
// Parameters:
//  Value - Arbitrary - Value to compare with
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the number is greater than or equal
// YAxUnit.Predicate().Attribute("Quantity").GreaterOrEqual(0);
//
// // Check that the date is greater than or equal
// YAxUnit.Predicate().Attribute("Date").GreaterOrEqual(CurrentDate());
Function GreaterOrEqual(Value) Export
	
	AddPredicate(Expressions().GreaterOrEqual, Value);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking that the object (property) value is less than the specified one
// 
// Parameters:
//  Value - Arbitrary - Value to compare with
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the number is less
// YAxUnit.Predicate().Attribute("Quantity").LessThan(100);
//
// // Check that the date is less
// YAxUnit.Predicate().Attribute("Date").LessThan(CurrentDate());
Function LessThan(Value) Export
	
	AddPredicate(Expressions().Less, Value);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking that the object (property) value is less than or equal to the specified one
// 
// Parameters:
//  Value - Arbitrary - Value to compare with
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the number is less than or equal
// YAxUnit.Predicate().Attribute("Quantity").LessOrEqual(100);
//
// // Check that the date is less than or equal
// YAxUnit.Predicate().Attribute("Date").LessOrEqual(CurrentDate());
Function LessOrEqual(Value) Export
	
	AddPredicate(Expressions().LessOrEqual, Value);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking that the object (property) value has the specified type
// 
// Parameters:
//  ValueType - Type - Type to check
//            - TypeDescription - Type description to check
//            - String - Type name to check
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check the type by name
// YAxUnit.Predicate().Attribute("Value").HasType("String");
//
// // Check the type by type
// YAxUnit.Predicate().Attribute("Date").HasType(Type("Date"));
//
// // Check the type by type description
// YAxUnit.Predicate().Attribute("Amount").HasType(New TypeDescription("Number"));
Function HasType(ValueType) Export
	
	AddPredicate(Expressions().HasType, ValueType);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking that the object (property) value has a type other than the specified one
// 
// Parameters:
//  ValueType - Type - Type to check
//            - TypeDescription - Type description to check
//            - String - Type name to check
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the value is not a string
// YAxUnit.Predicate().Attribute("Value").HasTypeOtherThan("String");
//
// // Check that the value is not a number
// YAxUnit.Predicate().Attribute("Amount").HasTypeOtherThan(Type("Number"));
Function HasTypeOtherThan(ValueType) Export
	
	AddPredicate(Expressions().NotHasType, ValueType);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking the length/size of the object (property) value for equality with the specified value
// 
// Parameters:
//  Value - Number - Expected length/size
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check the string length
// YAxUnit.Predicate().Attribute("Description").HasLength(10);
//
// // Check the array size
// YAxUnit.Predicate().Attribute("Items").HasLength(5);
//
// // Check the number of records in the table
// YAxUnit.Predicate().Attribute("Products").HasLength(100);
Function HasLength(Value) Export
	
	AddPredicate(Expressions().HasLength, Value);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking the length/size of the object (property) value for inequality with the specified value
// 
// Parameters:
//  Value - Number - Expected length/size
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the string length is not equal
// YAxUnit.Predicate().Attribute("Description").HasLengthOtherThan(0);
//
// // Check that the array size is not equal
// YAxUnit.Predicate().Attribute("Items").HasLengthOtherThan(1);
Function HasLengthOtherThan(Value) Export
	
	AddPredicate(Expressions().NotHasLength, Value);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking that the object (attribute) value contains a nested property
// 
// Parameters:
//  PropertyName - String - Property name to check
//               - Number - Collection index to check
//               - Arbitrary - Map key to check
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the structure has the property
// YAxUnit.Predicate().Attribute("Data").HasProperty("Code");
//
// // Check that the array has an item by index
// YAxUnit.Predicate().Attribute("Array").HasProperty(0);
//
// // Check that the map has a value by key
// YAxUnit.Predicate().Attribute("Map").HasProperty("Key");
Function HasProperty(PropertyName) Export
	
	AddPredicate(Expressions().HasProperty, PropertyName);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking that the object (attribute) value does not contain a nested property
// 
// Parameters:
//  PropertyName - String - Property name to check
//               - Number - Collection index to check
//               - Arbitrary - Map key to check
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the structure has no property
// YAxUnit.Predicate().Attribute("Data").DoesNotHaveProperty("Code");
//
// // Check that the array has no item
// YAxUnit.Predicate().Attribute("Array").DoesNotHaveProperty(10);
Function DoesNotHaveProperty(PropertyName) Export
	
	AddPredicate(Expressions().NotHasProperty, PropertyName);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking that the object (attribute) value contains the specified value
// 
// Parameters:
//  Value - Arbitrary - Value to search for
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the substring is present
// YAxUnit.Predicate().Attribute("Description").Contains("Product");
//
// // Check that the array contains the item
// YAxUnit.Predicate().Attribute("Items").Contains("SearchedItem");
Function Contains(Value) Export
	
	AddPredicate(Expressions().Contains, Value);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking that the object (attribute) value does not contain the specified value
// 
// Parameters:
//  Value - Arbitrary - Value to search for
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the substring is absent
// YAxUnit.Predicate().Attribute("Description").DoesNotContain("ForbiddenWord");
//
// // Check that the array does not contain the item
// YAxUnit.Predicate().Attribute("Items").DoesNotContain("UnwantedItem");
Function DoesNotContain(Value) Export
	
	AddPredicate(Expressions().NotContains, Value);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking that the string matches the specified regular expression
//
// Parameters:
//  Value - String - Regular expression to check
//
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the pattern matches
// YAxUnit.Predicate().Attribute("Code").ContainsStringByPattern("\d{6}");
//
// // Check the date format
// YAxUnit.Predicate().Attribute("DateAsString").ContainsStringByPattern("\d{2}\.\d{2}\.\d{4}");
Function ContainsStringByPattern(Value) Export
	
	AddPredicate(Expressions().ContainsStringByPattern, Value);
	Return YAxPredicates;
	
EndFunction

// Adds a predicate checking that the string does not match the specified regular expression
//
// Parameters:
//  Value - String - Regular expression to check
//
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the pattern does not match
// YAxUnit.Predicate().Attribute("Code").DoesNotContainStringByPattern("[A-Z]");
//
// // Check the date format
// YAxUnit.Predicate().Attribute("DateAsString").DoesNotContainStringByPattern("\d{2}-\d{2}-\d{4}");
Function DoesNotContainStringByPattern(Value) Export
	
	AddPredicate(Expressions().NotContainsStringByPattern, Value);
	Return YAxPredicates;
	
EndFunction

// Adds a condition that the checked value (or its property value) is in the list of values
// 
// Parameters:
//  Values - Array of Arbitrary - Values to check
//         - ValueList of Arbitrary - Values to check
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check membership in an array of values
// YAxUnit.Predicate().Attribute("Status").InList(YAxCollections.ValueToArray("New", "InProgress", "Completed"));
//
// // Check membership in a value list
// StatusList = New ValueList;
// StatusList.Add("New");
// StatusList.Add("InProgress");
// YAxUnit.Predicate().Attribute("Status").InList(StatusList);
Function InList(Values) Export
	
	AddPredicate(Expressions().InList, Values);
	Return YAxPredicates;
	
EndFunction

// Adds a condition that the checked value (or its property value) is within the specified interval.
// 
// The checked value can be on the interval boundary.
// 
// Parameters:
//  IntervalStart - Arbitrary - Left boundary of the interval. Can be of any type that allows comparing values
//  IntervalEnd - Arbitrary - Right boundary. Can be of any type that allows comparing values
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
//
// Example:
// // Check that the number is within the interval
// YAxUnit.Predicate().Attribute("Quantity").Between(0, 100);
Function Between(IntervalStart, IntervalEnd) Export
	
	Return BetweenInclusive(IntervalStart, IntervalEnd);
	
EndFunction

// Adds a condition that the checked value (or its property value) is within the specified interval.
// 
// The checked value can be on the interval boundary.
// 
// Parameters:
//  IntervalStart - Arbitrary - Left boundary of the interval. Can be of any type that allows comparing values
//  IntervalEnd - Arbitrary - Right boundary. Can be of any type that allows comparing values
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
Function BetweenInclusive(IntervalStart, IntervalEnd) Export
	
	Predicate = AddPredicate(Expressions().BetweenIncludingBounds, IntervalStart);
	Predicate.Insert("IntervalEnd", IntervalEnd);
	Return YAxPredicates;
	
EndFunction

// Adds a condition that the checked value (or its property value) is within the specified interval.
// 
// The checked value cannot be on the interval boundary.
// 
// Parameters:
//  IntervalStart - Arbitrary - Left boundary of the interval. Can be of any type that allows comparing values
//  IntervalEnd - Arbitrary - Right boundary. Can be of any type that allows comparing values
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
Function BetweenExclusive(IntervalStart, IntervalEnd) Export
	
	Predicate = AddPredicate(Expressions().BetweenExcludingBounds, IntervalStart);
	Predicate.Insert("IntervalEnd", IntervalEnd);
	Return YAxPredicates;
	
EndFunction

// Adds a condition that the checked value (or its property value) is within the specified interval.
// 
// The checked value can be on the start boundary of the interval.
// 
// Parameters:
//  IntervalStart - Arbitrary - Left boundary of the interval. Can be of any type that allows comparing values
//  IntervalEnd - Arbitrary - Right boundary. Can be of any type that allows comparing values
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
Function BetweenIncludingStart(IntervalStart, IntervalEnd) Export
	
	Predicate = AddPredicate(Expressions().BetweenIncludingStart, IntervalStart);
	Predicate.Insert("IntervalEnd", IntervalEnd);
	Return YAxPredicates;
	
EndFunction

// Adds a condition that the checked value (or its property value) is within the specified interval.
// 
// The checked value can be on the end boundary of the interval.
// 
// Parameters:
//  IntervalStart - Arbitrary - Left boundary of the interval. Can be of any type that allows comparing values
//  IntervalEnd - Arbitrary - Right boundary. Can be of any type that allows comparing values
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
Function BetweenIncludingEnd(IntervalStart, IntervalEnd) Export
	
	Predicate = AddPredicate(Expressions().BetweenIncludingEnd, IntervalStart);
	Predicate.Insert("IntervalEnd", IntervalEnd);
	Return YAxPredicates;
	
EndFunction

// Returns the set of built assertions.
// 
// It is recommended to use this method when a deferred predicate check is planned. For example, you want to build two predicate sets
// and check them depending on a condition.
// 
// The method copies the configured assertion set into an array and returns it, so the state is preserved and can be passed on.
//  
// Returns:
//  Array of see YAxFactory.PredicateExpression - Set of predicates
Function Get() Export
	
	Return YAxCollections.CopyArray(CurrentContext().Predicates);
	
EndFunction

// Returns the enumeration structure with predicate expression types
// 
// Returns:
//  FixedStructure - Expressions
Function Expressions() Export
	
	Expressions = New Structure;
	Expressions.Insert("Equal", "Equal");
	Expressions.Insert("NotEqual", "NotEqual");
	Expressions.Insert("Filled", "Filled");
	Expressions.Insert("NotFilled", "NotFilled");
	Expressions.Insert("Greater", "Greater");
	Expressions.Insert("GreaterOrEqual", "GreaterOrEqual");
	Expressions.Insert("Less", "Less");
	Expressions.Insert("LessOrEqual", "LessOrEqual");
	Expressions.Insert("HasType", "HasType");
	Expressions.Insert("NotHasType", "NotHasType");
	Expressions.Insert("HasLength", "HasLength");
	Expressions.Insert("NotHasLength", "NotHasLength");
	Expressions.Insert("HasProperty", "HasProperty");
	Expressions.Insert("NotHasProperty", "NotHasProperty");
	Expressions.Insert("Contains", "Contains");
	Expressions.Insert("NotContains", "NotContains");
	Expressions.Insert("ContainsStringByPattern", "ContainsStringByPattern");
	Expressions.Insert("NotContainsStringByPattern", "NotContainsStringByPattern");
	Expressions.Insert("InList", "InList");
	Expressions.Insert("BetweenIncludingBounds", "BetweenIncludingBounds");
	Expressions.Insert("BetweenExcludingBounds", "BetweenExcludingBounds");
	Expressions.Insert("BetweenIncludingStart", "BetweenIncludingStart");
	Expressions.Insert("BetweenIncludingEnd", "BetweenIncludingEnd");
	
	//@skip-check constructor-function-return-section
	Return New FixedStructure(Expressions);
	
EndFunction

#EndRegion

#Region Private

// Initializes the predicate builder
// Parameters:
//  Conditions - Structure, Map of Arbitrary - Set of conditions the predicate is initialized with
//               Key - String - Attribute name
//               Value - Arbitrary - Value the attribute must be equal to
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates.
Function Initialize(Conditions = Undefined) Export
	
	If TypeOf(Conditions) = Type("Array") Then
		Return InitializeFromArray(Conditions);
	ElsIf TypeOf(Conditions) = Type("CommonModule") And Conditions = YAxPredicates Then
		Return InitializeFromPredicate(Conditions);
	Else
		YAxContextInternal.SetContextValue(ContextKey(), NewContext());
		
		If ValueIsFilled(Conditions) Then
			For Each Element In Conditions Do
				Attribute(Element.Key).Equal(Element.Value);
			EndDo;
		EndIf;
		
		Return YAxPredicates;
	EndIf;
	
EndFunction

// Initializes the predicate from an array of expressions
//
// Parameters:
//  Predicates - Array of see YAxFactory.PredicateExpression - Set of predicates
//
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates
Function InitializeFromArray(Predicates)
	
	Context = NewContext();
	
	For Each Predicate In Predicates Do
		Context.Predicates.Add(Predicate);
	EndDo;
	
	YAxContextInternal.SetContextValue(ContextKey(), Context);
	
	Return YAxPredicates;
	
EndFunction

// Initializes the predicate from an existing predicate
//
// Parameters:
//  Predicate - CommonModule.YAxPredicates - Predicate setup module, see YAxUnit.Predicate
//
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates
Function InitializeFromPredicate(Predicate)
	
	Context = NewContext();
	PredicateContext = CurrentContext();
	
	For Each PredicateFromContext In PredicateContext.Predicates Do
		Context.Predicates.Add(PredicateFromContext);
	EndDo;
	
	YAxContextInternal.SetContextValue(ContextKey(), Context);
	
	Return YAxPredicates;
	
EndFunction

// Context.
// 
// Returns:
//  see NewContext
Function CurrentContext()
	
	//@skip-check constructor-function-return-section
	Return YAxContextInternal.ContextValue(ContextKey());
	
EndFunction

Function ContextKey()
	
	Return "Predicates";
	
EndFunction

// New context.
// 
// Returns:
//  Structure - New context:
// * Predicates - Array of see YAxFactory.PredicateExpression - Registered predicates
// * AttributeName - Undefined, String - Name of the checked attribute
Function NewContext()
	
	Description = New Structure();
	Description.Insert("Predicates", New Array());
	Description.Insert("AttributeName", Undefined);
	
	Return Description;
	
EndFunction

Function AddPredicate(ComparisonKind, Value)
	
	Context = CurrentContext();
	
	Predicate = YAxFactory.PredicateExpression(ComparisonKind, Context.AttributeName, Value);
	Context.Predicates.Add(Predicate);
	
	Return Predicate;
	
EndFunction

#EndRegion
