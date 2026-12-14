////////////////////////////////////////////////////////////////////////////////
// CBK_TestPosting: data and tools for the tests of document posting
//------------------------------------------------------------------------------
// A test of posting creates its own company file in miniature, posts a document the same way
// a user does (filling check, then writing in the posting mode) and compares register records
// with an expected text:
//
//  Data    = CBK_TestPosting.NewAccountingData();
//  Invoice = CBK_TestPosting.NewDocumentObject("SalesInvoice", '20240110', Data);
//  CBK_TestPosting.AddLine(Invoice, Data.Service, 2, 50);
//  CBK_TestPosting.Post(Invoice);
//
//  YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Invoice.Ref, Data))
//      .Equal("Dr AccountsReceivable 100; Cr Income 100");
//
// Names in the expected text are keys of the Data structure. Records are summed up by the listed
// fields and sorted, so the text does not depend on the order of records.
//
// Every test module that uses this module must run its tests in a transaction, and every test suite
// must set the functional options before its tests and restore them after. See SetFunctionalOptions().
//
// A document that cannot be posted breaks the transaction of the test: any later access to the database
// fails. So a test of a refusal must try to post the wrong document in the very end, with
// CheckPostingIsRefused() or CheckUnpostingIsRefused().
//
// Documents are posted without webhooks, so the tests do not call external services.
////////////////////////////////////////////////////////////////////////////////

#Region Public

#Region Options

// Turns on the listed functional options that change the posting and turns off the others.
// Call it from a Before handler of a test suite. The After handler of the suite must call
// CBK_TestData.RestoreFunctionalOptionConstants().
//
// Parameters:
//  EnabledOptions - String - comma-separated names of constants, for example "SalesTaxCharging"
//
Procedure SetFunctionalOptions(EnabledOptions = "") Export

	ControlledOptions = "MultiCurrency,SalesTaxCharging,AvataxEnabled,EnableLots,"
		+ "EnhancedInventoryShipping,EnhancedInventoryReceiving,acsC1_Enable,rarus_UseSpools";

	EnabledNames = FieldNames(EnabledOptions);
	For Each ConstantName In FieldNames(ControlledOptions) Do
		CBK_TestData.SetFunctionalOptionConstant(ConstantName, EnabledNames.Find(ConstantName) <> Undefined);
	EndDo;

EndProcedure

#EndRegion

#Region Data

// Creates accounts, a location, companies and products and sets the accounting settings.
//
// Returns:
//  Structure - key: name used in the expected texts, value: reference
//
Function NewAccountingData() Export

	Data = New Structure;
	Data.Insert("Currency", Catalogs.Currencies.USD);

	SetSettings(Data);
	AddAccounts(Data);
	SetCurrencyAccounts(Data);
	SetStatusProperties();
	AddCompanies(Data);
	AddProducts(Data);

	RefreshReusableValues();

	Return Data;

EndFunction

// Creates a product.
//
// Parameters:
//  Data       - Structure - see NewAccountingData()
//  Name       - String    - description and the key to add to Data
//  Attributes - Structure - other attribute values
//
// Returns:
//  CatalogRef.Products
//
Function NewProduct(Data, Name, Attributes = Undefined) Export

	AllAttributes = New Structure;
	AllAttributes.Insert("Type",                      Enums.InventoryTypes.Inventory);
	AllAttributes.Insert("CostingMethod",             Enums.InventoryCosting.WeightedAverage);
	AllAttributes.Insert("InventoryOrExpenseAccount", Data.Inventory);
	AllAttributes.Insert("IncomeAccount",             Data.Income);
	AllAttributes.Insert("COGSAccount",               Data.CostOfSales);
	AllAttributes.Insert("WasteAccount",              Data.Waste);
	AllAttributes.Insert("DisassemblyExpenseAccount", Data.DisassemblyExpense);
	AllAttributes.Insert("UnitSet",                   Data.UnitSet);
	AllAttributes.Insert("LandedCostAllocationType",  Enums.LandedCostAllocationTypes.ByAmount);
	AllAttributes.Insert("PricePrecision",            2);
	AddProperties(AllAttributes, Attributes);

	Product = CBK_TestData.NewCatalogItem("Products", Name, AllAttributes);
	Data.Insert(Name, Product);

	Return Product;

EndFunction

// Creates an agency and a sales tax rate of 10 percent: Data.Agency and Data.SalesTaxRate.
// The documents must be posted with the functional option SalesTaxCharging.
//
// Parameters:
//  Data - Structure - see NewAccountingData()
//
Procedure NewSalesTax(Data) Export

	Data.Insert("Agency", CBK_TestData.NewCatalogItem("SalesTaxAgencies", "Test agency"));
	Data.Insert("SalesTaxRate", CBK_TestData.NewCatalogItem("SalesTaxRates", "Test rate",
		New Structure("Agency, Rate", Data.Agency, 10)));

EndProcedure

// Puts a product in stock with the ItemAdjustment document.
//
// Parameters:
//  Data         - Structure - see NewAccountingData()
//  Product      - CatalogRef.Products
//  Quantity     - Number
//  Amount       - Number
//  DocumentDate - Date
//  Location     - CatalogRef.Locations - Data.Location if not set
//
// Returns:
//  DocumentRef.ItemAdjustment
//
Function NewStock(Data, Product, Quantity, Amount, DocumentDate = '20240101', Location = Undefined) Export

	Adjustment = NewDocumentObject("ItemAdjustment", DocumentDate, Data);
	Adjustment.Product              = Product;
	Adjustment.Location             = ?(Location = Undefined, Data.Location, Location);
	Adjustment.IncomeExpenseAccount = Data.Expense;
	Adjustment.Quantity             = Quantity;
	Adjustment.Amount               = Amount;
	Post(Adjustment);

	Return Adjustment.Ref;

EndFunction

#EndRegion

#Region Documents

