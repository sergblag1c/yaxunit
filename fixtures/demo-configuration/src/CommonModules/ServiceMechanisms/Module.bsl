// The function prepares the parameter list used at system start.
//
// Returns:
//  Arbitrary - parameters.
//
Function GetParameters() Export
	
	Parameters = New Structure;
	Parameters.Insert("ShortCaption", CommonSettingsStorageWork.GetShortCaptionText());
	
	TaskPanelOSParameters = New Structure;
	TaskPanelOSParameters.Insert("CheckMailPicture", PictureLib.CheckMail);
	TaskPanelOSParameters.Insert("OrderListPicture", PictureLib.OrderList);
	
	Parameters.Insert("TaskPanelOSParameters", TaskPanelOSParameters);
	
	Return New FixedStructure(Parameters);
	
EndFunction
