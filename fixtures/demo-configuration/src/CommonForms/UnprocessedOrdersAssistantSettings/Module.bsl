&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	If Not AccessRight("Administrator", Metadata) Then
		
		UserMsg = New UserMessage;
		UserMsg.Text = "The setting is available to the administrator only";
		UserMsg.Message();
		Cancel = True;
		Return;
		
	EndIf;	
	
	Job = ScheduledJobs.FindPredefined("AssistantUnprocessedOrders");
	DaysCountValue = Job.Schedule.DaysRepeatPeriod;
	
	If Object.UnprocessedOrdersCheckPeriod = 0 Then
		Object.UnprocessedOrdersCheckPeriod = 30;
	EndIf;
	
EndProcedure

&AtServer
Procedure BeforeWriteAtServer(Cancel, CurrentObject, WriteParameters)
	
	Job = ScheduledJobs.FindPredefined("AssistantUnprocessedOrders");
	Job.Schedule.DaysRepeatPeriod = DaysCountValue;
	Job.Write();
	
EndProcedure

&AtClient
Procedure OnOpen(Cancel)
	
	SetNumberStrings();
	
EndProcedure

&AtClient
Procedure DaysCountOnChange(Item)
	
	SetNumberStrings();
	
EndProcedure

&AtClient
Procedure CheckIntervalOnChange(Item)
	
	SetNumberStrings();
	
EndProcedure

&AtClient
Procedure SetNumberStrings()
	
	DaysCountText = 
		NumberInWords(";day;;days;days;days", DaysCountValue, NumericValueType.Cardinal);
		
	CheckIntervalText = 
		NumberInWords(";days;;days;days;days", Object.UnprocessedOrdersCheckPeriod, NumericValueType.Cardinal);
		
EndProcedure


&AtServer
Procedure AfterWriteAtServer(CurrentObject, WriteParameters)
	
	Assistant.SettingsChanged();

EndProcedure
