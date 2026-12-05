
&AtClient
Procedure CommandProcessing(CommandParameter, CommandExecutionParameters)
	
	OpenForm("Catalog.Meetings.Form.Calendar",
		,
		CommandExecutionParameters.Source,
		CommandExecutionParameters.Uniqueness,
		CommandExecutionParameters.Window,
		CommandExecutionParameters.URL
	);
	
EndProcedure
