
//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS 
// 

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	If Not ValueIsFilled(Parameters.Key) And Not ValueIsFilled(Parameters.CopyingValue) Then
		// when copying, clear the file name so that no impression arises that the file content is copied too
		Object.FileName = "";
	EndIf;
EndProcedure

&AtClient
Procedure OnOpen(Cancel)

#If Not MobileClient Then
	
	Items.RecordAndWrite.Visible = False;
	Items.RecordVideoAndWrite.Visible = False;
	Items.TakePhotoAndWrite.Visible = False;
	Items.AddSavedImage.Visible = False;
	Items.AddSavedVideoAndWrite.Visible = False;
	Items.AddSavedPhotoAndWrite.Visible = False;
	
#Else
	
	If ReadOnly = False Then
		Items.RecordAndWrite.Enabled = MultimediaTools.IsAudioRecordingSupported();
		Items.RecordVideoAndWrite.Enabled = MultimediaTools.IsVideoRecordingSupported();
		Items.TakePhotoAndWrite.Enabled = MultimediaTools.IsPhotoSupported();
		Items.AddSavedImage.Enabled = True;
		Items.AddSavedVideoAndWrite.Enabled = True;
		Items.AddSavedPhotoAndWrite.Enabled = True;
	Else
		Items.RecordAndWrite.Enabled = False;
		Items.RecordVideoAndWrite.Enabled = False;
		Items.TakePhotoAndWrite.Enabled = False;
		Items.AddSavedImage.Enabled = False;
		Items.AddSavedVideoAndWrite.Enabled = False;
		Items.AddSavedPhotoAndWrite.Enabled = False;
	EndIf;
	
#EndIf

EndProcedure

&AtClient
Procedure BeforeWrite(Cancel, WriteParameters)
	If Object.FileName = "" Then
		ShowMessageBox(, "No file selected!");
		Cancel = True;
	EndIf;
EndProcedure

&AtClient
Procedure SelectFileFromDiskAndWrite()
	IsNewObject = Not ValueIsFilled(Object.Ref);
	Notification = New NotifyDescription("ChooseFileFromDiskAndWriteCompletion", ThisObject, IsNewObject);
	BeginPutFile(Notification, , "", True);
EndProcedure

&AtClient
Procedure ChooseFileFromDiskAndWriteCompletion(Result, TempStorageAddress, ChosenName, IsNewObject) Export
	If Result Then
		Object.FileName = ChosenName;

		If Not ValueIsFilled(Object.Description) Then
			Object.Description = GetFileName(ChosenName);
		EndIf;

		PutFileToObject(TempStorageAddress);
		If IsNewObject Then
			RepresentDataChange(Object.Ref, DataChangeType.Create);
		Else
			RepresentDataChange(Object.Ref, DataChangeType.Update);
		EndIf;
	EndIf;
EndProcedure

&AtClient
Procedure AfterPuttingFiles(PutFiles, AdditionalParameters) Export
		
	Var ChosenName;
	
	If Not PutFiles = Undefined Then
		
#If MobileClient Then
		File = New File(PutFiles[0].Name);
		ChosenName = File.GetMobileDeviceLibraryFilePresentation();
#EndIf
		Object.FileName = ChosenName;
		PutFileToObject(PutFiles[0].Storage);
		
	Else
		
		UserNotification = New UserMessage;
		UserNotification.Text = "Files not uploaded";
		UserNotification.Message();
		
	EndIf;
		
EndProcedure

&AtClient
Procedure AfterGettingCatalog(Catalog, AdditionalParameters) Export
	
	Dialog = New FileDialog(FileDialogMode.Open);
	Dialog.Catalog = Catalog;
	NotificationAfterPuttingFiles = New NotifyDescription("AfterPuttingFiles", ThisObject);
	BeginPuttingFiles(NotificationAfterPuttingFiles, , Dialog, False);  
	
EndProcedure

&AtClient
Procedure ReadFileAndSaveToDisk()
	
	If Not ValueIsFilled(Object.Ref) Then
		ShowMessageBox(, "Data is not written");
		Return;
	EndIf;
	
	If IsBlankString(Object.FileName) Then
		ShowMessageBox(, "Name is not specified");
		Return;
	EndIf;
	
	Address = GetURL(Object.Ref, "FileData");
	GetFile(Address, Object.FileName, True);
