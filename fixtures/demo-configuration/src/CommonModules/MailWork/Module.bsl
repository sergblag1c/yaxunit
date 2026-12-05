// Get the profile and the sender name for the current settings.
//
// Parameters:
// SenderName - String - the default mail message sender name is returned in this parameter.
// UseIMAP - Boolean - the flag of using IMAP for mail processing is returned in this parameter.
//
// Returns:
// InternetMailProfile - property set for connecting to the mail server, filled with the current settings (see the corresponding constants).
Function GetProfile(SenderName = "", UseIMAP = False) Export
	Query = New Query;
	Query.Text = "SELECT
	               |	Constants.SMTPServerAddress,
	               |	Constants.SMTPPort,
	               |	Constants.SMTPUser,
	               |	Constants.SMTPPassword,
	               |	Constants.POP3ServerAddress,
	               |	Constants.POP3Port,
	               |	Constants.POP3User,
	               |	Constants.POP3Password,
				   |	Constants.IMAPServerAddress,
				   |	Constants.IMAPPort,
				   |	Constants.IMAPUser,
				   |	Constants.IMAPPassword,
				   |	Constants.SSLIMAP,
				   |	Constants.UseIMAP,
	               |	Constants.InternetMailTimeout,
	               |	Constants.MailSenderName,
                   |    Constants.SSLPOP3,
                   |    Constants.SSLSMTP,
                   |    Constants.IMAPSecureAuthenticationOnly,
                   |    Constants.POP3SecureAuthenticationOnly,
                   |    Constants.SMTPSecureAuthenticationOnly                   
	               |FROM
	               |	Constants AS Constants";
	Selection = Query.Execute().Select();
	Selection.Next();
	
	Profile = New InternetMailProfile;
    
	Profile.SMTPServerAddress = Selection.SMTPServerAddress;
	Profile.SMTPPort = Selection.SMTPPort;
	Profile.SMTPUseSSL = Selection.SSLSMTP;
    Profile.SMTPPassword = Selection.SMTPPassword;
	Profile.SMTPUser = Selection.SMTPUser;
	Profile.SMTPSecureAuthenticationOnly = 
            Selection.SMTPSecureAuthenticationOnly;    
    
	Profile.IMAPServerAddress = Selection.IMAPServerAddress;
	Profile.IMAPPort = Selection.IMAPPort;
	Profile.IMAPUseSSL = Selection.SSLIMAP;
	Profile.IMAPUser = Selection.IMAPUser;
	Profile.IMAPPassword = Selection.IMAPPassword;
	Profile.IMAPSecureAuthenticationOnly = 
            Selection.IMAPSecureAuthenticationOnly;	
	
	Profile.POP3ServerAddress = Selection.POP3ServerAddress;
	Profile.POP3Port = Selection.POP3Port;
    Profile.POP3UseSSL = Selection.SSLPOP3;
	Profile.Password = Selection.POP3Password;
	Profile.User = Selection.POP3User;
	Profile.POP3SecureAuthenticationOnly = 
            Selection.POP3SecureAuthenticationOnly;
	
	Profile.Timeout = Selection.InternetMailTimeout;
    
	SenderName = Selection.MailSenderName;
	UseIMAP = Selection.UseIMAP;
    
	Return Profile;
EndFunction

// Get the IDs of the previously loaded mails.
//
// Returns:
// Array of String - IDs of the mails loaded into the system.
Function GetLoadedMailIDs() Export
	IDs = New Array();
	Query = New Query;
	Query.Text = "SELECT MessageID FROM Catalog.IncomingEmails";
	Selection = Query.Execute().Select();
	While Selection.Next() Do
		IDs.Add(Selection.MessageID);
	EndDo;
	Return IDs;
EndFunction

