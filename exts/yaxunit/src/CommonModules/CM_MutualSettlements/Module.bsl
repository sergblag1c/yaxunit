// Tests of CommonModule.MutualSettlements
//
// Not tested here: handlers that write, post or delete a Credit applying document.
// They need posted invoices and belong to tests of the Credit applying document.

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module MutualSettlements. GetAccountsReceivablePayableBalance()")
			.AddServerTest("GetAccountsReceivablePayableBalance", "GetAccountsReceivablePayableBalance(). Record type, factor, number of rows")
				.WithParameters("Debit", 1, 1)
				.WithParameters("Debit", -1, 0)
				.WithParameters("Credit", 1, 0)
				.WithParameters("Credit", -1, 1)
			.AddServerTest("GetAccountsReceivablePayableBalance_Row", "GetAccountsReceivablePayableBalance(). Returns the document, the account and amounts")
			.AddServerTest("GetAccountsReceivablePayableBalance_FilterByDocument", "GetAccountsReceivablePayableBalance(). Filters by a document, an array and a type")
			.AddServerTest("GetAccountsReceivablePayableBalance_OtherCompany", "GetAccountsReceivablePayableBalance(). Ignores balances of other companies")
		.AddTestSuite("Common module MutualSettlements. FindPrepayments()")
			.AddServerTest("FindPrepayments_SalesInvoice", "FindPrepayments(). Finds cash receipts of the same sales order")
			.AddServerTest("FindPrepayments_PurchaseInvoice", "FindPrepayments(). Finds invoice payments of the same purchase order")
			.AddServerTest("FindPrepayments_NoOrder", "FindPrepayments(). Returns an empty array for an invoice without orders")
		.AddTestSuite("Common module MutualSettlements. GetAccountsFilterToApplyCredits()")
			.AddServerTest("GetAccountsFilterToApplyCredits_Invoice", "GetAccountsFilterToApplyCredits(). Invoice: adds the prepayment account")
				.WithParameters("SalesInvoice", "ARAccount", "DefaultPrepaymentAR")
				.WithParameters("PurchaseInvoice", "APAccount", "DefaultPrepaymentAP")
			.AddServerTest("GetAccountsFilterToApplyCredits_Return", "GetAccountsFilterToApplyCredits(). Return: uses only the document account")
				.WithParameters("SalesReturn", "ARAccount", "DefaultPrepaymentAR")
				.WithParameters("PurchaseReturn", "APAccount", "DefaultPrepaymentAP")
			.AddServerTest("GetAccountsFilterToApplyCredits_SameAccount", "GetAccountsFilterToApplyCredits(). Does not repeat the same account")
		.AddTestSuite("Common module MutualSettlements. PrepareAllocationTable()")
			.AddServerTest("PrepareAllocationTable_Manually", "PrepareAllocationTable(). Skips zero amounts in the manual mode")
			.AddServerTest("PrepareAllocationTable_Automatically", "PrepareAllocationTable(). Keeps zero amounts in the automatic mode")
			.AddServerTest("PrepareAllocationTable_SeveralAccounts", "PrepareAllocationTable(). Adds a row for each account")
		.AddTestSuite("Common module MutualSettlements. AllocateAvailableAmount()")
			.AddServerTest("AllocateAvailableAmount_OneDocument", "AllocateAvailableAmount(). Amount, balance, amount to apply, result")
				.WithParameters(100, 60, 0, 60)
				.WithParameters(100, 150, 0, 100)
				.WithParameters(100, 60, 40, 40)
				.WithParameters(100, 60, 80, 60)
				.WithParameters(0, 60, 0, 0)
			.AddServerTest("AllocateAvailableAmount_SeveralDocuments", "AllocateAvailableAmount(). Allocates in the order of rows until the amount runs out")
			.AddServerTest("AllocateAvailableAmount_ReportingCurrency", "AllocateAvailableAmount(). The last document gets the rest in the reporting currency")
			.AddServerTest("AllocateAvailableAmount_NoBalance", "AllocateAvailableAmount(). Skips documents without a balance")
		.AddTestSuite("Common module MutualSettlements. Applied credits")
			.AddServerTest("GetDocumentAppliedCredits_EmptyRef", "GetDocumentAppliedCredits(). Returns an empty table for an empty reference")
			.AddServerTest("GetDocumentAppliedCredits", "GetDocumentAppliedCredits(). Sums amounts by document and skips the document itself")
			.AddServerTest("GetEmptyAllocationTable", "GetEmptyAllocationTable(). Returns a table with two columns")
		.AddTestSuite("Common module MutualSettlements. PrepareDataForApplyCreditsBeforeWrite()")
			.AddServerTest("PrepareDataForApplyCreditsBeforeWrite_Manually", "PrepareDataForApplyCreditsBeforeWrite(). Manual mode: adds the allocation table")
			.AddServerTest("PrepareDataForApplyCreditsBeforeWrite_KeepTable", "PrepareDataForApplyCreditsBeforeWrite(). Manual mode: keeps the passed table")
			.AddServerTest("PrepareDataForApplyCreditsBeforeWrite_Automatically", "PrepareDataForApplyCreditsBeforeWrite(). Other modes: clears the passed table")
			.AddServerTest("PrepareDataForApplyCreditsBeforeWrite_Skip", "PrepareDataForApplyCreditsBeforeWrite(). Does nothing: cancel, data exchange")
				.WithParameters(True, False)
				.WithParameters(False, True)
	;

