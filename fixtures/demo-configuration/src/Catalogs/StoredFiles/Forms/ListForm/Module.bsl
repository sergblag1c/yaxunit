//////////////////////////////////////////////////////////////////////////////// 
// PROCEDURES AND FUNCTIONS 
// 

// The function extracts the value of the "owner" item from the list form filter
// 
// Return value: 
// CatalogRef.Products, or Undefined if the owner is not found
&AtClient
Function GetOwnerValue()
	
	For Each FilterItem In List.Filter.Items Do
		
		If TypeOf(FilterItem) =  Type("DataCompositionFilterItem")
			 And String(FilterItem.LeftValue) = "Owner"
			 And FilterItem.ComparisonType = DataCompositionComparisonType.Equal Then
			 
			Return FilterItem.RightValue;
			
		EndIf;
		
	EndDo;
	
	Return Undefined;
	
EndFunction

// The procedure gets the list of files transferred to the server and creates the corresponding catalog items
&AtServer
Procedure CreateCatalogItems(UploadedFiles, Owner)
	
	For Each UploadedFile In UploadedFiles Do
		
		File = New File(UploadedFile.Value.Name);
		StoredFile = Catalogs.StoredFiles.CreateItem();
		StoredFile.Owner = Owner;
		StoredFile.Description = File.Name;
		StoredFile.FileName = File.Name;
		BinaryData = GetFromTempStorage(UploadedFile.Value.Storage);
		StoredFile.FileData = New ValueStorage(BinaryData, New Deflation());
		StoredFile.Write();
		
	EndDo;
	
EndProcedure

// The function builds an array of descriptions of the transferred files for the selected rows of the list
&AtClient
Function SelectedFilesDescription()
	
	TransferredFiles = New Array;
	For Each Row In Items.List.SelectedRows Do
		
		RowData = Items.List.RowData(Row);
		Ref = GetURL(Row, "FileData");
		FilePath = RowData.Code + "\" + RowData.FileName;
		Description = New TransferableFileDescription(FilePath, Ref);
		TransferredFiles.Add(Description);
		
	EndDo;
	
	Return TransferredFiles;
	
EndFunction

//////////////////////////////////////////////////////////////////////////////// 
// Command handlers
//

&AtClient
Procedure UploadFiles(Command)
	
	NotificationAfterExtensionAttach = New NotifyDescription("UploadFilesAfterExtensionAttach", ThisObject);
	BeginAttachingFileSystemExtension(NotificationAfterExtensionAttach);
	
EndProcedure

&AtClient
Procedure UploadFilesAfterExtensionAttach(Connected, Parameters) Export
	
	If Connected Then
		
		Form = GetForm("Catalog.StoredFiles.Form.FileUploadForm");
		Form.Owner = GetOwnerValue();
		Form.CallbackDescriptionOnClose =
			New NotifyDescription("UploadFilesCompletion", ThisObject);
		Form.Open();
		
	Else
		
		ShowMessageBox( ,
			"This feature is unavailable because the file extension is not attached.");
		
	EndIf;
	
EndProcedure

&AtClient
Procedure UploadFilesCompletion(Result, Parameters) Export
	If Not Result = Undefined Then
		CreateCatalogItems(Result.UploadedFiles, Result.Owner);
		Items.List.Refresh();
	EndIf;
EndProcedure

&AtClient
Procedure OpenFile(Command)
	
	TransferredFiles = SelectedFilesDescription();
	If TransferredFiles.Count() = 0 Then
		Return;
	EndIf;
	NotificationAfterExtensionAttach = New NotifyDescription("OpenFileAfterExtensionAttach", ThisObject, TransferredFiles);
	BeginAttachingFileSystemExtension(NotificationAfterExtensionAttach);
	
EndProcedure

&AtClient
Procedure OpenFileAfterExtensionAttach(ExtensionConnected, TransferredFiles) Export
	
	If ExtensionConnected Then
		OpenFilesViaExtension(TransferredFiles);
	Else
		OpenFilesWithoutExtension(TransferredFiles);
	EndIf;
	
