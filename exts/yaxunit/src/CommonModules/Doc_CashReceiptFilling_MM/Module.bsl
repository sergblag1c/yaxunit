// Tests of filling of Document.CashReceipt on the basis of other documents.
// The form of a cash receipt calls procedures of the manager module instead of the Filling handler.
// They work only with form data, so a test opens the form CBK_CashReceipt on the client,
// and the form calls the same test on the server. See the notes to the form.

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Sales")
		.AddTestSuite("Document CashReceipt filling. Payments of customers")
			.AddClientTest("FillObjectByDocument_Invoice", "FillObjectByDocument. A payment has the customer and pays the invoice, other documents of the customer are only listed")
			.AddClientTest("FillObjectByDocument_PartlyPaidInvoice", "FillObjectByDocument. Takes only the balance of an invoice")
			.AddClientTest("FillObjectBySalesOrder_Order", "FillObjectBySalesOrder. A prepayment has the order and its total")
			.AddClientTest("FillObjectBySalesOrder_PartlyPrepaidOrder", "FillObjectBySalesOrder. Takes only the amount that is not prepaid yet")
		.AddTestSuite("Document CashReceipt filling. Refunds of vendors")
			.AddClientTest("FillObjectByDocument_VendorRefund", "FillObjectByDocument. Receives the refund of a purchase return")
			.AddClientTest("FillObjectByDocument_Prepayment", "FillObjectByDocument. Receives the prepayment made with a bill payment")
			.AddClientTest("FillObjectByPurchaseOrder_PrepaidOrder", "FillObjectByPurchaseOrder. Receives the prepayment of a purchase order")
	;

EndProcedure

#Region PaymentsOfCustomers

Procedure FillObjectByDocument_Invoice(Form = Undefined) Export

#If Client Then
	ExecuteWithForm("FillObjectByDocument_Invoice");
#Else
	Data = CBK_TestPosting.NewAccountingData();

	AddSalesDocument(Data, "Invoice",      "SalesInvoice", 80);
	AddSalesDocument(Data, "OtherInvoice", "SalesInvoice", 40);
	AddSalesDocument(Data, "CreditMemo",   "SalesReturn",  10);
	Documents.CashReceipt.FillObjectByDocument(Form.Object, Data.Invoice);

	YAxUnit.ExpectThat(Form.Object.OperationType, "OperationType").Equal(Enums.ReceiptPaymentOperationTypes.Payment);
	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Form.Object, "Company, Currency, ARAccount, AmountApplied, UnappliedPayment, CashPayment", Data))
		.Equal("Customer Currency AccountsReceivable 80 -80 -");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Form.Object, "LineItems", "Document, Account, BalanceFCY, Payment", Data))
		.Equal("Invoice AccountsReceivable 80 80; OtherInvoice AccountsReceivable 40 -");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Form.Object, "CreditMemos", "Document, Account, BalanceFCY, Payment", Data))
		.Equal("CreditMemo AccountsReceivable 10 -");

	CheckPosting(Form, 80, "Dr Bank 80; Cr AccountsReceivable 80", Data);
#EndIf

EndProcedure

Procedure FillObjectByDocument_PartlyPaidInvoice(Form = Undefined) Export

#If Client Then
	ExecuteWithForm("FillObjectByDocument_PartlyPaidInvoice");
#Else
	Data = CBK_TestPosting.NewAccountingData();

	AddSalesDocument(Data, "Invoice", "SalesInvoice", 80);
	CBK_TestPosting.AddPayment(Data, "FirstPayment", "CashReceipt", Data.Invoice, 30);
	Documents.CashReceipt.FillObjectByDocument(Form.Object, Data.Invoice);

	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Form.Object, "LineItems", "Document, BalanceFCY, Payment", Data)).Equal("Invoice 50 50");

	CheckPosting(Form, 50, "Dr Bank 50; Cr AccountsReceivable 50", Data);
#EndIf

EndProcedure

Procedure FillObjectBySalesOrder_Order(Form = Undefined) Export

#If Client Then
	ExecuteWithForm("FillObjectBySalesOrder_Order");
#Else
	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestData.SetConstant("UseSOPrepayment", True);
	CBK_TestPosting.AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20);
	Documents.CashReceipt.FillObjectBySalesOrder(Form.Object, Data.Order);

	YAxUnit.ExpectThat(Form.Object.OperationType, "OperationType").Equal(Enums.ReceiptPaymentOperationTypes.Prepayment);
	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Form.Object, "Company, SalesOrder, ARAccount, CashPayment, DocumentTotal", Data))
		.Equal("Customer Order CustomerPrepayments 80 80");

	CheckPosting(Form, 80, "Dr Bank 80; Cr CustomerPrepayments 80", Data);
#EndIf

EndProcedure

Procedure FillObjectBySalesOrder_PartlyPrepaidOrder(Form = Undefined) Export

#If Client Then
	ExecuteWithForm("FillObjectBySalesOrder_PartlyPrepaidOrder");
#Else
	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20);
	CBK_TestPosting.AddPrepayment(Data, "Prepayment", "Order", 30);
	Documents.CashReceipt.FillObjectBySalesOrder(Form.Object, Data.Order);

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Form.Object, "SalesOrder, CashPayment", Data)).Equal("Order 50");
#EndIf

