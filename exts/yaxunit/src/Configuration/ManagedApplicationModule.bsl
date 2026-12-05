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

#Region Variables

// BSLLS:ExportVariables-off
Var YAxTestContextData Export; // Stores the client test context data, see YAxContextInternal.
Var YAxExternalServiceConnectionParams Export; // Stores the data for connecting to the external RPC server, 
                                                      // see YAxExternalTestRunInternalClient.ConnectToServer
Var YAxCurrentTestExecutionState Export; // Stores the current test runner state, 
                                                  // used to handle and recover from critical errors.
// BSLLS:ExportVariables-on

#EndRegion

/////////////////////////////////////////////////////////////////////////////////
// Module event handlers
///////////////////////////////////////////////////////////////////////////////// 
#Region EventHandlers

/////////////////////////////////////////////////////////////////////////////////
// APPLICATION START
///////////////////////////////////////////////////////////////////////////////// 

// Used to take control in the extension after the application startup is processed
//@skip-check not-allowed-pragma
&After("ПриНачалеРаботыСистемы")
Procedure YAxRunUnitTestsOnStartup()
	
	YAxRunnerInternalClient.RunUnitTests();
	
EndProcedure

&After("OnStart")
Procedure YAxOnStart()
	
	YAxRunUnitTestsOnStartup();
	
EndProcedure

&After("ОбработкаОтображенияОшибки")
Procedure YAxHandleGlobalError(ErrorInfo, SessionTerminationRequired, StandardProcessing)
	
	YAxRunnerInternalClient.HandleGlobalError(ErrorInfo, SessionTerminationRequired, StandardProcessing);
	
EndProcedure

&After("ErrorDisplayProcessing")
Procedure YAxErrorDisplayProcessing(ErrorInfo, SessionTerminationRequired, StandardProcessing)
	
	YAxHandleGlobalError(ErrorInfo, SessionTerminationRequired, StandardProcessing);
	
EndProcedure

#EndRegion