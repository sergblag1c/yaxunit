
Procedure Filling(FillingData, FillingText, StandardProcessing)
	
	User = Undefined;
	If TypeOf(FillingData) = Type("Structure") Then
		FillPropertyValues(ThisObject, FillingData);
		
		User = FillingData.Owner;
		If User = Undefined Then
			User = InfoBaseUsers.CurrentUser();
		EndIf;
		
	Else
		User = InfoBaseUsers.CurrentUser();
	EndIf;
	
	Owner = Catalogs.Users.FindByCode(User);
	
EndProcedure

Procedure BeforeWrite(Cancel)
	
	If DataExchange.Load Then
		Return;
	EndIf;
	
	If Owner = Undefined Then
		User = InfoBaseUsers.CurrentUser();
		Owner = Catalogs.Users.FindByCode(User);
	EndIf;
	
EndProcedure

Procedure FillCheckProcessing(Cancel, CheckedAttributes)
	
	If NOT IsPeriodValid() Then
		Cancel = True;
	EndIf;
	
EndProcedure

Function IsPeriodValid()
	
	Success = True;
	
	If EndTime < StartTime Then
		Notification = New UserMessage();
		Notification.Text = "The end date cannot be earlier than the start date.";
		Notification.Field  = "EndTime";
		Notification.SetData(ThisObject);
		Notification.Message();
		
		Success = False;
		
	EndIf;
	
	Return Success;
	
EndFunction
