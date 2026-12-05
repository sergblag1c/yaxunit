// The function checks that the data must be transferred to the given node
//
// Parameters:
//  Data - Arbitrary - object, record set, ... that must be checked.
//            What is transferred everywhere is not processed
//  ExchangeNode - ExchangePlanRef - node of the exchange plan to which the transfer is performed
//
// Returns:
//  Boolean - True if the transfer must be performed,
//			  otherwise the transfer must not be performed
//
Function IsDataTransferNeeded(Data, ExchangeNode) Export
	
	TransferNeeded = True;
    
    If TypeOf(Data) = Type("DocumentObject.Order") Then
		
		// Checking that the document author is the current user  
		If Data.Author <> Users.CurrentUser() Then
			TransferNeeded = False;
        EndIf;	
        
	EndIf;
	
    If TypeOf(Data) = Type("CatalogObject.Meetings") Then
		
		// Checking that the owner is the current user  
		If Data.Owner <> Users.CurrentUser() Then
			TransferNeeded = False;
        EndIf;	
        
    EndIf;
    
    If TypeOf(Data) = Type("InformationRegisterRecordSet.MobileReports") Then
        
        // Checking that the record is intended for this recipient  
        If Data.Filter.Recipient.Value <> ExchangeNode.Code Then
        	TransferNeeded = False;
        EndIf;	
        
	EndIf;
	
	Return TransferNeeded;
	
EndFunction

// The procedure writes the data to the XML format
// The procedure analyzes the passed data object and, based on this analysis,
// writes it in a certain way to the XML format
//
// Parameters:
//  XMLWriter - Arbitrary - object that writes the XML data
//  Data - Arbitrary - data to be written to the XML format
//
Procedure WriteData(XMLWriter, Data) Export
    
    // In this case, there is no data that requires non-standard processing
    // Writing the data using the standard method
    WriteXML(XMLWriter, Data);
	
EndProcedure

// The function reads the data from the XML format
// The procedure analyzes the passed XMLReader object and, based on this analysis,
// reads the data from it in a certain way
//
// Parameters:
//  XMLReader - Arbitrary - object that reads the XML data
//
// Returns:
//  Arbitrary - value read from the XMLReader object
//
Function ReadData(XMLReader) Export
	
	// Trying to read the value from the XMLReader object in the standard way
	Data = ReadXML(XMLReader);
	
	// In the mobile application it is not always possible to reliably determine the user in the list
	// but at the moment of synchronization the user is known
	If TypeOf(Data) = Type("DocumentObject.Order") Then
		
		If Data.Author.IsEmpty() Then
			Data.Author = Users.CurrentUser();
		EndIf;	
		AuthorObject = Data.Author.GetObject();
		If AuthorObject = Undefined Then
			Data.Author = Users.CurrentUser();
		EndIf;	
		
	EndIf;	
	If TypeOf(Data) = Type("CatalogObject.Meetings") Then
		
		If Data.Owner.IsEmpty() Then
			Data.Owner = Users.CurrentUser();
		EndIf;	
		AuthorObject = Data.Owner.GetObject();
		If AuthorObject = Undefined Then
			Data.Owner = Users.CurrentUser();
		EndIf;	
		
	EndIf;	

	Return Data;
	
EndFunction

// The procedure registers the changes for all data included in the exchange plan
//
// Parameters:
//  ExchangeNode - ExchangePlanRef - node of the exchange plan for which the changes are registered
Procedure RegisterDataChanges(ExchangeNode) Export

	ExchangePlanContent = ExchangeNode.Metadata().Content;
    For Each ExchangePlanContentItem In ExchangePlanContent Do
        
        ExchangePlans.RecordChanges(ExchangeNode, ExchangePlanContentItem.Metadata);
        
	EndDo;

EndProcedure