// Creates a document object and fills the attributes common for most documents.
//
// Parameters:
//  DocumentName - String
//  DocumentDate - Date
//  Data         - Structure - see NewAccountingData()
//  Attributes   - Structure - other attribute values
//
// Returns:
//  DocumentObject
//
Function NewDocumentObject(DocumentName, DocumentDate, Data, Attributes = Undefined) Export

	IsPurchase = IsPurchaseDocument(DocumentName);

	Values = New Structure;
	Values.Insert("Date",           DocumentDate);
	Values.Insert("DueDate",        DocumentDate);
	Values.Insert("gh_date",        DocumentDate);
	Values.Insert("Number",         UniqueNumber(Metadata.Documents[DocumentName].NumberLength));
	Values.Insert("Currency",       Data.Currency);
	Values.Insert("ExchangeRate",   1);
	Values.Insert("Location",       Data.Location);
	Values.Insert("Company",        ?(IsPurchase, Data.Vendor, Data.Customer));
	Values.Insert("ARAccount",      Data.AccountsReceivable);
	Values.Insert("APAccount",      Data.AccountsPayable);
	Values.Insert("BankAccount",    Data.Bank);
	Values.Insert("PaymentMethod",  Catalogs.PaymentMethods.Cash);
	Values.Insert("DepositType",    "2");
	Values.Insert("BankAccountCurrency",             Data.Currency);
	Values.Insert("BankAccountCurrencyExchangeRate", 1);
	Values.Insert("CrossExchangeRate",               1);
	Values.Insert("ShipTo",         Data.CustomerAddress);
	Values.Insert("BillTo",         Data.CustomerAddress);
	Values.Insert("ShipFrom",       Data.CustomerAddress);
	Values.Insert("CompanyAddress", Data.VendorAddress);
	Values.Insert("RemitTo",        Data.VendorAddress);
	Values.Insert("SalesTaxAddress", Enums.SalesTaxAddresses.Shipping);
	Values.Insert("ApplyCredit",     Enums.CreditApplyingMethods.NotApply);

	Document = Documents[DocumentName].CreateDocument();
	FillPropertyValues(Document, Values);
	If Attributes <> Undefined Then
		FillPropertyValues(Document, Attributes);
	EndIf;

	Return Document;

EndFunction

// Adds a product line and recalculates the document totals.
//
// Parameters:
//  Document   - DocumentObject
//  Product    - CatalogRef.Products
//  Quantity   - Number
//  Price      - Number
//  Attributes - Structure - other values of the line
//
// Returns:
//  DocumentTabularSectionRow
//
Function AddLine(Document, Product, Quantity, Price, Attributes = Undefined) Export

	Values = New Structure;
	Values.Insert("LineID",     New UUID);
	Values.Insert("Product",    Product);
	Values.Insert("ProductDescription", Product.Description);
	Values.Insert("UnitSet",    Product.UnitSet);
	Values.Insert("Unit",       Product.UnitSet.DefaultSaleUnit);
	Values.Insert("QtyItem",    Quantity);
	Values.Insert("QtyUnits",   Quantity);
	Values.Insert("QtyUM",      Quantity);
	Values.Insert("PriceUnits", Price);
	Values.Insert("Subtotal",   Quantity * Price);
	Values.Insert("LineTotal",  Quantity * Price);
	If Document.Metadata().Attributes.Find("Location") <> Undefined Then
		Values.Insert("Location", Document.Location);
	EndIf;

	Line = Document.LineItems.Add();
	FillPropertyValues(Line, Values);
	If Attributes <> Undefined Then
		FillPropertyValues(Line, Attributes);
	EndIf;

	SetTotals(Document);

	Return Line;

EndFunction

// Creates and posts a document with one product line.
//
// Parameters:
//  DocumentName   - String
//  DocumentDate   - Date
//  Data           - Structure - see NewAccountingData()
//  Product        - CatalogRef.Products
//  Quantity       - Number
//  Price          - Number
//  Attributes     - Structure - other attribute values of the document
//  LineAttributes - Structure - other values of the line
//
// Returns:
//  DocumentRef
//
Function NewPostedDocument(DocumentName, DocumentDate, Data, Product, Quantity, Price, Attributes = Undefined, LineAttributes = Undefined) Export

	Document = NewDocumentObject(DocumentName, DocumentDate, Data, Attributes);
	AddLine(Document, Product, Quantity, Price, LineAttributes);
	Post(Document);

	Return Document.Ref;

EndFunction

// Adds a taxable service and a sales tax of 10 percent to a sales document and recalculates the totals.
// Only one such line can be added to a document.
//
// Parameters:
//  Document - DocumentObject
//  Data     - Structure - see NewAccountingData() and NewSalesTax()
//  Amount   - Number    - amount without the tax
//
Procedure AddTaxedLine(Document, Data, Amount) Export

	Document.SalesTaxRate    = Data.SalesTaxRate;
	Document.TaxableSubtotal = Amount;
	Document.SalesTax        = Round(Amount / 10, 2);

	TaxLine = Document.SalesTaxAcrossAgencies.Add();
	TaxLine.Agency       = Data.Agency;
	TaxLine.SalesTaxRate = Data.SalesTaxRate;
	TaxLine.Rate         = 10;
	TaxLine.Amount       = Document.SalesTax;

	AddLine(Document, Data.Service, 1, Amount, New Structure("Taxable, TaxableAmount", True, Amount));

EndProcedure

// Adds a document to pay to CashReceipt or InvoicePayment.
//
// Parameters:
//  Payment      - DocumentObject
//  PaidDocument - DocumentRef
//  Amount       - Number
//  Discount     - Number
//
Procedure AddPaidDocument(Payment, PaidDocument, Amount, Discount = 0) Export

	Line = Payment.LineItems.Add();
	Line.Document = PaidDocument;
	Line.Payment  = Amount;
	Line.Discount = Discount;

EndProcedure

