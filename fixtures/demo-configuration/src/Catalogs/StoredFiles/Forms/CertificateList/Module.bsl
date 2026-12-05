
&AtClient
Var CertificatesMap;
&AtClient
Var SelectionParameters;
&AtClient
Var SelectedCertificate;

//////////////////////////////////////////////////////////////////////////////// 
// Common procedures and functions 
// 

// determines the types of certificate stores whose certificates must be put into the list
// InputSelectionParameters - list of certificate store types
&AtClient
Procedure Setup(InputSelectionParameters) Export
	SelectionParameters = InputSelectionParameters;
EndProcedure

// returns the selection results in the form
// - for multiple choice - an array of certificates
// - for single choice - the selected cryptography certificate
&AtClient
Function GetSelectionResult()
	If Parameters.MultipleChoice Then
		SelectionResult = New Array;
		For Each ValueTableRow In SelectionTable Do
			If ValueTableRow.Selected Then 
				SelectionResult.Add(CertificatesMap[ValueTableRow]);
			EndIf;
		EndDo;
		Return SelectionResult;
	Else
		Return SelectedCertificate;
	EndIf;
EndFunction

//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS 
// 

&AtClient
Procedure OnOpen(Cancel)
	CertificatesMap = New Map;
	// Filling the certificate table
	CryptoManager = New CryptoManager();
	
	Notification = New NotifyDescription(
		"GetCertificatesAfterCryptoManagerCreation",
		ThisObject);
	CryptoManager.BeginInitialization(Notification, "", "", 75);
	
#If Not MobileClient Then
	Items.ShowListButton.Visible = False;
#Else
	Items.ShowListButton.Visible = True;
#EndIf
	
EndProcedure

&AtClient
Procedure GetCertificatesAfterCryptoManagerCreation(CryptoManager, Context) Export	
	
	// checking that the file is not signed with this certificate yet
	
	Context = New Structure;
	Context.Insert("CryptoManager", CryptoManager);
	Context.Insert("StoreReceived", New Array());
	
	GetNextCertificateStore(, Context); 

EndProcedure

&AtClient
Procedure GetCertificatesAfterCertificateListClose(Context) Export	
	
	SelectionTable.Clear();
	GetNextCertificateStore(, Context); 

EndProcedure

&AtClient
Procedure GetNextCertificateStore(Store, Context) Export	
	
	If Store <> Undefined Then
		
		Context.StoreReceived.Add(True);
		
		Notification = New NotifyDescription(
			"AfterStoreCertificatesReceived",
			ThisObject, Context);		
		Store.BeginGetAll(Notification);		
		
	EndIf;
	
	If Context.StoreReceived.Count() = SelectionParameters.Count() Then
		Return;
	EndIf;
	
	CurrentStore = SelectionParameters[Context.StoreReceived.Count()];
	
	Context2 =  New Structure;
	Context2.Insert("CryptoManager", Context.CryptoManager);
	Context2.Insert("StoreReceived", Context.StoreReceived);
	Context2.Insert("Presentation", String(CurrentStore));

	Notification = New NotifyDescription(
		"GetNextCertificateStore",
		ThisObject, Context2);
	Context.CryptoManager.BeginGetCertificateStore(
		Notification, CurrentStore.Value);
	
EndProcedure

&AtClient
Procedure AfterStoreCertificatesReceived(StoreCertificates, Context) Export	
	CurrentDateValue = CurrentDate();
	For Each Certificate In StoreCertificates Do
		If Certificate.EndDate < CurrentDateValue Then 
			Continue; // filtering out expired certificates
		EndIf;
		NewRow = SelectionTable.Add();
		CertificatesMap.Insert(NewRow, Certificate);
		NewRow.CertificatePresentation = Certificate.Subject.CN + " issued by " + Certificate.Issuer.CN + " valid until " + Certificate.EndDate;
		NewRow.StorageType = Context.Presentation;
	EndDo;
EndProcedure	

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	If Parameters.MultipleChoice Then
		Items.PerformSelection.Visible = False;
		Title = "Recipient certificate list";
	Else
		Items.OKButton.DefaultButton = False;
		Items.PerformSelection.DefaultButton = True;
		Items.OKButton.Visible = False;
		Items.Cancel.Visible = False;
		Items.SelectionTableSelected.Visible = False;
		Title = "Certificate for signature creation";
	EndIf;
EndProcedure

&AtClient
Procedure SelectionTableChoice(Item, SelectedRow, Field, StandardProcessing)
	If Not Parameters.MultipleChoice Then
		StandardProcessing = False;
		If Not SelectedRow = Undefined Then 
			SelectedCertificate = CertificatesMap[ SelectionTable[SelectedRow] ];
			Close(SelectedCertificate);
		EndIf;
	EndIf;
EndProcedure

&AtClient
Procedure PerformSelection(Command)
	If Not Parameters.MultipleChoice Then
		CurrentData = Items.SelectionTable.CurrentData;
		If Not CurrentData = Undefined Then 
			SelectedCertificate = CertificatesMap[ CurrentData ];
			Close(SelectedCertificate);
		EndIf;
	EndIf;
EndProcedure

&AtClient
Procedure OK(Command)
	Close(GetSelectionResult());
EndProcedure

&AtClient
Procedure ShowList(Command)
	
#If MobileClient Then
	CryptoManager = New CryptoManager();
	
	Notification = New NotifyDescription(
		"ShowCertificateListAfterCryptoManagerCreation",
		ThisObject);
	CryptoManager.BeginInitialization(Notification, "", "", 1);
#EndIf
	
EndProcedure

#If MobileClient Then

&AtClient
Procedure ShowCertificateListAfterCryptoManagerCreation(CryptoManager, Context) Export	
	
	// checking that the file is not signed with this certificate yet
	
	Context = New Structure;
	Context.Insert("CryptoManager", CryptoManager);
	Context.Insert("StoreReceived", New Array());
	
	Notification = New NotifyDescription(
		"GetCertificatesAfterCertificateListClose",
		ThisObject,
		Context);
	CryptoManager.ShowCertificateList(Notification);

EndProcedure

#EndIf
