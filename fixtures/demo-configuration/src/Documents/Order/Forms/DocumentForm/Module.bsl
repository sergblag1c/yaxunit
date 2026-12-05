//////////////////////////////////////////////////////////////////////////////// 
// Variables
// 

&AtClient
Var GoodsStorageAddress;

&AtServer
Var OrderStatusAtCreation;

//////////////////////////////////////////////////////////////////////////////// 
// PROCEDURES AND FUNCTIONS 
// 

// Returns the price of the specified goods on the date according to the price type
// 
// Parameters: 
//  Date       - Date - the date the price is determined for. 
//  Goods      - CatalogRef.Products - the goods to determine the price of. 
//  PriceType  - CatalogRef.PriceTypes - the price type. 
// 
// Returns: 
//  Number - the goods price on the specified date according to the price type.
&AtServerNoContext
Function GetGoodsPrice(Date, Goods, PriceType)
	GoodsPrice = InformationRegisters.GoodsPrices.GetLast(
		Date, New Structure("Product, PriceType", Goods, PriceType));
	Return GoodsPrice.Price;
EndFunction

// Returns the price type of the specified customer
// 
// Parameters: 
//  Customer - CatalogRef.Counterparties - the counterparty. 
// 
// Returns: 
//  CatalogRef.PriceTypes - the price type of the specified customer.
&AtServerNoContext
Function GetCustomerPriceType(Customer)
	Query = New Query();
	Query.Text = "SELECT PriceType FROM Catalog.Counterparties WHERE Ref = &Customer";
	Query.SetParameter("Customer", Customer);
	Selection = Query.Execute().Select();
	If Selection.Next() Then
		Return Selection.PriceType;
	EndIf;
	Return Catalogs.PriceTypes.EmptyRef();
EndFunction

// Determines whether the goods is a service
&AtServerNoContext
Function IsService(Goods)
	
	Return ?(Goods.ProductType = Enums.ProductTypes.Service, True, False);
	
EndFunction

// Sets the goods Prices and calculates the totals for each row
// of the Products tabular section.
// 
// Parameters: 
//  None.
// 
// Returns: 
//  None.
&AtServer
Procedure RecalculateGoodsPricesAndAmounts(RecalculateForAllGoods)
	Query = New Query();
	Query.Text = "SELECT
	               |	GoodsPricesSliceLast.Price,
	               |	GoodsPricesSliceLast.Product
	               |FROM
	               |	InformationRegisters.GoodsPrices.SliceLast(
	               |		,
	               |		PriceType = &PriceType
	               |			AND Product IN (&Goods)) AS GoodsPricesSliceLast";
	Query.SetParameter("PriceType", Object.PriceType);
	GoodsArray = New Array();
	For Each Row In Object.Products Do 
		GoodsArray.Add(Row.Product);
	EndDo;
	Query.SetParameter("Goods", GoodsArray);
	
	PricesTable = Query.Execute().Unload();
	PricesTable.Indexes.Add("Product");
	For Each Row In Object.Products Do 
		If Row.Price = 0 Or RecalculateForAllGoods Then
			GoodsPrice = PricesTable.Find(Row.Product, "Product");
			If GoodsPrice <> Undefined Then
				Row.Price = GoodsPrice.Price;
			Else 	
				Row.Price = 0;
			EndIf;
		EndIf;	
		Row.Amount = Row.Price * Row.Quantity;
		Row.ChangedAmount = False;
		Row.IsService = IsService(Row.Product);
	EndDo;
EndProcedure

// Puts the goods list to the temp storage and returns its address 
&AtServer
Function PutGoodsToStorage() 
	Return PutToTempStorage(Object.Products.Unload(,"Product,Price,Quantity"), UUID);
EndFunction	

// Restores the goods list from the temp storage
&AtServer
Procedure GetGoodsFromStorage(GoodsStorageAddress)
	Object.Products.Load(GetFromTempStorage(GoodsStorageAddress));
	RecalculateGoodsPricesAndAmounts(False);   
