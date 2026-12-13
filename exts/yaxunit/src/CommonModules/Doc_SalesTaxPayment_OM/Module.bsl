// Tests of posting of Document.SalesTaxPayment

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Sales tax")
		.AddTestSuite("Document SalesTaxPayment posting. All tests")
			.Before("TurnSalesTaxOn").After("RestoreFunctionalOptions")
			.AddServerTest("PaidTax", "Posting. Payment of the tax 10 charged by a cash sale, records in the accrual method")
				.WithParameters(10, "Expense Accrual CashSale 10")
				.WithParameters(4, "Expense Accrual CashSale 4")
				.WithParameters(12, "Expense Accrual CashSale 10; Expense Accrual ThisDocument 2")
			.AddServerTest("BothMethods", "Posting. Writes off the tax of both accounting methods")
			.AddServerTest("Adjustment", "Posting. A penalty is charged and paid with the same document")
			.AddServerTest("TaxPeriod", "Posting. Does not pay the tax that is charged after the tax period")
			.AddServerTest("AdvancePayment", "Posting. CURRENT BEHAVIOR: a payment in advance is written to SalesTaxOwed but not to SalesTaxCollected")
			.AddServerTest("NoAccountingTransaction", "Posting. CURRENT BEHAVIOR: the payment makes no transaction in the general journal")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnSalesTaxOn() Export

	CBK_TestPosting.SetFunctionalOptions("SalesTaxCharging");

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

#Region AllTests

Procedure PaidTax(Amount, ExpectedRecords) Export

	Data = CBK_TestPosting.NewAccountingData();

	ChargeTax(Data);
	Payment = NewPayment(Data, Amount);

	YAxUnit.ExpectThat(AccrualRecords(Payment, Data)).Equal(ExpectedRecords);

EndProcedure

Procedure BothMethods() Export

	Data = CBK_TestPosting.NewAccountingData();

	ChargeTax(Data);
	Payment = NewPayment(Data, 10);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Payment, "SalesTaxCollected", "RecordType, AccountingMethod, ChargeDocument", "TaxAmountRC", Data))
		.Equal("Expense Accrual CashSale 10; Expense Cash CashSale 10");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Payment, "SalesTaxOwed", "RecordType, ChargeType, Agency", "GrossSale, TaxableSale, TaxPayable", Data))
		.Equal("Expense Accrual Agency 100 100 10; Expense Cash Agency 100 100 10");

EndProcedure

Procedure Adjustment() Export

	Data = CBK_TestPosting.NewAccountingData();

	ChargeTax(Data);
	Payment = NewPayment(Data, 10, 3);

	YAxUnit.ExpectThat(AccrualRecords(Payment, Data))
		.Equal("Expense Accrual CashSale 10; Expense Accrual ThisDocument 3; Receipt Accrual ThisDocument 3");

EndProcedure

Procedure TaxPeriod() Export

	Data = CBK_TestPosting.NewAccountingData();

	ChargeTax(Data);
	LaterSale = CBK_TestPosting.NewDocumentObject("CashSale", '20240203', Data);
	CBK_TestPosting.AddTaxedLine(LaterSale, Data, 50);
	CBK_TestPosting.Post(LaterSale);
	Payment = NewPayment(Data, 10);

	YAxUnit.ExpectThat(AccrualRecords(Payment, Data)).Equal("Expense Accrual CashSale 10");

EndProcedure

// AddSalesTaxCollectedRecords() goes through the balances of the register by accounting methods.
// When nothing is owed there are no balances, so the advance is lost.
Procedure AdvancePayment() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewSalesTax(Data);
	Payment = NewPayment(Data, 10);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Payment, "SalesTaxOwed", "RecordType, ChargeType, Agency", "TaxPayable", Data))
		.Equal("Expense Accrual Agency 10; Expense Cash Agency 10");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Payment, "SalesTaxCollected", "RecordType, AccountingMethod", "TaxAmountRC", Data)).Equal("");

EndProcedure

// The document has a bank account and an account of adjustments and declares GeneralJournal, CashFlowData
// and GeneralJournalAnalyticsDimensions as its registers, but nothing writes there.
Procedure NoAccountingTransaction() Export

	Data = CBK_TestPosting.NewAccountingData();

	ChargeTax(Data);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(NewPayment(Data, 10), Data)).Equal("");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	ChargeTax(Data);

	CBK_TestPosting.CheckUnpostingAndReposting(NewPayment(Data, 10), Data);

EndProcedure

#EndRegion

#EndRegion

#Region Private

// A cash sale of 100 with a tax of 10.
Procedure ChargeTax(Data)

	CBK_TestPosting.NewSalesTax(Data);
	Sale = CBK_TestPosting.NewDocumentObject("CashSale", '20240110', Data);
	CBK_TestPosting.AddTaxedLine(Sale, Data, 100);
	CBK_TestPosting.Post(Sale);
	Data.Insert("CashSale", Sale.Ref);

EndProcedure

// A payment for January.
Function NewPayment(Data, Amount, AdjustmentAmount = 0)

	Payment = CBK_TestPosting.NewDocumentObject("SalesTaxPayment", '20240205', Data);
	Payment.SalesTaxAgency    = Data.Agency;
	Payment.TaxPeriodEnding   = '20240131';
	Payment.AccountingBasis   = Enums.AccountingMethod.Accrual;
	Payment.Payment           = Amount;
	Payment.TotalPayment      = Amount + AdjustmentAmount;
	Payment.MadeAdjustment    = AdjustmentAmount <> 0;
	Payment.AdjustmentAmount  = AdjustmentAmount;
	Payment.AdjustmentAccount = Data.Expense;
	CBK_TestPosting.Post(Payment);

	Return Payment.Ref;

EndFunction

Function AccrualRecords(Payment, Data)

	AllRecords = CBK_TestPosting.Records(Payment, "SalesTaxCollected", "RecordType, AccountingMethod, ChargeDocument", "TaxAmountRC", Data);

	Texts = New Array;
	For Each Record In StrSplit(AllRecords, ";") Do
		If StrFind(Record, " Accrual ") > 0 Then
			Texts.Add(TrimAll(Record));
		EndIf;
	EndDo;

	Return StrConcat(Texts, "; ");

EndFunction

#EndRegion
