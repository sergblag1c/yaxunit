// Tests of CommonModule.DocumentPosting

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Document engine")
		.AddTestSuite("Common module DocumentPosting. Flags of additional properties")
			.AddServerTest("FlagValue", "FlagValue(). Value of the flag, result")
				.WithParameters(True, True)
				.WithParameters(False, False)
			.AddServerTest("FlagValue_NoFlag", "FlagValue(). False when there is no such flag")
			.AddServerTest("IsNew", "IsNew(). Reads the IsNew flag")
			.AddServerTest("ManualAdjustment", "ManualAdjustment(). Reads the ManualAdjustment flag")
			.AddServerTest("WriteChangesOnly", "WriteChangesOnly(). Reads the WriteChangesOnly flag")
		.AddTestSuite("Common module DocumentPosting. Posting options")
			.AddServerTest("PostingOption", "SetPostingOption() and GetPostingOption(). Return the stored value")
			.AddServerTest("GetPostingOption_Default", "GetPostingOption(). Returns the default value for a missing option")
		.AddTestSuite("Common module DocumentPosting. Dates")
			.AddServerTest("AdjustDocumentDate_Today", "AdjustDocumentDate(). Sets the current time for a document of today")
			.AddServerTest("AdjustDocumentDate_OtherDay", "AdjustDocumentDate(). Does not change the date of another day")
			.AddServerTest("GetBalancePointInTime_NewBackDated", "GetBalancePointInTime(). End of the day for a new back-dated document")
			.AddServerTest("GetBalancePointInTime_NewCurrent", "GetBalancePointInTime(). Undefined for a new document of today")
			.AddServerTest("GetBalancePointInTime_Existing", "GetBalancePointInTime(). Includes the moment of an existing document")
		.AddTestSuite("Common module DocumentPosting. Document parameters")
			.AddServerTest("GetDocumentPresentation", "GetDocumentPresentation(). Name, number and date; turns standard processing off")
			.AddServerTest("PrepareDocumentParametersBeforeWrite", "PrepareDocumentParametersBeforeWrite(). Collects the document state")
		.AddTestSuite("Common module DocumentPosting. Query collection")
			.AddServerTest("AddQueryToCollection_TableName", "AddQueryToCollection(). Substitutes the table name and stores it as the presentation")
			.AddServerTest("AddQueryToCollection_EmptyText", "AddQueryToCollection(). Does not add an empty query")
			.AddServerTest("RemoveQueriesFromCollection", "RemoveQueriesFromCollection(). Removes queries by name, ignores the case and unnamed queries")
			.AddServerTest("TableExists", "TableExists(). Table name, result")
				.WithParameters("Header", True)
				.WithParameters("HEADER", True)
				.WithParameters("Lines", False)
				.WithParameters("", False)
			.AddServerTest("TableExists_Undefined", "TableExists(). True when there is no query collection")
			.AddServerTest("RequiresTableForPostingInRegisters", "RequiresTableForPostingInRegisters(). Register name, result for a list in a string")
				.WithParameters("GeneralJournal", True)
				.WithParameters("Inventory", True)
				.WithParameters("Other", False)
			.AddServerTest("RequiresTableForPostingInRegisters_AllRegisters", "RequiresTableForPostingInRegisters(). True when the registers are not limited")
		.AddTestSuite("Common module DocumentPosting. Temporary tables and query results")
			.AddServerTest("TempTableExists", "TempTableExists(). Finds a temporary table, ignores the case")
			.AddServerTest("IsTemporaryTable", "IsTemporaryTable(). Tells the result of a temporary table from a selection")
			.AddServerTest("UnloadDataStructuresForPosting", "UnloadDataStructuresForPosting(). Puts selections into posting tables, skips temporary tables")
			.AddServerTest("GetStructureFromQueryResult", "GetStructureFromQueryResult(). Returns the values of the first row")
			.AddServerTest("SetParametersFromQuery", "SetParametersFromQuery(). Turns the selected columns into parameters and clears the text")
			.AddServerTest("AddRecordTypesToQueryParameters", "AddRecordTypesToQueryParameters(). Adds record types of both registers")
			.AddServerTest("Delimiters", "GetDelimeterOfBatchQuery() and GetDelimeterOfSelectQuery(). Join queries into a valid text")
	;

