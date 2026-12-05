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

// see YAxTestData.Fake
//
// Parameters:
//  ExpectedType - TypeDescription, Type - Type or type description to generate a value for
//  FillAttributes - Structure - Attributes to fill when generating a reference value
//
// Returns:
//  Arbitrary
Function Fake(ExpectedType, FillAttributes = Undefined) Export
	
	TypeDescriptionPassed = TypeOf(ExpectedType) = Type("TypeDescription");
	
	If Not TypeDescriptionPassed Then
		ValueType = ExpectedType;
	ElsIf ExpectedType.Types().Count() > 1 Then
		TypeIndex = YAxTestData.RandomPositiveNumber(ExpectedType.Types().Count());
		ValueType = ExpectedType.Types()[TypeIndex - 1];
	Else
		ValueType = ExpectedType.Types()[0];
	EndIf;
	
	Value = Undefined;
	
	If ValueType = Type("Number") Then
		
		Value = FakeNumber(ExpectedType);
		
	ElsIf ValueType = Type("String") Then
		
		Value = FakeString(ExpectedType);
		
	ElsIf ValueType = Type("Date") Then
		
		Value = FakeDate(ExpectedType);
		
	ElsIf ValueType = Type("Boolean") Then
		
		Value = YAxTestData.RandomBoolean();
		
	ElsIf ValueType = Type("UUID") Then
		
		Value = FakeUUID(ExpectedType);
		
	ElsIf YAxDataTypesInternal.IsSystemEnum(ValueType) Then
		
		Value = RandomSystemEnumValue(ValueType);
		
	Else
		
		Value = FakeInfobaseValue(ValueType, FillAttributes);
		
	EndIf;
	
	If Value = Undefined Then
		Raise StrTemplate("Generating fake values for `%1` is not supported", ExpectedType);
	EndIf;
	
	If TypeDescriptionPassed Then
		Value = ExpectedType.AdjustValue(Value);
	EndIf;
	
	Return Value;
	
EndFunction

Function FakeValues(Attributes, FillAttributes = Undefined) Export
	
#If ThinClient Then
	ServerCallRequired = False;
	
	For Each Attribute In Attributes Do
		ContainsRefType = ?(TypeOf(Attribute.Value) = Type("Type"),
							YAxDataTypesInternal.IsRefType(Attribute.Value),
							YAxDataTypesInternal.ContainsRefType(Attribute.Value));
		If ContainsRefType Then
			ServerCallRequired = True;
			Break;
		EndIf;
	EndDo;
	
	If ServerCallRequired Then
		Return YAxTestDataInternalServerCall.FakeValues(Attributes, FillAttributes);
	EndIf;
#EndIf
	
	Values = New Structure;
	
	For Each Attribute In Attributes Do
		Value = Fake(Attribute.Value, FillAttributes);
		Values.Insert(Attribute.Key, Value);
	EndDo;
	
	Return Values;
	
EndFunction

#If Not WebClient Then
	
// see YAxTestData.NewTempFileName
Function NewTempFileName(Extension = Undefined) Export
	
	//@skip-check missing-temporary-file-deletion
	Result = GetTempFileName(Extension); // BSLLS:MissingTemporaryFileDeletion-off
	AddTempFile(Result);
	Return Result;
	
EndFunction

#EndIf

Procedure AddTempFile(File) Export
	
	TempFilesBuffer().Add(File);
	
EndProcedure

Procedure AddTestRecord(Record) Export
	
#If Server Then
	If TransactionActive() And YAxExecutionSettings.InTransaction() Then
		Return;
	EndIf;
#EndIf
	If YAxExecutionSettings.DeleteTestData() Then
		TestDataBuffer().Add(Record);
	EndIf;
	
EndProcedure

Procedure DeleteTestData() Export
	
	YAxFiles.DeleteTempFiles(TempFilesBuffer());
	
	If YAxExecutionSettings.DeleteTestData() Then
		YAxTestData.Delete(TestDataBuffer(), True);
	EndIf;
	
EndProcedure

// Returns a map of search and replacement substrings
//	Returns:
//		Map of String
Function SubstringsToReplaceInPropertyNames() Export
	
	ReplaceableSubstrings = New Map;
	ReplaceableSubstrings.Insert(".", "_tchk_");
	
	Return ReplaceableSubstrings;
	
EndFunction

Function RandomNumberGenerator() Export
	
	Return YAxInternalReusable.RandomNumberGenerator();
	
EndFunction

Function CreateRecord(Manager, Data, WriteParameters, ReturnObject) Export
	
#If Server Then
	Return YAxTestDataInternalServer.CreateRecord(Manager, Data, WriteParameters, ReturnObject);
#Else
	Return YAxTestDataInternalServerCall.CreateRecord(Manager, Data, WriteParameters, ReturnObject);
#EndIf
	
EndFunction

Procedure WriteRegistrarMovements(Registrar, Data, Manager, WriteParameters) Export
	
#If Server Then
	YAxTestDataInternalServer.WriteRegistrarMovements(Registrar, Data, Manager, WriteParameters);
