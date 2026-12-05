&AtClient
Procedure LoadCertificate(Command)
	Notification = New NotifyDescription("LoadCertificateCompletion", ThisObject);
	BeginPutFile(Notification, , "", True, UUID);
EndProcedure

&AtClient
Procedure LoadCertificateCompletion(Result, TempStorageAddress, SelectedName, AdditionalParameters) Export
	If Result Then
		CertificateAddress = TempStorageAddress;
		CertificateLoadedFlag = Not IsBlankString(CertificateAddress);
	EndIf;
EndProcedure


&AtServer
Procedure OnWriteAtServer(Cancel, CurrentObject, WriteParameters)
	If CertificateAddress <> "" Then
		BinaryData = GetFromTempStorage(CertificateAddress);
		Constants.IOSMobileAppCertificate.Set(New ValueStorage(BinaryData, New Deflation()));
	EndIf;
EndProcedure


&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	Certificate = Constants.IOSMobileAppCertificate.Get().Get();
	CertificateLoadedFlag = ValueIsFilled(Certificate);
	UsePushNotificationsOnChangeAtServer();

EndProcedure


&AtClient
Procedure UsePushNotificationsOnChange(Item)
	UsePushNotificationsOnChangeAtServer();
EndProcedure


&AtServer
Procedure UsePushNotificationsOnChangeAtServer()
	If Object.UsePushNotifications = Enums.PushNotifications.UseAuxiliaryService Then
		Items.Local.Visible = False;
		Items.Service.Visible = True;
	ElsIf Object.UsePushNotifications = Enums.PushNotifications.SendDirectly Then
		Items.Local.Visible = True;
		Items.Service.Visible = False;
	Else
		Items.Local.Visible = False;
		Items.Service.Visible = False;
	EndIf;
EndProcedure


&AtClient
Procedure GetLogin(Command)
	GoToURL("https://pushnotifications.1c.com/push/publishers/new");
EndProcedure
