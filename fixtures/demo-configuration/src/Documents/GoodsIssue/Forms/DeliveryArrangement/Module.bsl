
&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	DocumentDate = Parameters.DocumentDate;
	SpreadsheetDocument = Documents.GoodsIssue.GetTemplate("DeliveryForm");
	SpreadsheetDocument.Area("ДатаОформления").Value = DocumentDate;
EndProcedure

&AtClient
Procedure SpreadsheetDocumentOnChangeAreaContent(Area, AdditionalParameters)
	If Area.Name = "ДатаДоставки" Then
		SpreadsheetDocument.Area("СрокДоставки").Value = 
		    Number(SpreadsheetDocument.Area("ДатаДоставки").Value - BegOfDay(DocumentDate)) / (24 * 60 * 60);
	ElsIf Area.Name = "СрокДоставки" Then
		SpreadsheetDocument.Area("ДатаДоставки").Value = 
		    BegOfDay(DocumentDate) + SpreadsheetDocument.Area("СрокДоставки").Value * 24 * 60 * 60;
	EndIf	
EndProcedure

&AtClient
Procedure OnOpen(Cancel)
	Items.SpreadsheetDocument.CurrentArea = SpreadsheetDocument.Area("Адрес");
EndProcedure

&AtClient
Procedure PrintDocumentPackage(Command)
	Package = PrintDocumentPackageOnServer();
	Package.Print(PrintDialogUseMode.Use);
EndProcedure

&AtServer
Function PrintDocumentPackageOnServer()
	Package = New RepresentableDocumentBatch;
	
	Package.Content.Add().Data = PutToTempStorage(SpreadsheetDocument, UUID);
	
	DeliveryNote = New SpreadsheetDocument;
	Parameters.Document.GetObject().PrintForm(DeliveryNote);
	Package.Content.Add().Data = PutToTempStorage(DeliveryNote, UUID);
	
	Return Package;
EndFunction
