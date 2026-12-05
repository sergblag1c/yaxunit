
&AtClient
Procedure CommandProcessing(CommandParameter, CommandExecutionParameters)
	FormParameters = New Structure("");
	OpenForm("DataProcessor.Guide.Form", FormParameters, CommandExecutionParameters.Source, CommandExecutionParameters.Uniqueness, CommandExecutionParameters.Window);
EndProcedure