EndProcedure
	
#If MobileClient Then
	
&AtClient
Procedure PutMultimedia(MultimediaData)
	
	If MultimediaData <> Undefined Then
		IsNewObject = Not ValueIsFilled(Object.Ref);
		TempStorageAddress = PutToTempStorage(MultimediaData.GetBinaryData(), UUID);
		ContentType = MultimediaData.ContentType;
		Number = StrFind(ContentType, "/");
		If Number > 0 Then
			ContentType = Left(ContentType, Number - 1);
		EndIf;
		Object.Description = ContentType + " " + String(CurrentDate());
		Object.FileName = StrReplace(String(CurrentDate()), ":", "_") + "." + MultimediaData.FileExtension;
		PutFileToObject(TempStorageAddress);
		If IsNewObject Then
			RepresentDataChange(Object.Ref, DataChangeType.Create);
		Else
			RepresentDataChange(Object.Ref, DataChangeType.Update);
		EndIf;
	EndIf;
	
EndProcedure
	
&AtClient
Procedure RecordAudioAndWrite(Command)
	
	MultimediaData = MultimediaTools.MakeAudioRecording();
	PutMultimedia(MultimediaData);
	
EndProcedure

&AtClient
Procedure RecordVideoAndWrite(Command)
	
	MultimediaData = MultimediaTools.MakeVideoRecording();
	PutMultimedia(MultimediaData);
	
EndProcedure

&AtClient
Procedure TakePhotoAndWrite(Command)
	
	MultimediaData = MultimediaTools.MakePhoto();
	PutMultimedia(MultimediaData);
	
EndProcedure

&AtClient
Procedure AddSavedAudioAndWrite(Command)
	
	CatalogType = MobileDeviceLibraryCatalogType.Audio;
	NotificationAfterGettingCatalog = New NotifyDescription("AfterGettingCatalog", ThisObject);
	BeginGetMobileDeviceLibraryCatalog(NotificationAfterGettingCatalog, CatalogType);
	
EndProcedure

&AtClient
Procedure AddSavedVideoAndWrite(Command)
	
	CatalogType = MobileDeviceLibraryCatalogType.Video;
	NotificationAfterGettingCatalog = New NotifyDescription("AfterGettingCatalog", ThisObject);
	BeginGetMobileDeviceLibraryCatalog(NotificationAfterGettingCatalog, CatalogType);
	
EndProcedure

&AtClient
Procedure AddSavedPhotoAndWrite(Command)
	
	CatalogType = MobileDeviceLibraryCatalogType.Pictures;
	NotificationAfterGettingCatalog = New NotifyDescription("AfterGettingCatalog", ThisObject);
	BeginGetMobileDeviceLibraryCatalog(NotificationAfterGettingCatalog, CatalogType);
	
EndProcedure

#EndIf

//////////////////////////////////////////////////////////////////////////////// 
// Cryptography command handlers 
// 

&AtClient
Procedure Sign(Command)  
	// Gets data to the client
	// Signs it
	// Puts the file and the signature on the server
	
	Notification = New NotifyDescription(
		"SignAfterExtensionAttach",
		ThisObject);
	BeginAttachingCryptoExtension(Notification);
	
EndProcedure

&AtClient
Procedure SignAfterExtensionAttach(Result, AdditionalParameters) Export
	
	If Not Result Then
		UserNotification = New UserMessage;
		UserNotification.Text = "The cryptography extension must be installed for the requested operation";
		UserNotification.Message();
		Return;
	EndIf;
	Data = GetFileData();
	If Data.Count() = 0 Then
		ShowMessageBox(, 
			"There is no file data!!!",
			10);
		Return;
	EndIf;
	FileBinaryData = Data[0];
	Data.Delete(0);
	FormParameters = New ValueList;
	FormParameters.Add(CryptoCertificateStoreType.PersonalCertificates);
	Context = New Structure;
	Context.Insert("Data", Data);
	Context.Insert("FileBinaryData", FileBinaryData);
	GetCertificateList(FormParameters, False, "SignAfterCertificateList", Context);
