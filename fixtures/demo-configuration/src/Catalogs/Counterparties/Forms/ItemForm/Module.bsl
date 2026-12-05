&AtServer
Procedure UseCurrentLocationServer(AddressData, LocationData)
	
	Object.Region = Catalogs.Regions.FindByDescription(AddressData.State);
	Object.Country = AddressData.Country;
	Object.City = AddressData.City;
	Object.Street = AddressData.AddressLine;
	Object.House = AddressData.AddressLine2;
	Object.PostalCode = AddressData.ZipCode;
	If LocationData <> Undefined Then
		Object.Latitude = LocationData.Coordinates.Latitude;
		Object.Longitude = LocationData.Coordinates.Longitude;
	EndIf;
	
EndProcedure

&AtServer
Procedure CreateNewFileServer(Data, Extension, ContentType)
	
	ContentTypeName = ContentType;
	SeparatorPosition = StrFind(ContentTypeName, "/");
	If SeparatorPosition > 0 Then
		ContentTypeName = Left(ContentTypeName, SeparatorPosition - 1);
	EndIf;
	File = New File(StrReplace(String(CurrentDate()), ":", "_") + "." + Extension);
	
	StoredFile = Catalogs.StoredFiles.CreateItem();
	StoredFile.Owner = Object.Ref;
	StoredFile.Description = ContentTypeName + " " + String(CurrentDate());
	StoredFile.FileName = File.Name;
	StoredFile.FileData = New ValueStorage(Data, New Deflation());
	StoredFile.Signature = New ValueStorage(Undefined, New Deflation());
	StoredFile.Encrypted = False;
	StoredFile.Signed = False;
	StoredFile.Write();
	
EndProcedure

&AtServer
Procedure FillFromContactServer(ContactData)
	
#If MobileAppServer Then
	Object.Description = ContactData.LastName + " " + ContactData.FirstName + " " + ContactData.MiddleName;
	If ContactData.Addresses.Count() > 0 Then
		UseCurrentLocationServer(ContactData.Addresses[0].Value, Undefined);
	EndIf;
	For Each PhoneNumber In ContactData.PhoneNumbers Do
		If PhoneNumber.DataType = ContactDataPhoneNumberType.HomeFax
			OR PhoneNumber.DataType = ContactDataPhoneNumberType.WorkFax
			Or PhoneNumber.DataType = ContactDataPhoneNumberType.OtherFax Then
			Object.Fax = PhoneNumber.Value;
		Else
			Object.Phone = PhoneNumber.Value;
		EndIf;
	EndDo;
	If ContactData.Emails.Count() > 0 Then
		Object.Email = ContactData.Emails[0].Value;
	EndIf;
	If ContactData.URLs.Count() > 0 Then
		Object.WebSite = ContactData.URLs[0].Value;
	EndIf;
	Object.AdditionalInfo = ContactData.Note;
#EndIf
	
EndProcedure

#If MobileClient Then
	
&AtClient
Procedure CreateNewFile(MultimediaData)
	
	If MultimediaData <> Undefined Then
		CreateNewFileServer(MultimediaData.GetBinaryData(),MultimediaData.FileExtention,MultimediaData.MIMEType);
	EndIf;
	
EndProcedure

#EndIf

&AtClient
Function GetCounterpartyCoordinates()
	
#If MobileClient Then
	Coordinates = Undefined;
	If Object.Latitude <> 0 OR Object.Longitude <> 0 Then
		Coordinates = New GeographicCoordinates(Object.Latitude, Object.Longitude);
	Else
		AddressDataStructure = New Structure();
		AddressDataStructure.Insert("State",Object.Region);
		AddressDataStructure.Insert("Country",Object.Country);
		AddressDataStructure.Insert("City",Object.City);
		AddressDataStructure.Insert("AddressLine",Object.Street);
		AddressDataStructure.Insert("AddressLine2",Object.House);
		AddressDataStructure.Insert("ZipCode",Object.PostalCode);
		AddressData = New AddressData(AddressDataStructure);	
		Coordinates = GetLocationByAddress(AddressData);
	EndIf;
	Return Coordinates;
#EndIf

EndFunction

//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS
//

&AtClient
Procedure OnOpen(Cancel)
	Raise "123";
