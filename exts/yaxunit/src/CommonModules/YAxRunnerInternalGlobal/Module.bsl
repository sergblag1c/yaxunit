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

// NOTE ON PROCEDURE NAMES.
// This is a GLOBAL common module (`<global>true</global>`), and its procedures are dispatched by a bare
// name from the global context: `YAxAsyncProcessingInternalClient.DeferredCall("YAxWebSocketPolling")`
// and the two deferred test-execution handlers below. No static check validates such a name — renaming a
// procedure here requires updating every string literal that calls it in the same step.

#Region Internal

Procedure YAxWebSocketPolling() Export
	
	YAxExternalTestRunInternalClient.PollVKWebSocketMessages();
	
EndProcedure

Procedure YAxDeferredRunTestExecutionHandler() Export
	
	CurrentState = YAxTestExecutionStateInternal.CurrentState();
	Handler = CurrentState.Handler;
	YAxAsyncProcessingInternalClient.CallHandler(Handler, CurrentState.Result);
	
EndProcedure

Procedure YAxDeferredRunNextTestExecutionHandler() Export
	
	CurrentState = YAxTestExecutionStateInternal.CurrentState();
	YAxAsyncProcessingInternalClient.CallNextHandler(CurrentState.ExecutionParameters);
	
EndProcedure

Procedure YAxRecoverAfterGlobalError() Export
	
	CurrentState = YAxTestExecutionStateInternal.CurrentState();
	If CurrentState = Undefined Then
		Return;
	EndIf;
	
	Handler = CurrentState.Handler;
	
	YAxAsyncProcessingInternalClient.CallHandler(Handler, CurrentState.Result, True);
	
EndProcedure

#EndRegion
