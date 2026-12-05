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

Procedure ExecutableScenarios() Export

YAxTests
	.AddTest("SettingsFileFilter");

EndProcedure

// Checks that the settings file selection filter is correct.
//
// The file dialog filter format is "Description|Mask". Without the "|" separator the dialog does not
// filter files by mask, and when the description equals the mask it shows the mask itself instead of
// a human-readable name (see #659).
Procedure SettingsFileFilter() Export

Filter = YAxUserInterfaceInternalClient.SettingsFileFilter();
FilterParts = StrSplit(Filter, "|", False);

YAxUnit.ExpectThat(FilterParts, "The settings file selection filter (#659) must contain the *.json mask")
	.Contains("*.json");
YAxUnit.ExpectThat(FilterParts[0], "The filter description must not equal the mask")
	.NotEqual("*.json");

EndProcedure

#EndRegion
