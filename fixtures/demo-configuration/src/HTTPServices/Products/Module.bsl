
Function ProductPathGET(Request)
	
	Var Response, Selection, XMLText;

	Try
		
		If Request.URLParameters["*"] = "" Then
			Selection = GetProductsByCodeAndParent(, Catalogs.Products.EmptyRef());	
			XMLText = CreateXMLFromSelection(Selection);
		Else
			
			PathParts = SplitStringToArray(Request.URLParameters["*"], "/");	
			Parent = Undefined;
			For PathPartIndex = 0 To PathParts.Count() - 1 Do			
				Selection
				   = GetProductsByCodeAndParent(PathParts[PathPartIndex], Parent);
				
				If Selection.Next() Then 
					// Reached the last segment of the path.
					// Output a single product, expand a folder and output it
					If PathPartIndex = PathParts.Count() - 1 Then
						If Selection.IsFolder Then
							Selection = GetProductsByCodeAndParent(,Selection.GetObject().Ref);	
							XMLText = CreateXMLFromSelection(Selection);
						Else
							XMLText = CreateXMLFromItem(Selection.GetObject());
						EndIf
					Else
						// Keep moving along the path segments. 
						// For a folder, get its child products and folders
						If Selection.IsFolder Then
							Parent = Selection.Ref;
						Else
							Response = New HTTPServiceResponse(400);
							Response.SetBodyFromString(
						    	"The item " + PathParts[PathPartIndex] + " is not a folder");
							Return Response;
						EndIf
					EndIf
				Else
					// The item (product or folder) was not found
					Response = New HTTPServiceResponse(404);
					Return Response;
				EndIf; 
			
			EndDo; 
		EndIf;	
		
		Response = New HTTPServiceResponse(200);
		Response.SetBodyFromString(XMLText);
		// Helps the client understand what data it received.
		// Browsers, for example, apply convenient XML syntax highlighting
		Response.Headers.Insert("Content-type", "application/xml");	
		
	Except
		// In the error diagnostics we want to keep only the message,
		// without the line and the module.
		// This is not necessarily the best practice; in many cases
		// this information can safely be returned to the consumer.
		Response = New HTTPServiceResponse(500);
		ErrorDetails = ErrorInfo();
		MessageText = ErrorDetails.Description;
		If ErrorDetails.Cause <> Undefined Then
			MessageText = MessageText + ":" + ErrorDetails.Cause.Description;
		EndIf;
		Response.SetBodyFromString(MessageText);
	EndTry;
	
	Return Response;
	
	
	
EndFunction

Function CreateXMLFromSelection(Selection)
    
    Var HasMoreItems, XMLWriterObject, ResultText;
    
	XMLWriterObject =  New XMLWriter();
	XMLWriterObject.SetString();
	XMLWriterObject.WriteXMLDeclaration();
	XMLWriterObject.WriteStartElement("Products");
	
	HasMoreItems = Selection.Next();
	While HasMoreItems Do	
		WriteXML(XMLWriterObject, Selection.GetObject());		
		HasMoreItems = Selection.Next();
	EndDo; 
	
	XMLWriterObject.WriteEndElement();
	ResultText = XMLWriterObject.Close();

	Return ResultText;

EndFunction

Function CreateXMLFromItem(Item)
	
	XMLWriterObject =  New XMLWriter();
	XMLWriterObject.SetString();
	XMLWriterObject.WriteXMLDeclaration();
	XMLWriterObject.WriteStartElement("Products");
    WriteXML(XMLWriterObject, Item);
	XMLWriterObject.WriteEndElement();
	ResultText = XMLWriterObject.Close();		
	Return ResultText;

EndFunction


Function GetProductsByCodeAndParent(Code = "", Parent = Undefined)

   
	   Filter = New Structure();
	   If Code <> "" Then
		  Filter.Insert("Code", Code); 
	   EndIf; 
	   
	   If Parent <> Undefined Then
		   Selection = Catalogs.Products.Select(Parent,, Filter);	   
	   Else	   
		   Selection = Catalogs.Products.Select(,, Filter);	   
	   EndIf; 
       	   
	   Return Selection;   

EndFunction // GetProductsByNameAndParent()

Function SplitStringToArray(Val SourceString, Separator = ",", SkipEmptyStrings = True) Export 
	
	Parts = New Array();
	ModifiedString = StrReplace(SourceString, Separator, Chars.LF);
	
	For Counter = 1 To StrOccurrenceCount(ModifiedString, Chars.LF) + 1 Do
		ResultText = StrGetLine(ModifiedString, Counter);
		If ResultText <> "" Then		
			 Parts.Add(ResultText);		
		EndIf; 	 
    EndDo; 
  
  Return Parts;
	
EndFunction

Function ProductPathDELETE(Request)
	
	Var Response, Selection;

	Try
		
		If Request.URLParameters["*"] = "" Then
			// Deleting all products is forbidden
			Response = New HTTPServiceResponse(400);
			Response.SetBodyFromString("All products cannot be deleted!");
			Return Response;
		Else
			
			PathParts = SplitStringToArray(Request.URLParameters["*"], "/");	
			Parent = Undefined;
			For PathPartIndex = 0 To PathParts.Count() - 1 Do			
				Selection
				   = GetProductsByCodeAndParent(PathParts[PathPartIndex], Parent);
				
				If Selection.Next() Then 
					// Reached the last segment of the path.
					// Output a single product, expand a folder and output it
					If PathPartIndex = PathParts.Count() - 1 Then
						Selection.GetObject().SetDeletionMark(True);
						If Selection.IsFolder Then
							ChildSelection = GetProductsByCodeAndParent(,Selection.GetObject().Ref);
							HasMoreItems = ChildSelection.Next();
							While HasMoreItems Do	
								ChildSelection.GetObject().SetDeletionMark(True);
								HasMoreItems = ChildSelection.Next();
							EndDo; 							
						EndIf
					Else
						// Keep moving along the path segments. 
						// For a folder, get its child products and folders
						If Selection.IsFolder Then
							Parent = Selection.Ref;
						Else
							Response = New HTTPServiceResponse(400);
							Response.SetBodyFromString(
						    	"The item " + PathParts[PathPartIndex] + " is not a folder");
							Return Response;
						EndIf
					EndIf
				Else
					// The item (product or folder) was not found
					Response = New HTTPServiceResponse(404);
					Return Response;
				EndIf; 
			
			EndDo; 
		EndIf;	
		
		// Response code 204 - No Content
		Response = New HTTPServiceResponse(204);

		
	Except
		Response = New HTTPServiceResponse(500);
		ErrorDetails = ErrorInfo();
		MessageText = ErrorDetails.Description;
		If ErrorDetails.Cause <> Undefined Then
			MessageText = MessageText + ":" + ErrorDetails.Cause.Description;
		EndIf;
		Response.SetBodyFromString(MessageText);
	EndTry;
	
	Return Response;

EndFunction
