// Tests of CommonModule.LedgerSyncClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Data import and conversion")
		.AddTestSuite("Common module LedgerSyncClientServer. Error codes")
			.AddServerTest("DoNotRefreshErrors", "DoNotRefreshErrors(). Includes all errors that need a fix of the bank connection")
	;

EndProcedure

Procedure DoNotRefreshErrors() Export

	Result = LedgerSyncClientServer.DoNotRefreshErrors();

	YAxUnit.ExpectThat(Result.Find(998)).IsNotUndefined();
	YAxUnit.ExpectThat(Result.Find(997)).IsNotUndefined();
	For Each ErrorNumber In LedgerSyncClientServer.FixBankConnectionNeeded() Do
		YAxUnit.ExpectThat(Result.Find(ErrorNumber), ErrorNumber).IsNotUndefined();
	EndDo;

EndProcedure

#EndRegion