EndProcedure

&AtClient
Procedure SignAfterCertificateList(Result, Context) Export
	If Result = DialogReturnCode.Cancel Then 
		Return;
	EndIf;
	
	CryptoManager = New CryptoManager();
	
	Context2 = New Structure;
	Context2.Insert("CryptoManager", CryptoManager);
	Context2.Insert("FileBinaryData", Context.FileBinaryData);
	Context2.Insert("Certificate", Result);
	Context2.Insert("Data", Context.Data);
	
	Notification = New NotifyDescription(
		"SignAfterCryptoManagerCreation",
		ThisObject, Context2);
	CryptoManager.BeginInitialization(Notification, "", "", 75);
	
EndProcedure

&AtClient
Procedure SignAfterCryptoManagerCreation(CryptoManager, Context) Export	
	
	// checking that the file is not signed with this certificate yet
	
	Context.Insert("SignaturesReceived", New Array());
	GetNextSignatures(, Context);
	
EndProcedure

&AtClient
Procedure GetNextSignatures(SignatureCertificates, Context) Export
	
	If SignatureCertificates  <> Undefined Then
		For Each SignatureCertificate In SignatureCertificates Do
			If Context.Certificate = SignatureCertificate Then 
				ShowMessageBox( ,
					"The file is already signed with this certificate",
					10);
				Return;
			EndIf;
		EndDo;
		
		Context.SignaturesReceived.Add(True);
	EndIf;
	
	If Context.SignaturesReceived.Count() = Context.Data.Count() Then
			
		// signing
		Context2 = New Structure;
		Context2.Insert("CryptoManager", Context.CryptoManager);
		Context2.Insert("FileBinaryData", Context.FileBinaryData);
		Context2.Insert("Certificate", Context.Certificate);
		Context2.Insert("Data", Context.Data);
		RequestPassword(Context.CryptoManager, "SignCompletion2", Context2);	

		Return;
		
	EndIf;
	
	CurrentData = Context.Data[Context.SignaturesReceived.Count()];			
	
	Notification = New NotifyDescription(
		"GetNextSignatures",
		ThisObject, Context);
	Context.CryptoManager.BeginGetCertificatesFromSignature(
		Notification, CurrentData);
	
EndProcedure

&AtClient
Procedure SignCompletion2(Result, Context) Export
	If Result = DialogReturnCode.OK Then
		
		Notification = New NotifyDescription(
			"AfterFileSigning",
			ThisObject, Context);
		Context.CryptoManager.BeginSigning(
			Notification, Context.FileBinaryData, Context.Certificate); 
		
	EndIf;
EndProcedure

&AtClient
Procedure AfterFileSigning(SignedData, Context) Export
	
	Context.Data.Add(SignedData);
	// Saving on the server; using an empty string removes the need
	// to pass the file back to the server - it has not changed
	WriteFileData("", Context.Data);
	RepresentDataChange(Object.Ref, DataChangeType.Update);

EndProcedure

&AtClient
Procedure VerifySignature(Command)
	// Signatures are verified on the server
	If CheckSignatureAtServer() Then 
		ShowMessageBox( ,
			"Digital signature verification completed successfully", 
			3);
	EndIf;
EndProcedure

&AtClient
Procedure PutEncryptedToServer(Command)
	
	Notification = New NotifyDescription(
		"PutEncryptedAfterCryptoExtensionAttach",
		ThisObject);
	BeginAttachingCryptoExtension(Notification);
	
EndProcedure

&AtClient
Procedure PutEncryptedAfterCryptoExtensionAttach(Result, AdditionalParameters) Export
	
	If Not Result Then
		UserNotification = New UserMessage;
		UserNotification.Text = "The cryptography extension must be installed for the requested operation";
		UserNotification.Message();
		Return;
	EndIf;

	CryptoManager = New CryptoManager();

	Notification = New NotifyDescription(
		"PutEncryptedAfterManagerInitialization",
		ThisObject);
	CryptoManager.BeginInitialization(Notification, "", "", 75);
	
EndProcedure	

