&AtServer
Function PrintForm(CommandParameter)
	SpreadsheetDocument = New SpreadsheetDocument;
	SpreadsheetDocument.DisplayGrid = False;
	SpreadsheetDocument.Protection = False;
	SpreadsheetDocument.ReadOnly = False;
	SpreadsheetDocument.DisplayHeaders = False;
	
	Formed = False;
	
	For Each DocumentRef In CommandParameter Do
		DocumentObject = DocumentRef.GetObject();
		If Not DocumentObject.Posted Then
			UserMsg = New UserMessage();
			UserMsg.Text = "Document is not posted: " + String(DocumentObject);
			UserMsg.DataKey = DocumentRef;
			UserMsg.Message();
			Continue;
		EndIf;	
		DocumentObject.PrintForm(SpreadsheetDocument);
		Formed = True;
	EndDo;	
	
	If Formed Then
		Return SpreadsheetDocument;
	Else 	
		Return Undefined;
	EndIf;	
	
EndFunction

&AtClient
Procedure CommandProcessing(CommandParameter, CommandExecutionParameters)
	SpreadsheetDocument = PrintForm(CommandParameter);
	
	If SpreadsheetDocument <> Undefined Then
		SpreadsheetDocument.Show();
	EndIf;	
	
EndProcedure
