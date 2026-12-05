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

// NOTE ON DEFERRED CALL NAMES.
// The calls into YAxMetadataInternalServerCall keep the Russian method names until that module is
// translated; they are renamed together with it, in the same step.

#Region Internal

Function MetadataObjectDescription(Val Manager) Export
	
	Return YAxMetadataInternalServerCall.MetadataObjectDescription(Manager);
	
EndFunction

Function MetadataObjectDescriptionByTypeId(Val TypeId) Export
	
	Type = YAxDataTypesInternal.TypeById(TypeId);
	Return YAxMetadataInternalServerCall.MetadataObjectDescription(Type);
	
EndFunction

// Returns the metadata type descriptions.
// 
// Returns:
//  Structure - Metadata type descriptions
//
Function MetadataTypes() Export
	
	Return YAxMetadataInternalServerCall.MetadataTypes();
	
EndFunction

Function SynchronousCallsAllowed() Export
	
	Return YAxMetadataInternalServerCall.SynchronousCallsAllowed();
	
EndFunction

Function DocumentMovementRegisters(FullName) Export
	
	Return YAxMetadataInternalServerCall.DocumentMovementRegisters(FullName);
	
EndFunction

Function EngineVersion() Export
	
	Return YAxMetadataInternalServerCall.EngineVersion();
	
EndFunction

Function PluggedModulesSubsystems() Export
	
	Return YAxMetadataInternalServerCall.PluggedModulesSubsystems();
	
EndFunction

#EndRegion
