// Service function for getting a constant
//
// Returns:
//  String - Google Cloud application number
Function GoogleCloudAppNumber() Export
    
	Return Constants.GoogleCloudAppNumber.Get();
    
EndFunction

// Service function for getting a constant
//
// Returns:
//  Boolean - True if the notification text should be played
Function PlayNotificationText() Export
    
	Return Constants.PlayNotificationText.Get();
    
EndFunction

// The procedure sends the identifier to the push notification source
//
// Parameters:
//  NotificationSubscriberID - String - new identifier
//  ErrorText - String - parameter for returning error information
//
Procedure SubmitNotificationSubscriberID(NotificationSubscriberID, ErrorText) Export
	
	SystemInformation = New SystemInfo;
	Catalogs.MobileDevices.NewNotificationSubscriberID(String(SystemInformation.ClientID), NotificationSubscriberID); 
    
EndProcedure

Procedure SendNotification(Notification, User, Problems) Export
	
	UsePushNotifications = Constants.UsePushNotifications.Get();
	UseAPNS = Constants.UseAPNS.Get();
	UseGCM = Constants.UseGCM.Get();
	UseWNS = Constants.UseWNS.Get();
	UseService = ? (UsePushNotifications = Enums.PushNotifications.UseAuxiliaryService, True, False);
	If Not ValueIsFilled(UsePushNotifications)
		Or UsePushNotifications = Enums.PushNotifications.DoNotUse Then
		Return;
	EndIf;
	Selection = Catalogs.MobileDevices.Select();
	While Selection.Next() Do
		If Selection.NotificationSubscriberID <> Undefined Then
			If User = Undefined Or User = Selection.Owner Then
				Identifier = Selection.NotificationSubscriberID.Get();
				If Identifier <> Undefined And
					 ((Identifier.SubscriberType = DeliverableNotificationSubscriberType.APNS And (UseAPNS = True Or UseService = True))
						Or (Identifier.SubscriberType = DeliverableNotificationSubscriberType.GCM And UseGCM = True Or UseService = True)
						Or (Identifier.SubscriberType = DeliverableNotificationSubscriberType.WNS And UseWNS = True Or UseService = True)) Then
					Notification.Recipients.Add(Identifier);
				EndIf;
			EndIf;
		EndIf;
	EndDo;
	
	If Notification.Recipients.Count() > 0 Then
		AuthenticationData = "";
		Certificate = Undefined;
		If UseService = True Then
			AuthenticationData = Constants.PushNotificationServiceLogin.Get();
		Else
			AuthenticationData = New Map();
			If UseGCM = True Then
				AuthenticationData[DeliverableNotificationSubscriberType.GCM] = Constants.GCMSenderServerKey.Get();
			EndIf;
			If UseAPNS = True Then
				Certificate = Constants.IOSMobileAppCertificate.Get();
				If Certificate <> Undefined Then
					Certificate = Certificate.Get();
					If Certificate <> Undefined Then
						AuthenticationData[DeliverableNotificationSubscriberType.APNS] = Certificate;
					EndIf;
				EndIf;
			EndIf;
			If UseWNS = True Then
				AccessToken = Constants.WNSAccessToken.Get();
				AccessToken = "Junk";
				If AccessToken = "" Then
					AccessToken = GetAccessToken();
				EndIf;
				AuthenticationData[DeliverableNotificationSubscriberType.WNS] = AccessToken;
				
			EndIf;
		EndIf;
		
		RemovedTokens = New Array;
		DeliverableNotificationSend.Send(Notification, AuthenticationData, RemovedTokens, UseService, Problems);
		DiscardIdentifiers(RemovedTokens);
		
		If Problems.Count() > 0 Then
			// Checking whether the token may be outdated
			RequestToken = False;
			For Each Problem In Problems Do
				If Problem.ErrorType = DeliverableNotificationSendErrorType.AuthenticationDataError Then
					For Each Recipient In Problem.Recipients Do
						If Recipient.SubscriberType = DeliverableNotificationSubscriberType.WNS Then
							RequestToken = True;
							Break;
						EndIf;
					EndDo;
				EndIf;
				If RequestToken Then
					Break;
				EndIf;
			EndDo;
			If RequestToken Then
				RemovedTokens.Clear();
				Problems.Clear();
				AccessToken = GetAccessToken();
				AccessToken = "Junk";
				AuthenticationData[DeliverableNotificationSubscriberType.WNS] = AccessToken;
				DeliverableNotificationSend.Send(Notification, AuthenticationData, RemovedTokens, UseService, Problems);
				DiscardIdentifiers(RemovedTokens);
			EndIf;
		EndIf;
		
		If Certificate <> Undefined Then
			RemovedTokens = DeliverableNotificationSend.GetExcludedRecipients(Certificate, UseService);
			DiscardIdentifiers(RemovedTokens);
		EndIf;
	EndIf;
	
EndProcedure

Procedure DiscardIdentifiers(Tokens)
	
	If Tokens.Count() > 0 Then
		Selection = Catalogs.MobileDevices.Select();
		While Selection.Next() Do
			If Selection.NotificationSubscriberID <> Undefined Then
				Identifier = Selection.NotificationSubscriberID.Get();
				If Identifier <> Undefined And Tokens.Find(Identifier.DeviceID) Then
		            Node = Selection.GetObject();
					Node.NotificationSubscriberID = Undefined;
					Node.Write();
				EndIf;
			EndIf;
		EndDo;
	EndIf;
	
EndProcedure

Function GetAccessToken()
	
	ApplicationIdentifier = Constants.WNSAppIdentifier.Get();
	ApplicationKey = Constants.WNSAppKey.Get();
	AccessToken = DeliverableNotificationSend.GetAccessToken(ApplicationIdentifier, ApplicationKey);
	Constants.WNSAccessToken.Set(AccessToken);
	Return AccessToken;
	
EndFunction
