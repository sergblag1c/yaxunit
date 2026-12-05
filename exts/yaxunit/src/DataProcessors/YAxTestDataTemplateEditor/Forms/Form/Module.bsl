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

#Region FormEventHandlers

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	If Parameters.Property("EditMarkdown")
		And Parameters.EditMarkdown Then
		SpreadsheetDocumentEditing = False;
		TextDocumentTemplate = Parameters.MarkdownCode;
	Else
		SpreadsheetDocumentEditing = True;
	EndIf;
	
EndProcedure

&AtClient
Procedure OnOpen(Cancel)
	
	SetupFormItems(ThisObject);
	
EndProcedure

#EndRegion

#Region FormCommandsEventHandlers

&AtClient
Procedure EnableSpreadsheetDocumentEditing(Command)
	
	ConvertToSpreadsheet();

	SpreadsheetDocumentEditing = True;

	SetupFormItems(ThisObject);

	SettingsDataModified = True;
	
EndProcedure

&AtClient
Procedure EnableTextDocumentEditing(Command)
	
	ConvertToText();

	SpreadsheetDocumentEditing = False;

	SetupFormItems(ThisObject);

	SettingsDataModified = True;
	
EndProcedure

&AtClient
Procedure LoadSpreadsheetDocument(Command)
	
	StartReadingSpreadsheetDocument();
	
EndProcedure

&AtClient
Procedure SaveTextDocument(Command)
	
	StartWritingTextDocument();
	
EndProcedure

&AtClient
Procedure LoadTextDocument(Command)
	
	StartReadingTextDocument();
	
EndProcedure

#EndRegion

#Region Private

&AtClientAtServerNoContext
Procedure SetupFormItems(Form)
	
	Items = Form.Items;
	
	Items.EnableSpreadsheetDocumentEditingButton.Check = Form.SpreadsheetDocumentEditing;
	Items.EnableTextDocumentEditingButton.Check = Not Form.SpreadsheetDocumentEditing;
	
	If Form.SpreadsheetDocumentEditing Then
		Items.Pages.CurrentPage = Items.SpreadsheetDocumentPage;
	Else
		Items.Pages.CurrentPage = Items.TextDocumentPage;
	EndIf;
	
	Items.SpreadsheetDocumentCommandsGroup.Visible = Form.SpreadsheetDocumentEditing;
	Items.TextDocumentCommandsGroup.Visible = Not Form.SpreadsheetDocumentEditing;
	
EndProcedure

&AtServer
Procedure ConvertToSpreadsheet()
	
	SpreadsheetDocumentTemplate = DataProcessors.YAxTestDataTemplateEditor.ConvertToSpreadsheetDocument(
		TextDocumentTemplate);
	
EndProcedure

&AtServer
Procedure ConvertToText()
	
	TextDocumentTemplate = DataProcessors.YAxTestDataTemplateEditor.ConvertToTextDocument(SpreadsheetDocumentTemplate);
	
EndProcedure

#Region ReadingSpreadsheetDocument

&AtClient
Procedure StartReadingSpreadsheetDocument()
	
	Filters = New Array();
	Filters.Add("Spreadsheet document" + "|*.mxl");
	Filters.Add("Excel sheet" + "|*.xls");
	Filters.Add("Excel 2007-... sheet" + "|*.xlsx");
	Filters.Add("ODF spreadsheet" + "|*.ods");
	
	//@skip-check bsl-legacy-check-dynamic-feature-access
	Dialog = New FileDialog(FileDialogMode.Open);
	Dialog.Filter = StrConcat(Filters, "|");
	Dialog.FilterIndex = 0;
	Dialog.Multiselect = False;
	
	Handler = New NotifyDescription("ContinueSpreadsheetFileSelection", ThisObject);
	
	Dialog.Show(Handler);
	
EndProcedure

&AtClient
Procedure ContinueSpreadsheetFileSelection(SelectedFiles, AdditionalParameters) Export
	
	If SelectedFiles = Undefined Then
		Return;
	EndIf;
	
	Handler = New NotifyDescription("ContinueSpreadsheetReading", ThisObject);
	
	BeginPutFile(Handler, , SelectedFiles[0], False, UUID);
	
EndProcedure

&AtClient
Procedure ContinueSpreadsheetReading(Result, Address, SelectedFileName, AdditionalParameters) Export
	
	SelectedFile = New File(SelectedFileName);
	
	ReadSpreadsheetDocumentAtServer(Address, SelectedFile.Extension);
	
	DeleteFromTempStorage(Address);
	
EndProcedure

&AtServer
Procedure ReadSpreadsheetDocumentAtServer(FileAddress, FileExtension)
	
	TempFile = GetTempFileName(FileExtension);
	
	FileData = GetFromTempStorage(FileAddress);  // BinaryData
	FileData.Write(TempFile);
	
	SpreadsheetDocumentTemplate.Read(TempFile);
	
	DeleteFiles(TempFile);
	
EndProcedure

#EndRegion

//@skip-check bsl-legacy-check-dynamic-feature-access
//@skip-check bsl-legacy-check-type-environments
#Region WritingTextDocument

&AtClient
Procedure StartWritingTextDocument()
	
	Dialog = New FileDialog(FileDialogMode.Save);
	Dialog.Filter = "Text document" + "|*.txt";
	Dialog.FilterIndex = 0;
	
	Handler = New NotifyDescription("ContinueTextDocumentWriting", ThisObject);
	
	Dialog.Show(Handler);
	
EndProcedure

&AtClient
Procedure ContinueTextDocumentWriting(SelectedFiles, AdditionalParameters) Export
	
	If SelectedFiles = Undefined Then
		Return;
	EndIf;
	
	WriteTextDocumentAtClient(SelectedFiles[0]);
	
EndProcedure

&AtClient
Procedure WriteTextDocumentAtClient(FileName)
	
	Writer = New TextWriter();
	Writer.Open(FileName);
	Writer.WriteLine(TextDocumentTemplate);
	Writer.Close();
	
EndProcedure

#EndRegion

//@skip-check bsl-legacy-check-dynamic-feature-access
//@skip-check bsl-legacy-check-type-environments
#Region ReadingTextDocument

&AtClient
Procedure StartReadingTextDocument()
	
	Dialog = New FileDialog(FileDialogMode.Open);
	Dialog.Filter = "Text document" + "|*.txt";
	Dialog.FilterIndex = 0;
	
	Handler = New NotifyDescription("ContinueTextDocumentReading", ThisObject);
	
	Dialog.Show(Handler);
	
EndProcedure

&AtClient
Procedure ContinueTextDocumentReading(SelectedFiles, AdditionalParameters) Export
	
	If SelectedFiles = Undefined Then
		Return;
	EndIf;
	
	ReadTextDocumentAtClient(SelectedFiles[0]);
	
EndProcedure

&AtClient
Procedure ReadTextDocumentAtClient(FileName)
	
	Reader = New TextReader();
	Reader.Open(FileName);
	TextDocumentTemplate = Reader.Read();
	Reader.Close();
	
EndProcedure

#EndRegion

#EndRegion