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

// The client context is served by YAxContextInternalServerCall.
// A thin client has no storage of its own (CommonSettingsStorage / SystemSettingsStorage are
// not available there) and a common module cannot hold a module variable - the platform refuses to
// load such a module. SetupContext therefore initializes the context once, in the server call.

#Region Internal

// Initializes the context. The actual storage is created by YAxContextInternalServerCall
// during SetupContext, so there is nothing to do here.
//
// Parameters:
//  LaunchParams - Structure - see YAxFactory.LaunchParameters
//  EngineOptions - Structure - see YAxFactory.EngineOptions
Procedure InitializeContext(LaunchParams, EngineOptions) Export

EndProcedure

// Returns the stored context data
//
// Returns:
//  Structure - context data, Undefined when the context has not been initialized
Function ContextData() Export

	//@skip-check constructor-function-return-section
	Return YAxContextInternalServerCall.ContextData();

EndFunction

// Clears the stored context data
Procedure DeleteContext() Export

	YAxContextInternalServerCall.DeleteContext();

EndProcedure

#EndRegion
