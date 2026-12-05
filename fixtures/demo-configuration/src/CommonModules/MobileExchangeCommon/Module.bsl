// The procedure, based on the analysis of the data type, replaces the data with data that removes
// the information from the node where it must not be present
//
// Parameters:
//  Data - Arbitrary - object, record set, ... that must be converted
Procedure PrepareDataDeletion(Data) 
	
	// Getting the metadata description object corresponding to the data
	MetadataObject = ?(TypeOf(Data) = Type("ObjectDeletion"), Data.Ref.Metadata(), Data.Metadata());
    // Checking the type, only the types implemented on the mobile platform are of interest
	If Metadata.Catalogs.Contains(MetadataObject)
	 	Or Metadata.Documents.Contains(MetadataObject) Then
		
		// Moving the object deletion for object types
		Data = New ObjectDeletion(Data.Ref);
		
	ElsIf Metadata.InformationRegisters.Contains(MetadataObject)
		Or Metadata.AccumulationRegisters.Contains(MetadataObject)
		Or Metadata.Sequences.Contains(MetadataObject) Then
		
		// Clearing the data
		Data.Clear();
		
	EndIf;	
	
EndProcedure

// The function forms the exchange package that will be sent to the "ExchangeNode" node 
//
// Parameters:
//  ExchangeNode - ExchangePlanRef - node of the "mobile" exchange plan with which the exchange is performed
//
// Returns:
//  Arbitrary - the formed package placed in the value storage
Function CreateExchangePackage(ExchangeNode) Export
    
	XMLWriter = New XMLWriter;
	
	XMLWriter.SetString("UTF-8");
	XMLWriter.WriteXMLDeclaration();
    
	MessageWriter = ExchangePlans.CreateMessageWriter();
    MessageWriter.BeginWrite(XMLWriter, ExchangeNode);					
    
	XMLWriter.WriteNamespaceMapping("xsi", "http://www.w3.org/2001/XMLSchema-instance");
	XMLWriter.WriteNamespaceMapping("v8",  "http://v8.1c.ru/data");
    
	DeletionDataType = Type("ObjectDeletion");
    
	ChangesSelection = ExchangePlans.SelectChanges(ExchangeNode, MessageWriter.MessageNo);
	While ChangesSelection.Next() Do
		
		Data = ChangesSelection.Get();
        
		// If data transfer is not needed, then the data deletion may need to be written
		If Not MobileExchangeOverridable.IsDataTransferNeeded(Data, ExchangeNode) Then
			
			// Getting the value with possible data deletion
			PrepareDataDeletion(Data); 
            
		EndIf;	
		
		// Writing the data to the message
		MobileExchangeOverridable.WriteData(XMLWriter, Data);
        
    EndDo;
    
	MessageWriter.EndWrite();
    
	Return New ValueStorage(XMLWriter.Close(), New Deflation(9));
    
EndFunction

// The procedure puts into the infobase the data received from the "ExchangeNode" node 
//
// Parameters:
//  ExchangeNode - ExchangePlanRef - node of the "mobile" exchange plan with which the exchange is performed
//  ExchangeData - ValueStorage - exchange package received from the ExchangeNode node
Procedure AcceptExchangePackage(ExchangeNode, ExchangeData) Export
    
	XMLReader = New XMLReader;
	XMLReader.SetString(ExchangeData.Get());
    MessageReader = ExchangePlans.CreateMessageReader();
	MessageReader.BeginRead(XMLReader);
    ExchangePlans.DeleteChangeRecords(MessageReader.Sender, MessageReader.ReceivedNo);

    BeginTransaction();
    While CanReadXML(XMLReader) Do
        
		Data = MobileExchangeOverridable.ReadData(XMLReader);
        
		If Not Data = Undefined Then
			
            Data.DataExchange.Sender = MessageReader.Sender;
            Data.DataExchange.Load = True;
            
            Data.Write();
        
        EndIf;
        
    EndDo;
    CommitTransaction();
    
    MessageReader.EndRead();
    XMLReader.Close();
    
EndProcedure