// Calculates the totals of a document as the form of the document does:
// Document total = Line items + G/L accounts + Discount + Shipping + Sales tax, the discount is negative.
//
// Parameters:
//  Document - DocumentObject
//
Procedure SetTotals(Document) Export

	Totals = New Structure("Discount, Shipping, SalesTax", 0, 0, 0);
	FillPropertyValues(Totals, Document);
	Totals.Insert("LineSubtotal",  0);
	Totals.Insert("ExpensesTotal", 0);

	TabularSections = Document.Metadata().TabularSections;
	If TabularSections.Find("LineItems") <> Undefined
		And TabularSections.LineItems.Attributes.Find("LineTotal") <> Undefined Then
		Totals.LineSubtotal = Document.LineItems.Total("LineTotal");
	EndIf;
	If TabularSections.Find("Accounts") <> Undefined Then
		Totals.ExpensesTotal = Document.Accounts.Total("Amount");
	EndIf;

	Totals.Insert("Subtotal",      Totals.LineSubtotal + Totals.ExpensesTotal + Totals.Discount);
	Totals.Insert("DocumentTotal", Totals.Subtotal + Totals.Shipping + Totals.SalesTax);

	ExchangeRate = 1;
	If Document.Metadata().Attributes.Find("ExchangeRate") <> Undefined Then
		ExchangeRate = Document.ExchangeRate;
	EndIf;

	AllTotals = New Structure;
	For Each Total In Totals Do
		AllTotals.Insert(Total.Key,        Total.Value);
		AllTotals.Insert(Total.Key + "RC", Round(Total.Value * ExchangeRate, 2));
	EndDo;
	AllTotals.Insert("AcquisitionCost",   Totals.LineSubtotal);
	AllTotals.Insert("AcquisitionCostRC", Round(Totals.LineSubtotal * ExchangeRate, 2));
	FillPropertyValues(Document, AllTotals);

EndProcedure

// Creates a document on the basis of another object the same way the commands of the Generate menu do:
// the form of the new document passes its basis or filling values to the Filling handler of the document.
// The date is set again after the filling, because some handlers replace it with the current date.
//
// Parameters:
//  DocumentName - String
//  FillingData  - AnyRef, Structure - a basis or filling values
//  DocumentDate - Date
//
// Returns:
//  DocumentObject - not written
//
Function NewFilledDocument(DocumentName, FillingData, DocumentDate) Export

	Document = Documents[DocumentName].CreateDocument();
	Document.Date = DocumentDate;

	GetUserMessages(True);
	Document.Fill(FillingData);
	Messages = UserMessagesText();
	If Not IsBlankString(Messages) Then
		Raise StrTemplate("%1 is not filled: %2", DocumentName, Messages);
	EndIf;

	SetDateAndNumber(Document, DocumentDate);

	Return Document;

EndFunction

// Sets the date and, if it is empty, a unique number of a new document.
//
// Parameters:
//  Document     - DocumentObject
//  DocumentDate - Date
//
Procedure SetDateAndNumber(Document, DocumentDate) Export

	Document.Date = DocumentDate;
	If Not ValueIsFilled(Document.Number) Then
		Document.Number = UniqueNumber(Document.Metadata().NumberLength);
	EndIf;

EndProcedure

// Checks the filling of a document and posts it. Raises an exception with the messages
// for the user if the document is not posted.
//
// Parameters:
//  Document - DocumentObject
//
Procedure Post(Document) Export

	Message = PostingError(Document);
	If Not IsBlankString(Message) Then
		Raise StrTemplate("%1 is not posted: %2", Document.Metadata().Name, Message);
	EndIf;

EndProcedure

// Tries to post a document. If the document is not posted, the database cannot be used until the end of the test.
//
// Parameters:
//  Document - DocumentObject
//
// Returns:
//  String - messages that were shown to the user and the error text, an empty string if the document is posted
//
Function PostingError(Document) Export

	GetUserMessages(True);

	If Not Document.CheckFilling() Then
		Return "Filling check failed. " + UserMessagesText();
	EndIf;

	Return WritingError(Document, DocumentWriteMode.Posting);

EndFunction

// Clears the posting of a document. Raises an exception if it fails.
//
// Parameters:
//  Ref - DocumentRef
//
Procedure Unpost(Ref) Export

	Message = UnpostingError(Ref);
	If Not IsBlankString(Message) Then
		Raise StrTemplate("Posting of %1 is not cleared: %2", Ref.Metadata().Name, Message);
	EndIf;

EndProcedure

// Tries to clear the posting of a document. If it fails, the database cannot be used until the end of the test.
//
// Parameters:
//  Ref - DocumentRef
//
// Returns:
//  String - error text, an empty string if the posting is cleared
//
Function UnpostingError(Ref) Export

	GetUserMessages(True);

	Return WritingError(Ref.GetObject(), DocumentWriteMode.UndoPosting);

EndFunction

#EndRegion

#Region Sources

// Creates and posts a document with one line of Data.Item and adds it to Data, so that the expected texts can name it:
// Data[Name] is the document and Data[Name + "Line"] is the ID of its line, for example Data.Order and Data.OrderLine.
//
// Parameters:
//  Data           - Structure - see NewAccountingData()
//  Name           - String
//  DocumentName   - String
//  DocumentDate   - Date
//  Quantity       - Number
//  Price          - Number
//  Attributes     - Structure - other attribute values of the document
//  LineAttributes - Structure - other values of the line, see also OrderLink()
//
Procedure AddPostedDocument(Data, Name, DocumentName, DocumentDate, Quantity, Price, Attributes = Undefined, LineAttributes = Undefined) Export

	AddSource(Data, Name, NewPostedDocument(DocumentName, DocumentDate, Data, Data.Item, Quantity, Price, Attributes, LineAttributes));

EndProcedure

// Writes a document with one line of Data.Item without posting and adds it to Data, see AddPostedDocument().
//
// Parameters:
//  Data         - Structure - see NewAccountingData()
//  Name         - String
//  DocumentName - String
//  DocumentDate - Date
//  Quantity     - Number
//  Price        - Number
//  Attributes   - Structure - other attribute values of the document
//
Procedure AddDraft(Data, Name, DocumentName, DocumentDate, Quantity, Price, Attributes = Undefined) Export

	Document = NewDocumentObject(DocumentName, DocumentDate, Data, Attributes);
	AddLine(Document, Data.Item, Quantity, Price);

	Message = WritingError(Document, DocumentWriteMode.Write);
	If Not IsBlankString(Message) Then
		Raise StrTemplate("%1 is not written: %2", DocumentName, Message);
	EndIf;

	AddSource(Data, Name, Document.Ref);

