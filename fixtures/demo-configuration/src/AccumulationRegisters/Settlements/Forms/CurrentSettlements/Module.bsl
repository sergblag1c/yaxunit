&AtServer
Procedure FillBalanceTable()
	Query = New Query("SELECT
	                      |	Balances.Counterparty,
	                      |	Balances.Currency,
	                      |	Balances.AmountBalance AS AmountBalance
	                      |FROM
	                      |	AccumulationRegister.Settlements.Balance AS Balances
	                      |AUTOORDER");
	Selection = Query.Execute().Select();
	While Selection.Next() Do
		NewRow = Balances.Add();
		NewRow.Counterparty = Selection.Counterparty;
		NewRow.Currency = Selection.Currency;
		If Selection.AmountBalance > 0 Then
			NewRow.OurDebt = Selection.AmountBalance;
		Else
			NewRow.DebtToUs = Selection.AmountBalance * -1;
		EndIf;	
	EndDo
	
EndProcedure

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	FillBalanceTable();
EndProcedure

&AtClient
Procedure BalancesTableSelection(Item, SelectedRow, Field, StandardProcessing)
	ShowValue( ,Balances.FindByID(SelectedRow).Counterparty);
	StandardProcessing = False;
EndProcedure

&AtClient
Procedure RefreshExecute(Command)
	Balances.Clear();
	FillBalanceTable();
EndProcedure
