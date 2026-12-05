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

// NOTE ON KEPT RUSSIAN KEY.
// The "MetadataObjectDescription" structure-kind marker passed to YAxCommon.ThisStructureHasType is a
// structure key and moves in the dedicated structure-key pass.

#Region Internal

Function IsMetadataObjectDescription(Value) Export
	
	Return YAxDataTypesInternal.IsStructure(TypeOf(Value)) And YAxCommon.ThisStructureHasType(Value, "MetadataObjectDescription");
	
EndFunction

#EndRegion
