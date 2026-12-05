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

#If Server Or ThickClientOrdinaryApplication Then

#Region VariableDescription

Var CurrentObject;
Var CurrentType;
Var ObjectStack;
Var Factory;

#EndRegion

#Region Public

// Sets a property value of the XDTO object.
//
// Parameters:
//  PropertyName - String - XDTO object property name.
//  Value - Arbitrary - XDTO object property value.
//
// Returns:
//  DataProcessorObject.YAxXDTOObjectBuilder - the current builder for call chaining.
//
// Example:
//  Builder.Set("Name", "Test");
//
Function Set(PropertyName, Value) Export
	
	CurrentObject[PropertyName] = Value;
	
	Return ThisObject;
	
EndFunction

// Sets property values of the XDTO object.
//
// Parameters:
//  AttributeValues - Structure - structure where the key is the property name and the value is the property value.
//
// Returns:
//  DataProcessorObject.YAxXDTOObjectBuilder - the current builder for call chaining.
//
// Example:
//  Values = New Structure("Name, Age", "Test", 18);
//  Builder.SetAttributes(Values);
//
Function SetAttributes(AttributeValues) Export
	
	For Each AttributeValue In AttributeValues Do
		CurrentObject[AttributeValue.Key] = AttributeValue.Value;
	EndDo;
	
	Return ThisObject;
	
EndFunction

// Sets a fake value for the given XDTO object property.
//
// Fake value generation specifics:
// for primitive types a random value is generated, for object types a new XDTO object is created
// and recursively filled with fake values, and for collections a random number of items is generated
// (based on the collection type) and every item is filled with fake values.
//
// Parameters:
//  PropertyName - String - XDTO object property name.
//
// Returns:
//  DataProcessorObject.YAxXDTOObjectBuilder - the current builder for call chaining.
//
// Example:
//  Builder.Fake("Address");
//
Function Fake(PropertyName) Export
	
	PropertyInfo = Property(PropertyName);
	Value = RandomPropertyValue(PropertyInfo, 0);
	Set(PropertyName, Value);
	
	Return ThisObject;
	
EndFunction

// Sets fake values for the given XDTO object properties.
//
// For fake value generation specifics see YAxXDTOObjectBuilder.Fake
//
// Parameters:
//  PropertyNames - String, Array of String - XDTO object property names, separated by commas or given as an array.
//
// Returns:
//  DataProcessorObject.YAxXDTOObjectBuilder - the current builder for call chaining.
//
// Example:
//  Builder.FakeAttributes("Name,Surname,Age");
//  Builder.FakeAttributes(New Array().Add("Phone").Add("Email"));
//
Function FakeAttributes(PropertyNames) Export
	
	If TypeOf(PropertyNames) = Type("String") Then
		PropertyNameCollection = YAxStrings.SplitString(PropertyNames, ",");
	Else
		PropertyNameCollection = PropertyNames;
	EndIf;
	
	For Each PropertyName In PropertyNameCollection Do
		Fake(PropertyName);
	EndDo;
	
	Return ThisObject;
	
EndFunction

// Fills the required XDTO object properties with fake values.
//
// The required properties are determined from the XDTO metadata (property.Nillable = False).
// For fake value generation specifics see YAxXDTOObjectBuilder.Fake
//
// Returns:
//  DataProcessorObject.YAxXDTOObjectBuilder - the current builder for call chaining.
//
// Example:
//  Builder.FakeRequiredFields();
//
Function FakeRequiredFields() Export
	
	For Each PropertyInfo In CurrentType.Properties Do
		
		If Not PropertyInfo.Nillable And IsNotFilled(PropertyInfo, CurrentObject[PropertyInfo.Name]) Then
			SetRandomPropertyValue(CurrentObject, PropertyInfo, 0);
		EndIf;
		
	EndDo;
	
	Return ThisObject;
	
EndFunction

// Fills all unfilled XDTO object properties with fake values.
//
// For fake value generation specifics see YAxXDTOObjectBuilder.Fake
//
// Returns:
//  DataProcessorObject.YAxXDTOObjectBuilder - the current builder for call chaining.
//
// Example:
//  Builder.FakeUnfilled();
//
Function FakeUnfilled() Export
	
	For Each PropertyInfo In CurrentType.Properties Do
		
		If IsNotFilled(PropertyInfo, CurrentObject[PropertyInfo.Name]) Then
			SetRandomPropertyValue(CurrentObject, PropertyInfo, 0);
		EndIf;
		
	EndDo;
	
	Return ThisObject;
	
EndFunction

