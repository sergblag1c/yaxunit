&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	// Set the form settings for the case of opening in choice mode
	Items.List.ChoiceMode = Parameters.ChoiceMode;
	Items.List.MultipleChoice = ?(Parameters.CloseOnChoice = Undefined, False, Not Parameters.CloseOnChoice);
	If Parameters.ChoiceMode Then
		PurposeUseKey = "ChoicePick";
		WindowOpeningMode = FormWindowOpeningMode.BlockOwnerWindow;
	Else
		PurposeUseKey = "List";
	EndIf;
	
EndProcedure