EndProcedure

&AtClient
Procedure OpenFilesWithoutExtension(TransferredFiles) 
	
	For Each Description In TransferredFiles Do
		Fragments = StrSplit(Description.Name, "\");
		GetFile(Description.Storage, Fragments[Fragments.UBound()]);
	EndDo;
	
EndProcedure

&AtClient
Procedure OpenFilesViaExtension(TransferredFiles) 
	
#If Not MobileClient Then
	NotificationAfterCatalogChoice = New NotifyDescription("AfterCatalogChoice", ThisObject, TransferredFiles);
	Catalog = CommonSettingsStorageWork.GetWorkingDirectory();
	If Catalog = Undefined OR Catalog = "" Then
		Dialog = New FileDialog(FileDialogMode.SelectCatalog);
		Dialog.Title = "Choosing a temporary file storage directory";
		Dialog.Show(NotificationAfterCatalogChoice);
	Else
		SelectedFiles = New Array;
		SelectedFiles.Add(Catalog);
		ExecuteNotifyProcessing(NotificationAfterCatalogChoice, SelectedFiles);
	EndIf;
#Else
	NotificationAfterTempFilesCatalog = New NotifyDescription("GetTempFilesCatalog", ThisObject, TransferredFiles);
	BeginGettingTempFilesCatalog(NotificationAfterTempFilesCatalog);
#EndIf
	
EndProcedure

&AtClient
Procedure GetTempFilesCatalog(TempFilesCatalogName, TransferredFiles) Export
	
	SelectedFiles = New Array;
	SelectedFiles.Add(TempFilesCatalogName);
	AfterCatalogChoice(SelectedFiles, TransferredFiles);
	
EndProcedure

&AtClient
Procedure AfterCatalogChoice(SelectedFiles, TransferredFiles) Export
	
	If SelectedFiles = Undefined Then
		Return;
	EndIf;
	
	Catalog = SelectedFiles[0];
#If Not MobileClient Then
	CommonSettingsStorageWork.SaveWorkingDirectory(Catalog);
#EndIf
	
	Calls = New Array;
	GetFilesCall =  New Array;
	GetFilesCall.Add("BeginGettingFiles");
	GetFilesCall.Add(TransferredFiles);
	GetFilesCall.Add("");
	GetFilesCall.Add(False);
	Calls.Add(GetFilesCall);
	For Each Description In TransferredFiles Do
		Description.Name = Catalog + "\" + Description.Name;
		LaunchApplicationCall =  New Array;
		LaunchApplicationCall.Add("BeginRunningApplication");
		LaunchApplicationCall.Add(Description.Name);
		Calls.Add(LaunchApplicationCall);
	EndDo;
	
	NotificationAfterUserPermissionRequest = New NotifyDescription(
		"AfterUserPermissionRequest", ThisObject, TransferredFiles);
	BeginRequestingUserPermission(NotificationAfterUserPermissionRequest, Calls);
	
EndProcedure

&AtClient
Procedure AfterUserPermissionRequest(PermissionsGranted, TransferredFiles) Export
	
	If Not PermissionsGranted Then
		Return;
	EndIf;
	
	NotificationAfterGettingFiles = New NotifyDescription("AfterGettingFiles", ThisObject);
	BeginGettingFiles(NotificationAfterGettingFiles, TransferredFiles, "", False);
EndProcedure

&AtClient
Procedure AfterGettingFiles(TransferredFiles, AdditionalParameters) Export
	If Not TransferredFiles = Undefined Then
		For Each Description In TransferredFiles Do
			NotificationAfterApplicationLaunch = New NotifyDescription(
				"AfterApplicationLaunch", ThisObject, Description.Name);
			BeginRunningApplication(NotificationAfterApplicationLaunch, Description.Name);
		EndDo;
	EndIf;
EndProcedure

&AtClient
Procedure AfterApplicationLaunch(ReturnCode, ApplicationName) Export
	; // 
EndProcedure