// Get new mails from the specified profile.
//
// Parameters:
// Profile - InternetMailProfile - description of the connection to the mail server to get the mails from.
// UseIMAP - Boolean - the flag of using IMAP.
// Mailbox - String - the mailbox to get the mails from.
//
// Returns:
// Number - number of received mails.
Function GetNewMails(Profile, UseIMAP, Mailbox) Export
	Mail = New InternetMail;
	
	Try
		If UseIMAP Then
			Mail.Connect(Profile, InternetMailProtocol.IMAP);
			If Mailbox = "" Then
				Mailbox = "INBOX";
			EndIf;
			Mail.CurrentMailbox = Mailbox;
		Else;
			Mail.Connect(Profile, InternetMailProtocol.POP3);
		EndIf;
	Except
		UserMessage = New UserMessage();
		UserMessage.Text = "Error connecting to the mail server. Check the settings.";
		UserMessage.Message();
		Return 0;
	EndTry;
	
	LoadedMails = GetLoadedMailIDs();
	NewMailIDs = Mail.GetIDs(LoadedMails);
	If NewMailIDs.Count() = 0 Then
		Return 0;
	EndIf;
	Mails = Mail.Select(False, NewMailIDs);
	For Each MailItem In Mails Do 
		MailObject = Catalogs.IncomingEmails.CreateItem();
		MailObject.MessageID = MailItem.ID[0];
		MailObject.Description = MailItem.Subject;
		MailObject.Date = MailItem.Date;
		MailObject.Sender = MailItem.Sender;		
		If UseIMAP Then
		    MailObject.Mailbox = "IMAP/" + Mailbox;
		Else
			MailObject.Mailbox = "POP3";
		EndIf;
		For Each TextItem In MailItem.Texts Do
			If TextItem.TextType = InternetMailTextType.HTML Then
				MailObject.ContentType = Enums.IncomingEmailContentType.HTML;
				Text = TextItem.Text;
				If Find(Text, "<HTML>") = 0 Then
					Text = "<HTML><BODY>" + Text + "</BODY></HTML>";
				EndIf;
				Attachments = New Array;
				// process attachments to build the HTML correctly
				For Each Attachment In MailItem.Attachments Do
					ID = "cid:" + Attachment.ID;
					If Find(Text, ID) <> 0 Then
						Attachments.Add(Attachment);
					EndIf;
				EndDo;
				Break;
			ElsIf TextItem.TextType = InternetMailTextType.PlainText Then
				MailObject.ContentType = Enums.IncomingEmailContentType.Text;
				Text = TextItem.Text;
			EndIf;
		EndDo;
		
		
		BeginTransaction();
		MailObject.SetNewObjectRef(Catalogs.IncomingEmails.GetRef());
		If MailObject.ContentType = Enums.IncomingEmailContentType.HTML Then
			For Each Attachment In Attachments Do
				AttachmentObject = Catalogs.MailAttachments.CreateItem();
				AttachmentObject.Owner = MailObject.GetNewObjectRef();
				AttachmentObject.Description = Attachment.Name;
				AttachmentObject.Data = New ValueStorage(Attachment.Data, New Deflation());
				AttachmentObject.Write();
				ID = """cid:" + Attachment.ID + """";
				NewID = GetURL(AttachmentObject.Ref, "Data");
				Text = StrReplace(Text, ID, "'" + NewID + "'");
			EndDo;	
		EndIf;
		MailObject.Text = Text;
		MailObject.Write();
		CommitTransaction();
	EndDo;
	Mail.Disconnect();
	Return Mails.Count();
EndFunction

// Create an internet mail message.
//
// Parameters:
// Mail - CatalogRef.OutgoingEmails - the catalog item to build the InternetMailMessage object from.
// Sender - String - the mail message sender name
//
// Returns:
// InternetMailMessage - the mail message ready to be sent.
Function CreateInternetMailMessage(Mail, Sender) Export
	Var HTML, Pictures;
	Message = New InternetMailMessage;
	Message.Subject = Mail.Description;
	Message.Sender = Sender;
	
	Recipients = TrimAll(Mail.Recipient);
	While Recipients <> "" Do
		Position = Find(Recipients, ";");
		If Position = 0 Then
			Recipient = Recipients;
			Recipients = "";
		Else
			Recipient = TrimR(Left(Recipients, Position - 1));
			Recipients = TrimL(Mid(Recipients, Position + 1));
		EndIf;
		If Recipient <> "" Then
			Message.Recipients.Add(Recipient);
		EndIf;
	EndDo;
	
	Content = Mail.Content.Get();
	Content.GetHTML(HTML, Pictures);
	For Each Picture In Pictures Do
		Attachment = Message.Attachments.Add(Picture.Value.GetBinaryData());
		Attachment.ID = Picture.Key; 
		HTML = StrReplace(HTML, Picture.Key, "cid:" + Attachment.ID);
	EndDo;		
	
	Text = Message.Texts.Add(HTML);
	Text.TextType = InternetMailTextType.HTML;
	Return Message;
EndFunction

// Send a mail message.
//
// Parameters:
// Mail - CatalogRef.OutgoingEmails - the mail to send.
//
// Returns:
// Boolean - True if the mail was sent successfully, False if the mail server profile is not created.
Function SendMail(Mail) Export
	Var Sender;
	ErrorMessage = "";
	Profile = GetProfile(Sender);
	If Profile.SMTPServerAddress = "" Then
		Return False;
	EndIf;
	Message = CreateInternetMailMessage(Mail, Sender);
	
	InternetMail = New InternetMail;
	InternetMail.Connect(Profile);
	InternetMail.Send(Message);
    InternetMail.Disconnect();
	
	RS = InformationRegisters.OutgoingEmailsState.CreateRecordSet();
	RS.Filter.Email.Set(Mail);
	Record = RS.Add();
	Record.Email = Mail;
	Record.IsSent = True;
	RS.Write();
	Return True;
