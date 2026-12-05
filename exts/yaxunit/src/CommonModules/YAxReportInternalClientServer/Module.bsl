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

// Merges the tags of a module, a suite and a test result into a unique list.
//
// Parameters:
//  Module - Structure - Test module description
//  Suite - Structure - Test suite description
//  TestResult - Structure - Test result
//
// Returns:
//  Array of String - Unique tags
//
Function UniqueTags(Module, Suite, TestResult) Export
	
	Tags = YAxCollections.MergeArrays(Module.Tags, Suite.Tags, TestResult.Tags);
	Return YAxStrings.UniqueStrings(Tags);
	
EndFunction

#EndRegion