EndProcedure

#Region GetAccountsReceivablePayableBalance

Procedure GetAccountsReceivablePayableBalance(RecordTypeName, Factor, ExpectedCount) Export

	Data = NewBalance(RecordTypeName);

	Result = MutualSettlements.GetAccountsReceivablePayableBalance(
		Data.Account, '20240201', Data.Currency, Data.Company, , Factor).Unload();

	YAxUnit.ExpectThat(Result.Count()).Equal(ExpectedCount);

EndProcedure

Procedure GetAccountsReceivablePayableBalance_Row() Export

	Data = NewBalance("Credit");

	Result = MutualSettlements.GetAccountsReceivablePayableBalance(
		Data.Account, '20240201', Data.Currency, Data.Company, , -1).Unload();

	YAxUnit.ExpectThat(Result.Count()).Equal(1);
	YAxUnit.ExpectThat(Result[0].Document).Equal(Data.Document);
	YAxUnit.ExpectThat(Result[0].Account).Equal(Data.Account);
	YAxUnit.ExpectThat(Result[0].AmountBalance).Equal(100);
	YAxUnit.ExpectThat(Result[0].AmountRCBalance).Equal(125);

EndProcedure

Procedure GetAccountsReceivablePayableBalance_FilterByDocument() Export

	Data         = NewBalance("Debit");
	DocumentList = New Array;
	DocumentList.Add(Data.Document);

	YAxUnit.ExpectThat(BalanceRowCount(Data, Data.Document), "Document").Equal(1);
	YAxUnit.ExpectThat(BalanceRowCount(Data, DocumentList), "Array").Equal(1);
	YAxUnit.ExpectThat(BalanceRowCount(Data, Documents.SalesInvoice.EmptyRef()), "Document type").Equal(1);
	YAxUnit.ExpectThat(BalanceRowCount(Data, CBK_TestData.NotExistingDocument("SalesInvoice")), "Other document").Equal(0);
	YAxUnit.ExpectThat(BalanceRowCount(Data, Documents.SalesReturn.EmptyRef()), "Other document type").Equal(0);

EndProcedure

Procedure GetAccountsReceivablePayableBalance_OtherCompany() Export

	Data = NewBalance("Debit");
	Data.Company = CBK_TestData.NewCatalogItem("Companies", "Other test company");

	YAxUnit.ExpectThat(BalanceRowCount(Data)).Equal(0);

EndProcedure

#EndRegion

#Region FindPrepayments

