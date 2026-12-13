// Tests of CommonModule.DownloadedTransactionsFunctionalityClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Banking")
		.AddTestSuite("Common module DownloadedTransactionsFunctionalityClientServer. GetAssigningOption()")
			.AddServerTest("GetAssigningOption", "GetAssigningOption(). Presentation of a document, Transfer or New")
	;

EndProcedure

Procedure GetAssigningOption() Export

	Document = CBK_TestData.NotExistingDocument("Deposit");
	Transfer = Documents.BankTransfer.EmptyRef();

	YAxUnit.ExpectThat(DownloadedTransactionsFunctionalityClientServer.GetAssigningOption(Document, "Deposit 15")).Equal("Deposit 15");
	YAxUnit.ExpectThat(DownloadedTransactionsFunctionalityClientServer.GetAssigningOption(Transfer, "")).Equal("Transfer");
	YAxUnit.ExpectThat(DownloadedTransactionsFunctionalityClientServer.GetAssigningOption(Undefined, "")).Equal("New");

EndProcedure

#EndRegion
