&AtClient
Procedure CallExecute(Command)
	
#If MobileClient Then
	TelephonyTools.DialNumber(Data, False);
#EndIf
    
EndProcedure

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	Data = Parameters.Data;
	Text = Parameters.Text;
	
EndProcedure