&AtClient
Procedure PutEncryptedAfterManagerInitialization(CryptoManager, AdditionalParameters) Export
	
	Context = New Structure;
	Context.Insert("CryptoManager", CryptoManager);
	Context.Insert("IsNewObject", Not ValueIsFilled(Object.Ref));
	Context.Insert("SourceDataForEncryption", Undefined);
		
	Notification = New NotifyDescription(
		"PutEncryptedAfterFileExtensionAttach",
		ThisObject, Context);
	BeginAttachingFileSystemExtension(Notification);		
	
EndProcedure	

&AtClient
Procedure PutEncryptedAfterFileExtensionAttach(Result, Context) Export
	
	// choosing a file on disk that must be encrypted and saved on the server
	// if the file extension is not attached, the operation is performed
	// suboptimally: traffic with the server grows and security decreases
	If Result Then

		Dialog = New FileDialog(FileDialogMode.Open);
		
		Notification = New NotifyDescription(
			"PutEncryptedAfterFileDialogChoice",
			ThisObject, Context);
		Dialog.Show(Notification)
		
	Else
		Notification = New NotifyDescription(
			"PutEncryptedAfterPuttingWithoutExtension",
			ThisObject, Context);
		BeginPutFile(Notification, , , True);
		Return;
	EndIf;

EndProcedure

&AtClient
Procedure PutEncryptedAfterFileDialogChoice(ChosenFiles, Context) Export
	
	If ChosenFiles = Undefined Then
		Return;
	EndIf;
	
	Context.SourceDataForEncryption = ChosenFiles[0];
	PutEncryptedContextData(ChosenFiles[0], Context);	
		 
EndProcedure

&AtClient
Procedure PutEncryptedAfterPuttingWithoutExtension(Result, FileAddressForEncryption, ChosenName, Context) Export
	// Copy-paste from PutEncryptedToServer
	If Not Result Then
		Return;
	EndIf;	

	Context.SourceDataForEncryption = GetFromTempStorage(FileAddressForEncryption);
	PutEncryptedContextData(ChosenName, Context);
		 
EndProcedure

&AtClient
Procedure PutEncryptedContextData(ChosenFile, Context) Export
	
	NameParts = StrSplit(ChosenFile, GetPathSeparator());
	If NameParts.Count() <= 0 Then 
		Return;
	EndIf;
	
	Object.FileName = NameParts[NameParts.Count() - 1];

	// Building a list of certificates that can be used to decrypt the file
	FormParameters = New ValueList;
	FormParameters.Add(CryptoCertificateStoreType.RecipientCertificates);
	FormParameters.Add(CryptoCertificateStoreType.PersonalCertificates);
	
	GetCertificateList(FormParameters, True, "PutEncryptedAtServerCompletion", Context);
EndProcedure

&AtClient
Procedure PutEncryptedAtServerCompletion(Result, Context) Export
	If Result = DialogReturnCode.Cancel Then 
		Return;
	EndIf;

	Certificates = Result;
	
	If Certificates = Undefined Or Certificates.Count() = 0 Then 
		Return;
	EndIf;
	
	Notification = New NotifyDescription(
		"PutEncryptedAfterEncryption",
		ThisObject, Context);
	
	// encrypting for the selected certificates
	Context.CryptoManager.BeginEncryption(
		Notification, Context.SourceDataForEncryption, Certificates);
		
EndProcedure

&AtClient
Procedure PutEncryptedAfterEncryption(EncryptedBinaryData, Context) Export
		
	Object.Encrypted = True;

	// Saving on the server
	WriteFileData(EncryptedBinaryData, New Array);
	If Context.IsNewObject Then
		RepresentDataChange(Object.Ref, DataChangeType.Create);
	Else
		RepresentDataChange(Object.Ref, DataChangeType.Update);
	EndIf;
EndProcedure

&AtServer
Function EncryptAtServer(CertificateData, ErrorText)
	Certificates = New Array();
	For Each CertificateDataItem In CertificateData Do
		Certificates.Add(New CryptoCertificate(CertificateDataItem));
	EndDo;
	
	CryptoManager = New CryptoManager("", "", 75);
	Data = GetFileData();
	If Data.Count() = 0 Then
		ErrorText = "There is no file data!!!";
		Return False;
	EndIf;
	FileBinaryData = Data[0];
	Data.Delete(0);
	
	// encrypting
	EncryptedBinaryData = CryptoManager.Encrypt(FileBinaryData, Certificates);

	// Saving on the server
	Object.Encrypted = True;
	WriteFileData(EncryptedBinaryData, Data);
	Return True;
