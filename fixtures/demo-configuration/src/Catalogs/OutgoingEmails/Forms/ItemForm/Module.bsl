&AtServerNoContext
Function GetContactPersonByRecipient(Recipient)
	Query = New Query;
	Query.Text =
	"SELECT
	|	Counterparties.ContactPerson
	|FROM
	|	Catalog.Counterparties AS Counterparties
	|WHERE
	|	Counterparties.Ref = &Recipient";
	Query.Parameters.Insert("Recipient", Recipient);
	Selection = Query.Execute().Select();
	ContactPerson = "";
	If Selection.Next() Then
		ContactPerson = Selection.ContactPerson;
	EndIf;
	Return ContactPerson;
EndFunction

&AtServerNoContext
Procedure AddRecipients(Recipient, Recipients)
	Query = New Query;
	Query.Text =
	"SELECT
	|	Counterparties.Email
	|FROM
	|	Catalog.Counterparties AS Counterparties
	|WHERE
	|	Counterparties.Ref ";
	If TypeOf(Recipients) = Type("Array") Then
		Query.Text = Query.Text + "IN (&Recipients)";
	Else
		Query.Text = Query.Text + "= &Recipients";
	EndIf;
	Query.Parameters.Insert("Recipients", Recipients);
	Selection = Query.Execute().Select();
	While Selection.Next() Do
		If Recipient <> "" Then
			Recipient = Recipient + "; ";
		EndIf;
		Recipient = Recipient + Selection.Email;
	EndDo;
