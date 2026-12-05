
&AtClient
Procedure CommandProcessing(CommandParameter, CommandExecutionParameters)
	OpenForm("DataProcessor.AdministrativeService.Form", , CommandExecutionParameters.Source, CommandExecutionParameters.Uniqueness, CommandExecutionParameters.Window);
EndProcedure
