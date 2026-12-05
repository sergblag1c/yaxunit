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

// Set the default settings.
// 
// Parameters:
//  LaunchParameters - see YAxFactory.LaunchParameters
Procedure SetDefaultLaunchParameters(LaunchParameters) Export
	
	LaunchParameters.settings.InTransaction = True;
	
EndProcedure

Procedure Initialization(LaunchParameters) Export
	
	TestingAssistantServerCall.InitialSetup();
	
EndProcedure

Procedure SetupEngineOptions(EngineOptions) Export
	
	EngineOptions.Insert("IsYAxUnitTesting", True);
	EngineOptions.DataExchangeLoadOnCreation = True;
	
EndProcedure

#EndRegion