EndFunction

&AtClient
Procedure Encrypt(Command)
	
	Notification = New NotifyDescription(
		"EncryptAfterExtensionAttach",
		ThisObject);
	BeginAttachingCryptoExtension(Notification);
	
EndProcedure

&AtClient
Procedure EncryptAfterExtensionAttach(Result, AdditionalParameters) Export	
	
	If Not Result Then
		UserNotification = New UserMessage;
		UserNotification.Text = "The cryptography extension must be installed for the requested operation";
		UserNotification.Message();
		Return;
	EndIf;
	
	If Object.Encrypted Then
		UserNotification = New UserMessage;
		UserNotification.Text = "The file is already encrypted";
		UserNotification.Message();
		Return;
	EndIf;
	
	If Object.Signed Then
		UserNotification = New UserMessage;
		UserNotification.Text = "The file is signed, encryption is prohibited";
		UserNotification.Message();
		Return;
	EndIf;
	
	// Building a list of certificates that can be used to decrypt the file
	FormParameters = New ValueList;
	FormParameters.Add(CryptoCertificateStoreType.RecipientCertificates);
	FormParameters.Add(CryptoCertificateStoreType.PersonalCertificates);
	GetCertificateList(FormParameters, True, "EncryptCompletion");
EndProcedure

&AtClient
Procedure EncryptCompletion(Result, Context) Export

	If Result = DialogReturnCode.Cancel Then 
		Return;
	EndIf;
	
	Certificates = Result;
	
	If Certificates = Undefined Or Certificates.Count() = 0 Then 
		Return;
	EndIf;
	
	IsNewObject = Not ValueIsFilled(Object.Ref);
	
	Context = New Structure;
	Context.Insert("IsNewObject", IsNewObject);
	Context.Insert("Certificates", Certificates);
	Context.Insert("CertificateData", New Array());
	UnloadNextCertificateForEncryption(, Context);

EndProcedure

&AtClient
Procedure UnloadNextCertificateForEncryption(UnloadedData, Context) Export
	
	Var ErrorText;
	
	If UnloadedData <> Undefined Then
				
		Context.CertificateData.Add(UnloadedData);
		
	EndIf;
	
	If Context.CertificateData.Count() = Context.Certificates.Count() Then
		
		Result = EncryptAtServer(Context.CertificateData, ErrorText);
	
		If Not Result Then
			UserNotification = New UserMessage;
			UserNotification.Text = ErrorText;
			UserNotification.Message();
			Return;
		EndIf;
		
		If Context.IsNewObject Then
			RepresentDataChange(Object.Ref, DataChangeType.Create);
		Else
			RepresentDataChange(Object.Ref, DataChangeType.Update);
		EndIf;
		
		Return;
		
	EndIf;
	
	CurrentCertificate = Context.Certificates[Context.CertificateData.Count()];			
	
	Notification = New NotifyDescription(
		"UnloadNextCertificateForEncryption",
		ThisObject, Context);
	CurrentCertificate.BeginUnload(Notification);

EndProcedure	

&AtClient
Procedure GetDecrypted(Command)
	// Get data to the client
	// Decrypt it
	// If it is binary data, pass it to the server
	// Put it into a file
	If Not TypeOf(Object.Owner) = Type("CatalogRef.Counterparties") Then 
		UserNotification = New UserMessage;
		UserNotification.Text = "Only counterparty files can be decrypted";
		UserNotification.Message();
		Return;
	EndIf;
	
	Notification = New NotifyDescription(
		"GetDecryptedAfterExtensionAttach",
		ThisObject);
	BeginAttachingCryptoExtension(Notification);
	
EndProcedure

