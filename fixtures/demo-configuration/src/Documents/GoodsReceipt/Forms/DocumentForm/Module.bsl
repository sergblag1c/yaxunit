//////////////////////////////////////////////////////////////////////////////// 
// PROCEDURES AND FUNCTIONS
//

// Returns the purchase price of the specified goods on the date 
// 
// Parameters: 
//  Date  - Date - the date the price is determined for. 
//  Goods - CatalogRef.Products - the goods to determine the price of. 
// 
// Returns: 
//  Number - the goods price on the specified date.
&AtServerNoContext
Function GetGoodsPrice(Date, Goods)

	PriceType = Catalogs.PriceTypes.Purchase;
	GoodsPrice = InformationRegisters.GoodsPrices.GetLast(
		Date, New Structure("Product, PriceType", Goods, PriceType));

	Return GoodsPrice.Price;

EndFunction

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

// Returns the goods by barcode
&AtServerNoContext
Function GetGoodsByBarcode(Barcode)
	Return Catalogs.Products.FindByAttribute("Barcode", Barcode);
EndFunction


// Adds the goods to the invoice or increases the quantity of the goods already added
&AtClient
Function AddGoods(Goods)

	Rows = Object.Products.FindRows(New Structure("Product", Goods));

	If Rows.Count() > 0 Then

		Row = Rows[0];

	Else

		Row = Object.Products.Add();
		Row.Product = Goods;
		Row.Price = GetGoodsPrice(Object.Date, Goods);

	EndIf;

	Row.Quantity = Row.Quantity + 1;
	Row.Amount = Row.Quantity * Row.Price;

	Items.Products.CurrentRow = Row.GetID();
	Items.Products.CurrentItem = Items.Products.ChildItems.ProductsQuantity;
	Items.Products.ModifyRow();

EndFunction

//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS
//

&AtClient
Procedure ProductsProductOnChange(Item)

	Row = GetCurrentGoodsRow();
	Row.Price = GetGoodsPrice(Object.Date, Row.Product);
	Row.Amount = Row.Quantity * Row.Price;

EndProcedure

&AtClient
Procedure ProductsPriceOnChange(Item)

	Row = GetCurrentGoodsRow();
	Row.Amount = Row.Quantity * Row.Price;

EndProcedure

&AtClient
Procedure ProductsQuantityOnChange(Item)

	Row = GetCurrentGoodsRow();
	Row.Amount = Row.Quantity * Row.Price;

EndProcedure

&AtClient
Procedure ExternalEvent(Source, Event, Data)
	
	If Event = "BarcodeScanner" Then
		
		If IsInputAvailable() Then
			Goods = GetGoodsByBarcode(Data);
			If Not Goods.IsEmpty() Then
				AddGoods(Goods);
			EndIf
		EndIf
			
	EndIf;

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
	
	SetPrivilegedMode(True);
	TradeEquipmentEnabled = Constants.TradeEquipmentUsage.Get();
	SetPrivilegedMode(False);
	
EndProcedure

&AtClient
Procedure OnOpen(Cancel)
	
	If TradeEquipmentEnabled Then
		
		TradeEquipment.BeginBarcodeScannerConnection();
		
	EndIf;
		
EndProcedure

&AtServer
Procedure OnReadAtServer(CurrentObject)
	
	OptionParameters = New Structure("Organization", Object.Organization);
	SetFormFunctionalOptionParameters(OptionParameters);
	
EndProcedure

&AtServer
Procedure AfterWriteAtServer(CurrentObject, WriteParameters)
	
	OptionParameters = New Structure("Organization", Object.Organization);
	SetFormFunctionalOptionParameters(OptionParameters);
	
EndProcedure
