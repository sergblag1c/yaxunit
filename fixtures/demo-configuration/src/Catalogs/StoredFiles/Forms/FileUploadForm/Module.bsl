
//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS
//

&AtClient
Procedure FilesListBeforeAddRow(Item, Cancel, Clone, Parent, IsFolder, Parameter)
	Cancel = True;
	AddFiles();
EndProcedure

&AtClient
Procedure AddFiles()
	
	FileChoice = New FileDialog(FileDialogMode.Open);
	FileChoice.MultipleChoice = True;
	FileChoice.Title = "File selection";
	FileChoice.Filter = "All files" + " (*.*)|*.*";
	FileChoice.Preview = True;
	
	NotificationAfterFilesChoice = New NotifyDescription(
		"AfterFilesChoice", ThisObject);
	FileChoice.Show(NotificationAfterFilesChoice);
	
EndProcedure

&AtClient
Procedure AddFilesExecute(Command)
	AddFiles();
EndProcedure

&AtClient
Procedure AfterFilesChoice(ChosenFiles, AdditionalParameters) Export
	If Not ChosenFiles = Undefined Then
		For Each File In ChosenFiles Do
			FilesList.Add(File);
		EndDo;
	EndIf;
EndProcedure

&AtClient
Procedure AddFolder()
	FileChoice = New FileDialog(FileDialogMode.SelectCatalog);
	NotificationAfterCatalogChoice = New NotifyDescription("AfterCatalogChoice", ThisObject);
	FileChoice.Show(NotificationAfterCatalogChoice);
EndProcedure

&AtClient
Procedure AddFolderExecute(Command)
	AddFolder();
EndProcedure

&AtClient
Procedure AfterCatalogChoice(ChosenFiles, AdditionalParameters) Export
	
	If ChosenFiles = Undefined Then
		Return;
	EndIf;
	
	Catalog = ChosenFiles[0];
	NotificationAfterFilesSearch = New NotifyDescription("AfterFilesSearch", ThisObject);
	BeginFindingFiles(NotificationAfterFilesSearch, Catalog, "*.*", True);
	
EndProcedure

&AtClient
Procedure AfterFilesSearch(FoundFiles, AdditionalParameters) Export
	For Each File In FoundFiles Do
		NotificationAfterIsFileCheck = New NotifyDescription("AfterIsFileCheck", ThisObject, File.FullName);
		File.BeginCheckingIsFile(NotificationAfterIsFileCheck);
	EndDo;
EndProcedure

&AtClient
Procedure AfterIsFileCheck(IsFile, FullFileName) Export
	If IsFile Then
		FilesList.Add(FullFileName);
	EndIf;
EndProcedure

&AtClient
Procedure Upload()
	
	If Not CheckFilling() Then
		Return;
	EndIf;
	
	ClearMessages();
	If FilesList.Count() = 0 Then
		UserNotification = New UserMessage;
		UserNotification.Text = "Files are not selected";
		UserNotification.Message();
		Return;
	EndIf;
	
	FilesToPut = New Array;
	For Each File In FilesList Do
		Description = New TransferableFileDescription(File.Value, "");
		FilesToPut.Add(Description);
	EndDo;
	
	NotificationAfterPuttingFiles = New NotifyDescription("AfterPuttingFiles", ThisObject);
	BeginPuttingFiles(NotificationAfterPuttingFiles, FilesToPut, , False);  

EndProcedure

&AtClient
Procedure UploadExecute(Command)
	Upload();
EndProcedure

&AtClient
Procedure AfterPuttingFiles(PutFiles, AdditionalParameters) Export
	If Not PutFiles = Undefined Then
		
		For Each File In PutFiles Do
			UploadedFiles.Add(File);
		EndDo;
		Result = New Structure;
		Result.Insert("UploadedFiles", UploadedFiles);
		Result.Insert("Owner", Owner);
		Close(Result);
		
	Else
		
		UserNotification = New UserMessage;
		UserNotification.Text = "Files not uploaded";
		UserNotification.Message();
		
	EndIf;
EndProcedure
