&AtServerNoContext
Function GetLastIncomingEmail()
	Query = New Query;
	Query.Text =
		"SELECT TOP 1
		|	IncomingEmails.Ref AS Ref
		|FROM
		|	Catalog.IncomingEmails AS IncomingEmails
		|		INNER JOIN (SELECT
		|		MAX(IncomingEmails.Date) AS MaxDate
		|		FROM
		|			Catalog.IncomingEmails AS IncomingEmails) AS T
		|		ON IncomingEmails.Date = T.MaxDate
		|
		|ORDER BY
		|	Ref";

	QueryResult = Query.Execute();
	DetailRecords = QueryResult.Select();
	If NOT DetailRecords.Next() Then
		Return Catalogs.IncomingEmails.EmptyRef();
	EndIf;
	Return DetailRecords.Ref;
EndFunction

&AtClient
Procedure ReceiveEmails(Command)
	Count = 0;
	If Not MailWorkServerCall.GetMails(Count, UseIMAP, IMAPMailbox) Then
		Buttons = New ValueList;
		Buttons.Add(1, "Configure email");
		Buttons.Add(2, "Close");

		Notification = New NotifyDescription("GetEmailsCommandCompletion", ThisObject);
		ShowQueryBox(Notification, "Internet mail settings are not specified!", Buttons,, 1);
		Return;
	EndIf;

	If Count <> 0 Then
		Items.IncomingList.Refresh();
		ThisForm.RefreshDataDisplay();
		Items.IncomingList.CurrentRow = GetLastIncomingEmail();

		#If Not WebClient And Not MobileClient Then
			OSTaskbar.SetBadge(Count, True);
			OSTaskbar.Flash(3);
		#EndIf
	EndIf;

	ShowUserNotification("New emails: " + Count);
EndProcedure

&AtClient
Procedure GetEmailsCommandCompletion(Result, Parameters) Export
	If Result = 1 Then
		OpenForm("CommonForm.MailSettings");
	EndIf;
EndProcedure

&AtClient
Procedure NewEmail(Command)
	FormParameters = New Structure();
	OpenForm("Catalog.OutgoingEmails.Form.ItemForm", FormParameters, ThisObject);
EndProcedure

&AtClient
Procedure NewEmailFromTemplate(Command)
	FormParameters = New Structure("ByTemplate", True);
	OpenForm("Catalog.OutgoingEmails.Form.ItemForm", FormParameters, ThisObject);
EndProcedure

&AtClient
Procedure Reply(Command)
	If Items.PagesGroup.CurrentPage = Items.IncomingGroup Then
		Email = Items.IncomingList.CurrentRow;
	Else
		Email = Items.OutgoingList.CurrentRow;
	EndIf;
	FormParameters = New Structure("IncomingEmail", Email);
	OpenForm("Catalog.OutgoingEmails.Form.ItemForm", FormParameters, ThisObject);
EndProcedure

&AtClient
Procedure NotificationProcessing(EventName, Parameter, Source)
	If EventName = "RefreshIncomingEmailsList" Then
		Items.IncomingList.Refresh();
	EndIf;
EndProcedure

&AtServerNoContext
Function GetMailboxes()
	Return MailWork.GetIMAPMailboxes();
EndFunction

&AtServer
Procedure LoadMailboxesToChoiceList(ChoiceField)
	ChoiceField.ChoiceList.Clear();
	Try
		Mailboxes = GetMailboxes();
		For Each Mailbox In Mailboxes Do
			ChoiceField.ChoiceList.Add(Mailbox);
		EndDo;
	Except
		ErrorText = "Error filling the IMAP mailbox list: " + ErrorInfo().Description;
		UserMessageObject = New UserMessage;
		UserMessageObject.Text = ErrorText;
		UserMessageObject.Message();
	EndTry
EndProcedure

&AtServer
Procedure CreateMailbox(Mailbox)
	MailWork.CreateIMAPMailbox(Mailbox);
	LoadMailboxesToChoiceList(Items.IMAPMailbox);
EndProcedure

&AtClient
Procedure CreateIMAPMailbox(Command)
	Notification = New NotifyDescription("CreateIMAPMailboxCommandCompletion", ThisObject);
	ShowInputString(Notification, "<New Name>", "Enter the mailbox name")
EndProcedure

&AtClient
Procedure CreateIMAPMailboxCommandCompletion(Mailbox, Parameters) Export
	If Not Mailbox = Undefined Then
		CreateMailbox(Mailbox);
		IMAPMailbox = Mailbox;
		FilterEmailLists();
	EndIf;
EndProcedure

&AtServer
Procedure FillSettings()
	Profile = MailWork.GetProfile(, UseIMAP);
	Items.IMAPMailbox.Enabled = UseIMAP;
	Items.CreateIMAPMailboxCommand.Enabled = UseIMAP;
	FilterEmailLists();
EndProcedure

&AtServer
Procedure SetMailboxFilter(List)
	DeleteMailboxFilter(List);
	FilterItem = List.Filter.Items.Add(Type("DataCompositionFilterItem"));
	FilterItem.LeftValue = New DataCompositionField("Mailbox");
	FilterItem.ComparisonType = DataCompositionComparisonType.Equal;
	FilterItem.Use = True;
	FilterItem.ViewMode = DataCompositionSettingsItemViewMode.Inaccessible;
	If UseIMAP Then
		If IMAPMailbox = "" Then
			IMAPMailbox = "INBOX";
		EndIf;
		FilterItem.RightValue = "IMAP/" + IMAPMailbox;
	Else
		FilterItem.RightValue = "POP3";
	EndIf;
	SessionParameters.IMAPMailbox = IMAPMailbox;
EndProcedure

&AtServer
Procedure DeleteMailboxFilter(List)
	FilterItems = List.Filter.Items;
	CompositionField = New DataCompositionField("Mailbox");
	For Each FilterItem In FilterItems Do
		If FilterItem.LeftValue = CompositionField Then
			FilterItems.Delete(FilterItem);
		EndIf;
	EndDo;
EndProcedure

&AtServer
Procedure FilterEmailLists()
	SetMailboxFilter(IncomingList);
EndProcedure

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	FillSettings();
	LoadMailboxesToChoiceList(Items.IMAPMailbox);
EndProcedure

&AtClient
Procedure MailSettingsProcessing(Command)
	Notification = New NotifyDescription(
		"MailSettingsCommandCompletion", ThisObject);
	OpenForm("CommonForm.MailSettings",,,,,, Notification);
EndProcedure

&AtClient
Procedure MailSettingsCommandCompletion(Result, Parameters) Export
	FillSettings();
EndProcedure

&AtClient
Procedure IMAPMailboxOnChange(Element)
	FilterEmailLists();
EndProcedure
