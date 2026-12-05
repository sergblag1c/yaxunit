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
	.AddTest("PluggedModulesSubsystems")
	.AddTest("EventHandlers")
	.AddTest("SubsystemPluggedModules");

EndProcedure

Procedure PluggedModulesSubsystems() Export

YAxUnit.ExpectThat(YAxMetadataInternalCached.PluggedModulesSubsystems())
	.Filled()
	.Contains("YAxPlugins")
	.Contains("Tests_YAxPlugins");

EndProcedure

Procedure EventHandlers() Export

YAxUnit.ExpectThat(YAxPluginsInternalServerCall.EventHandlers("Initialization"))
	.Filled()
	.Contains("YAxUnitSetup")
	.Contains("YAxDependenciesInternal")
	.Contains("YAxLoggingInternal")
	.HasLengthGreaterThan(2);

EndProcedure

Procedure SubsystemPluggedModules() Export

YAxUnit.ExpectThat(YAxPluginsInternalServerCall.SubsystemPluggedModules("EventHandlers"))
	.Filled()
	.Contains("YAxLoggingInternal");

EndProcedure

#EndRegion
