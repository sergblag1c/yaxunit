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

// Compiles an external data processor from the given module texts.
//
// Parameters:
//  ObjectModuleText - String - text of the object module
//  OrdinaryFormModuleText - String - text of the ordinary form module
//  ManagedFormModuleText - String - text of the managed form module
//
// Returns:
//  Arbitrary - compiled data processor data
Function CompileExternalDataProcessor(ObjectModuleText = "", Val OrdinaryFormModuleText = "", Val ManagedFormModuleText = "") Export
	
	// The editor methods stay Russian: the data processors themselves are translated later, and a call
	// to a not yet translated module keeps its current member names.
	ObjectModuleId = "00ab4620-8498-4b18-a4f8-18b53138fcb5.0";
	FormId = "a10cd1fd-c4ba-437c-9925-b7354192a1ea.0";
	
	Editor = DataProcessors.YAxDataProcessorEditor.Create();
	Editor.LoadTemplate();
	Editor.SetFileData(ObjectModuleId + "/text", ObjectModuleText);
	
	FormData = Editor.FileText(FormId);
	FormData = StrReplace(FormData, "MODULE_PLACEHOLDER", ManagedFormModuleText(ManagedFormModuleText));
	Editor.SetFileData(FormId, FormData);
	
	Return Editor.BuildProcessor();
	
EndFunction

Function CompileAndAttachExternalDataProcessor(ObjectModuleText = "",
											  Val OrdinaryFormModuleText = "",
											  Val ManagedFormModuleText = "") Export
	
	Data = CompileExternalDataProcessor(ObjectModuleText, OrdinaryFormModuleText, ManagedFormModuleText);
	
	Return ExternalDataProcessors.Connect(PutToTempStorage(Data));
	
EndFunction

#EndRegion

#Region Private

Function ManagedFormModuleText(MainText)
	
	If Not ValueIsFilled(MainText) Then
		Return MainText;
	EndIf;
	
	MainText = StrReplace(MainText, """", """""");
	
	Lines = StrSplit(MainText, Chars.LF);
	Directive = "&AtClient ";
	
	For Index = 0 To Lines.UBound() Do
		Line = Lines[Index];
		If StrStartsWith(TrimL(Line), "Procedure ") Or StrStartsWith(TrimL(Line), "Function ") Then
			Lines[Index] = Directive + Line;
		EndIf;
	EndDo;
	
	Return StrConcat(Lines, Chars.LF);
	
EndFunction

#EndRegion
