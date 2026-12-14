////////////////////////////////////////////////////////////////////////////////
// CBK_CashReceipt: the form data of a cash receipt for tests
//------------------------------------------------------------------------------
// Some procedures work only with the form data of a cash receipt, and form data cannot be created on the server
// without a form. A client test opens this form and passes the name of its own server method, see
// "Testing server methods that work with a form" in the YAxUnit documentation:
//
//  OpenForm("CommonForm.CBK_CashReceipt", New Structure("TestMethod", "ModuleName.MethodName"));
//
// The server method gets this form. The attribute Object is a new cash receipt with the same additional columns
// as in the form of the document. The test is executed in a transaction that is always rolled back.
// The form itself is not shown.
////////////////////////////////////////////////////////////////////////////////

#Region FormEventHandlers

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)

	Cancel = True;

	If Not Parameters.Property("TestMethod") Then
		Return;
	EndIf;

	AddCashReceipt();

	CBK_TestPosting.SetFunctionalOptions();
	BeginTransaction();
	Try
		Execute(Parameters.TestMethod + "(ThisObject)");
		FinishTest();
	Except
		FinishTest();
		Raise;
	EndTry;

EndProcedure

#EndRegion

#Region Private

&AtServer
Procedure AddCashReceipt()

	NewAttributes = New Array;
	NewAttributes.Add(New FormAttribute("Object", New TypeDescription("DocumentObject.CashReceipt")));

	AmountType = New TypeDescription("Number", New NumberQualifiers(17, 2));
	DateType   = New TypeDescription("Date");

	NewAttributes.Add(New FormAttribute("Check",        New TypeDescription("Boolean"), "Object.LineItems"));
	NewAttributes.Add(New FormAttribute("BalanceFCY",   AmountType,                     "Object.LineItems"));
	NewAttributes.Add(New FormAttribute("DiscountDate", DateType,                       "Object.LineItems"));
	NewAttributes.Add(New FormAttribute("SalesOrder",
		New TypeDescription("String, DocumentRef.SalesOrder, DocumentRef.PurchaseOrder"), "Object.LineItems"));
	NewAttributes.Add(New FormAttribute("Terms",
		New TypeDescription("CatalogRef.PaymentTerms"), "Object.LineItems"));

	NewAttributes.Add(New FormAttribute("Check",        New TypeDescription("Boolean"), "Object.CreditMemos"));
	NewAttributes.Add(New FormAttribute("BalanceFCY",   AmountType,                     "Object.CreditMemos"));
	NewAttributes.Add(New FormAttribute("SalesOrder",
		New TypeDescription("DocumentRef.SalesOrder"), "Object.CreditMemos"));

	ChangeAttributes(NewAttributes);

EndProcedure

&AtServer
Procedure FinishTest()

	RollbackTransaction();
	CBK_TestData.RestoreFunctionalOptionConstants();
	RefreshReusableValues();

EndProcedure

#EndRegion
