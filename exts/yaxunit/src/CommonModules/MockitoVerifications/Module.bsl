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

// See Mockito.Verify
// 
// Parameters:
//  MockedObject - Arbitrary - Object under test
//  Description - String - Verification description
// 
// Returns:
//  CommonModule.MockitoVerifications - see MockitoVerifications
Function Verify(MockedObject, Description = Undefined) Export
	
	SetVerificationParameters(MockedObject, Description);
	Return MockitoVerifications;
	
EndFunction

// Starts an assertion for checking the number of method calls.
// 
// Sets the method call search parameters.
// Parameters:
//  MethodName - String - Name of the method of the object under test
//             - Arbitrary - Call of the method of the object under test
//  CallParameters - Array of Arbitrary - Parameters of the method call of the object under test, required when the method name is specified
// Returns:
//  CommonModule.MockitoVerifications - see MockitoVerifications
Function CallCount(MethodName = Undefined, CallParameters = Undefined) Export
	
	PositionOnMethod(MethodName, CallParameters);
	
	Return MockitoVerifications;
	
EndFunction

// Returns information about method calls.
// 
// Parameters:
//  MethodName - String - Name of the method of the object under test
//             - Arbitrary - Call of the method of the object under test
//  CallParameters - Array of Arbitrary - Parameters of the method call of the object under test, required when the method name is specified
// Returns:
//  Array of Structure - Method calls (see MockitoInternal.MethodCallStructure)
Function Calls(MethodName = Undefined, CallParameters = Undefined) Export
	
	PositionOnMethod(MethodName, CallParameters);
	
	Return CallStatistics();
	
EndFunction

//  Checks method calls (see CallCount). 
//  Their number must be equal to the passed value, otherwise an exception is raised.
//  
// Parameters:
//  Count - Number - Expected number of calls
//  Description - String - Check description, needed to identify a failed check
// 
// Returns:
//  CommonModule.MockitoVerifications - see MockitoVerifications
Function Equal(Count, Val Description = Undefined) Export
	
	Settings = VerificationParameters();
	
	Statistics = CallStatistics();
	YAxAssertions
		.What(Statistics, Settings.Description)
		.HavingPresentation(CheckedObjectDescription())
		.HasLength(Count, Description);
	
	Return MockitoVerifications;
	
EndFunction

// Checks method calls (see CallCount).
// Their number must be greater than the passed value, otherwise an exception is raised.
// Parameters:
//  Count - Number
//  Description - String - Check description, needed to identify a failed check
// 
// Returns:
//  CommonModule.MockitoVerifications - see MockitoVerifications
Function Greater(Count, Val Description = Undefined) Export
	
	Statistics = CallStatistics();
	YAxAssertions
		.What(Statistics, Description)
		.HavingPresentation(CheckedObjectDescription())
		.HasLengthGreaterThan(Count);
	
	Return MockitoVerifications;
	
EndFunction

// Checks method calls (see CallCount). 
// Their number must be less than the passed value, otherwise an exception is raised.
// Parameters:
//  Count - Number
//  Description - String - Check description, needed to identify a failed check
// 
// Returns:
//  CommonModule.MockitoVerifications - see MockitoVerifications
Function Less(Count, Val Description = Undefined) Export
	
	Statistics = CallStatistics();
	YAxAssertions
		.What(Statistics, Description)
		.HavingPresentation(CheckedObjectDescription())
		.HasLengthLessThan(Count);
	
	Return MockitoVerifications;
	
EndFunction

// Checks that there are method calls (see CallCount) matching the condition.
// Parameters:
//  Description - String - Check description, needed to identify a failed check
// 
// Returns:
//  CommonModule.MockitoVerifications - see MockitoVerifications
Function Filled(Val Description = Undefined) Export
	
	Statistics = CallStatistics(True);
	YAxAssertions
		.What(Statistics, Description)
		.HavingPresentation(CheckedObjectDescription())
		.Filled();
	
	Return MockitoVerifications;
	
