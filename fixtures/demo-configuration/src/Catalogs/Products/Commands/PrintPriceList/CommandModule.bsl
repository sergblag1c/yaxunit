&AtServer
Function PrintForm(CommandParameter)
	SpreadsheetDocument = New SpreadsheetDocument;
	SpreadsheetDocument.DisplayGrid = True;
	SpreadsheetDocument.DisplayHeaders = True;
	
	Formed = False;
	Template = Catalogs.Products.GetTemplate("PriceListTemplate"); 

	Header = Template.GetArea("Шапка");
	SpreadsheetDocument.Put(Header);

	ProductArea = Template.GetArea("ОбластьНоменклатура");
	
	Query = New Query;
	Query.Text = "SELECT
	              |    Products.Code AS Code,
	              |    Products.Description AS Name,
	              |    Products.Article AS Article,
	              |    Products.PictureFile AS PictureFile,
	              |    Products.DetailedDescription AS Description,
	              |    Products.ProductType AS ProductType,
	              |    GoodsPrices.Price AS Price
	              |FROM
	              |    InformationRegister.GoodsPrices AS GoodsPrices
	              |        LEFT JOIN Catalog.Products AS Products
	              |        ON GoodsPrices.Product = Products.Ref
	              |WHERE
	              |    Products.IsFolder = FALSE
	              |    AND GoodsPrices.PriceType = &PriceType
	              |
	              |ORDER BY
	              |    ProductType,
	              |    Products.Parent.Code,
	              |    Code";
	
	Query.SetParameter("PriceType", Catalogs.PriceTypes.FindByDescription("Retail"));
						
	Selection = Query.Execute().Select();
	While Selection.Next() Do
		ProductArea.Parameters.Fill(Selection);
		
		ProductDescription = "";
		
		Reader = New HTMLReader();
		Reader.SetString(Selection.Description);
		
		DomBuilder = New DOMBuilder();
		Html = DomBuilder.Read(Reader);
		
		If Not Html.DocumentElement = Undefined Then
			For Each Node In Html.DocumentElement.ChildNodes Do 
				If Node.NodeName = "body" Then
					For Each DescriptionElement In Node.ChildNodes Do 
						ProductDescription = ProductDescription + DescriptionElement.TextContent;
					EndDo;
				EndIf;
			EndDo;
		EndIf;
		ProductArea.Parameters.Description = ProductDescription;
		
		If (Selection.PictureFile <> Null) Then 
			ProductArea.Parameters.Picture = New Picture(Selection.PictureFile.FileData.Get());
		EndIf;
		
		SpreadsheetDocument.Put(ProductArea, Selection.Level());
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
