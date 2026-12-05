//////////////////////////////////////////////////////////////////////////////// 
// AUXILIARY PROCEDURES AND FUNCTIONS
//

&AtServer
Function FindSettingsByName(SettingsName)

	Query = New Query;
	Query.Text = "SELECT
	               |	ReportVariantsStorage.Code AS Code
	               |FROM
	               |	Catalog.ReportVariantsStorage AS ReportVariantsStorage
	               |WHERE
	               |	ReportVariantsStorage.ObjectKey = &ObjectKey
	               |	AND ReportVariantsStorage.Description = &Description";

	Query.Parameters.Insert("ObjectKey", ObjectKey);
	Query.Parameters.Insert("Description", SettingsName);
	QueryResult = Query.Execute();

	If QueryResult.IsEmpty() Then

		Return Undefined;

	Else

		Selection = QueryResult.Select();
		Selection.Next();
		Return Selection.Code;

	EndIf;

EndFunction

&AtServer
Function CreateNewSettings(SettingsName)

	Item = Catalogs.ReportVariantsStorage.CreateItem();
	Item.ObjectKey = ObjectKey;
	Item.Description = SettingsName;
	Item.Write();
	Return Item.Code;

EndFunction

&AtClient
Procedure ChooseSettingsToSave()

	SettingsCodeToSave = FindSettingsByName(SavedName);

	// A settings with this name already exists.
	If SettingsCodeToSave <> Undefined Then

		// Ask the user whether the settings should be overwritten.
		QuestionText = "Replace the variant ""%1""?";
		QuestionText = StrReplace(QuestionText, "%1", SavedName);
		Notification = New NotifyDescription(
			"ChooseSettingsToSaveQuestionCompletion",
			ThisObject,
			SettingsCodeToSave);
		ShowQueryBox(Notification, QuestionText, QuestionDialogMode.YesNo);
		Return;

	Else

		// There was no settings with this name yet - create a new one
		SettingsCodeToSave = CreateNewSettings(SavedName)

	EndIf;

	Close(New SettingsChoice(SettingsCodeToSave));

EndProcedure

&AtClient
Procedure ChooseSettingsToSaveQuestionCompletion(Result, SettingsCodeToSave) Export
	If Result = DialogReturnCode.Yes Then
		Close(New SettingsChoice(SettingsCodeToSave));
	EndIf;
EndProcedure

&AtServer
Procedure DeleteSettings(Ref)

	Ref.GetObject().Delete();

EndProcedure

//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS 
//

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)

	Var CurrentSettingsKey;

	Initialization = True;

	ObjectKey = Parameters.ObjectKey;
	CurrentSettingsKey = Parameters.CurrentSettingsKey;

	SettingsList.Parameters.SetParameterValue("ObjectKey", ObjectKey);

	Item = Catalogs.ReportVariantsStorage.FindByCode(CurrentSettingsKey);

	If Item <> Catalogs.ReportVariantsStorage.EmptyRef() Then

		Items.SettingsList.CurrentRow = Item;
		SavedName = Item.Description;
		
	Else
		// The variant was not found. Let us make a new variant name	
		VariantIndex = 1;
		While True Do
			
			SavedName = "Variant";
			
			If VariantIndex <> 1 Then
				
				SavedName = SavedName + " " + String(VariantIndex);
				
			EndIf;
			
			If Catalogs.ReportVariantsStorage.FindByDescription(SavedName) = Catalogs.ReportVariantsStorage.EmptyRef() Then
				// There is no variant with such a name
				
				Break;
				
			EndIf;
			
			VariantIndex = VariantIndex + 1;
			
		EndDo;

	EndIf;

EndProcedure

&AtClient
Procedure SettingsListOnActivateRow(Item)

	If Not Initialization Then
		
		If Item.CurrentData <> Undefined Then

			SavedName = Item.CurrentData.Description;

		Else

			SavedName = "";

		EndIf;
		
	Else
		
		Initialization = False;
		
	EndIf;

EndProcedure

&AtClient
Procedure SaveExecute(Command)

	ChooseSettingsToSave();

EndProcedure

&AtClient
Procedure SettingsListSelection(Item, SelectedRow, Field, StandardProcessing)

	StandardProcessing = False;
	ChooseSettingsToSave();

EndProcedure

&AtClient
Procedure SettingsListBeforeRowChange(Item, Cancel)

	Cancel = True;

EndProcedure

&AtClient
Procedure SettingsListBeforeDeleteRow(Item, Cancel)

	Cancel = True;

	If Items.SettingsList.CurrentRow <> Undefined Then
		Notification = New NotifyDescription(
			"SettingsBeforeDeleteQuestionCompletion",
			ThisObject);
		ShowQueryBox(Notification,
			"Delete variant """ + Items.SettingsList.CurrentData.Description + "?",
			QuestionDialogMode.YesNo);
	EndIf;

EndProcedure

&AtClient
Procedure SettingsBeforeDeleteQuestionCompletion(Result) Export
	If Result = DialogReturnCode.Yes Then
		DeleteSettings(Items.SettingsList.CurrentRow);
		Items.SettingsList.Refresh();
	EndIf;
EndProcedure

&AtClient
Procedure SettingsListBeforeAddRow(Item, Cancel, Copying)

	Cancel = True;

EndProcedure
