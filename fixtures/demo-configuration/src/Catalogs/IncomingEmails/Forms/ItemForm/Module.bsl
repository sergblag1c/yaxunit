
&AtClient
Var WasRead;

&AtClient
Procedure ReplyExecute(Command)
	FormParameters = New Structure("IncomingEmail", Object.Ref);
	OpenForm("Catalog.OutgoingEmails.Form.ItemForm", FormParameters);
	Close();
EndProcedure


&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	If Not ValueIsFilled(Parameters.Key) Then
		Filter = New Structure("Email", Parameters.Key);
		WasRead = InformationRegisters.IncomingEmailsState.Get(Filter).IsRead;
		If Not WasRead Then
			RecordSet = InformationRegisters.IncomingEmailsState.CreateRecordSet();
			RecordSet.Filter.Email.Set(Parameters.Key);
			Record = RecordSet.Add();
			Record.Email = Parameters.Key;
			Record.IsRead = True;
			RecordSet.Write();
		EndIf;
		If Object.ContentType = Enums.IncomingEmailContentType.Text Then
			EmailText = Object.Text;
			Items.MainGroup.CurrentPage = Items.TextGroup;
		Else
			HTMLContent = Object.Text;
			Items.MainGroup.CurrentPage = Items.HTMLGroup;
		EndIf;
	EndIf;		
EndProcedure


&AtClient
Procedure OnOpen(Cancel)
	If Not WasRead Then
		NotifyChanged(Object.Ref);
		//Notify("UpdateIncomingEmailsList");
	EndIf;
EndProcedure
