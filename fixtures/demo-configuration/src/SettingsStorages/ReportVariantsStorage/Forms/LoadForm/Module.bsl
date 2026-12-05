//////////////////////////////////////////////////////////////////////////////// 
// AUXILIARY PROCEDURES AND FUNCTIONS
//

&AtClient
Procedure ChooseSettings()

	If Items.SettingsList.CurrentRow <> Undefined Then 

		Close(New SettingsChoice(Items.SettingsList.CurrentData.Value));

	Else

		Close();

	EndIf;

EndProcedure

&AtServer
Procedure FillSettingsList()

	SettingsList = New ValueList;

	For Each Item In StandardSettings Do

		SettingsList.Add(Item.Value, Item.Presentation);

	EndDo;

	Query = New Query;
	Query.Text = "SELECT
	               |	ReportVariantsStorage.Code AS Code,
	               |	ReportVariantsStorage.Description AS Description
	               |FROM
	               |	Catalog.ReportVariantsStorage AS ReportVariantsStorage
	               |WHERE
	               |	ReportVariantsStorage.ObjectKey = &ObjectKey";

	Query.Parameters.Insert("ObjectKey", ObjectKey);

	QueryResult = Query.Execute();
	Selection = QueryResult.Select();

	While Selection.Next() Do

		SettingsList.Add(Selection.Code, Selection.Description);

	EndDo;

	SettingsList.SortByPresentation();

EndProcedure

&AtServer
Procedure DeleteSettings(SettingsKey)

	ItemToDelete = Catalogs.ReportVariantsStorage.FindByCode(SettingsKey);

	If ItemToDelete <> Catalogs.ReportVariantsStorage.EmptyRef() Then

		ItemToDelete.GetObject().Delete();
		FillSettingsList();

	EndIf;

EndProcedure

//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS
//

&AtClient
Procedure LoadExecute(Command)

	ChooseSettings();

EndProcedure

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)

	ObjectKey = Parameters.ObjectKey;
	CurrentSettingsKey = Parameters.CurrentSettingsKey;
	StandardSettings = Parameters.StandardSettings;

	FillSettingsList();

	Item = SettingsList.FindByValue(CurrentSettingsKey);
	If Item <> Undefined Then

		Items.SettingsList.CurrentRow = Item.GetID();

	EndIf;

EndProcedure

&AtClient
Procedure SettingsListOnBeforeRowChange(Item, Cancel)

	Cancel = True;

EndProcedure

&AtClient
Procedure SettingsListOnBeforeDeleteRow(Item, Cancel)

	Cancel = True;

	If Items.SettingsList.CurrentRow <> Undefined Then

		If StandardSettings.FindByValue(SettingsList.FindByID(Items.SettingsList.CurrentRow).Value) <> Undefined Then

			ShowMessageBox(, "The standard variant cannot be deleted", Undefined);

		Else
			Notification = New NotifyDescription(
				"SettingsBeforeDeleteQuestionCompletion",
				ThisObject);

			ShowQueryBox(Notification,
				"Delete variant """ + SettingsList.FindByID(Items.SettingsList.CurrentRow).Presentation + "?",
				QuestionDialogMode.YesNo);

		EndIf;

	EndIf;

EndProcedure

&AtClient
Procedure SettingsBeforeDeleteQuestionCompletion(Result, Parameters) Export
	If Result = DialogReturnCode.Yes Then
		DeleteSettings(
			SettingsList.FindByID(
				Items.SettingsList.CurrentRow).Value);
	EndIf;
EndProcedure

&AtClient
Procedure SettingsListOnSelection(Item, SelectedRow, Field, StandardProcessing)

	StandardProcessing = False;
	ChooseSettings();

EndProcedure

&AtClient
Procedure SettingsListOnBeforeAddRow(Item, Cancel, Copying)

	Cancel = True;

EndProcedure
