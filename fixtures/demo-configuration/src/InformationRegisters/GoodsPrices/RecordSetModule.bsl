#Region EventHandlers

Procedure BeforeWrite(Cancel, Replacement)
	
	If DataExchange.Load Then
		Return;
	EndIf;
	
	InformationRegisters.GoodsPrices.FilledCorrectly(ThisObject);
	
EndProcedure

Procedure FillCheckProcessing(Cancel, AttributesToCheck)
	
	InformationRegisters.GoodsPrices.FilledCorrectly(ThisObject);
	
EndProcedure

#EndRegion