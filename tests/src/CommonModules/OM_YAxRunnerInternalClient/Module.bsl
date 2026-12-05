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
		.AddTest("SaveReturnCodeHandler")
		.AddTest("LoadExternalDataProcessorTestsHandler");
		
EndProcedure

Procedure BeforeEachTest() Export
	
	YAxTestContext.SetValue("SavedState", YAxCurrentTestExecutionState);
	
EndProcedure

Procedure AfterEachTest() Export
	
	YAxCurrentTestExecutionState = YAxTestContext.Value("SavedState");
	
EndProcedure

Procedure SaveReturnCodeHandler() Export
	
	ResultFile = YAxUnit.TestData().NewTempFileName("txt");
	
	AdditionalParams = AdditionalTestingParams(ResultFile, ErrorArray());
	YAxRunnerInternalClient.SaveReturnCodeHandler(Undefined, AdditionalParams);
	
	CheckExecutionResult(ResultFile, "0");
	
	AdditionalParams = AdditionalTestingParams(ResultFile, ErrorArray(True));
	YAxRunnerInternalClient.SaveReturnCodeHandler(Undefined, AdditionalParams);
	
	CheckExecutionResult(ResultFile, "1");
EndProcedure

Procedure LoadExternalDataProcessorTestsHandler() Export
	
	ExecutionParams = ExecutionParams();
	ExecutionParams.Insert("ExternalDataProcessorName", "");
	ExecutionParams.Insert("MethodNames", Undefined);
	ExecutionParams.Insert("ModuleDescription", YAxRunnerInternalClient.TemporaryModuleDescription());
	ExecutionParams.ModuleDescription.Text =
	"Procedure ExecutableScenarios() Export
	|
	|	YAxTests
	|		.AddTest(""TestPassed"")
	|		.AddTest(""TestFailed"")
	|		.AddTest(""TestBroken"")
	|	;
	|
	|EndProcedure
	|
	|Procedure TestPassed() Export
	|	YAxUnit.ExpectThat(1).Equal(1);
	|EndProcedure
	|
	|Procedure TestFailed() Export
	|	YAxUnit.ExpectThat(1).Equal(2);
	|EndProcedure
	|
	|Procedure TestBroken() Export
	|	YAxUnit.ExpectThat(1).MissingMethod(2);
	|EndProcedure
	|";
	
	ExecutionParams.ModuleDescription.ManagedClient = True;
	ExecutionParams.ModuleDescription.OrdinaryClient = True;
	ExecutionParams.ModuleDescription.Server = True;
	
	AddChainHandler(ExecutionParams, "CreateExternalDataProcessorHandler");
	AddChainHandler(ExecutionParams, "LoadExternalDataProcessorTestsHandler");
	ExecutionParams.Chain.Add(YAxAsyncProcessingInternalClient.NewEmptyHandler(2));
	
	YAxAsyncProcessingInternalClient.CallNextHandler(ExecutionParams);
	
EndProcedure

#EndRegion

#Region Private

Function ExecutionParams()
	
	ExecutionParams = YAxRunnerInternalClient.ExecutionParams();
	ExecutionParams.IsMainExecutionChain = False;
	ExecutionParams.LaunchArguments = "";
	ExecutionParams.ExecutableTestModules = New Array;
	
	ExecutionParams.LaunchParameters = New Structure;
	ExecutionParams.TestResults = New Array;
	
	Return ExecutionParams;
	
EndFunction

Function AdditionalTestingParams(ResultFileName, ErrorArray)
	
	Tests = Tests(ErrorArray);
	TestSets = TestSets(Tests);
	ResultDescription = TestingResultDescription(TestSets);
	
	AdditionalParams = ExecutionParams();
	AdditionalParams.Chain.Add(YAxAsyncProcessingInternalClient.NewEmptyHandler(2));
	
	AdditionalParams.LaunchParameters.Insert("exitCode", ResultFileName);
	AdditionalParams.TestResults.Add(ResultDescription);
	
	Return AdditionalParams;
	
EndFunction

Function ErrorArray(AddFailedTest = False)
	Errors = New Array;
	ErrorDescription = YAxFactoryInternal.OccurredErrorDescription("Method skipped");
	ErrorDescription.ErrorType = YAxFactoryInternal.ErrorTypes().Skipped;
	Errors.Add(ErrorDescription);
	
	If AddFailedTest Then
		ErrorDescription = YAxFactoryInternal.OccurredErrorDescription("Execution error");
		ErrorDescription.ErrorType = YAxFactoryInternal.ErrorTypes().ExecutionError;
		Errors.Add(ErrorDescription);
	EndIf;
	
	Return Errors;
EndFunction

Function Tests(ErrorArray)
	Tests = New Array;
	Tests.Add(New Structure("Errors", ErrorArray));
	
	Return Tests;
EndFunction

Function TestSets(Tests)
	TestSets = New Array;
	TestSets.Add(New Structure("Tests, Errors", Tests, New Array));
	
	Return TestSets;
EndFunction

Function TestingResultDescription(TestSets)
	
	ResultDescription = New Structure;
	ResultDescription.Insert("Metadata", Undefined);
	ResultDescription.Insert("TestSets", TestSets);
	ResultDescription.Insert("Errors", New Array);
	ResultDescription.Insert("ExecutionSettings", Undefined);
	
	Return ResultDescription;
	
EndFunction

Procedure CheckExecutionResult(ResultFileName, ExpectedResult)
	ExecutionResult = TrimAll(YAxFiles.TextFileData(ResultFileName));
	YAxUnit.ExpectThat(ExecutionResult)
		.HasType("String")
		.Equal(ExpectedResult);
EndProcedure

Procedure AddChainHandler(ExecutionParams, MethodName)
	
	Handler = New NotifyDescription(MethodName, YAxRunnerInternalClient, ExecutionParams, "ErrorHandler", YAxRunnerInternalClient);
	ExecutionParams.Chain.Add(Handler);
	
EndProcedure

#EndRegion
