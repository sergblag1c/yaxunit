//////////////////////////////////////////////////////////////////////////////// 
// PROCEDURES AND FUNCTIONS 
//
// The module contains procedures and functions intended for working with trade equipment

// Starts connecting to the barcode scanner
//
// Parameters: 
//  CompletionDescription - NotifyDescription - description of the notification that will be called when the operation completes
Procedure BeginBarcodeScannerConnection(CompletionDescription = Undefined) Export
	
	// Parameters passed through the asynchronous call stack
	AdditionalParameters = New Structure("CompletionDescription", CompletionDescription);
	ComponentConnectionNotification = New NotifyDescription(
			"AfterScannerComponentConnection", ThisObject, AdditionalParameters);

	// Connecting the external scanner component
	// The platform's English name for the callback invocation is RunCallback (documented as the
	// pair "RunCallback" / the Russian notification-processing call), so the module uses it throughout.
	If BarcodeScannerDriver = Undefined Then
		BeginAttachingAddIn(ComponentConnectionNotification, "CommonTemplate.BarcodeScannerDriver", "Scanner");
	Else
		RunCallback(ComponentConnectionNotification, True);      
	EndIf;
	
EndProcedure

// Starts setting the properties after the external scanner component is connected
Procedure AfterScannerComponentConnection(ConnectionResult, AdditionalParameters) Export
	If ConnectionResult = False Then 
		Return;
	EndIf;
	OSType = GetOSType();
	
	ScannerParameters = CommonSettingsStorageWork.LoadScannerConnectionParameters(OSType);
	If ScannerParameters = Undefined Then
		ExecuteNotificationProcessingIfDefined(AdditionalParameters.CompletionDescription, False);
	EndIf;
	
	BarcodeScannerDriver = New ("AddIn.Scanner.BarcodeReader");

	// Adding the scanner settings to the additional parameters
	AdditionalParameters.Insert("ScannerParameters", ScannerParameters);

	// Setting the DataBits property
	DataBitsSetupNotification = New NotifyDescription("AfterDataBitsSetup", ThisObject, AdditionalParameters);
	BarcodeScannerDriver.BeginSettingDataBits(DataBitsSetupNotification, ScannerParameters.DataBits);
	
EndProcedure

// Starts setting the Port property
Procedure AfterDataBitsSetup(AdditionalParameters) Export
	
	// Setting the Port property
	PortSetupNotification = New NotifyDescription("AfterPortSetup", ThisObject, AdditionalParameters);
	BarcodeScannerDriver.BeginSettingPort(PortSetupNotification, AdditionalParameters.ScannerParameters.Port);
	
EndProcedure

// Starts setting the Speed property
Procedure AfterPortSetup(AdditionalParameters) Export
	
	// Setting the Speed property
	SpeedSetupNotification = New NotifyDescription("AfterSpeedSetup", ThisObject, AdditionalParameters);
	BarcodeScannerDriver.BeginSettingSpeed(SpeedSetupNotification, AdditionalParameters.ScannerParameters.Speed);
	
EndProcedure
	
// Starts setting the EventName property
Procedure AfterSpeedSetup(AdditionalParameters) Export
	
	// Setting the EventName property
	EventNameSetupNotification = New NotifyDescription("AfterEventNameSetup", ThisObject, AdditionalParameters);
	BarcodeScannerDriver.BeginSettingEventName(EventNameSetupNotification, "BarcodeScanner");
	
EndProcedure

// Tries to capture the device after all properties are set
Procedure AfterEventNameSetup(AdditionalParameters) Export
	
	// Checking whether the device is busy
	BusyCheckNotification = New NotifyDescription("AfterBusyCheck", ThisObject, AdditionalParameters);
	BarcodeScannerDriver.BeginGettingDeviceBusy(BusyCheckNotification);
	
EndProcedure

// Captures the device if it is free
Procedure AfterBusyCheck(DeviceIsBusy, AdditionalParameters) Export
	
	If DeviceIsBusy = True Then
		ExecuteNotificationProcessingIfDefined(AdditionalParameters.CompletionDescription, True);
	Else
		DeviceCaptureNotification = New NotifyDescription("AfterDeviceCapture", ThisObject, AdditionalParameters,
			"AfterDeviceCaptureError", ThisObject);
		BarcodeScannerDriver.BeginCallingCapture(DeviceCaptureNotification);
	EndIf;
	
EndProcedure
	
Procedure AfterDeviceCapture(CallResult, CallParameters, AdditionalParameters) Export
	
	// All connection operations completed successfully
	ExecuteNotificationProcessingIfDefined(AdditionalParameters.CompletionDescription, True);
	
EndProcedure

Procedure AfterDeviceCaptureError(Error, StandardProcessing, AdditionalParameters) Export
	
	StandardProcessing = False;
	ShowMessageBox( ,"Error trying to capture the device");
	ExecuteNotificationProcessingIfDefined(AdditionalParameters.CompletionDescription, False);
	
EndProcedure


// Disconnecting from the barcode scanner
// 
// Parameters: 
//  CompletionNotification - NotifyDescription - description of the notification that will be called when the operation completes
Procedure BeginBarcodeScannerDisconnection(CompletionNotification) Export

	If BarcodeScannerDriver <> Undefined Then

		ScannerDisconnectionNotification = New NotifyDescription("AfterScannerDisconnection", ThisObject, CompletionNotification);
		BarcodeScannerDriver.BeginCallingDetach(ScannerDisconnectionNotification);
		
	Else
		
		RunCallback(CompletionNotification);

	EndIf

EndProcedure

Procedure AfterScannerDisconnection(Result, Parameters, CompletionNotification) Export
	RunCallback(CompletionNotification);
EndProcedure

// Processes the notification if it is specified
// 
// Parameters: 
//  Notification - NotifyDescription - notification description to execute, may be Undefined
//  Result - Arbitrary - result that will be passed to the notification handler
Procedure ExecuteNotificationProcessingIfDefined(Notification, Result)
	If Not Notification = Undefined Then
		RunCallback(Notification, Result);
	EndIf;
EndProcedure

// Returns the operating system type
// 
// Returns: 
//  String - 'Windows' or 'Linux'
Function GetOSType()
	
	SystemInformation = New SystemInfo;
	
	If SystemInformation.PlatformType = PlatformType.Windows_x86 Or SystemInformation.PlatformType = PlatformType.Windows_x86_64 Then
		
		OSType = "Windows";
		
	ElsIf SystemInformation.PlatformType = PlatformType.Linux_x86 Or SystemInformation.PlatformType = PlatformType.Linux_x86_64 Then
		
		OSType = "Linux";
		
	EndIf;
	
	Return OSType;
	
EndFunction
