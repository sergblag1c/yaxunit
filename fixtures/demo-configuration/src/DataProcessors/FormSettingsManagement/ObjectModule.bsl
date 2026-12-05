// Gets the list of saved settings for the passed forms
//
// Parameters:
//  User - String - the user name whose form settings must be retrieved
//  FormsWithSavedSettings - ValueList - the value list the form settings are added to
Procedure GetSavedSettingsList(User, FormsWithSavedSettings) Export
	
	Var Presentation;
	Var Picture;
	
	SettingsType = "/FormSettings";
	SettingsTypeLength = StrLen(SettingsType);
	SelectionCriteria = New Structure("User", User);
	SettingsSelection = SystemSettingsStorage.Select(SelectionCriteria);
	
	While SettingsSelection.Next() Do
		
		If Right(SettingsSelection.ObjectKey, SettingsTypeLength) = SettingsType Then
		
			Presentation = "";
			Picture = Undefined;
			
			FirstSlash = Find(SettingsSelection.ObjectKey, "/");
			MetadataFormName = Left(SettingsSelection.ObjectKey, FirstSlash - 1);			
			
			MetadataFormNameParts = StrReplace(MetadataFormName, ".", Chars.LF);
			PartCount = StrLineCount(MetadataFormNameParts);
			
			If PartCount > 1 Then
				
				MetadataClassName = StrGetLine(MetadataFormNameParts, 1);
				MetadataObjectName = StrGetLine(MetadataFormNameParts, 2);
				Picture = GetMetadataClassPicture(MetadataClassName);
				
				MetadataObjectName = MetadataClassName + "." + MetadataObjectName;
				MetadataObject = Metadata.FindByFullName(MetadataObjectName);
				
				If MetadataObject <> Undefined Then
					Presentation = MetadataClassName + ". " + MetadataObject.Presentation() + ". ";
				Else
					Presentation = MetadataClassName + ". " + MetadataObjectName + ". ";
				EndIf;
			
				MetadataFormObject = Metadata.FindByFullName(MetadataFormName);
				
				If MetadataFormObject <> Undefined Then
					Presentation = Presentation + MetadataFormObject.Presentation();
				Else
					Presentation = Presentation + StrGetLine(MetadataFormNameParts, PartCount);
				EndIf;
				
			Else
				
				Presentation = MetadataFormName;
				
			EndIf;
			
			FormsWithSavedSettings.Add(MetadataFormName, Presentation, False, Picture);
			
		EndIf;
		
	EndDo;
	
EndProcedure

// Returns the picture of a metadata class
//
// Parameters:
//  MetadataClassName - String - the metadata class name to get the picture for
// Returns:
//  Arbitrary - the metadata class picture
Function GetMetadataClassPicture(MetadataClassName)
	
	If MetadataClassName = "Catalog" Then
		Return PictureLib.Catalog;
	ElsIf MetadataClassName = "FilterCriterion" Then
		Return PictureLib.FilterCriteria;
	ElsIf MetadataClassName = "SettingsStorage" Then
		Return PictureLib.SettingsStorage;
	ElsIf MetadataClassName = "Document" Then
		Return PictureLib.Document;
	ElsIf MetadataClassName = "DocumentJournal" Then
		Return PictureLib.DocumentJournal;
	ElsIf MetadataClassName = "Enum" Then
		Return PictureLib.Enum;
	ElsIf MetadataClassName = "Report" Then
		Return PictureLib.Report;
	ElsIf MetadataClassName = "DataProcessor" Then
		Return PictureLib.DataProcessor;
	ElsIf MetadataClassName = "InformationRegister" Then
		Return PictureLib.InformationRegister;
	ElsIf MetadataClassName = "AccumulationRegister" Then
		Return PictureLib.AccumulationRegister;
	ElsIf MetadataClassName = "ChartOfCharacteristicTypes" Then
		Return PictureLib.ChartOfCharacteristicTypes;
	ElsIf MetadataClassName = "ChartOfAccounts" Then
		Return PictureLib.ChartOfAccounts;
	ElsIf MetadataClassName = "AccountingRegister" Then
		Return PictureLib.AccountingRegister;
	ElsIf MetadataClassName = "ChartOfCalculationTypes" Then
		Return PictureLib.ChartOfCalculationTypes;
	ElsIf MetadataClassName = "CalculationRegister" Then
		Return PictureLib.CalculationRegister;
	ElsIf MetadataClassName = "BusinessProcess" Then
		Return PictureLib.BusinessProcess;
	ElsIf MetadataClassName = "Task" Then
		Return PictureLib.Task;
	EndIf;
	
EndFunction

// Copies form settings from one user to another
//
// Parameters:
//  SourceUser - String - the user name whose form settings are copied
//  TargetUsers - Array - the user names the form settings are copied to
//  SettingsArrayToCopy - Array - the form names whose settings must be copied
Procedure CopyFormSettings(SourceUser, TargetUsers, SettingsArrayToCopy) Export
	
	For Each Item In SettingsArrayToCopy Do
		
		Settings = SystemSettingsStorage.Load(Item + "/FormSettings", "", , SourceUser);
		
		If Settings <> Undefined Then
			
			For Each TargetUser In TargetUsers Do
				
				SystemSettingsStorage.Save(Item + "/FormSettings", "", Settings, , TargetUser);
				
			EndDo;
			
		EndIf;
		
	EndDo;
	
EndProcedure

// Deletes form settings
//
// Parameters:
//  User - String - the user name whose form settings are deleted
//  SettingsArrayToDelete - Array - the form names whose settings must be deleted
Procedure DeleteFormSettings(User, SettingsArrayToDelete) Export
	
	For Each Item In SettingsArrayToDelete Do
		
		SystemSettingsStorage.Delete(Item + "/FormSettings", "", User);
		
	EndDo;
	
EndProcedure
