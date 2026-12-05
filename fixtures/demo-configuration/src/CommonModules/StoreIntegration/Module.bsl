#Region Public

// Executes the exchanges for all active integration settings
Procedure ExecuteExchanges() Export
	
	Settings = ActiveExchangeSettings();
	
	For Each Setting In Settings Do
		ExecuteExchange(Setting);
			
	EndDo;
	
EndProcedure

// Executes the exchanges for the specified integration setting
// 
// Parameters:
//  Setting - CatalogRef.IntegrationSettings - reference to the exchange settings catalog
//  		  - Structure - settings data:
//              * Address - String
//              * User - String
//              * Password - String
//              * Organization - CatalogRef.Organizations
//              * Warehouse - CatalogRef.Warehouses
//              * Currency - CatalogRef.Currencies
//              * PriceType - CatalogRef.PriceTypes
Procedure ExecuteExchange(Setting) Export
	
	Result = ExecuteRequest(Setting, "/orders");

	If Not Result.Success Then
		RegisterRequestError(Setting, Result);
		Return;
	EndIf;

//{
//     "Data": [
//        {
//            "ID": 1,
//            "Customer": "Ivanov",
//            "Date": "2022-10-06T13:30",
//            "Products": [
//                {
//                    "Name": "Pen",
//                    "Quantity": 5,
//                    "Amount": 50
//                }
//                {
//                    "Name": "Pencil",
//                    "Quantity": 1,
//                    "Amount": 20
//                }
//            ]
//        }
//    ]
//}
		
	For Each Record In Result.Body.Data Do
		
		ProcessRecord(Setting, Record);
		
	EndDo;
	
EndProcedure

// Returns the list of active integration settings
// 
// Returns:
//  ValueTable - active exchange settings:
//	* Address - String
//	* User - String
//	* Password - String
//	* Organization - CatalogRef.Organizations
//	* Warehouse - CatalogRef.Warehouses
//	* Currency - CatalogRef.Currencies
//	* PriceType - CatalogRef.PriceTypes
Function ActiveExchangeSettings() Export
	
	Query = New Query;
	Query.Text =
	"SELECT
	|	IntegrationSettings.Ref,
	|	IntegrationSettings.Address,
	|	IntegrationSettings.User,
	|	IntegrationSettings.Password,
	|	IntegrationSettings.Organization,
	|	IntegrationSettings.Warehouse,
	|	IntegrationSettings.Currency,
	|	IntegrationSettings.PriceType
	|FROM
	|	Catalog.IntegrationSettings AS IntegrationSettings
	|WHERE
	|	NOT IntegrationSettings.DeletionMark";
	
	Return Query.Execute().Unload();
	
EndFunction

#EndRegion

#Region Internal

#EndRegion

#Region Private

Function ExecuteRequest(Setting, Resource)
	
	Address = Setting.Address + Resource;
	Result = Integration.ExecuteRequest(Address, Integration.ResponseFormats().ObjectJSON, Setting);
	
	Return Result;
	
EndFunction

Procedure RegisterRequestError(Setting, Result)
	
	If Result.StatusCode = 401 Then
		Result.Errors.Add("Failed to authorize");
	ElsIf Result.StatusCode >= 400 And Result.StatusCode < 500 Then
		Result.Errors.Add("Request error. The server rejected the request");
	ElsIf Result.StatusCode >= 500 And Result.StatusCode < 600 Then
		Result.Errors.Add("Service side error");
	ElsIf Result.StatusCode >= 300 And Result.StatusCode < 400 Then
		Result.Errors.Add("Request redirection. The service may have moved");
	EndIf;
	
	If TypeOf(Result.Body) = Type("String") Then
		Result.Errors.Add("Service response: " + Result.Body);
	ElsIf Result.Body.Property("Message") Then 
		Result.Errors.Add("Service response: " + Result.Body.Message);
	EndIf;
	
	ErrorText = "Failed to execute the exchange for the setting " + Setting + Chars.LF + StrConcat(Result.Errors, Chars.LF);
	
	ErrorRegistration.RegisterError(ErrorText);
	
EndProcedure

Procedure ProcessRecord(Setting, Record)
	
	Counterparty = FindCounterparty(Record.Customer);
	If Counterparty.IsEmpty() Then
		Counterparty = CreateCounterparty(Record.Customer);
	EndIf;
	
	Object = Documents.GoodsIssue.CreateDocument();
	
	Object.Organization = Setting.Organization;
	Object.Warehouse  = Setting.Warehouse;
	Object.Currency = Setting.Currency;
	Object.PriceType = Setting.PriceType;
	
	Object.Date = XMLValue(Type("Date"), Record.Date);
	Object.Customer = Counterparty;
	
	For Each ProductInfo In Record.Products Do
		
		Row = Object.Products.Add();
		Row.Product = FindProduct(ProductInfo.Name);
		Row.Quantity = ProductInfo.Quantity;
		Row.Amount = ProductInfo.Amount;
		Row.Price = Row.Amount;
		
	EndDo;
	
	Object.DataExchange.Load = True;
	Object.Write();
	
	If Object.CheckFilling() Then
		Try
			Object.DataExchange.Load = False;
			Object.Write(DocumentWriteMode.Posting);
		Except
			ErrorRegistration.RegisterError(ErrorInfo());
		EndTry;
	Else
		ErrorRegistration.RegisterError("The document failed the filling check");
	EndIf;
	
EndProcedure

Function FindCounterparty(Name)
	
	Query = New Query;
	Query.Text = 
	"SELECT
	|	Counterparties.Ref
	|FROM
	|	Catalog.Counterparties AS Counterparties
	|WHERE
	|	Counterparties.Description = &Name
	|	AND NOT Counterparties.IsFolder
	|	AND NOT Counterparties.DeletionMark";
	
	Query.SetParameter("Name", Name);
	
	Return ValueFromQuery(Query, Catalogs.Counterparties.EmptyRef());
	
EndFunction

Function FindProduct(Name)
	
	Query = New Query;
	Query.Text = 
	"SELECT
	|	Products.Ref
	|FROM
	|	Catalog.Products AS Products
	|WHERE
	|	Products.Description = &Name
	|	AND NOT Products.IsFolder
	|	AND NOT Products.DeletionMark";
	
	Query.SetParameter("Name", Name);
	
	Return ValueFromQuery(Query, Catalogs.Products.EmptyRef());
	
EndFunction

Function CreateCounterparty(Name)
	
	Object = Catalogs.Counterparties.CreateItem();
	Object.Description = Name;
	Object.Write();
	
	Return Object.Ref;
	
EndFunction

Function ValueFromQuery(Query, DefaultValue)
	
	Selection = Query.Execute().Select();
	
	If Selection.Next() Then
		Return Selection[0];
	Else
		Return DefaultValue;
	EndIf;
	
EndFunction

#EndRegion