EndProcedure

#EndRegion

#Region RefundsOfVendors

Procedure FillObjectByDocument_VendorRefund(Form = Undefined) Export

#If Client Then
	ExecuteWithForm("FillObjectByDocument_VendorRefund");
#Else
	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Bill", "PurchaseInvoice", '20240106', 10, 5);
	CBK_TestPosting.AddPayment(Data, "Payment", "InvoicePayment", Data.Bill, 50);
	PurchaseReturn = CBK_TestPosting.NewFilledDocument("PurchaseReturn",
		New Structure("ParentDocument, ReturnType", Data.Bill, Enums.ReturnTypes.Refund), '20240108');
	CBK_TestPosting.Post(PurchaseReturn);
	Data.Insert("Return", PurchaseReturn.Ref);
	Documents.CashReceipt.FillObjectByDocument(Form.Object, Data.Return);

	YAxUnit.ExpectThat(Form.Object.OperationType, "OperationType").Equal(Enums.ReceiptPaymentOperationTypes.Refund);
	YAxUnit.ExpectThat(Form.Object.Company, "Company").Equal(Data.Vendor);
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Form.Object, "LineItems", "Document, Account, BalanceFCY, Payment", Data))
		.Equal("Return AccountsReceivable 50 50");

	CheckPosting(Form, 50, "Dr Bank 50; Cr AccountsReceivable 50", Data);
#EndIf

EndProcedure

Procedure FillObjectByDocument_Prepayment(Form = Undefined) Export

#If Client Then
	ExecuteWithForm("FillObjectByDocument_Prepayment");
#Else
	Data = CBK_TestPosting.NewAccountingData();

	AddPrepaidPurchaseOrder(Data);
	Documents.CashReceipt.FillObjectByDocument(Form.Object, Data.Prepayment);

	CheckRefundOfPrepayment(Form, Data);
#EndIf

EndProcedure

Procedure FillObjectByPurchaseOrder_PrepaidOrder(Form = Undefined) Export

#If Client Then
	ExecuteWithForm("FillObjectByPurchaseOrder_PrepaidOrder");
#Else
	Data = CBK_TestPosting.NewAccountingData();

	AddPrepaidPurchaseOrder(Data);
	Documents.CashReceipt.FillObjectByPurchaseOrder(Form.Object, Data.Order);

	CheckRefundOfPrepayment(Form, Data);
#EndIf

EndProcedure

#EndRegion

#EndRegion

#Region Private

#If Client Then

// The form executes the test in OnCreateAtServer and cancels its opening, an error of the test is raised here.
Procedure ExecuteWithForm(TestName)

	OpenForm("CommonForm.CBK_CashReceipt", New Structure("TestMethod", "Doc_CashReceiptFilling_MM." + TestName));

EndProcedure

#Else

Procedure AddSalesDocument(Data, Name, DocumentName, Amount)

	Attributes = New Structure("ReturnType, RefundAccount", Enums.ReturnTypes.CreditMemo, Data.SalesReturns);
	Data.Insert(Name, CBK_TestPosting.NewPostedDocument(DocumentName, '20240106', Data, Data.Service, 1, Amount, Attributes));

EndProcedure

// An order for 50, 30 is prepaid.
Procedure AddPrepaidPurchaseOrder(Data)

	CBK_TestPosting.AddPostedDocument(Data, "Order", "PurchaseOrder", '20240105', 10, 5);
	CBK_TestPosting.AddPrepayment(Data, "Prepayment", "Order", 30);

EndProcedure

Procedure CheckRefundOfPrepayment(Form, Data)

	YAxUnit.ExpectThat(Form.Object.OperationType, "OperationType").Equal(Enums.ReceiptPaymentOperationTypes.Refund);
	YAxUnit.ExpectThat(Form.Object.Company, "Company").Equal(Data.Vendor);
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Form.Object, "LineItems", "Document, Account, BalanceFCY, Payment, SalesOrder", Data))
		.Equal("Prepayment VendorPrepayments 30 30 Order");

	CheckPosting(Form, 30, "Dr Bank 30; Cr VendorPrepayments 30", Data);

EndProcedure

// A user enters the amount of a payment and the form removes the documents that are not paid.
Procedure CheckPosting(Form, Amount, ExpectedTransactions, Data)

	Receipt = Form.FormAttributeToValue("Object");
	CBK_TestPosting.SetDateAndNumber(Receipt, '20240110');
	FillPropertyValues(Receipt, New Structure("CashPayment, BankAccount, BankAccountCurrency, PaymentMethod, DepositType",
		Amount, Data.Bank, Data.Currency, Catalogs.PaymentMethods.Cash, "2"));
	For Each LineItem In Receipt.LineItems.FindRows(New Structure("Payment", 0)) Do
		Receipt.LineItems.Delete(LineItem);
	EndDo;
	Receipt.CreditMemos.Clear();
	PaymentDocumentMethods.RecalculateTotals(Receipt);
	CBK_TestPosting.Post(Receipt);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Receipt.Ref, Data)).Equal(ExpectedTransactions);

EndProcedure

#EndIf

#EndRegion