EndProcedure

#Region Flagsofadditionalproperties

Procedure FlagValue(Value, ExpectedResult) Export

	YAxUnit.ExpectThat(DocumentPosting.FlagValue(New Structure("Flag", Value), "Flag")).Equal(ExpectedResult);

EndProcedure

Procedure FlagValue_NoFlag() Export

	YAxUnit.ExpectThat(DocumentPosting.FlagValue(New Structure, "Flag")).IsFalse();

EndProcedure

Procedure IsNew() Export

	YAxUnit.ExpectThat(DocumentPosting.IsNew(New Structure("IsNew", True))).IsTrue();
	YAxUnit.ExpectThat(DocumentPosting.IsNew(New Structure("ManualAdjustment", True))).IsFalse();

EndProcedure

Procedure ManualAdjustment() Export

	YAxUnit.ExpectThat(DocumentPosting.ManualAdjustment(New Structure("ManualAdjustment", True))).IsTrue();
	YAxUnit.ExpectThat(DocumentPosting.ManualAdjustment(New Structure("IsNew", True))).IsFalse();

EndProcedure

Procedure WriteChangesOnly() Export

	YAxUnit.ExpectThat(DocumentPosting.WriteChangesOnly(New Structure("WriteChangesOnly", True))).IsTrue();
	YAxUnit.ExpectThat(DocumentPosting.WriteChangesOnly(New Structure("IsNew", True))).IsFalse();

EndProcedure

#EndRegion

#Region Postingoptions

Procedure PostingOption() Export

	Properties = NewPostingProperties();

	DocumentPosting.SetPostingOption(Properties, "First");
	DocumentPosting.SetPostingOption(Properties, "Second", 5);

	YAxUnit.ExpectThat(DocumentPosting.GetPostingOption(Properties, "First")).IsTrue();
	YAxUnit.ExpectThat(DocumentPosting.GetPostingOption(Properties, "Second")).Equal(5);

EndProcedure

Procedure GetPostingOption_Default() Export

	YAxUnit.ExpectThat(DocumentPosting.GetPostingOption(NewPostingProperties(), "Missing")).IsUndefined();
	YAxUnit.ExpectThat(DocumentPosting.GetPostingOption(NewPostingProperties(), "Missing", 7)).Equal(7);

EndProcedure

#EndRegion

#Region Dates

Procedure AdjustDocumentDate_Today() Export

	StartTime    = CurrentSessionDate();
	DocumentDate = BegOfDay(StartTime);

	DocumentPosting.AdjustDocumentDate(DocumentDate);

	// At midnight the date may change between the two calls, so only the lower limit is checked.
	YAxUnit.ExpectThat(DocumentDate >= StartTime Or BegOfDay(CurrentSessionDate()) > BegOfDay(StartTime)).IsTrue();

EndProcedure

Procedure AdjustDocumentDate_OtherDay() Export

	DocumentDate = '20240115';

	DocumentPosting.AdjustDocumentDate(DocumentDate);

	YAxUnit.ExpectThat(DocumentDate).Equal('20240115');

EndProcedure

Procedure GetBalancePointInTime_NewBackDated() Export

	Result = DocumentPosting.GetBalancePointInTime(Documents.Deposit.EmptyRef(), '20240115103000');

	YAxUnit.ExpectThat(Result.Value).Equal('20240115235959');
	YAxUnit.ExpectThat(Result.BoundaryType).Equal(BoundaryType.Including);

EndProcedure

Procedure GetBalancePointInTime_NewCurrent() Export

	Result = DocumentPosting.GetBalancePointInTime(Documents.Deposit.EmptyRef(), CurrentSessionDate());

	YAxUnit.ExpectThat(Result).IsUndefined();

EndProcedure

