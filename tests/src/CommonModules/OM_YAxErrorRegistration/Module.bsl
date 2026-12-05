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
		.AddTest("AddErrorExplanation")
		.AddTest("ExecutionLogOutput")
		.AddTest("IsSkipError")
		.AddTest("SkipReason");
	
EndProcedure

Procedure AddErrorExplanation() Export
	
	YAxErrorRegistration.AddErrorExplanation("Explanation");
	
	Error = ExecutionError();
	YAxUnit.ExpectThat(Error)
		.Filled()
		.Property("Message")
			.Filled()
			.Contains("Explanation");
	
EndProcedure

Procedure ExecutionLogOutput() Export
	
	YAxUnit.AddMessage("Message 1");
	YAxUnit.AddMessage("Message 2");
	YAxUnit.AddWarning("Warning 1");
	
	Error = ExecutionError();
	
	YAxUnit.ExpectThat(Error)
		.Filled()
		.Property("Log")
			.Filled()
			.HasLength(3)
			.Contains("[INF] Message 1")
			.Contains("[INF] Message 2")
			.Contains("[WRN] Warning 1");
	
EndProcedure

// Test of the skip error classification (issue #709).
// Checks the IsSkipError predicate: an error produced by YAxUnit.Skip is recognized as a skip,
// while errors of other types and an empty value are not.
Procedure IsSkipError() Export
	
	YAxUnit.ExpectThat(YAxErrorRegistrationInternal.IsSkipError(TestSkipError("Skip reason")))
		.Equal(True);
	YAxUnit.ExpectThat(YAxErrorRegistrationInternal.IsSkipError(CaughtExecutionError()))
		.Equal(False);
	YAxUnit.ExpectThat(YAxErrorRegistrationInternal.IsSkipError(AssertionError()))
		.Equal(False);
	YAxUnit.ExpectThat(YAxErrorRegistrationInternal.IsSkipError(Undefined))
		.Equal(False);
	
EndProcedure

// Test of the skip reason extraction (issue #709).
// Checks that SkipReason returns the reason text without the [Skip] prefix and without wrapping.
Procedure SkipReason() Export
	
	Reason = YAxErrorRegistrationInternal.SkipReason(TestSkipError("Skip reason"));
	
	YAxUnit.ExpectThat(Reason)
		.Equal("Skip reason");
	
EndProcedure

#EndRegion

#Region Private

Function ErrorContextName()
	
	Return "ErrorData";
	
EndFunction

// Builds a test skip error - the same as calling YAxUnit.Skip inside an event handler.
Function TestSkipError(Reason)
	
	Try
		YAxErrorRegistrationInternal.Skip(Reason);
	Except
		Return ErrorInfo();
	EndTry;
	
	Return Undefined;
	
EndFunction

// Builds an ordinary execution error (not a skip).
Function CaughtExecutionError()
	
	Try
		Raise "Execution error text";
	Except
		Return ErrorInfo();
	EndTry;
	
EndFunction

// Builds an assertion error (with the [Failed] prefix).
Function AssertionError()
	
	Try
		YAxUnit.ExpectThat(1).Equal(2);
	Except
		Return ErrorInfo();
	EndTry;
	
	Return Undefined;
	
EndFunction

Function ExecutionError()
	
	Try
		//@skip-check module-unused-local-variable
		Result = 1 / 0;
	Except
		Error = ErrorInfo();
	EndTry;
	
	Test = New Structure("Errors, FullMethodName", New Array(), "Test");
	YAxErrorRegistrationInternal.RegisterTestExecutionError(Test, Error);
	Return Test.Errors[0];
	
EndFunction

#EndRegion