// Fills the unset object attributes with fake values, except the listed ones.
// 
// The required fields are determined from the object type.
// Fake values are generated and set for them:
// for primitive values a random value is generated, for object types a new object is created,
// and for collections a random number of random items is generated (based on the type).
// 
// Parameters:
//  ExcludedNames - String, Array of String - names of the excluded object or tabular section attributes, separated by commas or given as an array.
// 
// Returns:
//  DataProcessorObject.YAxXDTOObjectBuilder - the builder.
//
Function FakeUnfilledExcept(ExcludedNames) Export
	
	// Create a structure for case-insensitive lookup
	ExceptionStructure = New Structure;
	
	If TypeOf(ExcludedNames) = Type("String") Then
		ExcludedNameCollection = YAxStrings.SplitString(ExcludedNames, ",");
	Else
		ExcludedNameCollection = ExcludedNames;
	EndIf;
	
	// Fill the exception structure
	For Each ExcludedName In ExcludedNameCollection Do
		ExcludedName = TrimAll(ExcludedName);
		ExceptionStructure.Insert(Upper(ExcludedName), True);
	EndDo;
	
	For Each PropertyInfo In CurrentType.Properties Do
		
		If ExceptionStructure.Property(Upper(PropertyInfo.Name)) Then
			Continue;
		EndIf;
		
		If IsNotFilled(PropertyInfo, CurrentObject[PropertyInfo.Name]) Then
			SetRandomPropertyValue(CurrentObject, PropertyInfo, 0);
		EndIf;
		
	EndDo;
	
	Return ThisObject;
	
EndFunction

// Returns the root (main) constructed XDTO object.
//
// Returns:
//  XDTOObject - the constructed XDTO object.
//
// Example:
//  ObjectForTest = Builder.ObjectData();
//
Function ObjectData() Export
	
	Return ObjectStack[0];
	
EndFunction

// Adds a new XDTO object to the collection property of the current XDTO object
// and switches the builder context to the added object.
//
// Parameters:
//  PropertyName - String - name of the collection property that receives the new object.
//
// Returns:
//  DataProcessorObject.YAxXDTOObjectBuilder - the current builder for call chaining.
//                                             The builder context is switched to the added object.
//
// Example:
//  Builder
//      .AddNew("Phones") // Add a new phone to the "Phones" collection
//          .Set("Number", "123456") // Set the number of the added phone
//      .GoToOwner() // Return to the parent object
//      .AddNew("Phones") // Add one more phone
//          .Fake("Number"); // Fill the number with a fake value
//
Function AddNew(PropertyName) Export
	
	PropertyInfo = Property(PropertyName);
	
	If Not IsXDTOObjectType(PropertyInfo.Type) Then
		Raise StrTemplate("The method applies only to object properties. The attribute %1 has type %2", PropertyName, PropertyInfo.Type);
	EndIf;
	
	Collection = CurrentObject[PropertyInfo.Name];
	AddNewObjectToStack(PropertyInfo.Type);
	
	Collection.Add(CurrentObject);
	
	Return ThisObject;
	
EndFunction

// Switches the builder context to the parent XDTO object in the object stack.
// Used after the AddNew method to return to constructing the parent object.
//
// Returns:
//  DataProcessorObject.YAxXDTOObjectBuilder - the current builder for call chaining.
//                                             The builder context is switched to the parent object.
//
// Example:
//  Builder
//      .AddNew("Documents")
//          .Set("Series", "AB")
//          .Set("Number", "123456")
//      .GoToOwner() // The context is switched to the object that has the "Documents" property
//      .Set("Surname", "Ivanov");
//
Function GoToOwner() Export
	
	RemoveLastFromStack();
	
	Return ThisObject;
	
EndFunction

#EndRegion

#Region Internal

// Initializes the builder for the given XDTO object type.
// Creates the root XDTO object and puts it on the stack.
//
// Parameters:
//  ObjectTypeName - String - XDTO object type name.
//  Namespace - String - URI of the XDTO object type namespace.
//  ObjectFactory - XDTOFactory - (optional) XDTO factory used to create objects.
//                  The global XDTOFactory is used by default.
//
// Example:
//  Builder = YAxUnit.TestData().XDTOObjectBuilder("Product", "http://example.com/namespace", New XDTOFactory());
//
Procedure Initialize(ObjectTypeName, Namespace, ObjectFactory = Undefined) Export
	
	If ObjectFactory = Undefined Then
		Factory = XDTOFactory;
	Else
		Factory = ObjectFactory;
	EndIf;
	
	ObjectStack = New Array();
	
	ObjectType = Factory.Type(Namespace, ObjectTypeName);
	If ObjectType = Undefined Then
		Raise StrTemplate("Unknown type `%1`; namespace: `%2`", ObjectTypeName, Namespace);
	EndIf;
	
	AddNewObjectToStack(ObjectType);
	
EndProcedure

#EndRegion

#Region Private

Function Property(PropertyName)
	
	PropertyInfo = CurrentType.Properties.Get(PropertyName);
	
	If PropertyInfo = Undefined Then
		Message = StrTemplate("The XDTO type `%1` has no property `%2`", CurrentType.Name, PropertyName);
		Raise Message;
	EndIf;
	
	Return PropertyInfo;
	
EndFunction

