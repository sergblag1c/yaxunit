
Procedure SessionParametersSetting(SessionParameterNames)
	
	If SessionParameterNames = Undefined Then
		Users.DetermineCurrentUser();
		
		SessionParameters.IMAPMailbox = "";
	EndIf;
	
EndProcedure
