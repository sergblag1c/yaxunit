// Tests of CommonModule.Reports1099

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module Reports1099. GetRecentCategoriesList()")
			.AddServerTest("GetRecentCategoriesList", "GetRecentCategoriesList(). Returns categories of the passed year with a presentation")
			.AddServerTest("GetRecentCategoriesList_FromConstant", "GetRecentCategoriesList(). Takes the year from the constant by default")
		.AddTestSuite("Common module Reports1099. Set1099CategoryHistory()")
			.AddServerTest("Set1099CategoryHistory_New", "Set1099CategoryHistory(). Writes the category for its year")
			.AddServerTest("Set1099CategoryHistory_Replace", "Set1099CategoryHistory(). Replaces the category of the same year")
			.AddServerTest("Set1099CategoryHistory_Clear", "Set1099CategoryHistory(). Deletes the record when the category is cleared")
		.AddTestSuite("Common module Reports1099. UpdateCategory()")
			.AddServerTest("UpdateCategory_OnlyHistory", "UpdateCategory(). Changes only the history")
		.AddTestSuite("Common module Reports1099. GetMinimalTransactionDate()")
			.AddServerTest("GetMinimalTransactionDate_FirstRecord", "GetMinimalTransactionDate(). Returns the date of the first transaction")
			.AddServerTest("GetMinimalTransactionDate_TaxYear", "GetMinimalTransactionDate(). Is not later than the current tax year")
		.AddTestSuite("Common module Reports1099. Years and subcategories")
			.AddServerTest("GetMaxAvailableYearForReport", "GetMaxAvailableYearForReport(). Ignores CSV-only categories")
			.AddServerTest("GetSubcategories", "GetSubcategories(). Returns included categories and the category itself")
			.AddServerTest("GetSubcategories_None", "GetSubcategories(). Returns Undefined without subcategories")
			.AddServerTest("GetSubcategories_EmptyRef", "GetSubcategories(). Returns Undefined for an empty reference")
	;

EndProcedure

#Region GetRecentCategoriesList

Procedure GetRecentCategoriesList() Export

	Category = NewCategory(2091);
	NewCategory(2092);
	NewCategory(2091, New Structure("CSVPrintOnly", True));

	Result = Reports1099.GetRecentCategoriesList(2091);

	YAxUnit.ExpectThat(Result.Count()).Equal(1);
	YAxUnit.ExpectThat(Result[0].Value).Equal(Category);
	YAxUnit.ExpectThat(Result[0].Presentation).Equal("Test category - 1099-MISC (2091)");

EndProcedure

Procedure GetRecentCategoriesList_FromConstant() Export

	Category = NewCategory(2091);
	CBK_TestData.SetConstant("CurrentTaxYearFor1099", 2091);

	Result = Reports1099.GetRecentCategoriesList();

	YAxUnit.ExpectThat(Result.Count()).Equal(1);
	YAxUnit.ExpectThat(Result[0].Value).Equal(Category);

EndProcedure

#EndRegion

#Region Set1099CategoryHistory

Procedure Set1099CategoryHistory_New() Export

	Account  = CBK_TestData.NewAccount("Expense");
	Category = NewCategory(2091);

	Reports1099.Set1099CategoryHistory(Account, Category);

	YAxUnit.ExpectThat(CategoryFromHistory(Account, 2091)).Equal(Category);

EndProcedure

Procedure Set1099CategoryHistory_Replace() Export

	Account       = CBK_TestData.NewAccount("Expense");
	Category      = NewCategory(2091);
	OtherCategory = NewCategory(2092);
	Reports1099.Set1099CategoryHistory(Account, NewCategory(2091));
	Reports1099.Set1099CategoryHistory(Account, OtherCategory);

	Reports1099.Set1099CategoryHistory(Account, Category);

	YAxUnit.ExpectThat(CategoryFromHistory(Account, 2091)).Equal(Category);
	YAxUnit.ExpectThat(CategoryFromHistory(Account, 2092)).Equal(OtherCategory);

EndProcedure

