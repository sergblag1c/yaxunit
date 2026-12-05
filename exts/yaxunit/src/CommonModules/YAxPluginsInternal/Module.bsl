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

Function ReportGenerators() Export
	
	Return SubsystemModules("ReportGeneration", False, True);
	
EndFunction

Function CodeGenerationSetupModules() Export
	
	Return SubsystemModules("CodeGeneration", True, False);
	
EndFunction

Function EventHandlers(Subsystem) Export
	
	ServerSide = False;
	ClientSide = False;
#If Server Then
	ServerSide = True;
#EndIf

#If Client Then
	ClientSide = True;
#EndIf
	
	Return YAxInternalReusable.EventHandlers(Subsystem, ServerSide, ClientSide);
	
EndFunction

Function ConnectedModuleSubsystems() Export
	
	Return YAxMetadataInternalCached.PluggedModulesSubsystems();
	
EndFunction

Function SmokeTestModuleNames(ServerSide = True, ClientSide = True) Export
	
	Return YAxPluginsInternalServerCall.SubsystemPluggedModules("SmokeTests", ServerSide, ClientSide);
	
EndFunction

Function CodeGenerationSetupModuleNames() Export
	
	Return YAxPluginsInternalServerCall.SubsystemPluggedModules("CodeGeneration", True);
	
EndFunction

#EndRegion

#Region Private

Function SubsystemModules(SubsystemName, ServerSide, ClientSide)
	
	ModuleNames = YAxPluginsInternalServerCall.SubsystemPluggedModules(SubsystemName, ServerSide, ClientSide);
	
	Modules = New Array();
	
	For Each ModuleName In ModuleNames Do
		
		Module = YAxCommon.Module(ModuleName);
		Modules.Add(Module);
		
	EndDo;
	
	Return Modules;
	
EndFunction

#EndRegion
