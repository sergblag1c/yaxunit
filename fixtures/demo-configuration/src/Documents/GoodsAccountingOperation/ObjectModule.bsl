//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS 
// 

// The document copy handler also copies the register records
Procedure Copying(ObjectToCopy)
	ObjectToCopy.RegisterRecords.Inventory.Read();
    For Each SourceRecord In ObjectToCopy.RegisterRecords.Inventory Do
		Record = RegisterRecords.Inventory.Add();
		Record.RecordType = SourceRecord.RecordType;
		Record.Product = SourceRecord.Product;
		Record.Warehouse = SourceRecord.Warehouse;
		Record.Quantity = SourceRecord.Quantity;
	EndDo;
EndProcedure

// The event handler that runs before writing sets the document date
// for all register records
Procedure BeforeWrite(Cancel, WriteMode, PostingMode)
	
	For Each Record In RegisterRecords.Inventory Do
		Record.Period = Date;
	EndDo;	
	
EndProcedure	
