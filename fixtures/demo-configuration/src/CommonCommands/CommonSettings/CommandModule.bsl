
&AtClient
Procedure CommandProcessing(CommandParameter, CommandExecutionParameters)
	FormParameters = New Structure();
	OpenForm("CommonForm.CommonSettings", FormParameters, CommandExecutionParameters.Source, CommandExecutionParameters.Uniqueness, CommandExecutionParameters.Window, CommandExecutionParameters.URL);
EndProcedure
