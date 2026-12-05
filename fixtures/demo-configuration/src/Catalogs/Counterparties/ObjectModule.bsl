////////////////////////////////////////////////////////////////////////////////
// OBJECT EVENT HANDLERS

////////////////////////////////////////////////////////////////////////////////
// "Fill check" event handler
Procedure FillCheckProcessing(Cancel, CheckedAttributes)

	// If this is a folder,
	If IsFolder Then
		// further checks make no sense
		Return;
	EndIf;

	// We will check the PriceType attribute ourselves
	If PriceType.IsEmpty() Then

		// Letting the user know that the information is inconsistent
		Notification = New UserMessage();
		Notification.Text = "The counterparty must have a price type!";
		Notification.Field  = "PriceType";
		Notification.SetData(ThisObject);
		Notification.Message();

		// Removing the attribute from the automatically checked list
		CheckedAttributes.Delete(CheckedAttributes.Find("PriceType"));
		// Telling the platform that further work makes no sense
		Cancel = True;

	EndIf;

	// If the "Street" field is filled
	If Not IsBlankString(Street) Then

		// Then the Region, City and House fields must be filled too.
		CheckedAttributes.Add("Region");
		CheckedAttributes.Add("City");
		CheckedAttributes.Add("House");

	EndIf;

EndProcedure