Procedure FindPrepayments_SalesInvoice() Export

	Order      = CBK_TestData.NewDocument("SalesOrder", '20240101');
	OtherOrder = CBK_TestData.NewDocument("SalesOrder", '20240101');
	Second     = CBK_TestData.NewDocument("CashReceipt", '20240103', New Structure("SalesOrder", Order));
	First      = CBK_TestData.NewDocument("CashReceipt", '20240102', New Structure("SalesOrder", Order));
	CBK_TestData.NewDocument("CashReceipt", '20240102', New Structure("SalesOrder", OtherOrder));

	Result = MutualSettlements.FindPrepayments(NewInvoice("SalesInvoice", Order));

	YAxUnit.ExpectThat(Result.Count()).Equal(2);
	YAxUnit.ExpectThat(Result[0]).Equal(First);
	YAxUnit.ExpectThat(Result[1]).Equal(Second);

EndProcedure

Procedure FindPrepayments_PurchaseInvoice() Export

	Order   = CBK_TestData.NewDocument("PurchaseOrder", '20240101');
	Payment = CBK_TestData.NewDocument("InvoicePayment", '20240102', New Structure("PurchaseOrder", Order));

	Result = MutualSettlements.FindPrepayments(NewInvoice("PurchaseInvoice", Order));

	YAxUnit.ExpectThat(Result.Count()).Equal(1);
	YAxUnit.ExpectThat(Result[0]).Equal(Payment);

EndProcedure

Procedure FindPrepayments_NoOrder() Export

	Invoice = CBK_TestData.NewDocument("SalesInvoice", '20240105');

	YAxUnit.ExpectThat(MutualSettlements.FindPrepayments(Invoice).Count()).Equal(0);

EndProcedure

#EndRegion

#Region GetAccountsFilterToApplyCredits

Procedure GetAccountsFilterToApplyCredits_Invoice(DocumentName, AccountAttribute, PrepaymentAttribute) Export

	Account           = CBK_TestData.NewAccount("AccountsReceivable");
	PrepaymentAccount = CBK_TestData.NewAccount("OtherCurrentLiability");

	Result = AccountsFilter(DocumentName, AccountAttribute, Account, PrepaymentAttribute, PrepaymentAccount);

	YAxUnit.ExpectThat(Result.Count()).Equal(2);
	YAxUnit.ExpectThat(Result[0]).Equal(Account);
	YAxUnit.ExpectThat(Result[1]).Equal(PrepaymentAccount);

EndProcedure

Procedure GetAccountsFilterToApplyCredits_Return(DocumentName, AccountAttribute, PrepaymentAttribute) Export

	Account           = CBK_TestData.NewAccount("AccountsReceivable");
	PrepaymentAccount = CBK_TestData.NewAccount("OtherCurrentLiability");

	Result = AccountsFilter(DocumentName, AccountAttribute, Account, PrepaymentAttribute, PrepaymentAccount);

	YAxUnit.ExpectThat(Result.Count()).Equal(1);
	YAxUnit.ExpectThat(Result[0]).Equal(Account);

EndProcedure

Procedure GetAccountsFilterToApplyCredits_SameAccount() Export

	Account = CBK_TestData.NewAccount("AccountsReceivable");

	Result = AccountsFilter("SalesInvoice", "ARAccount", Account, "DefaultPrepaymentAR", Account);

	YAxUnit.ExpectThat(Result.Count()).Equal(1);

EndProcedure

#EndRegion

#Region PrepareAllocationTable

Procedure PrepareAllocationTable_Manually() Export

	Accounts  = ValueInArray(CBK_TestData.NewAccount("AccountsReceivable"));
	Document1 = CBK_TestData.NotExistingDocument("SalesInvoice");
	Document2 = CBK_TestData.NotExistingDocument("SalesInvoice");

	Result = MutualSettlements.PrepareAllocationTable(
		AllocationRows(Document1, 50, Document2, 0), Enums.CreditApplyingMethods.ApplyManually, Accounts);

	YAxUnit.ExpectThat(Result.Count()).Equal(1);
	YAxUnit.ExpectThat(Result[0].Document).Equal(Document1);
	YAxUnit.ExpectThat(Result[0].Account).Equal(Accounts[0]);
	YAxUnit.ExpectThat(Result[0].AmountToApply).Equal(50);
	YAxUnit.ExpectThat(Result[0].Autoapply).IsFalse();