EndProcedure

// Returns the line attributes that link a line of a shipment, a receipt, an invoice or a bill to a line of an order.
//
// Parameters:
//  Data  - Structure - see NewAccountingData()
//  Name  - String    - name of the order in Data
//  Price - Number    - price of the order, it is necessary for purchases
//
// Returns:
//  Structure - attributes of a line for AddLine() and AddPostedDocument()
//
Function OrderLink(Data, Name, Price = Undefined) Export

	Link = New Structure("Order, OrderLineID", Data[Name], Data[Name + "Line"]);
	If Price <> Undefined Then
		Link.Insert("OrderPriceUnits", Price);
	EndIf;

	Return Link;

EndFunction

// Posts a sales order for 4 items by 20 that a vendor must deliver to the customer: Data.Order.
//
// Parameters:
//  Data - Structure - see NewAccountingData()
//
Procedure AddDropshipOrder(Data) Export

	AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20, ,
		New Structure("Dropship, PlannedDropshipVendor", True, Data.Vendor));

EndProcedure

// Posts a dropship sales order for 4 items by 20 and a purchase order to the vendor by 5:
// Data.Order and Data.PurchaseOrder.
//
// Parameters:
//  Data - Structure - see NewAccountingData()
//
Procedure AddDropshipPurchaseOrder(Data) Export

	AddDropshipOrder(Data);

	Attributes = DropshipAttributes(Data);
	Attributes.Insert("BaseDocument", Data.Order);
	Attributes.Insert("UseIR",        True);
	AddPostedDocument(Data, "PurchaseOrder", "PurchaseOrder", '20240106', 4, 5, Attributes,
		New Structure("SalesOrder, SalesOrderLineID", Data.Order, Data.OrderLine));

EndProcedure

// Posts dropship orders and a delivery of all 4 items: Data.Order, Data.PurchaseOrder and Data.Delivery.
//
// Parameters:
//  Data - Structure - see NewAccountingData()
//
Procedure AddDropshipDelivery(Data) Export

	AddDropshipPurchaseOrder(Data);

	Attributes = DropshipAttributes(Data);
	Attributes.Insert("SalesOrder",     Data.Order);
	Attributes.Insert("Vendor",         Data.Vendor);
	Attributes.Insert("VendorShipFrom", Data.VendorAddress);
	AddPostedDocument(Data, "Delivery", "DropshipDelivery", '20240107', 4, 5, Attributes,
		New Structure("PurchaseOrder, PurchaseOrderLineID, SalesOrderLineID", Data.PurchaseOrder, Data.PurchaseOrderLine, Data.OrderLine));

EndProcedure

// Posts a payment and adds it to Data.
//
// Parameters:
//  Data         - Structure - see NewAccountingData()
//  Name         - String
//  DocumentName - String    - CashReceipt or InvoicePayment
//  PaidDocument - DocumentRef, Undefined - if not set, the payment stays unapplied
//  Amount       - Number
//
Procedure AddPayment(Data, Name, DocumentName, PaidDocument, Amount) Export

	Payment = NewDocumentObject(DocumentName, '20240107', Data);
	Payment.CashPayment   = Amount;
	Payment.OperationType = Enums.ReceiptPaymentOperationTypes.Payment;
	If PaidDocument <> Undefined Then
		AddPaidDocument(Payment, PaidDocument, Amount);
	EndIf;
	Post(Payment);

	AddSource(Data, Name, Payment.Ref);

EndProcedure

// Posts a prepayment for an order and adds it to Data. Turns on prepayments in the settings.
//
// Parameters:
//  Data      - Structure - see NewAccountingData()
//  Name      - String
//  OrderName - String    - name of a sales or purchase order in Data
//  Amount    - Number
//
Procedure AddPrepayment(Data, Name, OrderName, Amount) Export

	Attributes = New Structure("OperationType, CashPayment", Enums.ReceiptPaymentOperationTypes.Prepayment, Amount);

	If TypeOf(Data[OrderName]) = Type("DocumentRef.SalesOrder") Then
		WriteConstant("UseSOPrepayment", True);
		DocumentName = "CashReceipt";
		Attributes.Insert("SalesOrder", Data[OrderName]);
		Attributes.Insert("ARAccount",  Data.CustomerPrepayments);
	Else
		WriteConstant("UsePOPrepayment", True);
		DocumentName = "InvoicePayment";
		Attributes.Insert("PurchaseOrder", Data[OrderName]);
	EndIf;

	Prepayment = NewDocumentObject(DocumentName, '20240107', Data, Attributes);
	Post(Prepayment);

	AddSource(Data, Name, Prepayment.Ref);

EndProcedure

#EndRegion

#Region Records

// Returns the values of document attributes as a text.
//
// Parameters:
//  Document   - DocumentObject, DocumentRef
//  Attributes - String    - comma-separated names
//  Data       - Structure - see NewAccountingData()
//
// Returns:
//  String - values are separated with a space, for example "Customer Order 80"
//
Function AttributeValues(Document, Attributes, Data) Export

	Values = New Array;
	For Each AttributeName In FieldNames(Attributes) Do
		Values.Add(Presentation(Document[AttributeName], Data, Document));
	EndDo;

	Return StrConcat(Values, " ");

EndFunction

// Returns the rows of a tabular section as a text.
//
// Parameters:
//  Document       - DocumentObject, DocumentRef
//  TabularSection - String
//  Columns        - String    - comma-separated names
//  Data           - Structure - see NewAccountingData()
//
// Returns:
//  String - rows are in the order of the document and are separated with a semicolon, for example "Item 4 20; Service 1 30"
//
Function Lines(Document, TabularSection, Columns, Data) Export

	Rows = New Array;
	For Each Line In Document[TabularSection] Do
		Values = New Array;
		For Each ColumnName In FieldNames(Columns) Do
			Values.Add(Presentation(Line[ColumnName], Data, Document));
		EndDo;
		Rows.Add(StrConcat(Values, " "));
	EndDo;

	Return StrConcat(Rows, "; ");

