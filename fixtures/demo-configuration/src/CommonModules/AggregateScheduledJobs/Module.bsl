///////////////////////////////////////////////////////////////////////
// The module contains procedures and functions for working with aggregates,
// used by scheduled jobs

// Scheduled job UpdateSalesAggregates.
Procedure UpdateSalesAggregates() Export
	If AccumulationRegisters.Sales.GetAggregatesMode()
		 And  AccumulationRegisters.Sales.GetAggregatesUsing() Then
		 
		AccumulationRegisters.Sales.UpdateAggregates(True);
	EndIf;
EndProcedure

// Scheduled job RebuildSalesAggregates.
Procedure RebuildSalesAggregates() Export
	If AccumulationRegisters.Sales.GetAggregatesMode()
		And AccumulationRegisters.Sales.GetAggregatesUsing() Then
		
		AccumulationRegisters.Sales.RebuildAggregatesUsing();
	EndIf;
EndProcedure
