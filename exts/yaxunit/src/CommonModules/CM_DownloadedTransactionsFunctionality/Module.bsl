// Tests of CommonModule.DownloadedTransactionsFunctionality

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Banking")
		.AddTestSuite("Common module DownloadedTransactionsFunctionality. Strings and numbers")
			.AddServerTest("RemoveInsignificantChars", "RemoveInsignificantChars(). Replaces control characters and repeated spaces with one space")
			.AddServerTest("GetNewCodeWithLeadingZeros", "GetNewCodeWithLeadingZeros(). Code, length, result")
				.WithParameters("15", 5, "00015")
				.WithParameters("12345", 5, "12345")
				.WithParameters("A15", 5, "A15")
			.AddServerTest("Ceiling", "Ceiling(). Number, result")
				.WithParameters(1.01, 2)
				.WithParameters(2, 2)
				.WithParameters(0, 0)
				.WithParameters(-1.5, -1)
		.AddTestSuite("Common module DownloadedTransactionsFunctionality. FillAdditionalBankInfo()")
			.AddServerTest("FillAdditionalBankInfo", "FillAdditionalBankInfo(). Adds account details and counts banks with connection errors")
	;

EndProcedure

#Region Stringsandnumbers

Procedure RemoveInsignificantChars() Export

	Source = " Coffee" + Chars.Tab + Chars.LF + "shop" + Chars.NBSp + "  15 ";

	YAxUnit.ExpectThat(DownloadedTransactionsFunctionality.RemoveInsignificantChars(Source)).Equal("Coffee shop 15");

EndProcedure

Procedure GetNewCodeWithLeadingZeros(Code, CodeLength, ExpectedCode) Export

	YAxUnit.ExpectThat(DownloadedTransactionsFunctionality.GetNewCodeWithLeadingZeros(Code, CodeLength)).Equal(ExpectedCode);

EndProcedure

Procedure Ceiling(Number, ExpectedNumber) Export

	YAxUnit.ExpectThat(DownloadedTransactionsFunctionality.Ceiling(Number)).Equal(ExpectedNumber);

EndProcedure

#EndRegion

#Region FillAdditionalBankInfo

Procedure FillAdditionalBankInfo() Export

	Banks = New Array;
	Banks.Add(New Structure("GLAccount, Status", "1000", "OnlineWithErrors"));
	Banks.Add(New Structure("GLAccount, Status", "2000", "Online"));
	Details = New ValueTable;
	Details.Columns.Add("GLAccount");
	Details.Columns.Add("UpdatedOnUTC");
	Details.Columns.Add("BankBalance");
	Details.Columns.Add("GLBalance");
	Details.Columns.Add("UnapprovedTransactionsCount");
	Row = Details.Add();
	Row.GLAccount    = "1000";
	Row.UpdatedOnUTC = '20240115103000';
	Row.BankBalance  = 50;
	Row.GLBalance    = 40;
	Row.UnapprovedTransactionsCount = 3;

	Result = DownloadedTransactionsFunctionality.FillAdditionalBankInfo(Banks, Details);

	YAxUnit.ExpectThat(Result).Equal(1);
	YAxUnit.ExpectThat(Banks[0])
		.Property("UpdatedOnUTC").Equal("2024-01-15T10:30:00Z")
		.Property("BankBalance").Equal(50)
		.Property("GLBalance").Equal(40)
		.Property("UnapprovedTransactionsCount").Equal(3);
	YAxUnit.ExpectThat(Banks[0].Property("GLAccount")).IsFalse();
	YAxUnit.ExpectThat(Banks[1].BankBalance).Equal(0);

EndProcedure

#EndRegion

#EndRegion
