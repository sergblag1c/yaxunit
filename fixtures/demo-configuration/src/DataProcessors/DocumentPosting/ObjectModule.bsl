//Fills the list of document types
Procedure FillList() Export
	// Creating the document list
	For Each MetadataDocument In Metadata.Documents Do
		
		If MetadataDocument.Posting = Metadata.ObjectProperties.Posting.Allow Then
			DocumentList.Add(MetadataDocument.Name, MetadataDocument.Presentation());
		EndIf;	
		
	EndDo;	
	DocumentList.SortByPresentation();

	Post = "Posted";

EndProcedure	

//Posts the documents from the available list
Procedure PostDocuments(StartDate, EndDate, CurrentPostedCount) Export
	
	For Each DocumentListItem In SelectedDocuments Do
		
		Selection = Documents[DocumentListItem.Value].Select(StartDate, EndDate);
		
		While Selection.Next() Do
			
			If Post = "Posted" And Not Selection.Posted Then
				Continue;
			EndIf;
			
			If Post = "NotPosted" And Selection.Posted Then
				Continue;
			EndIf;
			
			DocumentObject = Selection.GetObject();
			DocumentObject.Write(DocumentWriteMode.Posting);
			CurrentPostedCount = CurrentPostedCount + 1;
		EndDo;	
		
	EndDo;	
	
EndProcedure
