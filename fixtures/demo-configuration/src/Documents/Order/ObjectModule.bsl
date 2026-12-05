
Procedure Filling(FillingData, StandardProcessing)
    
    If TypeOf(FillingData) = Type("CatalogRef.Counterparties") Then
        
		PriceType = FillingData.PriceType;
		Customer = FillingData.Ref;
        
    ElsIf TypeOf(FillingData) = Type("CatalogRef.Products") Then
        
        NewRow = Products.Add();
        NewRow.Product = FillingData.Ref;
        NewRow.Quantity = 1;
        
    EndIf;
    
	If IsNew() Then
		Author = Users.CurrentUser();
    EndIf;
    
EndProcedure

Procedure BeforeWrite(Cancel, WriteMode, PostingMode)
    
    If DataExchange.Load Then
		Return;
    EndIf;
    
	Amount = Products.Total("Amount");
	If IsNew() Then
        Author = Users.CurrentUser();
	EndIf;
    
EndProcedure

Procedure FillCheckProcessing(Cancel, AttributesToCheck)
    
	//Remove the currency from the list of attributes to check if currency accounting
	//is not enabled for the organization
	If Not GetFunctionalOption("CurrencyAccounting", New Structure("Organization", Organization)) Then
		AttributesToCheck.Delete(AttributesToCheck.Find("Currency"));
    EndIf;	
    
EndProcedure
