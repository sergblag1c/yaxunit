//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS
//

// handles the barcode scanner driver installation command
&AtClient
Procedure CommandProcessing(CommandParameter)

	// Connecting the external component
	BeginInstallAddIn(, "CommonTemplate.BarcodeScannerDriver");

EndProcedure