EndFunction

// Returns the transaction of a document in the GeneralJournal register as a text.
// Amounts are in the default currency and summed up by accounts.
//
// Parameters:
//  Recorder - DocumentRef
//  Data     - Structure - see NewAccountingData()
//
// Returns:
//  String - for example "Dr AccountsReceivable 100; Cr Income 100"
//
Function Transactions(Recorder, Data) Export

	Return Records(Recorder, "AccountingRegister.GeneralJournal", "RecordType, Account", "AmountRC", Data);

EndFunction

// Returns the records of a document in the InventoryJournal register as a text: quantity and amount.
// Products with the weighted average cost have the quantity by locations and the amount without a location.
//
// Parameters:
//  Recorder - DocumentRef
//  Data     - Structure - see NewAccountingData()
//
// Returns:
//  String - for example "Expense Item - 0 20; Expense Item Location 4 0"
//
Function StockMovements(Recorder, Data) Export

	Return Records(Recorder, "InventoryJournal", "RecordType, Product, Location", "Quantity, Amount", Data);

EndFunction

// Returns the statuses set by a document in the BackorderingStatuses register as a text.
//
// Parameters:
//  Recorder - DocumentRef
//  Data     - Structure - see NewAccountingData()
//
// Returns:
//  String - for example "Order Partially Shipped; ThisDocument Not Yet Invoiced"
//
Function Statuses(Recorder, Data) Export

	Return Records(Recorder, "InformationRegister.BackorderingStatuses", "Document, Status", "", Data);

EndFunction

// Returns the records of a document in a register as a text.
//
// Parameters:
//  Recorder     - DocumentRef
//  RegisterName - String    - full name, the prefix AccumulationRegister may be omitted
//  Dimensions   - String    - comma-separated fields to group by
//  Resources    - String    - comma-separated fields to sum up, records with zero totals are skipped
//  Data         - Structure - see NewAccountingData()
//
// Returns:
//  String - rows are separated with a semicolon, fields with a space
//
Function Records(Recorder, RegisterName, Dimensions, Resources, Data) Export

	FullName = ?(StrFind(RegisterName, ".") = 0, "AccumulationRegister." + RegisterName, RegisterName);

	Query = New Query("SELECT * FROM " + FullName + " AS Records WHERE Records.Recorder = &Recorder AND Records.Active");
	Query.SetParameter("Recorder", Recorder);
	Table = Query.Execute().Unload();

	DimensionNames = FieldNames(Dimensions);
	ResourceNames  = FieldNames(Resources);

	Rows = New Map;
	For Each Record In Table Do

		Fields = New Array;
		For Each DimensionName In DimensionNames Do
			Fields.Add(Presentation(Record[DimensionName], Data, Recorder));
		EndDo;
		RowKey = StrConcat(Fields, " ");

		Totals = Rows.Get(RowKey);
		If Totals = Undefined Then
			Totals = New Array;
			For Each ResourceName In ResourceNames Do
				Totals.Add(0);
			EndDo;
			Rows.Insert(RowKey, Totals);
		EndIf;
		For Index = 0 To Totals.UBound() Do
			Value = Record[ResourceNames[Index]];
			Totals[Index] = Totals[Index] + ?(TypeOf(Value) = Type("Number"), Value, 0);
		EndDo;

	EndDo;

	Return RowsText(Rows);

EndFunction

// Returns the records of a document in all its registers as a text.
//
// Parameters:
//  Recorder - DocumentRef
//  Data     - Structure - see NewAccountingData()
//
// Returns:
//  String - one line for each register with records
//
Function AllRecords(Recorder, Data) Export

	Lines = New Array;
	For Each Register In Recorder.Metadata().RegisterRecords Do

		Dimensions = New Array;
		Resources  = New Array;
		FullName   = Register.FullName();

		If StrStartsWith(FullName, "AccumulationRegister.") And Register.RegisterType = Metadata.ObjectProperties.AccumulationRegisterType.Balance
			Or StrStartsWith(FullName, "AccountingRegister.") Then
			Dimensions.Add("RecordType");
		EndIf;
		If StrStartsWith(FullName, "AccountingRegister.") Then
			Dimensions.Add("Account");
		EndIf;
		For Each Dimension In Register.Dimensions Do
			Dimensions.Add(Dimension.Name);
		EndDo;
		For Each Resource In Register.Resources Do
			If Resource.Type.ContainsType(Type("Number")) Then
				Resources.Add(Resource.Name);
			Else
				Dimensions.Add(Resource.Name);
			EndIf;
		EndDo;

		Text = Records(Recorder, FullName, StrConcat(Dimensions, ","), StrConcat(Resources, ","), Data);
		If Not IsBlankString(Text) Then
			Lines.Add(Register.Name + ": " + Text);
		EndIf;

	EndDo;

	Return StrConcat(Lines, Chars.LF);

EndFunction

#EndRegion

#Region Checks

// Checks that clearing the posting removes the register records of a document
// and that posting it again makes the same records.
//
// Parameters:
//  Recorder              - DocumentRef
//  Data                  - Structure - see NewAccountingData()
//  ExpectedAfterClearing - String - records that must stay, see AllRecords(). A document that changes
//                                   the status of an order returns the previous status to the order.
//
Procedure CheckUnpostingAndReposting(Recorder, Data, ExpectedAfterClearing = "") Export

	RecordsBefore = AllRecords(Recorder, Data);
	YAxUnit.ExpectThat(RecordsBefore, "Records of the posted document").Filled();

	Unpost(Recorder);
	YAxUnit.ExpectThat(AllRecords(Recorder, Data), "Records after the posting is cleared").Equal(ExpectedAfterClearing);

	Post(Recorder.GetObject());
	YAxUnit.ExpectThat(AllRecords(Recorder, Data), "Records after the second posting").Equal(RecordsBefore);

EndProcedure