#If NOT MobileClient Then
	// Commands make sense only on the mobile client
	Items.CallButton.Visible = False;
	Items.SendSMSButton.Visible = False;
	Items.BuildRouteButton.Visible = False;
	Items.ShowMapButton.Visible = False;
	Items.UseCurrentLocationButton.Visible = False;
	Items.MakeAudioRecordingButton.Visible = False;
	Items.MakeVideoRecordingButton.Visible = False;
	Items.TakePhotoButton.Visible = False;
	Items.FromContactsButton.Visible = False;
	Items.ShowMapButton.Enabled = False;
#Else
	Items.CallButton.Enabled = TelephonyTools.NumberDialingSupported();
	Items.SendSMSButton.Enabled = TelephonyTools.SMSSendingSupported(True);
	Items.MakeAudioRecordingButton.Enabled = MultimediaTools.AudioRecordingSupported();
	Items.MakeVideoRecordingButton.Enabled = MultimediaTools.VideoRecordingSupported();
	Items.TakePhotoButton.Enabled = MultimediaTools.PhotoSupported();
	Items.ShowMapButton.Enabled = MapRepresentationSupported();

	If Object.Ref.IsEmpty() Then
		BeginEditingItem();
	EndIf;
#EndIf

EndProcedure

&AtClient
Procedure NewBankAccountExecute(Command)

	If Object.Ref.IsEmpty() Then
		ShowMessageBox(, "The data is not written");
		Return;
	EndIf;

	// Preparing the fill values and opening the form of the counterparty's new Bank account.
	FillValues = New Structure();
	FillValues.Insert("DescriptionToFill", "Acc. " + Object.Description);
	FillValues.Insert("Owner", Object.Ref);
	ParametersStructure = New Structure("FillValues", FillValues);
	OpenForm("Catalog.CounterpartyBankAccounts.Form.ChoiceForm", ParametersStructure);

EndProcedure

&AtClient
Procedure Call(Command)
	
	If ValueIsFilled(Object.Phone) Then
		
#If MobileClient Then
		TelephonyTools.DialNumber(Object.Phone, False);
#EndIf
		
	Else
		
		// Let the user know that the data is inconsistent
		Notification = New UserMessage();
		Notification.Text = "Phone number is not specified!";
		Notification.Field  = "Object.Phone";
		Notification.Message();
		
	EndIf;
	
EndProcedure

&AtClient
Procedure SendSMS(Command)
	
	If ValueIsFilled(Object.Phone) Then
		
#If MobileClient Then
		SmsMessage = New SMSMessage();
		SmsMessage.To.Add(Object.Phone);
		TelephonyTools.SendSMS(SmsMessage, True);
#EndIf
		
	Else
		
		// Let the user know that the data is inconsistent
		Notification = New UserMessage();
		Notification.Text = "Phone number is not specified!";
		Notification.Field  = "Object.Phone";
		Notification.Message();
		
	EndIf;
	
EndProcedure

&AtClient
Procedure MakeAudioRecording(Command)
	
	If Object.Ref.IsEmpty() Then
		ShowMessageBox(, "The data is not written");
		Return;
	EndIf;
	
#If MobileClient Then
	MultimediaData = MultimediaTools.MakeAudioRecording();
	CreateNewFile(MultimediaData);
#EndIf
	
EndProcedure

&AtClient
Procedure MakeVideoRecording(Command)
	
	If Object.Ref.IsEmpty() Then
		ShowMessageBox(, "The data is not written");
		Return;
	EndIf;
	
#If MobileClient Then
	MultimediaData = MultimediaTools.MakeVideoRecording();
	CreateNewFile(MultimediaData);
#EndIf
	
EndProcedure

&AtClient
Procedure TakePhoto(Command)
	
	If Object.Ref.IsEmpty() Then
		ShowMessageBox(, "The data is not written");
		Return;
	EndIf;
	
#If MobileClient Then
	MultimediaData = MultimediaTools.MakePhoto();
	CreateNewFile(MultimediaData);
#EndIf
	
EndProcedure

&AtClient
Procedure RemindAboutCall(Command)

	If ValueIsFilled(Object.Phone) Then
		
#If MobileClient Then
		Handler = New NotifyDescription("AfterDateInput", ThisObject);
		ShowInputDate(Handler, CurrentDate(), "Enter the reminder time.");
#EndIf
		
	Else
		
		// Let the user know that the data is inconsistent
		Notification = New UserMessage();
		Notification.Text = "Phone number is not specified!";
		Notification.Field  = "Object.Phone";
		Notification.Message();
		
	EndIf;
	
EndProcedure

#If MobileClient Then