EndProcedure	


// Returns the reference to the current row in the goods list 
// 
// Parameters: 
//  None. 
// 
// Returns: 
//  CatalogRef.Products - the current goods in the list.
&AtClient
Function GetCurrentGoodsRow()
	Return Items.Products.CurrentData;
EndFunction

// Calculates the additional data of the document row
&AtClientAtServerNoContext
Procedure FillRowAdditionalData(Row)
	
	Row.ChangedAmount = Row.Amount <> Row.Quantity * Row.Price;
	
EndProcedure

// Returns the phone attribute value to the client
// 
// Parameters: 
//  Customer - CatalogRef.Counterparties - the counterparty whose phone is retrieved
// 
// Returns: 
//  String - the counterparty phone
&AtServerNoContext
Function GetPhone(Customer)
    
    Return Customer.Phone;
    
EndFunction

//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS 
// 

&AtClient
Procedure ProductsProductOnChange(Item)
	Row = GetCurrentGoodsRow();
	Row.IsService = IsService(Row.Product);
	Row.Price = GetGoodsPrice(Object.Date, Row.Product, Object.PriceType);
	Row.Quantity = ?(Row.IsService Or Row.Quantity = 0, 1, Row.Quantity);
	Row.Amount = Row.Quantity * Row.Price;
	FillRowAdditionalData(Row);
EndProcedure

&AtClient
Procedure CustomerOnChange(Item)
	PriceType = GetCustomerPriceType(Object.Customer);
	If Object.PriceType <> PriceType Then
		Object.PriceType = PriceType;
		If Object.Products.Count() > 0 Then
			RecalculateGoodsPricesAndAmounts(True);
		EndIf;	
	EndIf;
EndProcedure

&AtClient
Procedure PriceTypeOnChange(Item)
	If Object.Products.Count() > 0 Then
		RecalculateGoodsPricesAndAmounts(True);
	EndIf;	
EndProcedure

&AtClient
Procedure ProductsPriceOnChange(Item)
	Row = GetCurrentGoodsRow();
	Row.Amount = Row.Quantity * Row.Price;
	FillRowAdditionalData(Row);
EndProcedure

&AtClient
Procedure ProductsQuantityOnChange(Item) 
	Row = GetCurrentGoodsRow();
	Row.Amount = Row.Quantity * Row.Price;
	FillRowAdditionalData(Row);
EndProcedure

&AtClient
Procedure ProductsAmountOnChange(Item)
	Row = GetCurrentGoodsRow();
	FillRowAdditionalData(Row);
EndProcedure

// Selection command handler
&AtClient
Procedure SelectProducts(Command)
#If MobileClient Then
	SelectionFormName = "CommonForm.SelectionFormMobile";
#Else
	SelectionFormName = "CommonForm.SelectionForm";
#EndIf
	GoodsStorageAddress = PutGoodsToStorage();
	SelectionParameters = New Structure;
	SelectionParameters.Insert("DocumentProductsAddress", GoodsStorageAddress);
	SelectionParameters.Insert("PriceType", Object.PriceType);
	SelectionParameters.Insert("Warehouse", Object.Warehouse);
	SelectionForm = OpenForm(SelectionFormName, SelectionParameters, ThisObject);
EndProcedure

&AtClient
Procedure OrganizationOnChange(Item)
	
	OptionParameters = New Structure("Organization", Object.Organization);
	SetFormFunctionalOptionParameters(OptionParameters);
	
EndProcedure

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	If Parameters.Key.IsEmpty() Then 
		
		OptionParameters = New Structure("Organization", Object.Organization);
		SetFormFunctionalOptionParameters(OptionParameters);
		
	EndIf;
	
	For Each Row In Object.Products Do
		
		FillRowAdditionalData(Row);
		
	EndDo;
	
	OrderStatusAtCreation = Object.OrderStatus;
	
