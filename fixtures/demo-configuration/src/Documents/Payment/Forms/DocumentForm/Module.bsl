//////////////////////////////////////////////////////////////
// Event handlers

&AtClient
Procedure OrganizationOnChange(Item)
	
	OptionParameters = New Structure("Organization", Object.Organization);
	SetFormFunctionalOptionParameters(OptionParameters);
	
EndProcedure

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	If Parameters.Key.IsEmpty() Then 
		
		OptionParameters = New Structure("Organization", Object.Organization);
		SetFormFunctionalOptionParameters(OptionParameters);
		
	EndIf;
	
EndProcedure


&AtServer
Procedure OnReadAtServer(CurrentObject)
	
	OptionParameters = New Structure("Organization", Object.Organization);
	SetFormFunctionalOptionParameters(OptionParameters);
	
EndProcedure


&AtServer
Procedure AfterWriteAtServer(CurrentObject, WriteParameters)
	
	OptionParameters = New Structure("Organization", Object.Organization);
	SetFormFunctionalOptionParameters(OptionParameters);
	
EndProcedure