// Checks that posting a posted document again does not change its register records.
//
// Parameters:
//  Recorder - DocumentRef
//  Data     - Structure - see NewAccountingData()
//
Procedure CheckReposting(Recorder, Data) Export

	RecordsBefore = AllRecords(Recorder, Data);
	YAxUnit.ExpectThat(RecordsBefore, "Records of the posted document").Filled();

	Post(Recorder.GetObject());
	YAxUnit.ExpectThat(AllRecords(Recorder, Data), "Records after reposting").Equal(RecordsBefore);

EndProcedure

// Checks that a document cannot be posted and that the message for the user has the expected text.
// Nothing can be done with the database after this check, so it must be the last one in a test.
// YAxUnit assertions also do not work after it, so the procedure raises an exception itself.
//
// Parameters:
//  Document     - DocumentObject
//  ExpectedText - String - a part of the message
//
Procedure CheckPostingIsRefused(Document, ExpectedText) Export

	CheckRefusal(PostingError(Document), ExpectedText);

EndProcedure

// Checks that the posting of a document cannot be cleared. See the notes to CheckPostingIsRefused().
//
// Parameters:
//  Ref          - DocumentRef
//  ExpectedText - String - a part of the message
//
Procedure CheckUnpostingIsRefused(Ref, ExpectedText) Export

	CheckRefusal(UnpostingError(Ref), ExpectedText);

EndProcedure

// Checks that a document cannot be created on the basis of an object: the user gets a message
// and the document stays without lines.
//
// Parameters:
//  DocumentName - String
//  FillingData  - AnyRef, Structure - a basis or filling values
//  ExpectedText - String - a part of the message
//
Procedure CheckFillingIsRefused(DocumentName, FillingData, ExpectedText) Export

	Document = Documents[DocumentName].CreateDocument();
	Document.Date = '20240131';

	GetUserMessages(True);
	ErrorText = "";
	Try
		Document.Fill(FillingData);
	Except
		ErrorText = BriefErrorDescription(ErrorInfo());
	EndTry;

	YAxUnit.ExpectThat(UserMessagesText() + ErrorText, "Message for the user").Contains(ExpectedText);
	YAxUnit.ExpectThat(Document.LineItems.Count(), "Number of lines").Equal(0);

EndProcedure

// Returns the text about the lack of an item at the test location, as posting shows it to the user.
// The quantity has as many decimals as the infobase settings say ("Quantity field decimals").
//
// Parameters:
//  Quantity - Number - how much is missing
//
// Returns:
//  String - a part of the message for CheckPostingIsRefused() and CheckUnpostingIsRefused()
//
Function InsufficientBalanceText(Quantity) Export

	Return StrTemplate("insufficient balance of %1 at the Test location",
		Format(Quantity, GeneralFunctionsReusable.DefaultQuantityFormat()));

EndFunction

// Checks that the analytical register has the same amounts by accounts as the general journal.
//
// Parameters:
//  Recorder - DocumentRef
//  Data     - Structure - see NewAccountingData()
//
Procedure CheckAnalyticsMatchJournal(Recorder, Data) Export

	Analytics = Records(Recorder, "GeneralJournalAnalyticsDimensions", "RecordType, Account", "AmountRC", Data);

	Debits  = New Array;
	Credits = New Array;
	For Each Record In StrSplit(Analytics, ";", False) Do
		Record = TrimL(Record);
		If StrStartsWith(Record, "Receipt ") Then
			Debits.Add("Dr " + Mid(Record, StrLen("Receipt ") + 1));
		Else
			Credits.Add("Cr " + Mid(Record, StrLen("Expense ") + 1));
		EndIf;
	EndDo;
	For Each Record In Credits Do
		Debits.Add(Record);
	EndDo;

	YAxUnit.ExpectThat(StrConcat(Debits, "; "), "GeneralJournalAnalyticsDimensions").Equal(Transactions(Recorder, Data));

EndProcedure

#EndRegion

#EndRegion

#Region Private

#Region Data

Procedure SetSettings(Data)

	Settings = New Structure;
	Settings.Insert("DefaultCurrency",                     Data.Currency);
	Settings.Insert("SubStatus",                           "active"); // Writing is not blocked by the end of the trial.
	Settings.Insert("ReportingMethod",                     Enums.ReportingMethod.AccrualOnly);
	Settings.Insert("ModifiedCashAvailability",            False);
	Settings.Insert("CashBasisAccountingMethod",           Enums.CashBasisAccountingMethod.CashWithoutInventory);
	Settings.Insert("CashBasisPreviousAccountingMethod",   Enums.CashBasisAccountingMethod.EmptyRef());
	Settings.Insert("CashBasisAccountMappingCompleted",    False); // The test accounts have no cash basis equivalents.
	Settings.Insert("EnableNegativeInventoryTransactions", False);
	Settings.Insert("OverReceiving",                       False);
	Settings.Insert("UsePOPrepayment",                     False);
	Settings.Insert("UseSOPrepayment",                     False);

	// Default values for new documents.
	Settings.Insert("DefaultPaymentTerm",           Catalogs.PaymentTerms.EmptyRef());
	Settings.Insert("DefaultSalesTaxAddress",       Enums.SalesTaxAddresses.Shipping);
	Settings.Insert("SalesTaxDefault",              Catalogs.SalesTaxRates.EmptyRef());
	Settings.Insert("ApplyCreditDefault",           Enums.CreditApplyingMethods.NotApply);
	Settings.Insert("CopyDropshipPrintOptionsSO_PO", False);

	// Addresses of external services.
	Settings.Insert("zoho_auth_token",        "");
	Settings.Insert("sales_orders_webhook",   "");
	Settings.Insert("sales_invoices_webhook", "");
	Settings.Insert("cash_sales_webhook",     "");
	Settings.Insert("cash_receipts_webhook",  "");

	For Each Setting In Settings Do
		WriteConstant(Setting.Key, Setting.Value);
	EndDo;

EndProcedure