Procedure GetBalancePointInTime_Existing() Export

	Document = CBK_TestData.NotExistingDocument("Deposit");

	Result = DocumentPosting.GetBalancePointInTime(Document, '20240115103000');

	YAxUnit.ExpectThat(Result.Value.Date).Equal('20240115103000');
	YAxUnit.ExpectThat(Result.Value.Ref).Equal(Document);
	YAxUnit.ExpectThat(Result.BoundaryType).Equal(BoundaryType.Including);

EndProcedure

#EndRegion

#Region Documentparameters

Procedure GetDocumentPresentation() Export

	StandardProcessing = True;
	Data = New Structure("Name, Number, Date", "Deposit", " 15 ", '20240115');

	Result = DocumentPosting.GetDocumentPresentation(Data, StandardProcessing);

	YAxUnit.ExpectThat(Result).Equal("Deposit #15 " + Format('20240115', "DLF=D"));
	YAxUnit.ExpectThat(StandardProcessing).IsFalse();

EndProcedure

Procedure PrepareDocumentParametersBeforeWrite() Export

	Document = Documents.Deposit.CreateDocument();
	Document.Date = '20240115';

	Result = DocumentPosting.PrepareDocumentParametersBeforeWrite(Document);

	YAxUnit.ExpectThat(Result)
		.Property("Ref").Equal(Documents.Deposit.EmptyRef())
		.Property("Date").Equal('20240115')
		.Property("IsNew").IsTrue()
		.Property("Posted").IsFalse();
	YAxUnit.ExpectThat(Result.Metadata = Metadata.Documents.Deposit).IsTrue();

EndProcedure

#EndRegion

#Region Querycollection

Procedure AddQueryToCollection_TableName() Export

	Queries = New ValueList;

	Result = DocumentPosting.AddQueryToCollection(Queries, "SELECT 1 INTO #TableName#", "Lines");

	YAxUnit.ExpectThat(Result).Equal("SELECT 1 INTO Lines");
	YAxUnit.ExpectThat(Queries.Count()).Equal(1);
	YAxUnit.ExpectThat(Queries[0].Value).Equal("SELECT 1 INTO Lines");
	YAxUnit.ExpectThat(Queries[0].Presentation).Equal("Lines");

EndProcedure

Procedure AddQueryToCollection_EmptyText() Export

	Queries = New ValueList;

	DocumentPosting.AddQueryToCollection(Queries, "", "Lines");

	YAxUnit.ExpectThat(Queries.Count()).Equal(0);

EndProcedure

Procedure RemoveQueriesFromCollection() Export

	Queries = New ValueList;
	Queries.Add("1", "Header");
	Queries.Add("2", "Lines");
	Queries.Add("3", "");
	ToRemove = New ValueList;
	ToRemove.Add("x", "LINES");
	ToRemove.Add("x", "");
	ToRemove.Add("x", "Missing");

	DocumentPosting.RemoveQueriesFromCollection(Queries, ToRemove);

	YAxUnit.ExpectThat(StrConcat(Queries.UnloadValues(), ",")).Equal("1,3");

EndProcedure

Procedure TableExists(TableName, ExpectedResult) Export

	Queries = New ValueList;
	Queries.Add("1", "Header");

	YAxUnit.ExpectThat(DocumentPosting.TableExists(Queries, TableName)).Equal(ExpectedResult);

EndProcedure

Procedure TableExists_Undefined() Export

	YAxUnit.ExpectThat(DocumentPosting.TableExists(Undefined, "Header")).IsTrue();

EndProcedure

Procedure RequiresTableForPostingInRegisters(RegisterName, ExpectedResult) Export

	Result = DocumentPosting.RequiresTableForPostingInRegisters(RegisterName, "GeneralJournal, Inventory");

	YAxUnit.ExpectThat(Result).Equal(ExpectedResult);

EndProcedure

Procedure RequiresTableForPostingInRegisters_AllRegisters() Export

	YAxUnit.ExpectThat(DocumentPosting.RequiresTableForPostingInRegisters("GeneralJournal", Undefined)).IsTrue();

EndProcedure

#EndRegion