&AtClient
Procedure GetDecryptedAfterExtensionAttach(Result, AdditionalParameters) Export	
	
	If Not Result Then
		UserNotification = New UserMessage;
		UserNotification.Text = "The cryptography extension must be installed for the requested operation";
		UserNotification.Message();
		Cancel = True;
		Return;
	EndIf;
	Data = GetFileData();
	If Data.Count() = 0 Then
		UserNotification = New UserMessage;
		UserNotification.Text = "There is no file data!!!";
		UserNotification.Message();
		Return;
	EndIf;
	FileBinaryData = Data[0];
	Data.Delete(0);
	
	CryptoManager = New CryptoManager();
	Context = New Structure;
	Context.Insert("CryptoManager", CryptoManager);
	Context.Insert("FileBinaryData", FileBinaryData);
		
	Notification = New NotifyDescription(
		"GetDecryptedAfterManagerInitialization",
		ThisObject, Context);	
	CryptoManager.BeginInitialization(Notification, "", "", 75); 
		
EndProcedure

&AtClient
Procedure GetDecryptedAfterManagerInitialization(CryptoManager, Context) Export
		
	RequestPassword(CryptoManager, "GetDecryptedCompletion", Context);
	
EndProcedure

&AtClient
Procedure GetDecryptedCompletion(Result, Context) Export
	If Not Result = DialogReturnCode.OK Then
		Return;
	EndIf;
	
	Notification = New NotifyDescription(
		"GetDecryptedCompletionFileExtensionAttach",
		ThisObject, Context);
	BeginAttachingFileSystemExtension(Notification);		
	
EndProcedure

&AtClient
Procedure GetDecryptedCompletionFileExtensionAttach(Result, Context) Export
	
	// saving the decrypted file to the client file system
	If Result Then
		Dialog = New FileDialog(FileDialogMode.Save);
		Dialog.FullFileName = Object.FileName;
		
		Notification = New NotifyDescription(
			"GetDecryptedAfterFileChoice",
			ThisObject, Context);
		Dialog.Show(Notification);

	Else
		
		Notification = New NotifyDescription(
			"GetDecryptedWithoutExtension",
			ThisObject, Context);
		Context.CryptoManager.BeginDecryption(
			Notification, Context.FileBinaryData);	
			
	EndIf;

EndProcedure

&AtClient
Procedure GetDecryptedAfterFileChoice(ChosenFiles, Context) Export
	
	If ChosenFiles = Undefined Then
		Return;
	EndIf;		
	
	Notification = New NotifyDescription(
			"GetDecryptedWithExtension",
			ThisObject, Context);
	Context.CryptoManager.BeginDecryption(
		Notification, Context.FileBinaryData, ChosenFiles[0]);

EndProcedure

&AtClient
Procedure GetDecryptedWithoutExtension(DecryptedBinaryData, Context) Export
	
	TempStorageAddress = PutToTempStorage(DecryptedBinaryData, UUID);
	FileName = Object.FileName;
	GetFile(TempStorageAddress, FileName, True);	
	
EndProcedure

&AtClient
Procedure GetDecryptedWithExtension(DecryptedFile, Context) Export
	
	; // The file has been decrypted and written to DecryptedFile 
	
EndProcedure


//////////////////////////////////////////////////////////////////////////////// 
// PROCEDURES AND FUNCTIONS 
// 

// the procedure verifies signatures
// - returns True if all signatures passed verification
&AtServer
Function CheckSignatureAtServer()
	Data = GetFileData();
	If Data.Count() = 0 Then
		UserNotification = New UserMessage;
		UserNotification.Text = "There is no file data!!!";
		UserNotification.Message();
		Return False;
	EndIf;
	FileBinaryData = Data[0];
	Data.Delete(0);
	If Data.Count() = 0 Then
		UserNotification = New UserMessage;
		UserNotification.Text = "The file is not signed by anyone";
		UserNotification.Message();
		Return False;
	EndIf;
	CryptoManager = New CryptoManager("", "", 75);
	For Each SignatureBinaryData In Data Do
		CryptoManager.VerifySignature(FileBinaryData, SignatureBinaryData);
	EndDo;
	Return True;
EndFunction

