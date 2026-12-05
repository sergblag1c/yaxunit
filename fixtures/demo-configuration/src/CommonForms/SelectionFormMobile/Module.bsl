//////////////////////////////////////////////////////////////////////////////// 
// PROCEDURES AND FUNCTIONS 
//       

// Puts the selection results to the storage
&AtServer
Procedure WriteSelectionToStorage() 
    
	PutToTempStorage(Products.Unload(), DocumentProductsAddress);
    
EndProcedure


// Adds the goods to the selection
// If the goods was not selected before, a new row is added to the selection,
// otherwise its quantity is increased
//
// Parameters:
//  GoodsTable - ValueTable - the selection
//  Goods - CatalogRef.Products - the goods added to the selection
//  FormItems - FormItems - the selection form items
//
// Returns:
//  Number - the quantity of these goods in the selection
&AtClientAtServerNoContext
Function AddGoods(GoodsTable, Goods, FormItems)
    
	Rows = GoodsTable.FindRows(New Structure("Product", Goods));
	If Rows.Count() > 0 Then
		Row = Rows[0];
		Row.Quantity = Rows[0].Quantity + 1;
	Else 
		Row = GoodsTable.Add();
		Row.Product = Goods;
		Row.Quantity = 1;
	EndIf;	
	
	FormItems.Products.CurrentRow = Row.GetID();
	Return Row.Quantity;
    
EndFunction

// Adds the goods found by barcode to the selection
&AtServer
Function AddGoodsByBarcode(Barcode, MessageText)
	
	Query = New Query;
	Query.Text = "SELECT
	               |	Goods.Ref,
	               |	Goods.Description
	               |FROM
	               |	Catalog.Products AS Goods
	               |WHERE
	               |	Goods.Barcode = &Barcode";
	Query.Parameters.Insert("Barcode", Barcode);
	Selection = Query.Execute().Select();
	If Selection.Next() Then
		Quantity = AddGoods(Products, Selection.Ref, Items);
		MessageText = Selection.Description + " : " + Quantity;
		Return True;
	Else
		MessageText = "No goods with this barcode found!";
		Return False;
	EndIf;
	
EndFunction
	
//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS   
// 

&AtClient
Procedure ProductsListValueChoice(Item, Value, StandardProcessing)
    
	StandardProcessing = False;
	AddGoods(Products, Value, Items);
    
EndProcedure

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
    
	DocumentProductsAddress = Parameters.DocumentProductsAddress;
	Products.Load(GetFromTempStorage(DocumentProductsAddress));
	
EndProcedure

&AtClient
Procedure OKExecute(Command)
    
	WriteSelectionToStorage();
	FormOwner.ProcessSelection();
	Close();
    
EndProcedure

&AtClient
Procedure ProductsQuantityOnChange(Item)
    
    If Items.Products.CurrentData.Quantity = 0 Then
        Products.Delete(Items.Products.CurrentData);
    EndIf;
        
EndProcedure

&AtClient
Procedure StartScanningExecute(Command)
#If MobileClient Then
	If MultimediaTools.IsBarcodeScanningSupported() Then
		Notification = New NotifyDescription("BarcodeProcessing", ThisForm);
		MultimediaTools.ShowBarcodeScanning("Select goods.",
														Notification,,BarcodeType.Linear);
	EndIf;
#EndIf
EndProcedure


&AtClient
Procedure BarcodeProcessing(Barcode, Result, MessageText, AdditionalParameters) Export
	Result = AddGoodsByBarcode(Barcode, MessageText);
EndProcedure
