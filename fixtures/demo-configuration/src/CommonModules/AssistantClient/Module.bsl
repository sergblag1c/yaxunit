Procedure OnSystemStart() Export
	
	If NOT CollaborationSystem.InfoBaseRegistered() Then
		Return;
	EndIf;
	
	Handler = New NotifyDescription("ProcessMessageAction", ThisObject);
	CollaborationSystem.AttachMessageActionHandler(Handler);

EndProcedure

Procedure ProcessMessageAction(Message, Action, AdditionalParameters) Export
	
	If Action = "Settings" Then
		OpenForm("CommonForm.UnprocessedOrdersAssistantSettings");
		Return;
	EndIf;
	
	If Action = "CheckNow" Then
		Assistant.NotifyUnprocessedOrders();
		Return;
	EndIf;
	
EndProcedure