// the procedure saves the file on the server and, if present, the signature files
&AtServer
Procedure WriteFileData(FileBinaryData, SignatureBinaryData)
	CatalogItem = FormAttributeToValue("Object");
	// FileData is changed only if binary data is passed
	If TypeOf(FileBinaryData) = Type("BinaryData") Then
		CatalogItem.FileData = New ValueStorage(FileBinaryData, New Deflation());
	EndIf;

	CatalogItem.Signature = New ValueStorage(SignatureBinaryData, New Deflation());
	
	CatalogItem.Write();
	Modified = False;
	ValueToFormAttribute(CatalogItem, "Object");     

EndProcedure	

// the procedure gets the file and, if present, the signature files from the server
// as an array of binary data; the file comes first
&AtServer
Function GetFileData()
	Data = New Array;
	CatalogItem = FormAttributeToValue("Object");
	FileBinaryData = CatalogItem.FileData.Get();
	If TypeOf(FileBinaryData) = Type("BinaryData") Then
		Data.Add(FileBinaryData);
		SignatureFiles = CatalogItem.Signature.Get();
		If TypeOf(SignatureFiles) = Type("Array") Then
			For Each SignatureFile In SignatureFiles Do
				If TypeOf(SignatureFile) = Type("BinaryData") Then
					Data.Add(SignatureFile);
				EndIf;
			EndDo;
		EndIf;
	EndIf;
	
	Return Data;
EndFunction
	
// Interactive formation of the cryptography certificate list
// SelectionParameters - list of storage types whose certificates may participate in the selection
// MultipleChoice
&AtClient
Procedure GetCertificateList(SelectionParameters, MultipleChoice, CompletionProcedureName, Context = Undefined)
	FormParameters = New Structure;
	FormParameters.Insert("MultipleChoice", MultipleChoice);
	CertificateListForm = GetForm("Catalog.StoredFiles.Form.CertificateList", FormParameters);
	CertificateListForm.Setup(SelectionParameters);
	CertificateListForm.CallbackDescriptionOnClose =
		New NotifyDescription(CompletionProcedureName, ThisObject, Context);
	CertificateListForm.Open();
EndProcedure

// The procedure extracts object data from the temporary storage,
// modifies the catalog item and writes it.
// 
// Parameters: 
//  TempStorageAddress - String - temporary storage address. 
// 
// Return value: 
//  None.
&AtServer
Procedure PutFileToObject(TempStorageAddress)
	CatalogItem = FormAttributeToValue("Object");
	BinaryData = GetFromTempStorage(TempStorageAddress);
	CatalogItem.FileData = New ValueStorage(BinaryData, New Deflation());
	File = New File(CatalogItem.FileName);
	CatalogItem.FileName = File.Name;
	CatalogItem.Signature = New ValueStorage(Undefined, New Deflation());
	CatalogItem.Encrypted = False;
	CatalogItem.Signed = False;
	CatalogItem.Write();
	Modified = False;
	DeleteFromTempStorage(TempStorageAddress);
	ValueToFormAttribute(CatalogItem, "Object");     
EndProcedure

// interactive input of the password that protects the private key of a cryptography certificate
// puts the entered password into the Password parameter of the call
// returns True if the password has been entered
&AtClient
Procedure RequestPassword(CertificateManager, CompletionProcedureName, Context = Undefined)
	PasswordEntered = False;
	PasswordForm = GetForm("Catalog.StoredFiles.Form.PasswordForm");
	PasswordForm.CertificatesManager = CertificateManager;
	PasswordForm.CallbackDescriptionOnClose =
		New NotifyDescription(CompletionProcedureName, ThisObject, Context);
	PasswordForm.Open();
EndProcedure

// The function returns the file name from the full path
// 
// Parameters: 
//  FullFilePath - String - full path to the file. 
// 
// Return value: 
//  String - file name.
&AtClient
Function GetFileName(FullFilePath)
	
	If FullFilePath = "" Then
		Return "";
	EndIf;
	
	SeparatorPosition = StrFind(FullFilePath, 
		GetPathSeparator(), 
		SearchDirection.Backward);
		
	If SeparatorPosition = 0 Then
		Return FullFilePath;
	EndIf;
	
	Return Right(FullFilePath, 
		StrLen(FullFilePath) - SeparatorPosition);
	
	EndFunction
