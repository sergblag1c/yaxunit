&AtServer
Function PrintForm(CommandParameter)
	SpreadsheetDocument = New SpreadsheetDocument;
	SpreadsheetDocument.DisplayGrid = False;
	SpreadsheetDocument.DisplayHeaders = False;
	
	Formed = False;
	
	For Each ProductRef In CommandParameter Do
		ProductObject = ProductRef.GetObject();
		If ProductObject.IsFolder OR IsBlankString(ProductObject.Barcode) Then 
			Notification = New UserMessage();
			Notification.Text = "No barcode is set for " + String(ProductObject);
			Notification.Field  = "Barcode";
			Notification.SetData(ProductObject);
			Notification.Message();
			Continue;
		EndIf;	
		ProductObject.BarcodePrintForm(SpreadsheetDocument);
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
