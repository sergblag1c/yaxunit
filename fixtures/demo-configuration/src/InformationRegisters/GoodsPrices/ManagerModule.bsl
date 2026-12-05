// Checks that the record set is filled correctly.
//
// Parameters:
//  RecordSet - InformationRegisterRecordSet.GoodsPrices - the record set to check.
Procedure FilledCorrectly(RecordSet) Export
	
	For Each Row In RecordSet Do
		If Row.Price < 0 Then
			Raise "Product price cannot be negative";
		EndIf;
	EndDo;
	
EndProcedure