EndProcedure

Procedure PrepareAllocationTable_Automatically() Export

	Accounts  = ValueInArray(CBK_TestData.NewAccount("AccountsReceivable"));
	Document1 = CBK_TestData.NotExistingDocument("SalesInvoice");
	Document2 = CBK_TestData.NotExistingDocument("SalesInvoice");

	Result = MutualSettlements.PrepareAllocationTable(
		AllocationRows(Document1, 50, Document2, 0), Enums.CreditApplyingMethods.ApplyAutomatically, Accounts);

	YAxUnit.ExpectThat(Result.Count()).Equal(2);
	YAxUnit.ExpectThat(Result[1].Document).Equal(Document2);
	YAxUnit.ExpectThat(Result[1].AmountToApply).Equal(0);
	YAxUnit.ExpectThat(Result[1].Autoapply).IsTrue();

EndProcedure

Procedure PrepareAllocationTable_SeveralAccounts() Export

	Accounts = ValueInArray(CBK_TestData.NewAccount("AccountsReceivable"));
	Accounts.Add(CBK_TestData.NewAccount("OtherCurrentLiability"));
	Document = CBK_TestData.NotExistingDocument("SalesInvoice");

	Result = MutualSettlements.PrepareAllocationTable(
		AllocationRows(Document, 50), Enums.CreditApplyingMethods.ApplyManually, Accounts);

	YAxUnit.ExpectThat(Result.Count()).Equal(2);
	YAxUnit.ExpectThat(Result[0].Account).Equal(Accounts[0]);
	YAxUnit.ExpectThat(Result[1].Account).Equal(Accounts[1]);

EndProcedure

#EndRegion

#Region AllocateAvailableAmount

Procedure AllocateAvailableAmount_OneDocument(Amount, Balance, AmountToApply, ExpectedAmount) Export

	Table    = NewAllocationTable();
	Balances = NewBalanceTable();
	AddDocument(Table, Balances, AmountToApply, Balance);

	MutualSettlements.AllocateAvailableAmount(Amount, Amount, Table, Balances);

	YAxUnit.ExpectThat(Table[0].AvailableToApply).Equal(ExpectedAmount);
	YAxUnit.ExpectThat(Table[0].AvailableToApplyRC).Equal(ExpectedAmount);

EndProcedure

Procedure AllocateAvailableAmount_SeveralDocuments() Export

	Table    = NewAllocationTable();
	Balances = NewBalanceTable();
	AddDocument(Table, Balances, 0, 60);
	AddDocument(Table, Balances, 0, 60);
	AddDocument(Table, Balances, 0, 60);

	MutualSettlements.AllocateAvailableAmount(100, 100, Table, Balances);

	YAxUnit.ExpectThat(Table[0].AvailableToApply).Equal(60);
	YAxUnit.ExpectThat(Table[1].AvailableToApply).Equal(40);
	YAxUnit.ExpectThat(Table[2].AvailableToApply).Equal(0);

EndProcedure

Procedure AllocateAvailableAmount_ReportingCurrency() Export

	Table    = NewAllocationTable();
	Balances = NewBalanceTable();
	AddDocument(Table, Balances, 0, 1);
	AddDocument(Table, Balances, 0, 1);
	AddDocument(Table, Balances, 0, 1);

	MutualSettlements.AllocateAvailableAmount(3, 1, Table, Balances);

	YAxUnit.ExpectThat(Table[0].AvailableToApplyRC).Equal(0.33);
	YAxUnit.ExpectThat(Table.Total("AvailableToApplyRC")).Equal(1);

EndProcedure

Procedure AllocateAvailableAmount_NoBalance() Export

	Table    = NewAllocationTable();
	Balances = NewBalanceTable();
	AddDocument(Table, Balances, 0, 60);
	AddDocument(Table, Balances, 0, 60);
	Balances.Delete(0);

	MutualSettlements.AllocateAvailableAmount(50, 50, Table, Balances);

	YAxUnit.ExpectThat(Table[0].AvailableToApply).Equal(0);
	YAxUnit.ExpectThat(Table[1].AvailableToApply).Equal(50);

