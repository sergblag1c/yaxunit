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

Procedure CallHandler(Handler, Result = Undefined, RestartHandler = False) Export
	
	If Handler = Undefined Then
		Return;
	EndIf;
	
	IsMainChainHandler = Handler.AdditionalParameters <> Undefined
		And YAxDataTypesInternal.IsStructure(TypeOf(Handler.AdditionalParameters))
		And YAxCollections.StructureValue(Handler.AdditionalParameters, "IsMainExecutionChain", False);
	If NOT RestartHandler And IsMainChainHandler Then
		YAxTestExecutionStateInternal.InitializeState(Handler, Handler.AdditionalParameters, Result);
	EndIf;
	
	ExecuteNotifyProcessing(Handler, Result);
	
EndProcedure

Procedure CallNextHandler(ExecutionParams, Result = Undefined) Export
	
	Handler = NextHandler(ExecutionParams);
	
	If Handler <> Undefined Then
		YAxLogging.Debug("Calling a test runner handler: " + Handler.ProcedureName);
		CallHandler(Handler, Result);
	EndIf;
	
EndProcedure

// Next handler.
// 
// Parameters:
//  ExecutionParams - Structure - Asynchronous processing chain description
// 
// Returns:
//  NotifyDescription
Function NextHandler(ExecutionParams) Export
	
	ExecutionParams.NextHandlerIndex = ExecutionParams.NextHandlerIndex + 1;
	If ExecutionParams.NextHandlerIndex < ExecutionParams.Chain.Count() Then
		Handler = ExecutionParams.Chain[ExecutionParams.NextHandlerIndex];
	EndIf;
	
	Return Handler;
	
EndFunction

Function CurrentHandler(ExecutionParams) Export
	
	Return ExecutionParams.Chain[ExecutionParams.NextHandlerIndex];
	
EndFunction

Procedure AddChainHandler(ExecutionParams, Module, MethodName) Export
	
	Handler = New NotifyDescription(MethodName, Module, ExecutionParams, "ErrorHandler", YAxRunnerInternalClient);
	ExecutionParams.Chain.Add(Handler);
	
EndProcedure

Function AsyncProcessingChain() Export
	
	Params = New Structure();
	Params.Insert("IsMainExecutionChain", False);
	Params.Insert("Chain", New Array());
	Params.Insert("NextHandlerIndex", -1);
	
	Return Params;
	
EndFunction

Function NewEmptyHandler(ParamsCount = 1) Export
	
	MaxAllowedParamsCount = 3;
	
	If ParamsCount >= 1 And ParamsCount <= MaxAllowedParamsCount Then
		Return New NotifyDescription("EmptyHandler" + ParamsCount, ThisObject);
	Else
		Raise StrTemplate("Empty handler with %1 parameters is not implemented", ParamsCount);
	EndIf;
	
EndFunction

// BSLLS:MissingParameterDescription-off

//@skip-check module-empty-method
//@skip-check doc-comment-parameter-section
Procedure EmptyHandler1(Param1) Export
	
EndProcedure

//@skip-check module-empty-method
//@skip-check doc-comment-parameter-section
Procedure EmptyHandler2(Param1, Param2) Export
	
EndProcedure

//@skip-check module-empty-method
//@skip-check doc-comment-parameter-section
Procedure EmptyHandler3(Param1, Param2, Param3) Export
	
EndProcedure
// BSLLS:MissingParameterDescription-on

Procedure DeferredCall(MethodName, Interval = 0.1) Export
	
	AttachIdleHandler(MethodName, Interval, True);
	
EndProcedure

#EndRegion
