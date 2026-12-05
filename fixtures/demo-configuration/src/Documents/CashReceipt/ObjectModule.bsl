
//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS 
// 

Procedure Posting(Cancel, Mode)
	// Generating the record for the Settlements accumulation register
	RegisterRecords.Settlements.Write = True;
	Record = RegisterRecords.Settlements.Add();
	Record.RecordType = AccumulationRecordType.Receipt;
	Record.Period = Date;
	Record.Counterparty = Customer;
	Record.Currency = Currency;
	Record.Amount = Amount;
EndProcedure

Procedure Filling(FillingData, StandardProcessing)
	If TypeOf(FillingData) = Type("DocumentRef.GoodsIssue") Then
		Currency = FillingData.Currency;
		Customer = FillingData.Customer;
		Organization = FillingData.Organization;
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
		
		Customer = FillingData.Ref;
	EndIf;
EndProcedure

Procedure FillCheckProcessing(Cancel, AttributesToCheck)
	
	//Remove the currency from the list of attributes to check if currency accounting
	//is not enabled for the organization
	If Not GetFunctionalOption("CurrencyAccounting", New Structure("Organization", Organization)) Then
		AttributesToCheck.Delete(AttributesToCheck.Find("Currency"));
	EndIf;	
	
EndProcedure
