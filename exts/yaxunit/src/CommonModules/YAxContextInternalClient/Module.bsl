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

// The client context is a separate local copy stored in the exported application-module variable
// YAxTestContextData (a common module cannot hold a module variable - SU225). It is created by
// SetupContext on the client and is neither linked to nor synchronized with the server context.

#Region Internal

// Initializes the client context.
//
// Parameters:
//  LaunchParams - Structure - see YAxFactory.LaunchParameters
//  EngineOptions - Structure - see YAxFactory.EngineOptions
Procedure InitializeContext(LaunchParams, EngineOptions) Export
	
	YAxTestContextData = YAxContextInternal.ContextDescription(LaunchParams, EngineOptions);
	
EndProcedure

// Returns the stored context data
//
// Returns:
//  Structure - context data, Undefined when the context has not been initialized
Function ContextData() Export
	
	//@skip-check constructor-function-return-section
	Return YAxTestContextData;
	
EndFunction

// Clears the stored context data
Procedure DeleteContext() Export
	
	YAxTestContextData = Undefined;
	
EndProcedure

#EndRegion
