// Procedure - handler for the "Check mail" button click in the task panel
// Parameters:
//	 Parameters - Structure - additional parameters of the notification description
Procedure CheckMail(Parameters) Export
	
	#If Not WebClient And Not MobileClient Then
		Count = MailWorkServerCall.CheckMail();
		
		If Count <> 0 Then
			OSTaskbar.SetBadge(Count, True);
			OSTaskbar.Flash(3);
		EndIf;
		
		ShowUserNotification(StrTemplate("New messages: %1", Count));
	#EndIf
	
EndProcedure

// Procedure - handler for the "Open orders" button click in the task panel
// Parameters:
//	 Parameters - Structure - additional parameters of the notification description
Procedure OpenOrderList(Parameters) Export
	
	OpenForm("Document.Order.Form.ListForm");
	
EndProcedure

// Procedure that adds buttons to the application window preview menu
// Parameters:
//	 Parameters - Structure - launch parameters containing the button pictures
Procedure AddButtons(Parameters) Export
	
	#If Not WebClient And Not MobileClient Then
		TaskPanelButtons = New Array();
		
		CheckMailButton = New Structure;
		CheckMailButton.Insert("Picture", Parameters.CheckMailPicture);
		CheckMailButton.Insert("Title", "Check mail");
		CheckMailAction = New NotifyDescription("CheckMail", ThisObject);
		CheckMailButton.Insert("Action", CheckMailAction);
		TaskPanelButtons.Add(CheckMailButton);
		
		OpenFormButton = New Structure;
		OpenFormButton.Insert("Picture", Parameters.OrderListPicture);
		OpenFormButton.Insert("Title", "Open orders");
		OpenFormAction = New NotifyDescription("OpenOrderList", ThisObject);
		OpenFormButton.Insert("Action", OpenFormAction);
		TaskPanelButtons.Add(OpenFormButton);
		
		OSTaskbar.SetButtons(TaskPanelButtons);
	#EndIf
	
EndProcedure
