
&AtClient
Procedure CommandProcessing(CommandParameter, CommandExecutionParameters)
	FormParameters = New Structure("Addressees", CommandParameter);
	OpenForm("Catalog.OutgoingEmails.Form.ItemForm", FormParameters, CommandExecutionParameters.Source, CommandExecutionParameters.Uniqueness, CommandExecutionParameters.Window);
EndProcedure
