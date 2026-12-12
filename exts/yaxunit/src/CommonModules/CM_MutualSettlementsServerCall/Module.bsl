// Tests of CommonModule.MutualSettlementsServerCall

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module MutualSettlementsServerCall. GetParamsForCreditAllocationForm()")
			.AddServerTest("GetParamsForCreditAllocationForm", "GetParamsForCreditAllocationForm(). Returns data of the document")
		.AddTestSuite("Common module MutualSettlementsServerCall. GetAvailableCreditApplyingMethods()")
			.AddServerTest("GetAvailableCreditApplyingMethods", "GetAvailableCreditApplyingMethods(). Extended mode, number of methods")
				.WithParameters(True, 3)
				.WithParameters(False, 4)
		.AddTestSuite("Common module MutualSettlementsServerCall. GetAcountsReceivablePayableBalanceFactor()")
			.AddServerTest("GetAcountsReceivablePayableBalanceFactor", "GetAcountsReceivablePayableBalanceFactor(). Document, factor")
				.WithParameters("SalesInvoice", -1)
				.WithParameters("PurchaseReturn", -1)
				.WithParameters("PurchaseInvoice", 1)
				.WithParameters("SalesReturn", 1)
	;

EndProcedure

Procedure GetParamsForCreditAllocationForm() Export

	Attributes = New Structure;
	Attributes.Insert("Company",       CBK_TestData.NewCatalogItem("Companies", "Test company"));
	Attributes.Insert("Currency",      CBK_TestData.NewCurrency());
	Attributes.Insert("ARAccount",     CBK_TestData.NewAccount("AccountsReceivable"));
	Attributes.Insert("DocumentTotal", 100);
	Document = CBK_TestData.NewDocument("SalesInvoice", '20240115', Attributes);

	AllocationTable = New Array;
	AllocationTable.Add(New Structure("Document, Amount", Document, 50));

	Result = MutualSettlementsServerCall.GetParamsForCreditAllocationForm(Document, AllocationTable);

	YAxUnit.ExpectThat(Result)
		.Property("CreditDocument").Equal(Document)
		.Property("Company").Equal(Attributes.Company)
		.Property("Currency").Equal(Attributes.Currency)
		.Property("DocumentTotal").Equal(100)
		.Property("Factor").Equal(-1);
	YAxUnit.ExpectThat(Result.AllocationTable.Count()).Equal(1);
	YAxUnit.ExpectThat(Result.AllocationTable[0].Document).Equal(Document);
	YAxUnit.ExpectThat(Result.AllocationTable[0].Amount).Equal(50);

EndProcedure

Procedure GetAvailableCreditApplyingMethods(ExtendedMode, ExpectedCount) Export

	Result = MutualSettlementsServerCall.GetAvailableCreditApplyingMethods(Type("DocumentRef.SalesInvoice"), ExtendedMode);

	YAxUnit.ExpectThat(Result.Count()).Equal(ExpectedCount);
	YAxUnit.ExpectThat(Result[0].Value).Equal(Enums.CreditApplyingMethods.ApplyAutomatically);
	YAxUnit.ExpectThat(Result[1].Value).Equal(Enums.CreditApplyingMethods.ApplyManually);
	YAxUnit.ExpectThat(Result[2].Value).Equal(Enums.CreditApplyingMethods.NotApply);

EndProcedure

Procedure GetAcountsReceivablePayableBalanceFactor(DocumentName, ExpectedFactor) Export

	Result = MutualSettlementsServerCall.GetAcountsReceivablePayableBalanceFactor(Type("DocumentRef." + DocumentName));

	YAxUnit.ExpectThat(Result).Equal(ExpectedFactor);

EndProcedure

#EndRegion