EndProcedure

#EndRegion

#Region AppliedCredits

Procedure GetDocumentAppliedCredits_EmptyRef() Export

	Result = MutualSettlements.GetDocumentAppliedCredits(Documents.SalesInvoice.EmptyRef());

	YAxUnit.ExpectThat(Result.Count()).Equal(0);
	YAxUnit.ExpectThat(Result.Columns.Find("Document")).IsNotUndefined();
	YAxUnit.ExpectThat(Result.Columns.Find("Amount")).IsNotUndefined();

EndProcedure

Procedure GetDocumentAppliedCredits() Export

	Invoice = CBK_TestData.NewDocument("SalesInvoice", '20240105');
	Credit  = CBK_TestData.NewDocument("CashReceipt", '20240104');

	Rows = New Array;
	Rows.Add(New Structure("Document, AppliedAmount", Credit, 10));
	Rows.Add(New Structure("Document, AppliedAmount", Credit, 15));
	Rows.Add(New Structure("Document, AppliedAmount", Invoice, 25));
	CBK_TestData.NewDocument("CreditApplying", '20240105',
		New Structure("ParentDocument", Invoice),
		New Structure("CustomerCredits", Rows));

	Result = MutualSettlements.GetDocumentAppliedCredits(Invoice);

	YAxUnit.ExpectThat(Result.Count()).Equal(1);
	YAxUnit.ExpectThat(Result[0].Document).Equal(Credit);
	YAxUnit.ExpectThat(Result[0].Amount).Equal(25);

EndProcedure

Procedure GetEmptyAllocationTable() Export

	Result = MutualSettlements.GetEmptyAllocationTable();

	YAxUnit.ExpectThat(Result.Count()).Equal(0);
	YAxUnit.ExpectThat(Result.Columns.Count()).Equal(2);
	YAxUnit.ExpectThat(Result.Columns[0].Name).Equal("Document");
	YAxUnit.ExpectThat(Result.Columns[1].Name).Equal("Amount");

EndProcedure

#EndRegion

#Region PrepareDataForApplyCreditsBeforeWrite

Procedure PrepareDataForApplyCreditsBeforeWrite_Manually() Export

	Source = NewSource("ApplyManually");

	MutualSettlements.PrepareDataForApplyCreditsBeforeWrite(Source, False, Undefined, Undefined);

	YAxUnit.ExpectThat(Source.AdditionalProperties.Property("AllocationTable")).IsTrue();
	YAxUnit.ExpectThat(Source.AdditionalProperties.AllocationTable.Count()).Equal(0);

EndProcedure

Procedure PrepareDataForApplyCreditsBeforeWrite_KeepTable() Export

	Source = NewSource("ApplyManually");
	Source.AdditionalProperties.Insert("AllocationTable", "Passed table");

	MutualSettlements.PrepareDataForApplyCreditsBeforeWrite(Source, False, Undefined, Undefined);

	YAxUnit.ExpectThat(Source.AdditionalProperties.AllocationTable).Equal("Passed table");

EndProcedure

Procedure PrepareDataForApplyCreditsBeforeWrite_Automatically() Export

	Source = NewSource("ApplyAutomatically");
	Source.AdditionalProperties.Insert("AllocationTable", "Passed table");

	MutualSettlements.PrepareDataForApplyCreditsBeforeWrite(Source, False, Undefined, Undefined);

	YAxUnit.ExpectThat(TypeOf(Source.AdditionalProperties.AllocationTable)).Equal(Type("ValueTable"));
	YAxUnit.ExpectThat(Source.AdditionalProperties.AllocationTable.Count()).Equal(0);

EndProcedure

