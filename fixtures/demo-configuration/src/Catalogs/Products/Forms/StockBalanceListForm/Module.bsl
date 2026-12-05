//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS 
//

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)

If GetFunctionalOption("AccountingByWarehouse") Then

	// Set the Warehouse parameter of the dynamic StockBalances.
	If Parameters.Property("Warehouse") Then

		List.Parameters.SetParameterValue("AllWarehouses", False);
		List.Parameters.SetParameterValue("Warehouse", Parameters.Warehouse); 

	Else

		Cancel = True; 

	EndIf;

Else

	List.Parameters.SetParameterValue("AllWarehouses", True);
	List.Parameters.SetParameterValue("Warehouse", Catalogs.Warehouses.EmptyRef()); 

EndIf;

EndProcedure
