&AtServer
Procedure FillTimeChoiceList(FormInputField, Interval = 3600, Start = '00010101080000', End = '00010101200000') Export
	
	TimeList = FormInputField.ChoiceList;
	TimeList.Clear();
	
	ListTime = BegOfHour(Start);
	
	While BegOfHour(ListTime) <= BegOfHour(End) Do
		
		If NOT ValueIsFilled(ListTime) Then
			TimePresentation = "00:00";
		Else
			TimePresentation = Format(ListTime,"DF=HH:mm");
		EndIf;
		
		TimeList.Add(ListTime, TimePresentation);
		
		ListTime = ListTime + Interval;
		
	EndDo;
	
EndProcedure

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	FillTimeChoiceList(Items.StartTime);
	FillTimeChoiceList(Items.EndTime);
	
EndProcedure

&AtServer
Procedure OnWriteAtServer(Cancel, CurrentObject, WriteParameters)
	
	If ValueIsFilled(MarkForDeletionOnWrite) Then
		MarkForDeletionOnWrite.GetObject().SetDeletionMark(True);
		MarkForDeletionOnWrite = Catalogs.Meetings.EmptyRef();
	EndIf;
	
EndProcedure

&AtClient
Procedure AfterWrite(WriteParameters)

	Notify("Meeting_Write");

EndProcedure

&AtClient
Procedure StartTimeOnChoiceProcessing(Item, SelectedValue, StandardProcessing)
	
	SelectedValue = BegOfDay(Object.StartTime) + (SelectedValue - BegOfDay(SelectedValue));
	
EndProcedure

&AtClient
Procedure EndTimeOnChoiceProcessing(Item, SelectedValue, StandardProcessing)
	
	SelectedValue = BegOfDay(Object.EndTime) + (SelectedValue - BegOfDay(SelectedValue));
	
EndProcedure
