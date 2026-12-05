//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS 
// 
 
// Command handler AllSettlements
&AtClient
Procedure AllSettlementsExecute(Command)
	CurrentRow = Items.List.CurrentRow;
	ParametersStructure = New Structure("CurrentRow", CurrentRow);
	OpenForm("AccumulationRegister.Settlements.Form.ListForm", ParametersStructure, , True);
EndProcedure