#Region Temporarytablesandqueryresults

Procedure TempTableExists() Export

	Query = New Query("SELECT 1 AS Number INTO TestTable");
	Query.TempTablesManager = New TempTablesManager;
	Query.Execute();

	YAxUnit.ExpectThat(DocumentPosting.TempTableExists(Query.TempTablesManager, "TESTTABLE")).IsTrue();
	YAxUnit.ExpectThat(DocumentPosting.TempTableExists(Query.TempTablesManager, "Other")).IsFalse();
	YAxUnit.ExpectThat(DocumentPosting.TempTableExists(Query.TempTablesManager, "")).IsFalse();

EndProcedure

Procedure IsTemporaryTable() Export

	Query = New Query("SELECT 1 AS Number INTO TestTable; SELECT Number FROM TestTable");
	Query.TempTablesManager = New TempTablesManager;
	Results = Query.ExecuteBatch();

	YAxUnit.ExpectThat(DocumentPosting.IsTemporaryTable(Results[0].Unload())).IsTrue();
	YAxUnit.ExpectThat(DocumentPosting.IsTemporaryTable(Results[1].Unload())).IsFalse();

EndProcedure

Procedure UnloadDataStructuresForPosting() Export

	Query = New Query("SELECT 1 AS Number INTO TestTable; SELECT Number FROM TestTable");
	Query.TempTablesManager = New TempTablesManager;
	Queries = New ValueList;
	Queries.Add("", "Temporary");
	Queries.Add("", "Table_Lines");
	Properties = NewPostingProperties();
	DocumentPosting.PrepareDataStructuresBeforePosting(Properties);

	DocumentPosting.UnloadDataStructuresForPosting(Query, Properties, Queries);

	Tables = Properties.Posting.PostingTables;
	YAxUnit.ExpectThat(Tables.Count()).Equal(1);
	YAxUnit.ExpectThat(Tables.Table_Lines[0].Number).Equal(1);

EndProcedure

Procedure GetStructureFromQueryResult() Export

	Query = New Query("SELECT 5 AS Number, ""Text"" AS Description");

	Result = DocumentPosting.GetStructureFromQueryResult(Query.Execute());

	YAxUnit.ExpectThat(Result)
		.Property("Number").Equal(5)
		.Property("Description").Equal("Text");

EndProcedure

Procedure SetParametersFromQuery() Export

	Query = New Query("SELECT 5 AS Number, ""Text"" AS Description");

	DocumentPosting.SetParametersFromQuery(Query);

	YAxUnit.ExpectThat(Query.Parameters.Number).Equal(5);
	YAxUnit.ExpectThat(Query.Parameters.Description).Equal("Text");
	YAxUnit.ExpectThat(Query.Text).Equal("");

EndProcedure

Procedure AddRecordTypesToQueryParameters() Export

	Parameters = New Structure;

	DocumentPosting.AddRecordTypesToQueryParameters(Parameters);

	YAxUnit.ExpectThat(Parameters.Debit = AccountingRecordType.Debit).IsTrue();
	YAxUnit.ExpectThat(Parameters.Credit = AccountingRecordType.Credit).IsTrue();
	YAxUnit.ExpectThat(Parameters.Receipt = AccumulationRecordType.Receipt).IsTrue();
	YAxUnit.ExpectThat(Parameters.Expense = AccumulationRecordType.Expense).IsTrue();

EndProcedure

Procedure Delimiters() Export

	Text = "SELECT 1 AS Number" + DocumentPosting.GetDelimeterOfSelectQuery() + "SELECT 2"
		+ DocumentPosting.GetDelimeterOfBatchQuery() + "SELECT 3 AS Number";
	Query = New Query(Text);

	Results = Query.ExecuteBatch();

	YAxUnit.ExpectThat(Results.Count()).Equal(2);
	YAxUnit.ExpectThat(Results[0].Unload().Count()).Equal(2);

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewPostingProperties()

	Posting = New Structure("PostingOptions", New Structure);

	Return New Structure("Posting", Posting);

EndFunction

#EndRegion