EndFunction

// Checks that there are no method calls (see CallCount) matching the condition.
// Parameters:
//  Description - String - Check description, needed to identify a failed check
// 
// Returns:
//  CommonModule.MockitoVerifications - see MockitoVerifications
Function Empty(Val Description = Undefined) Export
	
	Statistics = CallStatistics(True);
	YAxAssertions
		.What(Statistics, Description)
		.HavingPresentation(CheckedObjectDescription())
		.NotFilled();
	
	Return MockitoVerifications;
	
EndFunction

#EndRegion

#Region Private

#Region Parameters

// Verification parameters.
// 
// Returns:
//  Structure:
//  * VerifiableObject - Arbitrary
//  * MethodCallStructure - see MockitoInternal.MethodCallStructure
//  * Description - String
Function VerificationParameters()
	
	//@skip-check constructor-function-return-section
	Return MockitoInternal.Settings().VerificationParameters;
	
EndFunction

Procedure SetVerificationParameters(MockedObject, Description)
	
	VerificationSettings = New Structure("VerifiableObject, Description, MethodCallStructure", MockedObject, Description);
	MockitoInternal.Settings().VerificationParameters = VerificationSettings;
	
EndProcedure

#EndRegion

Function CallStatistics(First = False)
	
	Parameters = VerificationParameters();
	MethodCallStructure = Parameters.MethodCallStructure;
	
	MethodCalls = MockitoInternal.CallStatistics(MethodCallStructure.Object, MethodCallStructure.MethodName);
	
	If MethodCalls = Undefined Then
		Return New Array();
	EndIf;
	
	If Not ValueIsFilled(MethodCallStructure.Parameters) Then
		Return MethodCalls;
	EndIf;
		
	VerificationConditions = MockitoInternal.ConditionsFromParameters(MethodCallStructure.Parameters);
	Result = New Array();
		
	For Each MethodCall In MethodCalls Do
			
		If MethodCall.Parameters.Count() < MethodCallStructure.Parameters.Count() Then
			Raise "The method signature has fewer parameters";
		EndIf;
			
		ConditionsCount = VerificationConditions.Count();
		Success = True;
			
		For Index = 0 To ConditionsCount - 1 Do
				
			Parameter = MethodCall.Parameters[Index];
			Condition = VerificationConditions[Index];
				
			Success = MockitoInternal.CheckParameter(Parameter, Condition);
				
			If Not Success Then
				Break;
			EndIf;
				
		EndDo;
			
		If Success Then
			Result.Add(MethodCall);
			If First Then
				Break;
			EndIf;
		EndIf;
			
	EndDo;
		
	Return Result;
	
EndFunction

Function CheckedObjectDescription()
	
	MethodCallStructure = VerificationParameters().MethodCallStructure;
	MockedObject = MethodCallStructure.Object;
	TypePresentation = YAxDataTypesInternal.TypePresentation(TypeOf(MockedObject));
	Return StrTemplate(" - calls of method `%1(%2).%3`,", MockedObject, TypePresentation, MethodCallStructure.MethodName);
	
EndFunction

Procedure PositionOnMethod(MethodName = Undefined, CallParameters = Undefined)
	
	Parameters = VerificationParameters();
	
	If MockitoInternal.IsMethodCallStructure(MethodName) Then
		MethodCallStructure = MethodName;
	Else
		Conditions = MockitoInternal.ConditionsFromParameters(CallParameters);
		MethodCallStructure = MockitoInternal.MethodCallStructure(Parameters.VerifiableObject, MethodName, Conditions);
	EndIf;
	
	If MethodCallStructure.Object <> Parameters.VerifiableObject Then
		Raise "Another verification object is set";
	EndIf;
	
	Parameters.MethodCallStructure = MethodCallStructure;
	
EndProcedure

#EndRegion
