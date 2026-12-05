
//////////////////////////////////////////////////////////////////////
// Command handlers

&AtClient
Procedure SaveExecute(Command)
	
	CommonSettingsStorageWork.SaveWorkingDirectory(WorkingDirectoryPath);
	CommonSettingsStorageWork.SetShortCaptionText(ShortCaption);
	If ClientApplication.GetShortCaption() <> ShortCaption Then
		
		ClientApplication.SetShortCaption(ShortCaption);
		
	EndIf;
	
	Close(True);
	
EndProcedure

//////////////////////////////////////////////////////////////////////
// Form event handlers

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	WorkingDirectoryPath = CommonSettingsStorageWork.GetWorkingDirectory();
	ShortCaption = CommonSettingsStorageWork.GetShortCaptionText();
	
EndProcedure

//////////////////////////////////////////////////////////////////////
// Form item event handlers

&AtClient
Procedure WorkingDirectoryPathStartChoice(Item, ChoiceData, ChoiceByAdding, StandardProcessing)
	
	StandardProcessing = False;
	
	Notification = New NotifyDescription("AfterExtensionAttach", ThisObject);
	BeginAttachingFileSystemExtension(Notification);
	
EndProcedure

&AtClient
Procedure AfterExtensionAttach(Attached, AdditionalParameters) Export
	If Not Attached Then
		
		ShowMessageBox( ,
			"This feature is unavailable because the file system extension is not attached.");
		
	EndIf;

	FileDialog = New FileDialog(FileDialogMode.SelectCatalog);
	FileDialog.Title = "Select the folder for temporary file storage";
	SelectionNotification = New NotifyDescription("AfterFolderSelect", ThisObject);
	FileDialog.Show(SelectionNotification);
	
EndProcedure

&AtClient
Procedure AfterFolderSelect(SelectedFiles, AdditionalParameters) Export
	If Not SelectedFiles = Undefined Then
		WorkingDirectoryPath = SelectedFiles[0];
	EndIf;  
EndProcedure
