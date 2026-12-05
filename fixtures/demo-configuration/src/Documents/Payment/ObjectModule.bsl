
//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS 
// 

Procedure Posting(Cancel, Mode)
	// Generating the record for the Settlements accumulation register
	RegisterRecords.Settlements.Write = True;
	Record = RegisterRecords.Settlements.Add();
	Record.RecordType = AccumulationRecordType.Expense;
	Record.Period = Date;
	Record.Counterparty = Supplier;
	Record.Amount = Amount;
	Record.Currency = Currency;
EndProcedure

Procedure Filling(FillingData, StandardProcessing)
	If TypeOf(FillingData) = Type("DocumentRef.GoodsReceipt") Then
		Currency    = FillingData.Currency;
		Supplier    = FillingData.Supplier;
		Organization = FillingData.Organization;
		Amount      = FillingData.Products.Total("Amount");
	ElsIf TypeOf(FillingData) = Type("CatalogRef.Counterparties") Then
		
		CounterpartyQuery = New Query("SELECT
		                                   |	Counterparties.IsFolder
		                                   |FROM
		                                   |	Catalog.Counterparties AS Counterparties
		                                   |WHERE
		                                   |	Counterparties.Ref = &CounterpartyRef");
		CounterpartyQuery.SetParameter("CounterpartyRef", FillingData);
		Selection = CounterpartyQuery.Execute().Select();
		If Selection.Next() And Selection.IsFolder Then
			Return;
		EndIf;
		
		Supplier = FillingData.Ref;
	EndIf;
EndProcedure

Procedure FillCheckProcessing(Cancel, AttributesToCheck)
	
	//Remove the currency from the list of attributes to check if currency accounting
	//is not enabled for the organization
	If Not GetFunctionalOption("CurrencyAccounting", New Structure("Organization", Organization)) Then
		AttributesToCheck.Delete(AttributesToCheck.Find("Currency"));
	EndIf;	
	
EndProcedure