Procedure AddAccounts(Data)

	AddAccount(Data, "Bank",                "Bank",                 "BankAccount");
	AddAccount(Data, "SecondBank",          "Bank");
	AddAccount(Data, "Undeposited",         "OtherCurrentAsset",     "UndepositedFundsAccount");
	AddAccount(Data, "AccountsReceivable",  "AccountsReceivable");
	AddAccount(Data, "AccountsPayable",     "AccountsPayable");
	AddAccount(Data, "CustomerPrepayments", "AccountsReceivable");
	AddAccount(Data, "VendorPrepayments",   "AccountsPayable");
	AddAccount(Data, "Inventory",           "Inventory",             "InventoryAccount");
	AddAccount(Data, "ShippedNotInvoiced",  "OtherCurrentAsset",     "InventoryShippedNotYetInvoiced");
	AddAccount(Data, "ReceivedNotBilled",   "OtherCurrentLiability", "InventoryReceivedNotYetBilled");
	AddAccount(Data, "ReceivedNotPaid",     "OtherCurrentLiability", "InventoryReceivedNotYetPaid");
	AddAccount(Data, "PaidNotReceived",     "OtherCurrentAsset",     "InventoryPaidNotYetReceived");
	AddAccount(Data, "DropshipClearing",    "OtherCurrentLiability", "DropshipClearingAccount");
	AddAccount(Data, "TaxPayable",          "OtherCurrentLiability", "TaxPayableAccount");
	AddAccount(Data, "Equity",              "Equity",                "RetainedEarningsAccount");
	AddAccount(Data, "Income",              "Income",                "IncomeAccount");
	AddAccount(Data, "ShippingIncome",      "Income",                "ShippingIncomeAccount");
	AddAccount(Data, "Discounts",           "Income",                "DiscountsAccount");
	AddAccount(Data, "SalesReturns",        "Income",                "DefaultSalesReturnAndRefundsAccount");
	AddAccount(Data, "OtherIncome",         "OtherIncome",           "MiscellaneousIncomeAccount");
	AddAccount(Data, "CostOfSales",         "CostOfSales",           "COGSAccount");
	AddAccount(Data, "PurchaseVariance",    "CostOfSales",           "PurchaseVarianceAccount");
	AddAccount(Data, "PurchaseReturns",     "CostOfSales",           "DefaultPurchaseReturnAndRefundsAccount");
	AddAccount(Data, "LandedCost",          "CostOfSales",           "DefaultLandedCostAccount");
	AddAccount(Data, "Expense",             "Expense",               "ExpenseAccount");
	AddAccount(Data, "ShippingExpense",     "Expense",               "ShippingExpenseAccount");
	AddAccount(Data, "DiscountsReceived",   "Expense",               "DiscountsReceived");
	AddAccount(Data, "Waste",               "Expense",               "WasteAccount");
	AddAccount(Data, "DisassemblyExpense",  "Expense",               "DisassemblyExpenseAccount");
	AddAccount(Data, "ConsignmentFees",     "Expense",               "DefaultConsignmentFeesAccount");
	AddAccount(Data, "ExchangeLoss",        "Expense",               "ExchangeLoss");
	AddAccount(Data, "AskCPA",              "Expense",               "AskCPAAccount");

EndProcedure

Procedure AddAccount(Data, Name, AccountTypeName, ConstantName = "")

	Attributes    = New Structure("Description", "Test " + Name);
	ExtDimensions = "";
	If AccountTypeName = "Bank" Then
		Attributes.Insert("Currency", Data.Currency);
	ElsIf AccountTypeName = "AccountsReceivable" Or AccountTypeName = "AccountsPayable" Then
		Attributes.Insert("Currency", Data.Currency);
		ExtDimensions = "Company,Document";
	EndIf;

	Account = CBK_TestData.NewAccount(AccountTypeName, Attributes, ExtDimensions);
	Data.Insert(Name, Account);

	If Not IsBlankString(ConstantName) Then
		WriteConstant(ConstantName, Account);
	EndIf;

EndProcedure

// A document that is created on the basis of another one takes these accounts if the source has no account.
Procedure SetCurrencyAccounts(Data)

	Currency = Data.Currency.GetObject();
	Currency.DefaultARAccount    = Data.AccountsReceivable;
	Currency.DefaultAPAccount    = Data.AccountsPayable;
	Currency.DefaultPrepaymentAR = Data.CustomerPrepayments;
	Currency.DefaultPrepaymentAP = Data.VendorPrepayments;
	Currency.DataExchange.Load   = True;
	Currency.Write();

EndProcedure

// The properties tell whether a document can be created from an order in this status.
// They are filled by an update handler, so they can be empty in a new infobase.
Procedure SetStatusProperties()

	If Not ValueIsFilled(Catalogs.BackorderingSalesOrderStatuses.Open.Type) Then
		Backordering.FillBackorderingStatusesPictureIDsAndType();
	EndIf;

EndProcedure

Procedure AddCompanies(Data)

	Terms = CBK_TestData.NewCatalogItem("PaymentTerms", "Test terms", New Structure("Days", 30));
	Data.Insert("Terms", Terms);

	Data.Insert("Location",       CBK_TestData.NewCatalogItem("Locations", "Test location"));
	Data.Insert("SecondLocation", CBK_TestData.NewCatalogItem("Locations", "Second test location"));

	For Each Name In StrSplit("Customer,Vendor", ",") Do

		Attributes = New Structure;
		Attributes.Insert("FullName",        "Test " + Name);
		Attributes.Insert("DefaultCurrency", Data.Currency);
		Attributes.Insert("Terms",           Terms);
		Attributes.Insert("ARAccount",       Data.AccountsReceivable);
		Attributes.Insert("APAccount",       Data.AccountsPayable);
		Attributes.Insert("Customer",        Name = "Customer");
		Attributes.Insert("Vendor",          Name = "Vendor");
		Company = CBK_TestData.NewCatalogItem("Companies", "Test " + Name, Attributes);

		AddressAttributes = New Structure;
		AddressAttributes.Insert("Owner",           Company);
		AddressAttributes.Insert("DefaultBilling",  True);
		AddressAttributes.Insert("DefaultShipping", True);
		AddressAttributes.Insert("DefaultRemitTo",  True);

		Data.Insert(Name, Company);
		Data.Insert(Name + "Address", CBK_TestData.NewCatalogItem("Addresses", "Primary", AddressAttributes));

	EndDo;

