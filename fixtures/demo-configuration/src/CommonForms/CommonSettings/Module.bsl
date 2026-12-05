// Refreshes the application interface after the common settings are written
&AtClient
Procedure AfterWrite(WriteParameters)
	RefreshInterface();
EndProcedure
