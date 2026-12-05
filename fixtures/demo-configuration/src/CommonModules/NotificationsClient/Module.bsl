
// Procedure - handler of push notifications and local notifications
// Parameters:
//	 Notification - DeliverableNotification - delivered notification
//	 Local - Boolean - the notification is local
//	 Shown - Boolean - the notification has already been shown to the user
//	 Parameters - Arbitrary - additional parameters
Procedure ProcessNotifications(Notification, Local, Shown, Parameters) Export
	
#If MobileClient Then
	
	If Not Shown Then
		// Otherwise the user has already been notified by system means.
		MultimediaTools.PlaySoundAlert();
	EndIf;
	
	If NotificationsServerCall.PlayNotificationText() Then
		MultimediaTools.PlayText(Notification.Text);
	EndIf;
	
#EndIf
	
	If Local = True Then
		If StrStartsWith(Notification.Data, "TN:") Then
			FormParameters = New Structure("Text, Data", Notification.Text, Mid(Notification.Data, 4));
			OpenForm("CommonForm.Call", FormParameters);
		EndIf;
	Else
		If Not Shown Then
			ShowMessageBox(, Notification.Text);
		EndIf;
	EndIf;
	
EndProcedure

// Procedure obtains the notification subscriber id
// - obtains a new id
// - sends the id to the push notification source
// - informs the user about the errors that occurred
Procedure UpdateNotificationSubscriberId() Export
	
#If MobileClient Then
	
		ApplicationNumbers = New Array();
		ApplicationNumber = NotificationsServerCall.GoogleCloudAppNumber();
		If ApplicationNumber <> "" Then
			ApplicationNumbers.Add(ApplicationNumber);
		EndIf;
		ApplicationNumbers.Add("797785657074"); // Application id on the 1C intermediary service
		
		Try
			NotificationSubscriberId = DeliverableNotificationSend.GetNotificationSubscriberId(ApplicationNumbers);
			ErrorText = "";
			NotificationsServerCall.SubmitNotificationSubscriberID(NotificationSubscriberId, ErrorText);
			If ErrorText <> "" Then
				UserMessage = New UserMessage();
				UserMessage.Text = ErrorText;
				UserMessage.Message();
			EndIf;
		Except
			Info = ErrorInfo();
			UserMessage = New UserMessage();
			UserMessage.Text = Info.Description;
			UserMessage.Message();
		EndTry;
	
#EndIf

EndProcedure
