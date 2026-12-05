// Exchange start operation
// verifies that the required node is added to the exchange plan and initialized correctly
//
// Parameters:
//  NodeCode - String - identifier of this node, used as the code of the exchange plan node
//  MobileComputerName - String - readable presentation of this node; optional and editable, used as the description of the exchange plan node
//  SentNo - Number - number of the last sent package; used to restore the exchange if the node was deleted
//  ReceivedNo - Number - number of the last received package; used to restore the exchange if the node was deleted
//  Version - Number - protocol version of the mobile application
//
// Returns:
//  String - code of the exchange plan node
//
Function StartExchange(NodeCode, MobileComputerName, SentNo, ReceivedNo, Version)
    
    If Number(Version) <> 6 Then
        
        Raise(NStr("en = 'The mobile application must be updated!'"));
        
    EndIf;
        
	If NOT AccessRight("Read", Metadata.ExchangePlans.Mobile) Then
        
        Raise(StrTemplate(NStr("en = 'User ""%1"" has no rights to synchronize data with the 1C:Orders application'"), Users.CurrentUser()));
        
    EndIf;
    
	SetPrivilegedMode(True);
    
	ExchangeNode = ExchangePlans.Mobile.ThisNode().GetObject();
    If Not ValueIsFilled(ExchangeNode.Code) Then
        
    	ExchangeNode.Code = "001";
    	ExchangeNode.Description = "Central";
    	ExchangeNode.Write();
        
    EndIf;
	
    ExchangeNode = ExchangePlans.Mobile.FindByCode(NodeCode); 
    If ExchangeNode.IsEmpty() Then
		
        NewNode = ExchangePlans.Mobile.CreateNode();
		
		BeginTransaction();
		
		DataLock = New DataLock;
		DataLockItem = DataLock.Add("Constant.NewExchangePlanNodeCode");
		DataLockItem.LockMode = DataLockMode.Exclusive;
		DataLock.Lock();

		NewNodeCode = Constants.NewExchangePlanNodeCode.Get();
		If NewNodeCode = 0 Then 
			NewNodeCode = 2;
		EndIf;	
		Constants.NewExchangePlanNodeCode.Set(NewNodeCode + 1);
		
		CommitTransaction();
		
		If StrLen(NewNodeCode) < 3 Then
			NewNode.Code = Format(NewNodeCode, "ND=3; NLZ=");
		Else
			NewNode.Code = NewNodeCode;
		EndIf;
        NewNode.Description = MobileComputerName;
        NewNode.SentNo = SentNo;
        NewNode.ReceivedNo = ReceivedNo;
        NewNode.Write();
        MobileExchangeOverridable.RegisterDataChanges(NewNode.Ref);
        ExchangeNode = NewNode.Ref;
        
    Else
        
        If ExchangeNode.DeletionMark OR            
             ExchangeNode.Description <> MobileComputerName Then
            
            Node = ExchangeNode.GetObject();
            Node.DeletionMark = False;
            Node.Description = MobileComputerName;
            Node.Write();
            
        EndIf;
        
        If ExchangeNode.SentNo <> SentNo OR
             ExchangeNode.ReceivedNo <> ReceivedNo Then
            
            Node = ExchangeNode.GetObject();
            Node.SentNo = SentNo;
            Node.ReceivedNo = ReceivedNo;
            Node.Write();
            MobileExchangeOverridable.RegisterDataChanges(ExchangeNode);
            
		EndIf;
        
	EndIf;
    Return ExchangeNode.Code;
EndFunction

// Data retrieval operation
// gets the package of changes intended for this node
//
// Parameters:
//  NodeCode - String - code of the node the exchange is performed with
//
// Returns:
//  ValueStorage - the storage containing the exchange package
//
Function GetData(NodeCode)
    
    ExchangeNode = ExchangePlans.Mobile.FindByCode(NodeCode); 
    
    If ExchangeNode.IsEmpty() Then
        Raise(NStr("en = 'Unknown device'") + " - " + NodeCode);
    EndIf;
    MobileExchangeOverridable.GenerateOrderedReports(ExchangeNode);
    Return MobileExchangeCommon.CreateExchangePackage(ExchangeNode);
    
EndFunction

// Data write operation
// writes the package of changes received from this node
//
// Parameters:
//  NodeCode - String - code of the node the exchange is performed with
//  MobileAppData - ValueStorage - the storage containing the exchange package
//
Function WriteData(NodeCode, MobileAppData)

    ExchangeNode = ExchangePlans.Mobile.FindByCode(NodeCode); 
    
    If ExchangeNode.IsEmpty() Then
        Raise(NStr("en = 'Unknown device'") + " - " + NodeCode);
	EndIf;
    MobileExchangeCommon.AcceptExchangePackage(ExchangeNode, MobileAppData);
    
EndFunction

// Remote report generation operation
//
// Parameters:
//  Settings - String - report settings, a structure serialized to XDTO
//  DecryptionInfoString - String - decryption information serialized to XDTO, filled by the operation
//
// Returns:
//  String - the generated report serialized to XDTO
//
Function GetReport(Settings, DecryptionInfoString)
    
    DecryptionInfo = Undefined;
    ReportDocument = MobileExchangeOverridable.GenerateReport(Settings, DecryptionInfo);
    DecryptionInfoString = XDTOSerializer.WriteXDTO(DecryptionInfo);
    Return XDTOSerializer.WriteXDTO(ReportDocument);
    
EndFunction

// Parameters:
//  NodeCode - String - code of the node the exchange is performed with
//  XDTOID - String - notification subscriber identifier serialized to XDTO
//
Function NewNotificationSubscriberID(NodeCode, XDTOID)
	
    SubscriberID = XDTOSerializer.ReadXDTO(XDTOID);
	ExchangeNode = ExchangePlans.Mobile.FindByCode(NodeCode); 
	
	If ExchangeNode.IsEmpty() Then
	    Raise(NStr("en = 'Unknown device'") + " - " + NodeCode);
	EndIf;
	
	Catalogs.MobileDevices.NewNotificationSubscriberID(ExchangeNode, SubscriberID); 
	
EndFunction
