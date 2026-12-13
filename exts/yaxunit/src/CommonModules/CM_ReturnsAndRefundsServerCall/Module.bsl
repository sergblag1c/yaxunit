// Tests of CommonModule.ReturnsAndRefundsServerCall

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Sales")
		.AddTestSuite("Common module ReturnsAndRefundsServerCall. GetParentDocumentChoiceFormParameters()")
			.AddServerTest("GetParentDocumentChoiceFormParameters", "GetParentDocumentChoiceFormParameters(). Collects the data of a new return")
	;

EndProcedure

Procedure GetParentDocumentChoiceFormParameters() Export

	Document = Documents.SalesReturn.CreateDocument();
	Document.Date          = '20240115';
	Document.DocumentTotal = 100;
	Document.ReturnType    = Enums.ReturnTypes.Refund;
	Document.ApplyCredit   = Enums.CreditApplyingMethods.ApplyAutomatically;

	Result = ReturnsAndRefundsServerCall.GetParentDocumentChoiceFormParameters(Document);

	YAxUnit.ExpectThat(Result.TypeOfDocument = Type("DocumentRef.SalesReturn")).IsTrue();
	YAxUnit.ExpectThat(Result.ReturnType).Equal(Enums.ReturnTypes.Refund);
	YAxUnit.ExpectThat(Result.DocumentTotal).Equal(100);
	YAxUnit.ExpectThat(Result.ApplyCredit).IsTrue();
	YAxUnit.ExpectThat(Result.AddItems).IsTrue();
	YAxUnit.ExpectThat(Result.DateOfActuality.Date).Equal('20240115');

EndProcedure

#EndRegion