// The function generates the report,
// used for remote generation from the mobile application 
//
// Parameters:
//  SettingsString - String - settings of the report being generated
//  DecryptionInfo - Arbitrary - variable into which the decryption information will be written
//
// Returns:
//  SpreadsheetDocument - the generated spreadsheet document
//
Function GenerateReport(SettingsString, DecryptionInfo) Export
    
    Settings = Undefined;
    If SettingsString <> "" Then
        
        XMLReader = New XMLReader;
        XMLReader.SetString(SettingsString);
        Settings = XDTOSerializer.ReadXML(XMLReader, Type("Structure"));
        
    Else
        Settings = New Structure;
        
    EndIf;
    
    Report = Reports.GoodsStockByWarehouse.Create();
    
    OutputParameters = Report.SettingsComposer.Settings.OutputParameters;
    OutputParameters.SetParameterValue("HorizontalOverallPlacement", DataCompositionTotalPlacement.Begin);
    OutputParameters.SetParameterValue("VerticalOverallPlacement", DataCompositionTotalPlacement.End);
    OutputParameters.SetParameterValue("TitleOutput", DataCompositionTextOutputType.DontOutput);
    OutputParameters.SetParameterValue("DataParametersOutput", DataCompositionTextOutputType.DontOutput);
    OutputParameters.SetParameterValue("FilterOutput", DataCompositionTextOutputType.DontOutput);
    
    // Simplification of the implementation, if desired these settings can be found,
    // but we know that in the GoodsStockByWarehouse report
    // "Product" is the second setting,
    // "Warehouse" is the third setting
    Item = Report.SettingsComposer.UserSettings.Items[1];
    Product = Undefined;
    Settings.Property("Product", Product);
    If Product <> Undefined 
        And Product <> Catalogs.Products.EmptyRef() Then
        
        Item.Use = True;
        Item.RightValue = Product;
        If Product.IsFolder Then
            
            Item.ComparisonType = DataCompositionComparisonType.InListByHierarchy;
            
        Else
            
            Item.ComparisonType = DataCompositionComparisonType.Equal;
            
        EndIf;
        
    Else
        Item.Use = False;
        
    EndIf;
    
	If GetFunctionalOption("AccountingByWarehouse") Then
	    Warehouse = Undefined;
	    Settings.Property("Warehouse", Warehouse);
	    Item = Report.SettingsComposer.UserSettings.Items[2];
	    If Warehouse <> Undefined 
	        And Warehouse <> Catalogs.Warehouses.EmptyRef() Then
	        
	        Item.Use = True;
	        Item.RightValue = Warehouse;
	        
	    Else
	        
	        Item.Use = False;
	        
	    EndIf;
        
	EndIf;

    SpreadsheetDocument = New SpreadsheetDocument();
	Settings = Report.SettingsComposer.GetSettings();
	DecryptionData = New DataCompositionDetailsData();
	AppearanceTemplate = Report.GetTemplate("MobileReportAppearance");
	
    TemplateComposer = New DataCompositionTemplateComposer;
    DataCompositionTemplate = TemplateComposer.Execute(Report.DataCompositionSchema, Settings, DecryptionInfo, AppearanceTemplate);

    DataCompositionProcessor = New DataCompositionProcessor;
    DataCompositionProcessor.Initialize(DataCompositionTemplate,, DecryptionData, True);

    OutputProcessor = New DataCompositionResultSpreadsheetDocumentOutputProcessor;
    OutputProcessor.SetDocument(SpreadsheetDocument);
    OutputProcessor.BeginOutput();
    OutputProcessor.Output(DataCompositionProcessor);
    OutputProcessor.EndOutput();

	DecryptionInfo = New Map;
	For Each DecryptionItem In DecryptionData.Items Do 
		If TypeOf(DecryptionItem) = Type("DataCompositionFieldDetailsItem") Then
	        Fields = DecryptionItem.GetFields();
	        If Fields.Count() > 0 Then
				DecryptionInfo.Insert(DecryptionItem.ID, Fields[0].Value); 
	        EndIf;
	    EndIf;
    EndDo;
    Return SpreadsheetDocument;
    
EndFunction

// The procedure generates the reports
// ordered remotely by the mobile application 
//
// Parameters:
//  ExchangeNode - ExchangePlanRef - node of the exchange plan for which the reports are generated
//
Procedure GenerateOrderedReports(ExchangeNode) Export
    
    RecordSet = InformationRegisters.MobileReports.CreateRecordSet();
    RecordSet.Filter.Kind.Set(Enums.MobileReportTypes.GoodsStockByWarehouse);
    RecordSet.Filter.Recipient.Set(ExchangeNode.Code);
    RecordSet.Read();
    
    // a set with such filters cannot contain more than one record
    If RecordSet.Count() > 0 And RecordSet[0].UpdateOnExchange = True Then
        
        DecryptionInfo = Undefined;
        SpreadsheetDocument = GenerateReport(RecordSet[0].Settings, DecryptionInfo);
        RecordSet[0].Content = New ValueStorage(SpreadsheetDocument);
        RecordSet[0].Kind = Enums.MobileReportTypes.GoodsStockByWarehouse;
        RecordSet[0].Recipient = ExchangeNode.Code;
	    XMLWriter = New XMLWriter;
	    XMLWriter.SetString();
        XDTOSerializer.WriteXML(XMLWriter, DecryptionInfo);
        RecordSet[0].DecodingInfo = XMLWriter.Close();
        RecordSet.Write();
        
    EndIf;
    
EndProcedure
