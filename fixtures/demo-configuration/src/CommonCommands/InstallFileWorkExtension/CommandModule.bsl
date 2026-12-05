//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS
//

// handles the command that installs the file system extension
&AtClient
Procedure CommandProcessing(CommandParameter, CommandExecutionParameters)
	BeginInstallFileSystemExtension();
EndProcedure
