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

Function DocumentsForPosting() Export
	
	TestParameters = OverriddenSetting(YAxSmokeTests.SmokeTestParameters(), "DocumentPosting");
	DocumentsSetting = OverriddenSetting(TestParameters, "Documents");
	
	Result = New Array;
	
	For Each DocumentMetadata In Metadata.Documents Do
		If DocumentMetadata.Posting = Metadata.ObjectProperties.Posting.Deny
			OR NOT IsDocumentSuitableForPosting(DocumentMetadata, DocumentsSetting) Then
			Continue;
		EndIf;
		
		DocumentDescription = New Structure("Type, Name", "Document", DocumentMetadata.Name);
		
		Result.Add(DocumentDescription);
	EndDo;
	
	Return Result;
	
EndFunction

Function LastDocument(DocumentName) Export
	
	Query = New Query;
	Query.Text = StrTemplate(
		"SELECT TOP 1
		|	Documents.Ref AS Ref
		|FROM
		|	Document.%1 AS Documents
		|WHERE
		|	Documents.Posted
		|ORDER BY
		|	Documents.Date DESC", DocumentName); // BSLLS:QueryParseError-off
	
	Selection = Query.Execute().Select();
	
	If Selection.Next() Then
		Return Selection.Ref;
	EndIf;
	
	Return Undefined;
	
EndFunction

#EndRegion

#Region Private

Function IsDocumentSuitableForPosting(DocumentMetadata, DocumentsSetting)
	
	If NOT AccessRight("Posting", DocumentMetadata) Then
		Return False;
	EndIf;
	
	If YAxSmokeTestsInternalClientServer.MatchesExceptionSets(DocumentMetadata.Name,
		DocumentsSetting.ExceptionSets) Then
		
		Return False;
	EndIf;
	
	DocumentSetting = OverriddenSetting(DocumentsSetting, DocumentMetadata.Name);
	
	Return DocumentSetting.Use;
	
EndFunction

Function BaseSetting()
	
	Setting = New Structure;
	Setting.Insert("Use", True);
	Setting.Insert("ExceptionSets", New Array);
	
	Return Setting;
	
EndFunction

Function OverriddenSetting(SourceSetting, Key)
	
	CurrentSetting = YAxCollections.StructureValue(SourceSetting, Key);
	
	If CurrentSetting = Undefined Then
		Return SourceSetting;
	EndIf;
	
	Setting = BaseSetting();
	FillPropertyValues(Setting, SourceSetting);
	
	SettingType = TypeOf(CurrentSetting);
	
	If SettingType = Type("Boolean") Then
		CurrentSetting = New Structure("Use", CurrentSetting);
	ElsIf CurrentSetting.Property("Exceptions") And ValueIsFilled(CurrentSetting.Exceptions) Then
		Exceptions = YAxSmokeTestsInternalClientServer.NormalizedExceptionSetting(CurrentSetting.Exceptions);
		
		ExceptionSets = YAxCollections.CopyArray(Setting.ExceptionSets, False);
		ExceptionSets.Add(Exceptions);
		
		Setting.ExceptionSets = ExceptionSets;
	EndIf;
	
	YAxCollections.AppendStructure(Setting, CurrentSetting);
	
	Return Setting;
	
EndFunction

#EndRegion