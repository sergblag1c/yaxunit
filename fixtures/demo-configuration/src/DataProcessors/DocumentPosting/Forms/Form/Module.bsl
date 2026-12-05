
//Posting the documents 
&AtClient
Procedure PostDocumentsExecute(Command)
	
	If Object.SelectedDocuments.Count() = 0 Then
		ShowMessageBox( ,
			"No documents selected!");
		Return;
	EndIf;	
	
	If Not ValueIsFilled(StartDate) Or Not ValueIsFilled(EndDate) Then
		ShowMessageBox( ,
			"Invalid interval!");
		Return;
	EndIf;	
	
	If StartDate > EndDate Then
		ShowMessageBox( ,
			"Invalid interval!");
		Return;
	EndIf;	
	
	//Posting the documents in a loop over the days of the selected interval
	PostedCount = 0;
	PostingDate = StartDate;
	While PostingDate <= EndDate Do
		
		UserInterruptProcessing();
		Status("Posting for " 
			+ Format(PostingDate, "DLF=DD") 
			+ Chars.LF 
			+ "Posted: " 
			+ PostedCount);
				  
		//Calling the posting on the server for one day		  
		CurrentPostedCount = 0;		  
		PostOnServer(PostingDate, CurrentPostedCount);
		PostedCount = PostedCount + CurrentPostedCount;
		
		PostingDate = PostingDate + 24 * 60 * 60;	
		
	EndDo;
	
	Status("Document posting completed"
		+ Chars.LF 
		+ "Posted: " 
		+ PostedCount);
EndProcedure

//Posting the documents for one day 
&AtServer
Procedure PostOnServer(PostingDate, CurrentPostedCount)
	DataProcessorObject = FormAttributeToValue("Object");
	DataProcessorObject.PostDocuments(PostingDate, EndOfDay(PostingDate), CurrentPostedCount);
EndProcedure

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	StartDate = BegOfDay(CurrentDate());
	EndDate = BegOfDay(CurrentDate());
	PostingMode = "Posted";
	
	//Preparing the list of document types
	DataProcessorObject = FormAttributeToValue("Object");
	DataProcessorObject.FillList();
	ValueToFormAttribute(DataProcessorObject, "Object");
EndProcedure

//Removing the documents from the selected list
&AtClient
Procedure RemoveFromSelected()
	For Each ItemID In Items.SelectedDocuments.SelectedRows Do
		Object.SelectedDocuments.Delete(Object.SelectedDocuments.FindByID(ItemID)); 
	EndDo;	
EndProcedure

//Adding the documents to the selected list
&AtClient
Procedure AddToSelected()
	For Each ItemID In Items.DocumentsList.SelectedRows Do
		Item = Object.DocumentsList.FindByID(ItemID);
		If Object.SelectedDocuments.FindByValue(Item.Value) <> Undefined Then
			Continue;
		EndIf;	
		Object.SelectedDocuments.Add(Item.Value, Item.Presentation);
	EndDo;	
	Object.SelectedDocuments.SortByPresentation();
EndProcedure

&AtClient
Procedure SelectedDocumentsChoice(Item, SelectedRow, Field, StandardProcessing)
	RemoveFromSelected();
EndProcedure

&AtClient
Procedure DocumentsListChoice(Item, SelectedRow, Field, StandardProcessing)
	AddToSelected();
EndProcedure

&AtClient
Procedure RemoveFromSelectedExecute(Command)
	RemoveFromSelected();
EndProcedure

&AtClient
Procedure AddToSelectedExecute(Command)
	AddToSelected();
EndProcedure
