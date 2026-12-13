// Tests of CommonModule.DownloadedTransactionsFunctionalityServerCall

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Banking")
		.AddTestSuite("Common module DownloadedTransactionsFunctionalityServerCall. GetAvailableDocumentTypes()")
			.AddServerTest("GetAvailableDocumentTypes", "GetAvailableDocumentTypes(). Document, deposit type, available documents, company filter")
				.WithParameters("CashReceipt", "1", "CashReceipt,CashSale", False)
				.WithParameters("CashSale", "1", "CashReceipt,CashSale", False)
				.WithParameters("CashReceipt", "2", "", True)
				.WithParameters("SalesInvoice", "1", "SalesInvoice", False)
				.WithParameters("PurchaseInvoice", "1", "PurchaseInvoice", True)
				.WithParameters("Deposit", "1", "", True)
			.AddServerTest("GetAvailableDocumentTypes_LimitedList", "GetAvailableDocumentTypes(). Returns only the types from the passed list")
	;

EndProcedure

Procedure GetAvailableDocumentTypes(DocumentName, DepositType, ExpectedNames, ExpectedFilter) Export

	Result = DownloadedTransactionsFunctionalityServerCall.GetAvailableDocumentTypes(
		Type("DocumentRef." + DocumentName), , DepositType);

	YAxUnit.ExpectThat(Result.AvailableDocumentTypes).Equal(DocumentTypes(ExpectedNames));
	YAxUnit.ExpectThat(Result.CompanyFilterIsRequired).Equal(ExpectedFilter);

EndProcedure

Procedure GetAvailableDocumentTypes_LimitedList() Export

	AllowedTypes = New ValueList;
	AllowedTypes.Add(Type("DocumentRef.CashSale"));

	Result = DownloadedTransactionsFunctionalityServerCall.GetAvailableDocumentTypes(Type("DocumentRef.CashReceipt"), AllowedTypes);

	YAxUnit.ExpectThat(Result.AvailableDocumentTypes).Equal(DocumentTypes("CashSale"));

EndProcedure

#EndRegion

#Region Private

Function DocumentTypes(Names)

	Result = New Array;
	For Each Name In StrSplit(Names, ",", False) Do
		Result.Add(Type("DocumentRef." + Name));
	EndDo;

	Return Result;

EndFunction

#EndRegion
