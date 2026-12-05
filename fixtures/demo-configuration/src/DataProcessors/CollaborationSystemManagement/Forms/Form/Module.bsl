&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	If InfoBaseUsers.CurrentUser().Name = "" Then
		Cancel = True;
		Return;
	EndIf;
	
	If Not AccessRight("RegistrationInCollaborationSystem", Metadata) Then
		Cancel = True;
		Return;
	EndIf;
	
	ServerAddress = "wss://1cdialog.com:443";
	InfoBaseName = Metadata.BriefInformation;
	
	If CollaborationSystem.InformationBaseIsRegistered() Then
		Items.Pages.CurrentPage = Items.CancelRegistrationPage;
	Else
		Caption = "Registration in the collaboration system";
		Items.Pages.CurrentPage = Items.CodeRequestPage;
	EndIf;
	
EndProcedure

&AtClient
Procedure GetRegistrationCode(Command)
	
	RegistrationParameters = New CollaborationSystemInfoBaseRegistrationParameters();
	RegistrationParameters.ServerAddress = ServerAddress;
	RegistrationParameters.Email = EmailAddress;
	RegistrationParameters.InfobaseName = InfoBaseName;
	
	Notification = New NotifyDescription("RegistrationCodeSent", ThisObject);
	CollaborationSystem.BeginInfoBaseRegistration(Notification, RegistrationParameters);
	
EndProcedure

&AtClient
Procedure RegistrationCodeSent(RegistrationCompleted, MessageText, AdditionalParameters) Export
	
	Notification = New NotifyDescription("CodeSentMessageShown", ThisObject);
	ShowMessageBox(Notification, MessageText);
	
EndProcedure

&AtClient
Procedure CodeSentMessageShown(AdditionalParameters) Export
	
	Items.Pages.CurrentPage = Items.RegistrationPage;
	
EndProcedure

&AtClient
Procedure Register(Command)
	
	RegistrationParameters = New CollaborationSystemInfoBaseRegistrationParameters();
	RegistrationParameters.ServerAddress = ServerAddress;
	RegistrationParameters.Email = EmailAddress;
	RegistrationParameters.InfobaseName = InfoBaseName;
	RegistrationParameters.ActivationCode = RegistrationCode;
	
	Notification = New NotifyDescription("Registered", ThisObject);
	CollaborationSystem.BeginInfoBaseRegistration(Notification, RegistrationParameters);
	
EndProcedure

&AtClient
Procedure Registered(RegistrationCompleted, MessageText, AdditionalParameters) Export
	
	If Not RegistrationCompleted Then
		ShowMessageBox(, MessageText);
		Return;
	EndIf;
	
	RunInitialization();
	
	AssistantClient.OnSystemStart();
	
	Close();

EndProcedure

&AtServerNoContext
Procedure RunInitialization()
	
	Assistant.Initialize();

EndProcedure

&AtClient
Procedure CancelRegistration(Command)
	
	Notification = New NotifyDescription("RegistrationCancelled", ThisObject);
	CollaborationSystem.BeginInfoBaseRegistrationCancellation(Notification);
	
EndProcedure

&AtClient
Procedure RegistrationCancelled(AdditionalParameters) Export
	
	Assistant.Deinitialize();
	Close();

EndProcedure


&AtClient
Procedure EMailOnTextEdit(Item, Text, StandardProcessing)
	
	Items.GetRegistrationCode.Enabled =
		Not IsBlankString(ServerAddress) And
		Not IsBlankString(Text) And
		Not IsBlankString(InfoBaseName);

	Items.Register.Enabled = 
		Not IsBlankString(ServerAddress) And
		Not IsBlankString(Text) And
		Not IsBlankString(InfoBaseName) And
		Not IsBlankString(RegistrationCode);

EndProcedure

&AtClient
Procedure ServerAddressOnTextEdit(Item, Text, StandardProcessing)
	
	Items.GetRegistrationCode.Enabled =
		Not IsBlankString(Text) And
		Not IsBlankString(EmailAddress) And
		Not IsBlankString(InfoBaseName);
		
	Items.Register.Enabled = 
		Not IsBlankString(Text) And
		Not IsBlankString(EmailAddress) And
		Not IsBlankString(InfoBaseName) And
		Not IsBlankString(RegistrationCode);

EndProcedure

&AtClient
Procedure InfobaseNameOnTextEdit(Item, Text, StandardProcessing)
	
	Items.GetRegistrationCode.Enabled =
		Not IsBlankString(ServerAddress) And
		Not IsBlankString(EmailAddress) And
		Not IsBlankString(Text);

	Items.Register.Enabled = 
		Not IsBlankString(ServerAddress) And
		Not IsBlankString(EmailAddress) And
		Not IsBlankString(Text) And
		Not IsBlankString(RegistrationCode);

EndProcedure

&AtClient
Procedure RegistrationCodeOnTextEdit(Item, Text, StandardProcessing)
	
	Items.Register.Enabled = 
		Not IsBlankString(ServerAddress) And
		Not IsBlankString(EmailAddress) And
		Not IsBlankString(InfoBaseName) And
		Not IsBlankString(Text);

EndProcedure


&AtClient
Procedure DisconnectionConfirmationOnChange(Item)
	
	Items.CancelRegistration.Enabled = DisconnectionConfirmation;

EndProcedure
