// Function returns the geolocation provider name depending on the settings
//
// Returns:
//  String - geolocation provider name
Function GetProviderName() Export
	
#If MobileClient Then
	Data = GeolocationServer.GetProviderName();
	Provider = Undefined;
	If Data.Choice = PredefinedValue("Enum.UseGeolocationProvider.MostEconomicalProvider") Then
		Provider = LocationTools.GetMostPowerSavingProvider(True);
	ElsIf Data.Choice = PredefinedValue("Enum.UseGeolocationProvider.MostAccurateProvider") Then
		Provider = LocationTools.GetMostAccurateProvider(True);
	Else
		If Not ValueIsFilled(Data.Name) Then
			Message = New UserMessage();
			Message.Text = "Geolocation provider is not selected!";
			Message.Message();
			Return "";
		EndIf;
		Provider = LocationTools.GetProvider(Data.Name, True);
		If Provider = Undefined Then
			Message = New UserMessage();
			Message.Text = "Geolocation provider is not available! Try to change the settings.";
			Message.Message();
			Return "";
		EndIf;
	EndIf;
	If Provider <> Undefined Then
		Return Provider.Name;
	EndIf;
#EndIf
	Return "";

EndFunction

// Procedure updates the installed geofences
Procedure UpdateGeofences() Export
	
	Counterparties =  GeolocationServer.GetCounterparties();
	
#If MobileClient Then
	LocationTools.DisableAllGeofencesMonitoring();
	If Counterparties.Count() > 0 Then
		NewGeofences = New Array();
		For Each Counterparty In Counterparties Do
			Geofence = New Geofence(Counterparty.Ref, Counterparty.Description, New GeographicCoordinates(Counterparty.Latitude, Counterparty.Longitude), 300);
			NewGeofences.Add(Geofence);
		EndDo;
		If LocationTools.CheckAvailabilityOfEnablingGeofencesMonitoring(NewGeofences.Count()) Then
			LocationTools.EnableGeofencesMonitoring(NewGeofences);
		Else
			For Each Geofence In NewGeofences Do
				If LocationTools.CheckAvailabilityOfEnablingGeofencesMonitoring(1) Then
					LocationTools.EnableGeofencesMonitoring(Geofence);
				Else
					Break;
				EndIf;
			EndDo;
		EndIf;
	EndIf;
#EndIf
	 
EndProcedure

// Function tries to update the current location
//
// Parameters:
//  ProviderName - String - geolocation provider name
//
// Returns:
//  Boolean - True if the attempt was successful
Function UpdateLocation(ProviderName) Export
    
#If MobileClient Then
	ProviderName = GetProviderName();
	If Not ValueIsFilled(ProviderName) Then
	    Return False;
	EndIf;
	If Not LocationTools.UpdateLocation(ProviderName, 60) Then // If the provider is available, 60 seconds are enough to determine the location
		Message = New UserMessage();
		Message.Text = "Failed to get data from the geolocation provider! Try to change the settings.";
		Message.Message();
        Return False;
	EndIf;
	Return True;
#EndIf

	Return False;
    
EndFunction

// Procedure - geofence notification handler
//
// Parameters:
//  Geofence - Geofence - geofence that triggered the notification
//  Position - Arbitrary - position relative to the geofence (GeofenceLocationRelative)
//  Parameters - Arbitrary - additional parameters
Procedure ProcessNotifications(Geofence, Position, Parameters) Export
	
#If MobileClient Then
		
	If Position = GeofenceLocationRelative.Inside Then
		
		Message = Geofence.Presentation + ": You are approaching the customer location. Show the list of their active orders?";
		Notification = New NotifyDescription(
			"OnGeofenceEntry",
			ThisObject);
		ShowQueryBox(Notification, Message, QuestionDialogMode.YesNo, Geofence);
		
	EndIf;
	
#EndIf

EndProcedure

// Procedure - handler of the answer to the geofence entry question
//
// Parameters:
//  Result - DialogReturnCode - dialog return code
//  Geofence - Geofence - geofence that triggered the notification
Procedure OnGeofenceEntry(Result, Geofence) Export
	If Result = DialogReturnCode.Yes Then
	    FormParameters = New Structure("GeofenceData", Geofence.Data);
	    OpenForm("Document.Order.Form.ListForm", FormParameters,, True);
	EndIf;
EndProcedure
