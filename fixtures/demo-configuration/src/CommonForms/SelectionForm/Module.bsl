//////////////////////////////////////////////////////////////////////////////// 
// PROCEDURES AND FUNCTIONS 
//       

// Puts the selection results to the storage
&AtServer
Procedure WriteSelectionToStorage() 
	PutToTempStorage(Products.Unload(), DocumentProductsAddress);
EndProcedure

&AtClient
Procedure AddGoods(Goods)
	Rows = Products.FindRows(New Structure("Product", Goods));
	If Rows.Count() > 0 Then
		Row = Rows[0];
		Row.Quantity = Rows[0].Quantity + 1;
	Else 
		Row = Products.Add();
		Row.Product = Goods;
		Row.Quantity = 1;
	EndIf;	
	
	Items.Products.CurrentRow = Row.GetID();
EndProcedure

//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS   
// 

&AtClient
Procedure ProductsListValueChoice(Item, Value, StandardProcessing)
	StandardProcessing = False;
	AddGoods(Value);
EndProcedure

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	Warehouse = Parameters.Warehouse;
	PriceType = Parameters.PriceType;
	ProductsList.Parameters.SetParameterValue("Warehouse", Warehouse); 
	ProductsList.Parameters.SetParameterValue("PriceType", PriceType); 
	DocumentProductsAddress = Parameters.DocumentProductsAddress;
	Products.Load(GetFromTempStorage(DocumentProductsAddress));
	
	Lines = New Array;
	If ValueIsFilled(Warehouse) Then
		Lines.Add("Warehouse: ");
		Lines.Add(New FormattedString(Warehouse.Description, StyleFonts.ImportantInfoFont, StyleColors.ImportantInfoTextColor));
	EndIf;
	
	If ValueIsFilled(PriceType) Then
		If ValueIsFilled(Warehouse) Then
			Lines.Add("     ");
		EndIf;
		
		Lines.Add("Price type: ");
		Lines.Add(New FormattedString(PriceType.Description, StyleFonts.ImportantInfoFont, StyleColors.ImportantInfoTextColor));
	EndIf;
	
	PriceTypeAndWarehouse = New FormattedString(Lines);
EndProcedure

&AtClient
Procedure OKExecute()
	WriteSelectionToStorage();
	FormOwner.ProcessSelection();
	Close();
EndProcedure

&AtClient
Procedure ProductsTreeOnActivateRow(Item)
	Items.ProductsList.CurrentParent = Item.CurrentRow;
EndProcedure

&AtClient
Procedure ProductsDrag(Item, DragParameters, StandardProcessing, Row, Field)
	AddGoods(DragParameters.Value);
	StandardProcessing = False;	
EndProcedure

&AtClient
Procedure ProductsListDragStart(Item, DragParameters, StandardProcessing)
	RowData = Items.ProductsList.RowData(DragParameters.Value);
	If RowData <> Undefined Then
		StandardProcessing = Not RowData.IsFolder;
	EndIf;
EndProcedure

&AtClient
Procedure ProductsDragCheck(Item, DragParameters, StandardProcessing, Row, Field)
	RowData = Items.ProductsList.RowData(DragParameters.Value);
	If RowData <> Undefined And Not RowData.IsFolder Then
		StandardProcessing = False;
	EndIf;
EndProcedure

