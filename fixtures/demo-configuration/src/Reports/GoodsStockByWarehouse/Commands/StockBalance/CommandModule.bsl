
&AtClient
Procedure CommandProcessing(CommandParameter, CommandExecutionParameters)
	
	FormParameters = New Structure;
	FormParameters.Insert("Filter", New Structure("Warehouse", CommandParameter));
	FormParameters.Insert("PurposeUseKey", "StockByWarehouse");
	FormParameters.Insert("GenerateOnOpen", True);
	OpenForm("Report.GoodsStockByWarehouse.Form", FormParameters, CommandExecutionParameters.Source, CommandExecutionParameters.Uniqueness, CommandExecutionParameters.Window);
	
EndProcedure
