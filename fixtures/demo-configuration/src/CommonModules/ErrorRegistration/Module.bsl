// Records the error by showing it to the user
//
// Parameters:
//  ErrorMessage - String - error text
Procedure RegisterError(ErrorMessage) Export
	
	UserMessage = New UserMessage();
	UserMessage.Text = ErrorMessage;
	UserMessage.Message();
	
EndProcedure