&AtClient
Procedure AfterDateInput(Date, Parameters) Export
	
	If NOT Date = Undefined Then
		
		LocalNotification = New DeliverableNotification();
		LocalNotification.Text = "Call back " + Object.Description;
		LocalNotification.Data = "TN:" + Object.Phone;
		LocalNotification.FireDateUniversalTime = ToUniversalTime(Date);
		DeliverableNotifications.AddLocalNotification(LocalNotification);
		
	EndIf;
	
EndProcedure

#EndIf

&AtClient
Procedure ShowMap(Command)
	
#If MobileClient Then
	Coordinates = GetCounterpartyCoordinates();
	If Coordinates <> Undefined Then
		ShowOnMap(Coordinates);
	Else
		// Let the user know that the data is inconsistent
		Notification = New UserMessage();
		Notification.Text = "The fields describing the counterparty address are not filled.";
		Notification.Field  = "Object.Region";
		Notification.Message();
	EndIf;
#EndIf

EndProcedure

&AtClient
Procedure UseCurrentLocation(Command)
	
#If MobileClient Then
	LocationName = "";		
	If GeolocationClient.UpdateLocation(LocationName) Then
		LocationData = LocationTools.GetLastLocation(LocationName);
		AddressData = GetAddressByLocation(LocationData.Coordinates);
		If AddressData <> Undefined Then
			UseCurrentLocationServer(AddressData, LocationData);
		Else
			Notification = New UserMessage();
			Notification.Text = "Failed to determine the address by the location.";
			Notification.Message();
		EndIf;
	EndIf;
#EndIf

EndProcedure

&AtClient
Procedure BuildRoute(Command)
	
#If MobileClient Then
	LocationData = Undefined;
	LocationName = "";		
	If GeolocationClient.UpdateLocation(LocationName) Then
		LocationData = LocationTools.GetLastLocation(LocationName);
	EndIf;
	
	If LocationData = Undefined Then
		Notification = New UserMessage();
		Notification.Text = "Failed to determine the current location.";
		Notification.Message();
		Return;
	EndIf;
	
	CounterpartyCoordinates = GetCounterpartyCoordinates();
	If CounterpartyCoordinates = Undefined Then
		Notification = New UserMessage();
		Notification.Text = "Failed to determine the counterparty location.";
		Notification.Message();
		Return;
	EndIf;
	
	ApplicationRun = New MobileDeviceApplicationRun("android.intent.action.VIEW",
		"http://maps.google.com/maps?saddr="
			+ XMLString(LocationData.Coordinates.Latitude) + "," + XMLString(LocationData.Coordinates.Longitude)
			+ "&daddr="
			+ XMLString(CounterpartyCoordinates.Latitude) + "," + XMLString(CounterpartyCoordinates.Longitude));
	ApplicationRun.Run(False);
	
#EndIf

EndProcedure

&AtClient
Procedure FillFromContacts(Command)
	
#If MobileClient Then
	ContactList = New ValueList();
	ContactManager = New ContactManager();
	ContactKeys = ContactManager.FindContacts();
	For Each ContactKey In ContactKeys Do
		Contact = ContactManager.GetContact(ContactKey);
		Presentation = Contact.ContactData.FirstName;
		If NOT IsBlankString(Presentation) And NOT IsBlankString(Contact.ContactData.MiddleName) Then
			Presentation = Presentation + " " + Contact.ContactData.MiddleName;
		EndIf;
		If NOT IsBlankString(Presentation) And NOT IsBlankString(Contact.ContactData.LastName) Then
			Presentation = Presentation + " " + Contact.ContactData.LastName;
		EndIf;
		If NOT IsBlankString(Presentation) And NOT IsBlankString(Contact.ContactData.NickName) Then
			Presentation = Contact.ContactData.NickName + "( " + Presentation  + " )";
		EndIf;
		ContactList.Add(ContactKey, Presentation);
	EndDo;
	
	Handler = New NotifyDescription("AfterSelection", ThisObject, ContactList);
	ShowChooseFromList(Handler, ContactList);

#EndIf

EndProcedure

#If MobileClient Then

&AtClient
Procedure AfterSelection(ContactKey, Parameters) Export
	
	If NOT ContactKey = Undefined Then
		
		ContactManager = New ContactManager();
		Contact = ContactManager.GetContact(ContactKey.Value);
		FillFromContactServer(Contact.ContactData);
		
	EndIf;
	
EndProcedure

#EndIf
