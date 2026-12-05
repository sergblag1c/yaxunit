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

// Returns the current test execution state.
//
// Returns:
//  Structure - Current test execution state
//
Function CurrentState() Export
	
	//@skip-check undefined-variable
	Return YAxCurrentTestExecutionState;
	
EndFunction

// Sets the stage state value under the specified key.
//
// Parameters:
//  Key - String - State value identifier
//  Value - Arbitrary - Value to store in the state
//
Procedure SetStageStateValue(Key, Value) Export
	
	State = CurrentState();
	If State = Undefined Then
		Raise "Test execution state is not initialized";
	Else
		State.State.Insert(Key, Value);
	EndIf;
	
EndProcedure

// Deletes the stage state value under the specified key.
//
// Parameters:
//  Key - String - State value identifier to delete
//
Procedure DeleteStageStateValue(Key) Export
	
	State = CurrentState();
	If State = Undefined Then
		Raise "Test execution state is not initialized";
	Else
		State.State.Delete(Key);
	EndIf;
	
EndProcedure

// Returns the stage state value by the attribute name.
//
// Parameters:
//  AttributeName - String - Attribute name to get the value for
//  DefaultValue - Arbitrary - Value returned when the attribute is not found
//
// Returns:
//  Arbitrary - Attribute value or the default value
//
Function StageStateValue(AttributeName, DefaultValue = Undefined) Export
	
	State = CurrentState();
	If State = Undefined Then
		Raise "Test execution state is not initialized";
	Else
		Return YAxCollections.StructureValue(State.State, AttributeName, DefaultValue);
	EndIf;
	
EndFunction

// Returns the last stage error and clears it from the state.
//
// Returns:
//  ErrorInfo - Error information or Undefined if there are no errors
//
Function LastStageError() Export
	
	If YAxCurrentTestExecutionState <> Undefined Then
		Error = YAxCurrentTestExecutionState.Error;
		YAxCurrentTestExecutionState.Error = Undefined;
	Else
		Error = Undefined;
	EndIf;
	
	Return Error;
	
EndFunction

// Checks whether a loop is detected during execution.
//
// Returns:
//  Boolean - True if a loop is detected, otherwise False
//
Function IsLooping() Export
	
	LoopCriterion = 100;
	
	State = CurrentState();
	State.LoopCounter = State.LoopCounter + 1;
	
	Return State.LoopCounter >= LoopCriterion;
	
EndFunction

// Initializes the test execution state.
//
// Parameters:
//  Handler - NotifyDescription - Stage launch handler
//  ExecutionParams - Structure - Stage execution parameters
//  Result - Arbitrary - Object to store results in
//
Procedure InitializeState(Handler, ExecutionParams, Result) Export
	
	TestExecutionState = NewTestExecutionState();
	TestExecutionState.Handler = Handler;
	TestExecutionState.ExecutionParameters = ExecutionParams;
	TestExecutionState.Result = Result;
	
	YAxCurrentTestExecutionState = TestExecutionState;
	
EndProcedure

// Resets the current test execution state.
//
Procedure ResetState() Export
	
	YAxCurrentTestExecutionState = Undefined; // BSLLS:UnusedLocalVariable-off
	
EndProcedure

#EndRegion

#Region Private

// New test execution state.
//
// Returns:
//  Structure - New test execution state:
// * Handler - NotifyDescription, Undefined - Stage launch handler
// * ExecutionParameters - Structure, Undefined - Stage execution parameters
// * Result - Arbitrary, Undefined - Object to store results in
// * State - Structure - Stage state values
// * LoopCounter - Number - Loop detection counter
// * Error - ErrorInfo, Undefined - Last stage error
//
Function NewTestExecutionState()
	
	State = New Structure;
	State.Insert("Handler", Undefined);
	State.Insert("ExecutionParameters", Undefined);
	State.Insert("Result", Undefined);
	State.Insert("State", New Structure);
	State.Insert("LoopCounter", 0);
	State.Insert("Error", Undefined);
	
	Return State;
	
EndFunction

#EndRegion