Procedure AddNewObjectToStack(Type)
	
	Object = NewObject(Type);
	ObjectStack.Add(Object);
	CurrentObject = Object;
	CurrentType = Type;
	
EndProcedure

Procedure RemoveLastFromStack()
	
	LastIndex = ObjectStack.UBound();
	
	CurrentObject = ObjectStack[LastIndex - 1];
	CurrentType = CurrentObject.Type();
	
	ObjectStack.Delete(LastIndex);
	
EndProcedure

Function RandomPropertyValue(PropertyInfo, Level = 0)
	
	PropertyType = PropertyInfo.Type;

	If TypeOf(PropertyType) = Type("XDTOValueType") Then
		Return RandomPrimitiveValue(PropertyInfo);
	ElsIf Level < 3 Then
		Return RandomObjectValue(PropertyInfo, Level + 1);
	Else
		Return Undefined;
	EndIf;
	
EndFunction

Function RandomPrimitiveValue(PropertyInfo)
	
	Type = PropertyInfo.Type;
	
	If Type.Name = "string" And StrFind(Lower(PropertyInfo.Name), "uid") Then
		Return YAxUnit.TestData().UniqueString();
	ElsIf Type.Name = "string" Then
		Return YAxUnit.TestData().RandomString();
	ElsIf Type.Name = "boolean" Then
		Return YAxUnit.TestData().RandomBoolean();
	ElsIf Type.Name = "integer" Then
		Return YAxUnit.TestData().RandomNumber();
	ElsIf Type.Name = "decimal" Then
		Return YAxUnit.TestData().RandomNumber(, , 3);
	ElsIf Type.Name = "time" Then
		Return YAxUnit.TestData().RandomTime();
	ElsIf Type.Name = "date" Then
		Return BegOfDay(YAxUnit.TestData().RandomDate());
	ElsIf Type.Name = "dateTime" Then
		Return YAxUnit.TestData().RandomDate();
	ElsIf Type.BaseType.Name = "AnyRef" Or Type.BaseType.Name = "AnyDBRef" Then
		Return YAxUnit.TestData().UniqueString();
	ElsIf ValueIsFilled(Type.Facets) And Type.Facets[0].FacetType = XDTOFacetType.Enumeration Then
		Return RandomEnumerationValue(Type);
	Else
		Raise "Unsupported XDTO primitive type: " + Type;
	EndIf;
	
EndFunction

Function RandomObjectValue(PropertyInfo, Level)
	
	Package = NewObject(PropertyInfo.Type);
	FillPackageWithRandomValues(Package, Level);
	
	Return Package;
	
EndFunction

Procedure FillPackageWithRandomValues(Package, Level = 0)
	
	Type = Package.Type();
	For Each PropertyInfo In Type.Properties Do
		
		If IsNotFilled(PropertyInfo, Package[PropertyInfo.Name]) Then
			SetRandomPropertyValue(Package, PropertyInfo, Level);
		EndIf;
		
	EndDo;
	
EndProcedure

Procedure SetRandomPropertyValue(Package, PropertyInfo, Level)
	
	IsList = IsList(PropertyInfo);
	
	If IsList Then
		RandomValueList(Package[PropertyInfo.Name], PropertyInfo, Level);
	Else
		Package[PropertyInfo.Name] = RandomPropertyValue(PropertyInfo, Level);
	EndIf;
	
EndProcedure

Function IsNotFilled(PropertyInfo, Value)
	
	IsList = IsList(PropertyInfo);
	
	If IsList And Value.Count() Then
		Return Value.Count() = 0;
	Else
		Return Not ValueIsFilled(Value);
	EndIf;
	
EndFunction

Function IsList(PropertyInfo)
	
	Return PropertyInfo.UpperBound = -1 Or PropertyInfo.UpperBound > 1;
	
EndFunction

Procedure RandomValueList(List, PropertyInfo, Level)
	
	UpperBound = PropertyInfo.LowerBound + 10;
	
	If PropertyInfo.UpperBound > 0 Then
		UpperBound = Min(UpperBound, PropertyInfo.UpperBound); // For large upper bound values
	EndIf;
	
	Count = YAxUnit.TestData().RandomNumber(PropertyInfo.LowerBound, UpperBound);
	
	For Index = 0 To Count Do
		Value = RandomPropertyValue(PropertyInfo, Level);
		List.Add(Value);
	EndDo;
	
EndProcedure

Function NewObject(Type)
	
	Return Factory.Create(Type);
	
EndFunction

Function IsXDTOObjectType(PropertyType)
	
	Return TypeOf(PropertyType) = Type("XDTOObjectType");
	
EndFunction

Function RandomEnumerationValue(Type)
	
	Values = New Array();
	
	For Each Facet In Type.Facets Do
		If Facet.FacetType = XDTOFacetType.Enumeration Then
			Values.Add(Facet.Value);
		EndIf;
	EndDo;
	
	Return YAxUnit.TestData().RandomValueFromList(Values);
	
EndFunction

#EndRegion

#EndIf
