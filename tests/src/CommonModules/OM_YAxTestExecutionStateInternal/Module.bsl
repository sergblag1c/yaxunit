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
//	YAxTests.Tag("state")
//		.AddTest("InitializeState")
//		.AddTest("SetStateValue")
//		.AddTest("DeleteStateValue")
//		.AddTest("GetStateValue")
//		.AddTest("LastStageError")
//		.AddTest("IsLooping")
//		.AddTest("ResetState");
EndProcedure

Procedure BeforeTest() Export
	
	YAxTestContext.SetValue("SavedState", YAxCurrentTestExecutionState);
	
EndProcedure

Procedure AfterTest() Export
	
		YAxCurrentTestExecutionState = YAxTestContext.Value("SavedState");
	
EndProcedure

Procedure InitializeState() Export
	Handler = New Structure;
	ExecutionParams = New Structure;
	Result = New Structure;
	
	YAxTestExecutionStateInternal.InitializeState(Handler, ExecutionParams, Result);
	
	CurrentState = YAxTestExecutionStateInternal.CurrentState();
	YAxUnit.ExpectThat(CurrentState, "State is not initialized")
		.NotEqual(Undefined)
		.Property("Handler").Equal(Handler)
		.Property("ExecutionParameters").Equal(ExecutionParams)
		.Property("Result").Equal(Result);
EndProcedure

Procedure SetStateValue() Export
	YAxTestExecutionStateInternal.InitializeState(New Structure, New Structure, New Structure);
	ContextKey = "TestKey";
	ContextValue = "TestValue";
	
	YAxTestExecutionStateInternal.SetStageStateValue(ContextKey, ContextValue);
	
	ReceivedValue = YAxTestExecutionStateInternal.StageStateValue(ContextKey);
	YAxUnit.ExpectThat(ReceivedValue, "The value is not set")
		.Equal(ContextValue);
EndProcedure

Procedure DeleteStateValue() Export
	YAxTestExecutionStateInternal.InitializeState(New Structure, New Structure, New Structure);
	ContextKey = "TestKey";
	ContextValue = "TestValue";
	YAxTestExecutionStateInternal.SetStageStateValue(ContextKey, ContextValue);
	
	YAxTestExecutionStateInternal.DeleteStageStateValue(ContextKey);
	
	ReceivedValue = YAxTestExecutionStateInternal.StageStateValue(ContextKey);
	YAxUnit.ExpectThat(ReceivedValue, "The value is not deleted")
		.Equal(Undefined);
EndProcedure

Procedure GetStateValue() Export
	YAxTestExecutionStateInternal.InitializeState(New Structure, New Structure, New Structure);
	ContextKey = "TestKey";
	ContextValue = "TestValue";
	DefaultValue = "DefaultValue";
	YAxTestExecutionStateInternal.SetStageStateValue(ContextKey, ContextValue);
	
	ReceivedValue = YAxTestExecutionStateInternal.StageStateValue(ContextKey, DefaultValue);
	ReceivedDefaultValue = YAxTestExecutionStateInternal.StageStateValue("MissingKey", DefaultValue);
	
	YAxUnit.ExpectThat(ReceivedValue, "Incorrect value")
		.Equal(ContextValue);
	YAxUnit.ExpectThat(ReceivedDefaultValue, "Incorrect default value")
		.Equal(DefaultValue);
EndProcedure

Procedure LastStageError() Export
	YAxTestExecutionStateInternal.InitializeState(New Structure, New Structure, New Structure);
	Error = New Structure("Message", "Test error");
	YAxCurrentTestExecutionState.Error = Error;
	
	ReceivedError = YAxTestExecutionStateInternal.LastStageError();
	
	YAxUnit.ExpectThat(ReceivedError, "Incorrect error")
		.Equal(Error);
	YAxUnit.ExpectThat(YAxTestExecutionStateInternal.LastStageError(), "The error is not cleared")
		.Equal(Undefined);
EndProcedure

Procedure IsLooping() Export
	YAxTestExecutionStateInternal.InitializeState(New Structure, New Structure, New Structure);
	
	For Counter = 1 To 100 Do
		Result = YAxTestExecutionStateInternal.IsLooping();
	EndDo;
	
	YAxUnit.ExpectThat(Result, "Looping is not detected")
		.IsTrue();
EndProcedure

Procedure ResetState() Export
	YAxTestExecutionStateInternal.InitializeState(New Structure, New Structure, New Structure);
	
	YAxTestExecutionStateInternal.ResetState();
	
	CurrentState = YAxTestExecutionStateInternal.CurrentState();
	YAxUnit.ExpectThat(CurrentState, "State is not reset")
		.Equal(Undefined);
EndProcedure

#EndRegion
