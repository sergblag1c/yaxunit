
//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS
//

// handles the command that installs the crypto extension
&AtClient
Procedure CommandProcessing(CommandParameter, CommandExecutionParameters)
	BeginInstallCryptoExtension();
EndProcedure