Procedure PrepareDataForApplyCreditsBeforeWrite_Skip(Cancel, DataExchangeLoad) Export

	Source = NewSource("ApplyManually");
	Source.DataExchange.Load = DataExchangeLoad;

	MutualSettlements.PrepareDataForApplyCreditsBeforeWrite(Source, Cancel, Undefined, Undefined);

	YAxUnit.ExpectThat(Source.AdditionalProperties.Property("AllocationTable")).IsFalse();

EndProcedure

#EndRegion

#EndRegion

#Region Private

// Creates a receivable balance of 100 (125 in the reporting currency) for a new company.
Function NewBalance(RecordTypeName)

	Result = New Structure;
	Result.Insert("Currency", CBK_TestData.NewCurrency());
	Result.Insert("Company",  CBK_TestData.NewCatalogItem("Companies", "Test company"));
	Result.Insert("Document", CBK_TestData.NewDocument("SalesInvoice", '20240105'));
	Result.Insert("Account",  CBK_TestData.NewAccount(
		"AccountsReceivable", New Structure("Currency", Result.Currency), "Company,Document"));

	CBK_TestData.NewGeneralJournalRecord('20240115', RecordTypeName, Result.Account,
		New Structure("Currency, Amount, AmountRC", Result.Currency, 100, 125),
		New Structure("Company, Document", Result.Company, Result.Document));

	Return Result;

EndFunction

Function BalanceRowCount(Data, FilterByDocument = Undefined)

	Return MutualSettlements.GetAccountsReceivablePayableBalance(
		Data.Account, '20240201', Data.Currency, Data.Company, FilterByDocument).Unload().Count();

EndFunction

Function NewInvoice(DocumentName, Order)

	Return CBK_TestData.NewDocument(DocumentName, '20240105', ,
		New Structure("LineItems", ValueInArray(New Structure("Order", Order))));

EndFunction

Function AccountsFilter(DocumentName, AccountAttribute, Account, PrepaymentAttribute, PrepaymentAccount)

	Currency = CBK_TestData.NewCurrency("QTA", New Structure(PrepaymentAttribute, PrepaymentAccount));
	Document = CBK_TestData.NewDocument(DocumentName, '20240105', New Structure(AccountAttribute, Account));

	Return MutualSettlements.GetAccountsFilterToApplyCredits(Document, Currency);

EndFunction

Function AllocationRows(Document1, Amount1, Document2 = Undefined, Amount2 = Undefined)

	Result = ValueInArray(New Structure("Document, Amount", Document1, Amount1));
	If Document2 <> Undefined Then
		Result.Add(New Structure("Document, Amount", Document2, Amount2));
	EndIf;

	Return Result;

EndFunction

Function NewAllocationTable()

	Return MutualSettlements.PrepareAllocationTable(New Array, Enums.CreditApplyingMethods.ApplyManually, New Array);

EndFunction

Function NewBalanceTable()

	Result = New ValueTable;
	Result.Columns.Add("Document");
	Result.Columns.Add("Account");
	Result.Columns.Add("AmountBalance");
	Result.Columns.Add("AmountRCBalance");

	Return Result;

EndFunction

Procedure AddDocument(Table, Balances, AmountToApply, Balance)

	Row = Table.Add();
	Row.Document      = CBK_TestData.NotExistingDocument("SalesInvoice");
	Row.Account       = ChartsOfAccounts.ChartOfAccounts.EmptyRef();
	Row.AmountToApply = AmountToApply;

	BalanceRow = Balances.Add();
	FillPropertyValues(BalanceRow, Row, "Document, Account");
	BalanceRow.AmountBalance   = Balance;
	BalanceRow.AmountRCBalance = Balance;

EndProcedure

Function NewSource(ApplyingMethodName)

	Source = New Structure;
	Source.Insert("Ref",                  Documents.SalesInvoice.EmptyRef());
	Source.Insert("ApplyCredit",          Enums.CreditApplyingMethods[ApplyingMethodName]);
	Source.Insert("DataExchange",         New Structure("Load", False));
	Source.Insert("AdditionalProperties", New Structure);

	Return Source;

EndFunction

Function ValueInArray(Value)

	Result = New Array;
	Result.Add(Value);

	Return Result;

EndFunction

#EndRegion
