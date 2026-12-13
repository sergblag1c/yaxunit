// Tests of CommonModule.DocumentQuoteClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Sales")
		.AddTestSuite("Common module DocumentQuoteClientServer. CheckExpirationDate()")
			.AddServerTest("CheckExpirationDate_Wrong", "CheckExpirationDate(). Clears a date earlier than the date of the quote")
			.AddServerTest("CheckExpirationDate_Correct", "CheckExpirationDate(). Accepts an empty date and a date not earlier than the quote")
				.WithParameters('00010101')
				.WithParameters('20240115')
				.WithParameters('20240116')
	;

EndProcedure

Procedure CheckExpirationDate_Wrong() Export

	Object = New Structure("Date, ExpirationDate", '20240115', '20240114');
	Cancel = False;

	DocumentQuoteClientServer.CheckExpirationDate(Object, Cancel);

	YAxUnit.ExpectThat(Cancel).IsTrue();
	YAxUnit.ExpectThat(Object.ExpirationDate).IsUndefined();

EndProcedure

Procedure CheckExpirationDate_Correct(ExpirationDate) Export

	Object = New Structure("Date, ExpirationDate", '20240115', ExpirationDate);
	Cancel = False;

	DocumentQuoteClientServer.CheckExpirationDate(Object, Cancel);

	YAxUnit.ExpectThat(Cancel).IsFalse();
	YAxUnit.ExpectThat(Object.ExpirationDate).Equal(ExpirationDate);

EndProcedure

#EndRegion