Procedure Set1099CategoryHistory_Clear() Export

	Account       = CBK_TestData.NewAccount("Expense");
	Category      = NewCategory(2091);
	OtherCategory = NewCategory(2092);
	Reports1099.Set1099CategoryHistory(Account, Category);
	Reports1099.Set1099CategoryHistory(Account, OtherCategory);

	Reports1099.Set1099CategoryHistory(Account, Catalogs.USTaxCategories1099.EmptyRef(), Category);

	YAxUnit.ExpectThat(CategoryFromHistory(Account, 2091)).IsUndefined();
	YAxUnit.ExpectThat(CategoryFromHistory(Account, 2092)).Equal(OtherCategory);

EndProcedure

#EndRegion

Procedure UpdateCategory_OnlyHistory() Export

	OldCategory = NewCategory(2091);
	Category    = NewCategory(2091);
	Account     = CBK_TestData.NewAccount("Expense", New Structure("Category1099", OldCategory));

	Reports1099.UpdateCategory(Category, OldCategory, True);

	YAxUnit.ExpectThat(CategoryFromHistory(Account, 2091)).Equal(Category);
	YAxUnit.ExpectThat(Account.Category1099).Equal(OldCategory);

EndProcedure

#Region GetMinimalTransactionDate

Procedure GetMinimalTransactionDate_FirstRecord() Export

	CBK_TestData.SetConstant("CurrentTaxYearFor1099", 0);
	NewTransaction('20150102');
	NewTransaction('20160102');
	NewTransaction('20141231');

	Result = Reports1099.GetMinimalTransactionDate();

	// The database may already contain a transaction dated January 1, 2015.
	YAxUnit.ExpectThat(Result).GreaterOrEqual('20150101').LessOrEqual('20150102');

EndProcedure

Procedure GetMinimalTransactionDate_TaxYear() Export

	CBK_TestData.SetConstant("CurrentTaxYearFor1099", 2016);
	NewTransaction('20200102');

	Result = Reports1099.GetMinimalTransactionDate();

	YAxUnit.ExpectThat(Year(Result)).LessOrEqual(2016);

EndProcedure

#EndRegion

Procedure GetMaxAvailableYearForReport() Export

	NewCategory(2091);
	NewCategory(2092, New Structure("CSVPrintOnly", True));

	YAxUnit.ExpectThat(Reports1099.GetMaxAvailableYearForReport()).Equal(2091);

EndProcedure

Procedure GetSubcategories() Export

	Category    = NewCategory(2091);
	Subcategory = NewCategory(2091, New Structure("IncludeInBox", Category));

	Result = Reports1099.GetSubcategories(Category);

	YAxUnit.ExpectThat(Result.Count()).Equal(2);
	YAxUnit.ExpectThat(Result[0]).Equal(Subcategory);
	YAxUnit.ExpectThat(Result[1]).Equal(Category);

EndProcedure

Procedure GetSubcategories_None() Export

	YAxUnit.ExpectThat(Reports1099.GetSubcategories(NewCategory(2091))).IsUndefined();

EndProcedure

Procedure GetSubcategories_EmptyRef() Export

	YAxUnit.ExpectThat(Reports1099.GetSubcategories(Catalogs.USTaxCategories1099.EmptyRef())).IsUndefined();

EndProcedure

#EndRegion

#Region Private

Function NewCategory(FormYear, Attributes = Undefined)

	AllAttributes = New Structure("FormYear, FormType", FormYear, "MISC");
	If Attributes <> Undefined Then
		For Each Attribute In Attributes Do
			AllAttributes.Insert(Attribute.Key, Attribute.Value);
		EndDo;
	EndIf;

	Return CBK_TestData.NewCatalogItem("USTaxCategories1099", "Test category", AllAttributes);

EndFunction

Function CategoryFromHistory(Account, FormYear)

	Query = New Query("SELECT Category1099 FROM InformationRegister.Categories1099 WHERE Account = &Account AND FormYear = &FormYear");
	Query.SetParameter("Account",  Account);
	Query.SetParameter("FormYear", FormYear);

	Selection = Query.Execute().Select();

	Return ?(Selection.Next(), Selection.Category1099, Undefined);

EndFunction

Procedure NewTransaction(Period)

	CBK_TestData.NewGeneralJournalRecord(Period, "Debit", CBK_TestData.NewAccount("Expense"), New Structure("AmountRC", 1));

EndProcedure

#EndRegion
