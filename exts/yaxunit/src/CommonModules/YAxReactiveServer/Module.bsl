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

// Developed by @zeegin (https://github.com/zeegin) aka Ingvar

#Region Internal

// Loads a reactive application both in the web client and in the thin client.
// 
// Parameters:
//  BinaryData - BinaryData - Reactive application, for example obtained from a template
//  StorageKey - UUID - Controls the lifetime of the temporary storage
// 
// Returns:
//  String - Address or data for the HTML document
//
Function LoadApplication(BinaryData, StorageKey) Export
	
	If YAxEnvironment.EnvironmentDescription().WebClient Then
		Return GetStringFromBinaryData(BinaryData);
	Else
		Return GetInfobaseURL() + "/" + PutToTempStorage(BinaryData, StorageKey);
	EndIf;
	
EndFunction

// Loads a reactive application from a common template.
// 
// Parameters:
//  TemplateName - String - Name of the common template
//  StorageKey - UUID - Controls the lifetime of the temporary storage
// 
// Returns:
//  String - Address or data for the HTML document
//
Function LoadApplicationFromTemplate(TemplateName, StorageKey) Export
	
	TemplateData = GetCommonTemplate(TemplateName);
	Return LoadApplication(TemplateData, StorageKey);
	
EndFunction

#EndRegion