EndFunction

// Check that the mail has the sent status.
//
// Parameters:
// Mail - CatalogRef.OutgoingEmails - the mail to check the sending status of.
//
// Returns:
// Boolean - True if the mail is sent, False if it is not.
Function IsMailSent(Mail) Export
	Filter = New Structure("Email", Mail);
	Return InformationRegisters.OutgoingEmailsState.Get(Filter).IsSent;
EndFunction

// Prepare the reply form for an existing mail.
//
// Parameters:
// IncomingMail - CatalogRef.IncomingEmails - the mail to reply to.
// OutgoingMail - CatalogRef.OutgoingMail - the form data of the outgoing mail editor.
// Text - FormattedDocument - the text editor field of the outgoing mail editor form.
Procedure FillReplyToMail(IncomingMail, OutgoingMail, Text) Export
	OutgoingMail.Description = "Reply to: " + IncomingMail.Description;
	OutgoingMail.Recipient = IncomingMail.Sender;
	HTML = IncomingMail.Text;
	Attachments = New Structure();
	If IncomingMail.ContentType = Enums.IncomingEmailContentType.HTML Then
		Query = New Query;
		Query.Text = 
			"SELECT
			|	Ref,
			|	Description,
			|	Data
			|FROM
			|	Catalog.MailAttachments
			|WHERE
			|	Owner = &Owner";

		Query.SetParameter("Owner", IncomingMail);
		Selection = Query.Execute().Select();
		PictureNumber = 1;
		While Selection.Next() Do
			URL = GetURL(Selection.Ref, "Data");
			Name = "img" + PictureNumber;
			PictureNumber = PictureNumber + 1;
			Data = Selection.Data.Get();
			HTML = StrReplace(HTML, URL, Name);
			Attachments.Insert(Name, New Picture(Data));
		EndDo;
	EndIf;
	Text.SetHTML(HTML, Attachments);
EndProcedure

// Fill the outgoing mail form by template.
//
// Parameters:
// OutgoingMail - CatalogRef.OutgoingMail - the form data of the outgoing mail editor.
// Text - FormattedDocument - the text editor field of the outgoing mail editor form.
Procedure FillMailByTemplate(OutgoingMail, Text) Export
	OutgoingMail.Description = "Commercial offer of LLC “1000 trinkets”";
	Paragraphs = Text.Items;
	Paragraphs.Add().Items.Add("To [Counterparty]");
	Paragraphs.Add();
	Paragraphs.Add().Items.Add("Dear [ContactPerson]!");
	Paragraphs.Add().Items.Add("We are glad to inform you about our new price offers.");
	Paragraphs.Add();
	Paragraphs.Add().Items.Add("[LetterDate]");
EndProcedure

// Get the list of mailboxes on the IMAP server for the account
//
// Returns:
// Array of String - list of mailboxes
Function GetIMAPMailboxes() Export
	UseIMAP = False;
	Profile = GetProfile(, UseIMAP);
	If NOT UseIMAP Then
		Return New Array;
	EndIf;
	InternetMail = New InternetMail;	
    InternetMail.Connect(Profile, InternetMailProtocol.IMAP);
	Mailboxes = InternetMail.GetMailboxes();	
	InternetMail.Disconnect();
	Return Mailboxes;         
EndFunction

// Create an IMAP mailbox
//
// Parameters:
// Mailbox - String - name of the mailbox to create.
Procedure CreateIMAPMailbox(Mailbox) Export
	Profile = GetProfile();
	InternetMail = New InternetMail;
	InternetMail.Connect(Profile, InternetMailProtocol.IMAP);
    InternetMail.CreateMailbox(Mailbox);
	InternetMail.Disconnect();	
EndProcedure

// Check the mail for new messages
//
// Parameters:
// UseIMAP - Boolean - the flag of using IMAP.
// IMAPMailbox - String - the mailbox to check.
//
// Returns:
// Number - number of received mails.
Function CheckMails(UseIMAP, IMAPMailbox) Export
	Count = 0;
	MailWork.GetMails(Count, UseIMAP, IMAPMailbox);	
	Return Count;
EndFunction

// Get the mails
//
// Parameters:
// Count - Number - number of received mails is returned in this parameter.
// UseIMAP - Boolean - the flag of using IMAP.
// IMAPMailbox - String - the mailbox to get the mails from.
//
// Returns:
// Boolean - True if the profile is filled, False otherwise.
Function GetMails(Count, UseIMAP, IMAPMailbox) Export
	Profile = MailWork.GetProfile();
	If Profile.SMTPServerAddress = "" Then
		Return False;               
	EndIf;

	Count = MailWork.GetNewMails(
	    Profile, UseIMAP, IMAPMailbox);
	Return True;
EndFunction