EndProcedure

Procedure AddProducts(Data)

	UnitSet = CBK_TestData.NewCatalogItem("UnitSets", "Test units");
	Unit    = CBK_TestData.NewCatalogItem("Units", "Each", New Structure("Owner, BaseUnit, Factor", UnitSet, True, 1));
	Box     = CBK_TestData.NewCatalogItem("Units", "Box",  New Structure("Owner, BaseUnit, Factor", UnitSet, False, 10));

	UnitSetObject = UnitSet.GetObject();
	UnitSetObject.DefaultPurchaseUnit = Unit;
	UnitSetObject.DefaultSaleUnit     = Unit;
	UnitSetObject.DefaultReportUnit   = Unit;
	UnitSetObject.DataExchange.Load   = True;
	UnitSetObject.Write();

	Data.Insert("UnitSet", UnitSet);
	Data.Insert("Unit",    Unit);
	Data.Insert("Box",     Box);

	NewProduct(Data, "Item");
	NewProduct(Data, "SecondItem");
	NewProduct(Data, "Service", New Structure("Type, InventoryOrExpenseAccount, CostingMethod",
		Enums.InventoryTypes.NonInventory, Data.Expense, Enums.InventoryCosting.EmptyRef()));

EndProcedure

Procedure WriteConstant(ConstantName, Value)

	ValueManager = Constants[ConstantName].CreateValueManager();
	ValueManager.Value = Value;
	ValueManager.DataExchange.Load = True;
	ValueManager.Write();

EndProcedure

Procedure AddProperties(Target, Source)

	If Source = Undefined Then
		Return;
	EndIf;

	For Each Property In Source Do
		Target.Insert(Property.Key, Property.Value);
	EndDo;

EndProcedure

#EndRegion

#Region Documents

Function IsPurchaseDocument(DocumentName)

	PurchaseDocuments = StrSplit("PurchaseOrder,ItemReceipt,PurchaseInvoice,PurchaseReturn,InvoicePayment,Check", ",");

	Return PurchaseDocuments.Find(DocumentName) <> Undefined;

EndFunction

Function DropshipAttributes(Data)

	Return New Structure("Dropship, DropshipCompany, DropshipShipTo", True, Data.Customer, Data.CustomerAddress);

EndFunction

Procedure AddSource(Data, Name, Ref)

	Data.Insert(Name, Ref);

	TabularSection = Ref.Metadata().TabularSections.Find("LineItems");
	If TabularSection <> Undefined And TabularSection.Attributes.Find("LineID") <> Undefined Then
		Data.Insert(Name + "Line", Ref.LineItems[0].LineID);
	EndIf;

EndProcedure

// Only digits: the number of a payment by check must be a number.
Function UniqueNumber(Length)

	Generator = New RandomNumberGenerator;
	Number    = "9";
	For Index = 2 To Min(Length, 9) Do
		Number = Number + Generator.RandomNumber(0, 9);
	EndDo;

	Return Number;

EndFunction

Function WritingError(Document, WriteMode)

	Document.AdditionalProperties.Insert("DoNotSendWebhook", True);
	Document.AdditionalProperties.Insert("PermitWrite", True);

	Try
		Document.Write(WriteMode);
		Return "";
	Except
		Return UserMessagesText() + BriefErrorDescription(ErrorInfo());
	EndTry;

EndFunction

Function UserMessagesText()

	Text = "";
	For Each Message In GetUserMessages(True) Do
		Text = Text + Message.Text + Chars.LF;
	EndDo;

	Return Text;

EndFunction

#EndRegion

#Region Checks

Procedure CheckRefusal(Message, ExpectedText)

	If IsBlankString(Message) Then
		Raise StrTemplate("The document is written, but it must be refused with the text ""%1""", ExpectedText);
	ElsIf StrFind(Message, ExpectedText) = 0 Then
		Raise StrTemplate("The document is refused, but the message has no text ""%1"": %2", ExpectedText, Message);
	EndIf;

EndProcedure

#EndRegion

#Region Records

Function FieldNames(Fields)

	Names = New Array;
	For Each Name In StrSplit(Fields, ",", False) Do
		Names.Add(TrimAll(Name));
	EndDo;

	Return Names;

EndFunction

Function Presentation(Value, Data, Recorder)

	If Value = AccountingRecordType.Debit Then
		Return "Dr";
	ElsIf Value = AccountingRecordType.Credit Then
		Return "Cr";
	ElsIf Value = Recorder Then
		Return "ThisDocument";
	ElsIf Value = Null Or Not ValueIsFilled(Value) Then
		Return "-";
	ElsIf TypeOf(Value) = Type("Number") Then
		Return Format(Value, "NDS=.; NG=0");
	ElsIf TypeOf(Value) = Type("Date") Then
		Return Format(Value, "DF=yyyy-MM-dd");
	EndIf;

	For Each NamedValue In Data Do
		If NamedValue.Value = Value Then
			Return NamedValue.Key;
		EndIf;
	EndDo;

	Return TrimAll(Value);

EndFunction

Function RowsText(Rows)

	SortedRows = New ValueList;
	For Each KeyAndTotals In Rows Do

		HasAmounts = KeyAndTotals.Value.Count() = 0;
		Text       = KeyAndTotals.Key;
		For Each Total In KeyAndTotals.Value Do
			HasAmounts = HasAmounts Or Total <> 0;
			Text       = Text + " " + Format(Total, "NZ=0; NDS=.; NG=0");
		EndDo;

		If HasAmounts Then
			// Debits go first.
			SortedRows.Add(?(StrStartsWith(Text, "Dr "), "0", "1") + Text, Text);
		EndIf;

	EndDo;
	SortedRows.SortByValue();

	Texts = New Array;
	For Each SortedRow In SortedRows Do
		Texts.Add(SortedRow.Presentation);
	EndDo;

	Return StrConcat(Texts, "; ");

EndFunction

#EndRegion

#EndRegion
