//////////////////////////////////////////////////////////////////////////////// 
// PROCEDURES AND FUNCTIONS
//

// Calculates the total for all goods in the document
Function GoodsTotalInDocument()
	GoodsTotal = 0;
	For Each GoodsRow In Products Do
		GoodsTotal = GoodsTotal + GoodsRow.Quantity * GoodsRow.Price;
	EndDo;
	Return GoodsTotal;
EndFunction

// Generates the printable form of the document
// 
// Parameters: 
//  None. 
// 
// Returns: 
//  SpreadsheetDocument - the generated spreadsheet document.
Procedure PrintForm(SpreadsheetDocument) Export

	Template = Documents.GoodsIssue.GetTemplate("PrintTemplate");

	// Title
	Area = Template.GetArea("Заголовок");
	SpreadsheetDocument.Put(Area);

	// Header
	Header = Template.GetArea("Шапка");
	Header.Parameters.Fill(ThisObject);
	Header.Parameters.СуммаПоТоварам = GoodsTotalInDocument();
	SpreadsheetDocument.Put(Header);

	// Products
	Area = Template.GetArea("ТоварыШапка");
	SpreadsheetDocument.Put(Area);
	GoodsArea = Template.GetArea("Товары");

	For Each GoodsRow In Products Do

		GoodsArea.Parameters.Fill(GoodsRow);
		SpreadsheetDocument.Put(GoodsArea);

	EndDo;
	
EndProcedure

// Recalculates the row totals of the document
// 
// Parameters: 
//  None. 
// 
// Returns: 
//  SpreadsheetDocument - the generated spreadsheet document.
Procedure Recalculate() Export

	For Each GoodsRow In Products Do

		GoodsRow.Amount = GoodsRow.Quantity * GoodsRow.Price;

	EndDo;

EndProcedure

////////////////////////////////////////////////////////////////////////////////
// OBJECT EVENT HANDLERS