EndProcedure

&AtServer
Procedure OnReadAtServer(CurrentObject)
	
	OptionParameters = New Structure("Organization", Object.Organization);
	SetFormFunctionalOptionParameters(OptionParameters);

	For Each Row In Object.Products Do
		
		FillRowAdditionalData(Row);
		Row.IsService = IsService(Row.Product);
		
	EndDo
	
EndProcedure

&AtServer
Procedure AfterWriteAtServer(CurrentObject, WriteParameters)
	
	OptionParameters = New Structure("Organization", Object.Organization);
	SetFormFunctionalOptionParameters(OptionParameters);
	
	For Each Row In Object.Products Do
		
		FillRowAdditionalData(Row);
		
	EndDo;
	
	If OrderStatusAtCreation <> CurrentObject.OrderStatus Then
		Notification = New DeliverableNotification();
		Notification.Text = "Order " + CurrentObject.Number + ": the state has changed";
		Problems = New Array;
    	NotificationsServerCall.SendNotification(Notification, CurrentObject.Author, Problems);
	EndIf;
	
EndProcedure

&AtClient
Procedure ProcessSelection() Export
	
	GetGoodsFromStorage(GoodsStorageAddress);  
	
EndProcedure

&AtClient
Procedure NewWriteProcessing(NewObject, Source, StandardProcessing)
	If TypeOf(NewObject) = Type("CatalogRef.Counterparties") Then
		Object.Customer = NewObject;
		PriceType = GetCustomerPriceType(Object.Customer);
		If Object.PriceType <> PriceType Then
			Object.PriceType = PriceType;
			If Object.Products.Count() > 0 Then
				RecalculateGoodsPricesAndAmounts(True);
			EndIf;	
		EndIf;
		CurrentItem = Items.Customer;
	EndIf;
EndProcedure


&AtClient
Procedure Call(Command)
    
    If ValueIsFilled(Object.Customer) Then
        
        Phone = GetPhone(Object.Customer);
        If ValueIsFilled(Phone) Then
#If MobileClient Then
		TelephonyTools.DialNumber(Phone, False);
#EndIf
        Else
    		UserMsg = New UserMessage();
    		UserMsg.Text = "The customer phone is not specified!";
    		UserMsg.Field  = "Object.Customer";
    		UserMsg.Message();
        EndIf
        
    Else
        
		UserMsg = New UserMessage();
		UserMsg.Text = "The customer is not selected!";
		UserMsg.Field  = "Object.Customer";
		UserMsg.Message();
        
    EndIf
    
EndProcedure

&AtClient
Procedure SendSMS(Command)
    
    If ValueIsFilled(Object.Customer) Then
        
        Phone = GetPhone(Object.Customer);
        If ValueIsFilled(Phone) Then
#If MobileClient Then
		SmsMessage = New SMSMessage();
		SmsMessage.Recipients.Add(Phone);
		TelephonyTools.SendSMS(SmsMessage, True);
#EndIf
        Else
    		UserMsg = New UserMessage();
    		UserMsg.Text = "The customer phone is not specified!";
    		UserMsg.Field  = "Object.Customer";
    		UserMsg.Message();
        EndIf
        
    Else
        
		UserMsg = New UserMessage();
		UserMsg.Text = "The customer is not selected!";
		UserMsg.Field  = "Object.Customer";
		UserMsg.Message();
        
    EndIf
    
EndProcedure

&AtClient
Procedure OnOpen(Cancel)
#If Not MobileClient Then
	
	// The call and SMS commands only make sense in the mobile client
    Items.Call.Visible = False;
    Items.SendSMS.Visible = False;
#Else
    Items.Call.Enabled = TelephonyTools.IsNumberDialingSupported();
    Items.SendSMS.Enabled = TelephonyTools.IsSMSSendingSupported(True);
	
#EndIf
EndProcedure
