//////////////////////////////////////////////////////////////////////////////// 
// PROCEDURES AND FUNCTIONS 
// 

// Filling the scanner driver connection parameters and saving them to the settings storage. 
// 
// Parameters: 
//  OSType           	- String - operating system type.
//  SelectedParameters  - Structure - initial data for the connection.
//  ScannerDriverAddress - String - address of the external scanner component
&AtServer
Procedure SaveScannerConnectionParameters(OSType, SelectedParameters)

	Parameters = New Structure();
	Parameters.Insert("DataBits", SelectedParameters.DataBits);
	Parameters.Insert("Speed", SelectedParameters.Speed);
	Parameters.Insert("Port", SelectedParameters.Port);
	
	If OSType = "Windows" Then
		
		CommonSettingsStorage.Save("CurrentScannerSettingsWindows",,Parameters);
		
	ElsIf OSType = "Linux" Then
	
		CommonSettingsStorage.Save("CurrentScannerSettingsLinux",,Parameters);
		
	EndIf;

EndProcedure

//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS
//

// processing the barcode scanner setup command
&AtClient
Procedure CommandProcessing(CommandParameter, CommandExecutionParameters)
	
	// Updating the current scanner settings 
	
	// Opening the trade equipment setup form
	Notification = New NotifyDescription("AfterCommandProcessing", ThisObject);
	OpenForm("Catalog.TradeEquipmentSettings.Form.ItemForm",
		New Structure("SelectionMode", True),,,,,
		Notification, FormWindowOpeningMode.LockEntireInterface);
		
EndProcedure

&AtClient
Procedure AfterCommandProcessing(SelectedSettings, Parameters) Export

	// if settings are selected - trying to connect the scanner
	If SelectedSettings <> Undefined Then
		
		SystemInformation = New SystemInfo;
		
		If SystemInformation.PlatformType = PlatformType.Windows_x86 Or SystemInformation.PlatformType = PlatformType.Windows_x86_64 Then
			
			OSType = "Windows";
			
		ElsIf SystemInformation.PlatformType = PlatformType.Linux_x86 Or SystemInformation.PlatformType = PlatformType.Linux_x86_64 Then
			
			OSType = "Linux";
			
		EndIf;
		
		SaveScannerConnectionParameters(OSType, SelectedSettings);
		// Applying the new barcode scanner connection settings
		Notification = New NotifyDescription("AfterBarcodeScannerDisconnection", ThisObject);
		TradeEquipment.BeginBarcodeScannerDisconnection(Notification);
	EndIf;
	
EndProcedure

&AtClient
Procedure AfterBarcodeScannerDisconnection(Result, Parameters) Export
	TradeEquipment.BeginBarcodeScannerConnection();
EndProcedure
