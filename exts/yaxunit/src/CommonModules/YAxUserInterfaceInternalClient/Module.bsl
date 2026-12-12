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

Procedure ChooseFileToSave(Filter, FileName, Callback) Export
	
	ChooseFile(FileDialogMode.Save, Filter, FileName, Callback);
	
EndProcedure

Procedure ChooseFileToOpen(Filter, FileName, Callback) Export
	
	ChooseFile(FileDialogMode.Open, Filter, FileName, Callback);
	
EndProcedure

Procedure ChooseFolder(FileName, Callback) Export
	
	ChooseFile(FileDialogMode.ChooseDirectory, Undefined, FileName, Callback);
	
EndProcedure

// Returns the file filter of the test settings file for the file dialog.
//
// Returns:
//  String - filter in the "Presentation|Mask" format
Function SettingsFileFilter() Export
	
	Return "Settings file (*.json)|*.json";
	
EndFunction

#EndRegion

#Region Private

Procedure AfterFileChoice(SelectedFiles, AdditionalParams) Export
	
	If SelectedFiles <> Undefined Then
		ExecuteNotifyProcessing(AdditionalParams.Notification, SelectedFiles[0]);
	EndIf;
	
EndProcedure

Procedure ChooseFile(Mode, Filter, FileName, Callback)
	
	FileDialog = New FileDialog(Mode);
	
	If ValueIsFilled(Filter) Then
		FileDialog.Filter = Filter;
	EndIf;
	FileDialog.MultiSelect = False;
	FileDialog.FullFileName = FileName;
	
	HandlerParams = New Structure("Notification", Callback);
	Handler = New NotifyDescription("AfterFileChoice", ThisObject, HandlerParams);
	FileDialog.Show(Handler);
	
EndProcedure

#EndRegion
