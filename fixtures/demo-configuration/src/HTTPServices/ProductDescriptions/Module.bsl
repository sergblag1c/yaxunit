
Function CallMethodPOST(Request)
	
	Var Response;


	Article = Request.QueryOptions.Get("Article");
	If Article = Undefined Then
		Response = New HTTPServiceResponse(400);
		Response.SetBodyFromString("The Article parameter is not specified");
		Return Response;
	EndIf;
	
	Product = GetProductByArticle(Article);
	If Product = Undefined Then
		Response = New HTTPServiceResponse(404);	
		Response.SetBodyFromString("Product not found");
		Return Response;
	EndIf;
	
	MethodName = Request.URLParameters["MethodName"];
	
	If MethodName = "SetDescription" Then
		ContentType = Request.Headers.Get("Content-Type");
		If ContentType <> "text/html" AND ContentType <> "text/plain" Then
			// Tell the client that this content type is not supported
			Response = New HTTPServiceResponse(415);	
		Else
			Product.Description = Request.GetBodyAsString();
			Product.Write();
			Response = New HTTPServiceResponse(204);	
		EndIf;			
	ElsIf MethodName = "GetDescription" Then
		Response = New HTTPServiceResponse(200);
		Response.SetBodyFromString(Product.Description);
		Response.Headers["Content-Type"] = "text/html";
	Else
		Response = New HTTPServiceResponse(404);
		Response.SetBodyFromString("Unknown method name");
	EndIf;
	
	
	Return Response;
EndFunction



Function GetProductByArticle(Article)

	QueryText = "SELECT Ref 
	        | FROM Catalog.Products 
			| WHERE Article = &Article";
			
	Query = New Query(QueryText);
	Query.SetParameter("Article", Article);

	Result = Query.Execute();
	Selection = Result.Select();

	If Selection.Next() Then
		Return Selection.Ref.GetObject();
	Else
		Return Undefined;
	EndIf;			

EndFunction
