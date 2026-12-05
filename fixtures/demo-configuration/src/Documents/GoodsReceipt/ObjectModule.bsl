////////////////////////////////////////////////////////////////////////////////
// OBJECT EVENT HANDLERS

Procedure Posting(Cancel, Mode)

	// Generating the register records for the Inventory accumulation register
	RegisterRecords.Inventory.Write = True;
	For Each GoodsRow In Products Do

		Record = RegisterRecords.Inventory.Add();
		Record.RecordType = AccumulationRecordType.Receipt;
		Record.Period = Date;
		Record.Product = GoodsRow.Product;
		Record.Warehouse = Warehouse;
		Record.Quantity = GoodsRow.Quantity;

	EndDo;

	// Generating the record for the Settlements accumulation register
	RegisterRecords.Settlements.Write = True;
	Record = RegisterRecords.Settlements.Add();
	Record.RecordType = AccumulationRecordType.Receipt;
	Record.Period = Date;
	Record.Counterparty = Supplier;
	Record.Currency = Currency;

	If Currency.IsEmpty() Then

		Record.Amount = Products.Total("Amount");

	Else

		Rate = InformationRegisters.CurrencyRates.GetLast(Date, New Structure("Currency", Currency)).Rate;

		If Rate = 0 Then
			Record.Amount = Products.Total("Amount");
		Else
			Record.Amount = Products.Total("Amount") / Rate;
		EndIf;

	EndIf;
	
	GenerateAccountingEntries();

EndProcedure

Procedure Filling(FillingData, StandardProcessing)

	If TypeOf(FillingData) = Type("CatalogRef.Counterparties") Then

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

Procedure GenerateAccountingEntries()
	
	Rate = InformationRegisters.CurrencyRates.GetLast(Date, New Structure("Currency", Currency)).Rate;

	If Rate = 0 Then
		Amount = Products.Total("Amount");
	Else
		Amount = Products.Total("Amount") / Rate;
	EndIf;
	
	RegisterRecords.Main.Write = True;
	Entry = RegisterRecords.Main.AddCredit();
	Entry.Organization = Organization;
	Entry.Period = Date;
	Entry.Amount = Amount;
	Entry.Account = ChartsOfAccounts.Main.Money;
	Entry.ExtDimensions[ChartsOfCharacteristicTypes.ExtDimensionTypes.Counterparty] = Supplier;
	Entry.ExtDimensions[ChartsOfCharacteristicTypes.ExtDimensionTypes.Currency] = Currency;
	Entry.ExtDimensions[ChartsOfCharacteristicTypes.ExtDimensionTypes.CounterpartyBankAccount] = CounterpartyBankAccount(Supplier);
	
	Entry = RegisterRecords.Main.AddDebit();
	Entry.Organization = Organization;
	Entry.Period = Date;
	Entry.Amount = Amount;
	Entry.Account = ChartsOfAccounts.Main.Products;
	Entry.ExtDimensions[ChartsOfCharacteristicTypes.ExtDimensionTypes.Counterparty] = Supplier;
	Entry.ExtDimensions[ChartsOfCharacteristicTypes.ExtDimensionTypes.Warehouse] = Warehouse;
	
EndProcedure

Function CounterpartyBankAccount(Counterparty)
	
	Query = New Query;
	Query.Text = 
	"SELECT TOP 1
	|	CounterpartyBankAccounts.Ref
	|FROM
	|	Catalog.CounterpartyBankAccounts AS CounterpartyBankAccounts
	|WHERE
	|	CounterpartyBankAccounts.Owner = &Owner
	|	AND NOT CounterpartyBankAccounts.DeletionMark";
	
	Query.SetParameter("Owner", Counterparty);
	
	Selection = Query.Execute().Select();
	
	If Selection.Next() Then
		Return Selection[0];
	Else
		Return Undefined;
	EndIf;
	
EndFunction