Procedure Posting(Cancel, Mode)

	// Generating register records for the Inventory and Sales accumulation registers.
	RegisterRecords.Inventory.Write = True;
	RegisterRecords.Sales.Write = True;
	If Mode = DocumentPostingMode.Online Then
		RegisterRecords.Inventory.LockForEdit = True;
	EndIf;	

	// Build a query to get information about the services
	Query = New Query("SELECT
					  |    GoodsInDocument.LineNumber AS LineNumber
					  |FROM
					  |    Document.GoodsIssue.Products AS GoodsInDocument
					  |WHERE
					  |    GoodsInDocument.Ref = &Ref
					  |    AND GoodsInDocument.Product.ProductType = VALUE(Enum.ProductTypes.Service)");

	Query.SetParameter("Ref", Ref);
	ServicesResult = Query.Execute().Unload();
	ServicesResult.Indexes.Add("LineNumber");

	For Each GoodsRow In Products Do

		FoundRow = ServicesResult.Find(GoodsRow.LineNumber, "LineNumber");
		If FoundRow = Undefined Then
			
			// Not a service
			Record = RegisterRecords.Inventory.Add();
			Record.RecordType = AccumulationRecordType.Expense;
			Record.Period = Date;
			Record.Product = GoodsRow.Product;
			Record.Warehouse = Warehouse;
			Record.Quantity = GoodsRow.Quantity;

		EndIf;

		Record = RegisterRecords.Sales.Add();
		Record.Period = Date;
		Record.Product = GoodsRow.Product;
		Record.Customer = Customer;
		Record.Quantity = GoodsRow.Quantity;
		Record.Amount = GoodsRow.Amount;

	EndDo;

	// Generating the record for the Settlements accumulation register.
	RegisterRecords.Settlements.Write = True;
	Record = RegisterRecords.Settlements.Add();
	Record.RecordType = AccumulationRecordType.Expense;
	Record.Period = Date;
	Record.Counterparty = Customer;
	Record.Currency = Currency;

	If Currency.IsEmpty() Then
		Record.Amount = Products.Total("Amount");
	Else

		Rate = InformationRegisters.CurrencyRates.GetLast(Date, New Structure("Currency", Currency)).Rate;

		If Rate = 0 Then
			Record.Amount = Products.Total("Amount");
		Else
			Record.Amount = Products.Total("Amount") / Rate;
		EndIf;

	EndIf;

	//Write the register records
	RegisterRecords.Write();
	
	If Not CheckStockBalances() Then
		Cancel = True;
	EndIf;
	
EndProcedure

Procedure FillCheckProcessing(Cancel, AttributesToCheck)

	//Remove the currency from the list of attributes to check if currency accounting
	//is not enabled for the organization
	If Not GetFunctionalOption("CurrencyAccounting", New Structure("Organization", Organization)) Then
		AttributesToCheck.Delete(AttributesToCheck.Find("Currency"));
	EndIf;	
	
	
	// Check that the "Customer" field is filled
	If Customer.IsEmpty() Then

		// If the Customer field is not filled, notify the user
		UserMsg = New UserMessage();
		UserMsg.Text = "The customer the invoice is issued for is not specified!";
		UserMsg.Field = "Customer";
		UserMsg.SetData(ThisObject);

		UserMsg.Message();

		// Tell the platform that we have handled the filling check of the "Customer" field ourselves
		AttributesToCheck.Delete(AttributesToCheck.Find("Customer"));
		// The document data is inconsistent, so there is no point in going on
		Cancel = True;

	EndIf;

	//If the warehouse is not filled, check whether the document contains anything but services
	If Warehouse.IsEmpty() And Products.Count() > 0 Then

		// Build a query to get information about the goods
		Query = New Query("SELECT
						  |    COUNT(*) AS Quantity
						  |FROM
						  |    Catalog.Products AS Goods
						  |WHERE
						  |    Goods.Ref IN (&GoodsInDocument)
						  |    AND Goods.ProductType = VALUE(Enum.ProductTypes.Good)");

		Query.SetParameter("GoodsInDocument", Products.UnloadColumn("Product"));
		Selection = Query.Execute().Select();
		Selection.Next();
		If Selection.Quantity = 0 Then
			// Tell the platform that we have handled the filling check of the "Warehouse" field ourselves
			AttributesToCheck.Delete(AttributesToCheck.Find("Warehouse"));
		EndIf;

	EndIf;

EndProcedure

Procedure Filling(FillingData, StandardProcessing)

	If TypeOf(FillingData) = Type("CatalogRef.Counterparties") Then

		CounterpartyQuery = New Query("SELECT
		                                   |	Counterparties.IsFolder,
		                                   |	Counterparties.PriceType
		                                   |FROM
		                                   |	Catalog.Counterparties AS Counterparties
		                                   |WHERE
		                                   |	Counterparties.Ref = &CounterpartyRef");
		CounterpartyQuery.SetParameter("CounterpartyRef", FillingData);
		Selection = CounterpartyQuery.Execute().Select();
		If Selection.Next() And Selection.IsFolder Then
			Return;
		EndIf;
		
		PriceType = Selection.PriceType;
		Customer  = FillingData.Ref;

	ElsIf TypeOf(FillingData) = Type("Structure") Then

		Value = Undefined;

		If FillingData.Property("Customer", Value) Then
			PriceType = Value.PriceType;
		EndIf;

	EndIf;

EndProcedure

Function CheckStockBalances()
	
	// Build a query to control the goods stock balances
	Query = New Query("SELECT
					  |    GoodsInDocument.Product AS Product,
					  |    SUM(GoodsInDocument.Quantity) AS Quantity,
					  |    MAX(GoodsInDocument.LineNumber) AS LineNumber
					  |
					  |PUT RequiredGoods
					  |
					  |FROM
					  |    Document.GoodsIssue.Products AS GoodsInDocument
					  |
					  |WHERE
					  |    GoodsInDocument.Ref = &Ref
					  |    AND GoodsInDocument.Product.ProductType = VALUE(Enum.ProductTypes.Good)
					  |
					  |GROUP BY
					  |    GoodsInDocument.Product
					  |
					  |INDEX BY
					  |    Product
					  |;
					  |
					  |////////////////////////////////////////////////////////////////////////////////
					  |SELECT
					  |    PRESENTATION(RequiredGoods.Product) AS ProductPresentation,
					  |    CASE
					  |        WHEN - ISNULL(GoodsStockBalances.QuantityBalance, 0) > GoodsInDocument.Quantity
					  |            THEN GoodsInDocument.Quantity
					  |        ELSE - ISNULL(GoodsStockBalances.QuantityBalance, 0)
					  |    END AS Shortage,
					  |    GoodsInDocument.Quantity - CASE
					  |        WHEN - ISNULL(GoodsStockBalances.QuantityBalance, 0) > GoodsInDocument.Quantity
					  |            THEN GoodsInDocument.Quantity
					  |        ELSE - ISNULL(GoodsStockBalances.QuantityBalance, 0)
					  |    END AS MaximumQuantity,
					  |    RequiredGoods.LineNumber AS LineNumber
					  |
					  |FROM
					  |    RequiredGoods AS RequiredGoods
					  |        LEFT JOIN AccumulationRegister.Inventory.Balance(
					  |                ,
					  |                Product IN
					  |                        (SELECT
					  |                            RequiredGoods.Product
					  |                        FROM
					  |                            RequiredGoods)
					  |                    AND Warehouse = &Warehouse) AS GoodsStockBalances
					  |        ON RequiredGoods.Product = GoodsStockBalances.Product
					  |        LEFT JOIN Document.GoodsIssue.Products AS GoodsInDocument
					  |        ON RequiredGoods.Product = GoodsInDocument.Product
					  |            AND RequiredGoods.LineNumber = GoodsInDocument.LineNumber
					  |
					  |WHERE
					  |    GoodsInDocument.Ref = &Ref AND
					  |    0 > ISNULL(GoodsStockBalances.QuantityBalance, 0)
					  |
					  |ORDER BY
					  |    LineNumber");

	Query.SetParameter("Warehouse", Warehouse);
	Query.SetParameter("Ref", Ref);
	ShortageResult = Query.Execute();

	ShortageSelection = ShortageResult.Select();
	
	Success = ShortageSelection.Count() = 0;
	
	// Report errors for the rows where the balance is insufficient
	While ShortageSelection.Next() Do

		UserMsg = New UserMessage();
		UserMsg.Text = "Not enough " 
			+ ShortageSelection.Shortage 
			+ " units of goods """ 
			+ ShortageSelection.ProductPresentation 
			+ """ at warehouse """ 
			+ Warehouse 
			+ """. Maximum quantity: " 
			+ ShortageSelection.MaximumQuantity 
			+ ".";
		UserMsg.Field = "Products" 
			+ "[" 
			+ (ShortageSelection.LineNumber - 1) 
			+ "]." 
			+ "Quantity";
		UserMsg.SetData(ThisObject);
		UserMsg.Message();

	EndDo;
	
	Return Success;

EndFunction