#Else
	YAxTestDataInternalServerCall.WriteRegistrarMovements(Registrar, Data, Manager, WriteParameters);
#EndIf
	
EndProcedure

// Creates a new object and fills it with data
//
// Parameters:
//  Manager - Arbitrary
//  Data - Structure - Object fill data
//  AdditionalProperties - Structure - Additional object properties
//  RefUUID - UUID - Unique identifier to be set as the object reference
//
// Returns:
//  Arbitrary - Created object
Function NewObject(Manager, Data, AdditionalProperties = Undefined, RefUUID = Undefined) Export
	
#If Server Then
	Return YAxTestDataInternalServer.NewObject(Manager, Data, AdditionalProperties, RefUUID);
#Else
	Return YAxTestDataInternalServerCall.NewObject(Manager, Data, AdditionalProperties, RefUUID);
#EndIf
	
EndFunction

Function FakeInfobaseValue(ValueType, FillAttributes = Undefined) Export
	
#If Server Then
	Return YAxTestDataInternalServer.FakeInfobaseValue(ValueType, FillAttributes);
#Else
	Return YAxTestDataInternalServerCall.FakeInfobaseValue(ValueType, FillAttributes);
#EndIf
	
EndFunction

Function FakeUUID(ExpectedType = Undefined) Export
	
	Return New UUID;
	
EndFunction

#EndRegion

#Region Private

#Region EventHandlers

Procedure AfterEachTest(EventDescription) Export
	
	DeleteTestData(); // Test data cleanup at the test level
	
EndProcedure

Procedure AfterTestSuite(EventDescription) Export
	
	DeleteTestData(); // Test data cleanup at the test level
	
EndProcedure

Procedure AfterAllTests(EventDescription) Export
	
	DeleteTestData(); // Test data cleanup at the test level
	
EndProcedure

// Event handler "InitializeContext"
// 
// Parameters:
//  ContextData - Structure
Procedure InitializeContext(ContextData) Export
	
	// The random number generator is created lazily in RandomNumberGenerator(). A platform
	// RandomNumberGenerator has no XDTO mapping, so it must not be stored in the context: the context
	// is transferred between the client and the server and would fail to serialize.

EndProcedure

#EndRegion

Function RandomSystemEnumValue(ValueType)
	
	Manager = YAxMethodsInternal.EvaluateSafely(YAxDataTypesInternal.SystemEnumName(ValueType));
	
	Values = New Array();
	
	For Each Value In Manager Do
		Values.Add(Value);
	EndDo;
	
	Return YAxTestData.RandomValueFromList(Values);
	
EndFunction

Function TempFilesBuffer()
	
	Return Buffer("TemporaryFiles");
	
EndFunction

Function TestDataBuffer()
	
	Return Buffer("TestData");
	
EndFunction

Function Buffer(BufferKey)
	
	CurrentContext = YAxUnit.Context().CurrentContext();
	
	If CurrentContext.Property(BufferKey) Then
		BufferData = CurrentContext[BufferKey];
	Else
		BufferData = New Array();
		CurrentContext.Insert(BufferKey, BufferData);
	EndIf;
	
	Return BufferData;
	
EndFunction

Function FakeNumber(ExpectedType)
	
	If TypeOf(ExpectedType) <> Type("TypeDescription") Then
		Return YAxTestData.RandomNumber();
	EndIf;
	
	MaxValue = 4294967295;
	If ExpectedType.NumberQualifiers.AllowedSign = AllowedSign.Nonnegative Or YAxTestData.RandomBoolean() Then
		MaxValue = ExpectedType.AdjustValue(MaxValue);
		Value = YAxTestData.RandomPositiveNumber(MaxValue, ExpectedType.NumberQualifiers.FractionDigits);
	Else
		MaxValue = ExpectedType.AdjustValue(-MaxValue);
		Value = YAxTestData.RandomNegativeNumber(MaxValue, ExpectedType.NumberQualifiers.FractionDigits);
	EndIf;
	
	Return Value;
	
EndFunction

Function FakeString(ExpectedType)
	
	If TypeOf(ExpectedType) <> Type("TypeDescription") Then
		Return YAxTestData.RandomString(YAxTestData.RandomPositiveNumber(100));
	EndIf;
	
	If ExpectedType.StringQualifiers.Length = 0 Then
		Value = YAxTestData.RandomString(YAxTestData.RandomPositiveNumber(100));
	Else
		Value = YAxTestData.RandomString(ExpectedType.StringQualifiers.Length);
	EndIf;
	
	Return Value;
	
EndFunction

Function FakeDate(ExpectedType)
	
	Interval = 315360000; // 10 years
	//@skip-check use-non-recommended-method
	Return YAxTestData.RandomDate(CurrentDate() - Interval, CurrentDate() + Interval); // BSLLS:DeprecatedCurrentDate-off
	
EndFunction

Function RandomNumberGeneratorContextName()
	
	Return "RandomGenerator";
	
EndFunction
#EndRegion
