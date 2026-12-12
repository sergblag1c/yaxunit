// Tests of the manager module of Document.Budget

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Document Budget. GetAccountTypesArrayByBudgetType()")
			.AddServerTest("GetAccountTypesArrayByBudgetType_IncomeStatement", "GetAccountTypesArrayByBudgetType(). Income statement types")
			.AddServerTest("GetAccountTypesArrayByBudgetType_BalanceSheet", "GetAccountTypesArrayByBudgetType(). CURRENT BEHAVIOR: balance sheet without accumulated depreciation")
			.AddServerTest("GetAccountTypesArrayByBudgetType_Empty", "GetAccountTypesArrayByBudgetType(). Returns an empty array for an empty type")
		.AddTestSuite("Document Budget. FillObjectWithImportWizardData()")
			.AddServerTest("FillObjectWithImportWizardData_Header", "FillObjectWithImportWizardData(). Fills the header and clears old lines")
			.AddServerTest("FillObjectWithImportWizardData_Accounts", "FillObjectWithImportWizardData(). Adds accounts of the budget type")
			.AddServerTest("FillObjectWithImportWizardData_Copy", "FillObjectWithImportWizardData(). Copies lines of another budget")
			.AddServerTest("FillObjectWithImportWizardData_File", "FillObjectWithImportWizardData(). Adds lines from a file")
	;

EndProcedure

#Region GetAccountTypesArrayByBudgetType

Procedure GetAccountTypesArrayByBudgetType_IncomeStatement() Export

	Result = Documents.Budget.GetAccountTypesArrayByBudgetType(Enums.BudgetTypes.IncomeStatement);

	YAxUnit.ExpectThat(Result).Equal(
		AccountTypes("Income,CostOfSales,Expense,OtherIncome,OtherExpense,IncomeTaxExpense"));

EndProcedure

// AccumulatedDepreciation is a balance sheet type, but the function does not return it.
Procedure GetAccountTypesArrayByBudgetType_BalanceSheet() Export

	Result = Documents.Budget.GetAccountTypesArrayByBudgetType(Enums.BudgetTypes.BalanceSheet);

	YAxUnit.ExpectThat(Result).Equal(
		AccountTypes("Bank,Inventory,AccountsReceivable,OtherCurrentAsset,FixedAsset,OtherNonCurrentAsset,"
			+ "AccountsPayable,OtherCurrentLiability,LongTermLiability,Equity"));

EndProcedure

Procedure GetAccountTypesArrayByBudgetType_Empty() Export

	Result = Documents.Budget.GetAccountTypesArrayByBudgetType(Enums.BudgetTypes.EmptyRef());

	YAxUnit.ExpectThat(Result.Count()).Equal(0);

EndProcedure

#EndRegion

#Region FillObjectWithImportWizardData

Procedure FillObjectWithImportWizardData_Header() Export

	Budget = Documents.Budget.CreateDocument();
	Budget.LineItems.Add();

	Documents.Budget.FillObjectWithImportWizardData(Budget, NewFillingData("CreateEmpty", "Nothing"));

	YAxUnit.ExpectThat(Budget.Year).Equal(2024);
	YAxUnit.ExpectThat(Budget.FiscalYear).IsTrue();
	YAxUnit.ExpectThat(Budget.FirstMonthOfFiscalYear).Equal(7);
	YAxUnit.ExpectThat(Budget.BudgetType).Equal(Enums.BudgetTypes.IncomeStatement);
	YAxUnit.ExpectThat(Budget.Description).Equal("Test budget");
	YAxUnit.ExpectThat(Budget.LineItems.Count()).Equal(0);

EndProcedure

Procedure FillObjectWithImportWizardData_Accounts() Export

	Income = CBK_TestData.NewAccount("Income");
	Bank   = CBK_TestData.NewAccount("Bank");
	Budget = Documents.Budget.CreateDocument();

	Documents.Budget.FillObjectWithImportWizardData(Budget, NewFillingData("CreateEmpty", "Accounts"));

	YAxUnit.ExpectThat(Budget.LineItems.Find(Income, "Account") <> Undefined, "Income").IsTrue();
	YAxUnit.ExpectThat(Budget.LineItems.Find(Bank, "Account") <> Undefined, "Bank").IsFalse();

EndProcedure

Procedure FillObjectWithImportWizardData_Copy() Export

	Account = CBK_TestData.NewAccount("Income");
	Source  = New Structure("LineItems", NewLines(Account));
	Budget  = Documents.Budget.CreateDocument();

	Documents.Budget.FillObjectWithImportWizardData(Budget, NewFillingData("CopyFromOtherBudget", Source));

	ExpectOneLine(Budget, Account);

EndProcedure

Procedure FillObjectWithImportWizardData_File() Export

	Account = CBK_TestData.NewAccount("Income");
	Budget  = Documents.Budget.CreateDocument();

	Documents.Budget.FillObjectWithImportWizardData(Budget, NewFillingData("ImportFromFile", NewLines(Account)));

	ExpectOneLine(Budget, Account);

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function AccountTypes(Names)

	Result = New Array;
	For Each Name In StrSplit(Names, ",") Do
		Result.Add(Enums.AccountTypes[Name]);
	EndDo;

	Return Result;

EndFunction

Function NewFillingData(CreationMethod, CreationParams)

	Result = New Structure;
	Result.Insert("Year",                   2024);
	Result.Insert("FiscalYear",             True);
	Result.Insert("FirstMonthOfFiscalYear", 7);
	Result.Insert("BudgetType",             Enums.BudgetTypes.IncomeStatement);
	Result.Insert("Description",            "Test budget");
	Result.Insert("CreationMethod",         CreationMethod);
	Result.Insert("CreationParams",         CreationParams);

	Return Result;

EndFunction

Function NewLines(Account)

	Result = New Array;
	Result.Add(New Structure("Account, Month1, Total", Account, 10, 120));

	Return Result;

EndFunction

Procedure ExpectOneLine(Budget, Account)

	YAxUnit.ExpectThat(Budget.LineItems.Count()).Equal(1);
	YAxUnit.ExpectThat(Budget.LineItems[0].Account).Equal(Account);
	YAxUnit.ExpectThat(Budget.LineItems[0].Month1).Equal(10);
	YAxUnit.ExpectThat(Budget.LineItems[0].Total).Equal(120);

EndProcedure

#EndRegion
