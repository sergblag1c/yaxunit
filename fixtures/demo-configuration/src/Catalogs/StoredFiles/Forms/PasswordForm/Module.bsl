&AtClient
Var CertificatesManager Export;

&AtClient
Procedure OnOpen(Cancel)
	Password = CertificatesManager.PrivateKeyAccessPassword;
EndProcedure

&AtClient
Procedure OK(Command)
	CertificatesManager.PrivateKeyAccessPassword = Password;
	Close(DialogReturnCode.OK);
EndProcedure