EndProcedure

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	If Not ValueIsFilled(Parameters.Key) Then
		Title = "Outgoing email (Creation)";
		Object.Date = CurrentDate();
		ByTemplate = Parameters.Property("ByTemplate");
		IncomingEmail = Parameters.IncomingEmail;
		If ByTemplate = True Then
			Items.FillByTemplate.Visible = True;
			MailWork.FillMailByTemplate(Object, MailContent);
		ElsIf Not ValueIsFilled(IncomingEmail) Then
			MailWork.FillReplyToMail(IncomingEmail, Object, MailContent);
		EndIf;
		Addressees = Parameters.Addressees;
		If Addressees <> Undefined Then
			Query = New Query;
			Query.Text = 
			"SELECT
			|	Counterparties.Email
			|FROM
			|	Catalog.Counterparties AS Counterparties
			|WHERE
			|	Counterparties.Ref IN (&Addressees)
			|	AND Counterparties.Email <> """"";
			Query.SetParameter("Addressees", Addressees);
			Recipient = "";
			Selection = Query.Execute().Select();
			While Selection.Next() Do
				If Recipient <> "" Then
					Recipient = Recipient + "; ";
				EndIf;
				Recipient = Recipient + Selection.Email;
			EndDo;
			Object.Recipient = Recipient;
		EndIf;
	EndIf;
EndProcedure

&AtServer
Procedure OnReadAtServer(CurrentObject)
	Content = CurrentObject.Content.Get();
	Title = CurrentObject.Description + " (Outgoing email)";
	If  MailWork.IsMailSent(CurrentObject.Ref) Then
		Title = Title + " - Sent";
	EndIf;
EndProcedure

&AtServer
Procedure BeforeWriteAtServer(Cancel, CurrentObject, WriteParameters)
	Content = CurrentObject.Content.Get();
	CurrentObject.Content = New ValueStorage(Content, New Deflation());
	CurrentObject.Text = Content.GetText();
EndProcedure

&AtServer
Function SendEmail(ErrorCode)
	If Not Write() Then
		ErrorCode = "WriteError";
		Return False;
	EndIf;
	If Not MailWork.SendMail(Object.Ref) Then
		ErrorCode = "SendError";
		Return False;
	EndIf;
	Title = Title + " - Sent";
	Return True;
EndFunction

&AtClient
Function SendEmailAtClient()
	ErrorCode = "";
	If Not SendEmail(ErrorCode) Then
		If ErrorCode = "SendError" Then
			Buttons = New ValueList;
			Buttons.Add(1, "Set up mail");
			Buttons.Add(2, "Close");
			
			Notification = New NotifyDescription(
				"SendEmailAtClientQuestionCompletion",
				ThisObject);
				
			ShowQueryBox(
				Notification,
				"Internet mail settings are not specified!",
				Buttons,
				,
				1);
		EndIf;
		Return False;
	EndIf;
	
	NavURL = GetURL(Object.Ref);
	ShowUserNotification("Email sent", NavURL, Object.Description);
	NotifyChanged(Object.Ref);
	Return True;
EndFunction

&AtClient
Procedure SendEmailAtClientQuestionCompletion(Result, ExtraParameters) Export
	If Result = 1 Then
		OpenForm("CommonForm.MailSettings");
	EndIf;
EndProcedure

&AtClient
Procedure Send(Command)
	SendEmailAtClient();
EndProcedure

&AtClient
Procedure SendAndClose(Command)
	If Not SendEmailAtClient() Then
		Return;
	EndIf;
	Close();
EndProcedure

&AtClient
Procedure InsertStringAtCurrentPosition(Field, Document, Text)
	Var Start, End;
	
	Field.GetTextSelectionBounds(Start, End);
	Position = Document.GetBookmarkPosition(Start);
	Document.Delete(Start, End);
	Start = Document.GetPositionBookmark(Position);
	Document.Insert(Start, Text);
	Position = Position + StrLen(Text);
	Bookmark = Document.GetPositionBookmark(Position);
	Field.SetTextSelectionBounds(Bookmark, Bookmark);
EndProcedure

&AtClient
Procedure InsertContact(Command)
	If Not ValueIsFilled(Object.Counterparty) Then
		UserNotification = New UserMessage;
		UserNotification.Text = "Select a counterparty";
		UserNotification.Message();
	Else
		ContactPerson = GetContactPersonByRecipient(Object.Counterparty);
		InsertStringAtCurrentPosition(Items.Content, MailContent, ContactPerson + " ");
	EndIf;
EndProcedure

&AtServer
Procedure AfterWriteAtServer(CurrentObject, WriteParameters)
	Title = CurrentObject.Description + " (Outgoing email)";
EndProcedure

&AtClient
Procedure CounterpartyOnChange(Item)
	AddRecipients(Object.Recipient, Object.Counterparty);
EndProcedure

&AtClient
Procedure MarkImportant(Command)
	Var Start, End;
	
	AllImportant = True;
	Items.Content.GetTextSelectionBounds(Start, End);
	If Start = End Then
		Return;
	EndIf;
	
	TextItems = New Array();
	For Each TextItem In MailContent.GenerateItems(Start, End) Do
		If Type(TextItem) = Type("FormattedDocumentText") Then
			TextItems.Add(TextItem);
		EndIf;
	EndDo;
	
	For Each TextItem In TextItems Do
		If TextItem.Font.Bold <> True And
			TextItem.TextColor <> New Color(255, 0, 0) Then
			AllImportant = False;
			Break;
		EndIf;
	EndDo;
	
	For Each TextItem In TextItems Do
		TextItem.Font = New Font(TextItem.Font, , , Not AllImportant);
		TextItem.TextColor = New Color(?(AllImportant, 0, 255), 0, 0);
	EndDo;
EndProcedure

&AtClient
Procedure FillByTemplate(Command)
	If Not ValueIsFilled(Object.Counterparty) Then
		UserNotification = New UserMessage;
		UserNotification.Text = "Select a counterparty";
		UserNotification.Message();
	Else
		FindAndReplace("[Counterparty]", Object.Counterparty);
		FindAndReplace("[ContactPerson]", GetContactPersonByRecipient(Object.Counterparty));
	EndIf;
	FindAndReplace("[LetterDate]", Object.Date);
EndProcedure

&AtClient
Procedure FindAndReplace(SearchString, ReplacementString)
	Var InsertedText, FormattingFont, FormattingTextColor, FormattingBackColor, FormattingURL;
	
	SearchResult = MailContent.FindText(SearchString);
	While ((SearchResult <> Undefined) And (SearchResult.BeginBookmark <> Undefined) And (SearchResult.EndBookmark <> Undefined)) Do
		NextSearchPosition = MailContent.GetBookmarkPosition(SearchResult.BeginBookmark) + StrLen(ReplacementString);
		FormattingItems = MailContent.GetItems(SearchResult.BeginBookmark, SearchResult.EndBookmark);
		For Each FormattingItem In FormattingItems Do
			If Type(FormattingItem) = Type("FormattedDocumentText") Then
				FormattingFont = FormattingItem.Font;
				FormattingTextColor = FormattingItem.TextColor;
				FormattingBackColor = FormattingItem.BackColor;
				FormattingURL = FormattingItem.URL;
				Break;
			EndIf;
		EndDo;	
		MailContent.Delete(SearchResult.BeginBookmark, SearchResult.EndBookmark);
		InsertedText = MailContent.Insert(SearchResult.BeginBookmark, ReplacementString);
		If InsertedText <> Undefined And FormattingFont <> Undefined Then
			InsertedText.Font = FormattingFont;
		EndIf;
		If InsertedText <> Undefined And FormattingTextColor <> Undefined Then
			InsertedText.TextColor = FormattingTextColor;
		EndIf;
		If InsertedText <> Undefined And FormattingBackColor <> Undefined Then
			InsertedText.BackColor = FormattingBackColor;
		EndIf;
		If InsertedText <> Undefined And FormattingURL <> Undefined Then
			InsertedText.URL = FormattingURL;
		EndIf;
		
		SearchResult = MailContent.FindText(SearchString, MailContent.GetPositionBookmark(NextSearchPosition));
	EndDo;
EndProcedure

&AtClient
Procedure BeforeClose(Cancel, ApplicationExit, WarningText, StandardProcessing)

	If Modified Then
		Cancel = True;
		If ApplicationExit = True Then
			WarningText = "The email has been modified. All changes will be lost.";
		Else
			StandardProcessing = False;
			NotificationDescription = New NotifyDescription("AnswerToQuestion", ThisObject);
			QuestionText = "The email has been modified. Save the changes?";
			Mode = QuestionDialogMode.YesNoCancel;
			ShowQueryBox(NotificationDescription, QuestionText, Mode, 0);
		EndIf;
	EndIf;

EndProcedure

&AtClient
Procedure AnswerToQuestion(Answer, ExtraParameters) Export
	If Answer = DialogReturnCode.Yes Then
		Write();
		Modified = False;
		Close();
	ElsIf Answer = DialogReturnCode.No Then
		Modified = False;
		Close();
	ElsIf Answer = DialogReturnCode.Cancel Then
		
	EndIf;
EndProcedure
