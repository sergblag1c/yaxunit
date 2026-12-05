////////////////////////////////////////////////////////////////////////////////
// MODULE VARIABLES
//

Var BarcodeScannerDriver Export; // Barcode scanner

Procedure OnSystemStart()
	
	Parameters = ServiceMechanisms.GetParameters();
	ClientApplication.SetShortCaption(Parameters.ShortCaption);
	
	TaskPanelClient.AddButtons(Parameters.TaskPanelOSParameters);
	
	AssistantClient.OnSystemStart();

// Push and local messages
#If MobileClient Then
	
	// the subscriber identifier must be obtained regularly, it may change
	NotificationsClient.UpdateNotificationSubscriberId();
	
	// Connecting the push notification handler
	NotificationDescription = New NotifyDescription("ProcessNotifications", NotificationsClient);
	DeliverableNotificationSend.ConnectNotificationHandler(NotificationDescription);
	
	// Connecting the geofence handler
	NotificationDescription = New NotifyDescription("ProcessNotifications", GeolocationClient);
	GeolocationTools.ConnectTrackedGeofenceBoundaryCrossingHandler(NotificationDescription);
	
#EndIf
EndProcedure
