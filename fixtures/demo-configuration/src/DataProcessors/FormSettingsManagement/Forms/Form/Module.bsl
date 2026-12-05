//////////////////////////////////////////////////////////////////////
// Helper procedures and functions

// Fills the list of infobase users
&AtServer
Procedure FillUsersList()
	
	UsersList = InfoBaseUsers.GetUsers();
	
	If UsersList.Count() > 0 Then
	
		For Each CurrentUser In UsersList Do
			
			Items.User.ChoiceList.Add(CurrentUser.Name);
			
		EndDo;
		
	Else
		
		Items.User.Enabled = False;
		Items.Copy.Enabled = False;
		
	EndIf;
	
EndProcedure

// Refreshes the list of saved form settings
&AtServer
Procedure RefreshFormsList()
	
	Processor = FormDataToValue(Object, Type("DataProcessorObject.FormSettingsManagement"));
	Forms.Clear();
	Processor.GetSavedSettingsList(SelectedUser, Forms);
	
EndProcedure

// Returns the selected settings as an array
//
// Returns:
//  Array - array of form settings names
&AtServer
Function GetSelectedSettingsArray()
	
	SettingsArray = New Array;
	
	SelectedItems = Items.FilteredFormsTable.SelectedRows;
	
	For Each SelectedItem In SelectedItems Do
		
		SettingsArray.Add(Forms.FindByValue(FilteredForms.FindByID(SelectedItem).Value).Value);
		
	EndDo;
	
	Return SettingsArray;
	
EndFunction

// Copies the selected settings to the specified user
// Parameters:
//  TargetUsers - Array - names of the users to copy the settings to
&AtServer
Procedure CopyOnServer(TargetUsers)

	SettingsToCopy = GetSelectedSettingsArray();
	
	Processor = FormDataToValue(Object, Type("DataProcessorObject.FormSettingsManagement"));
	Processor.CopyFormSettings(SelectedUser, TargetUsers, SettingsToCopy);
		
EndProcedure

// Deletes the selected settings
&AtServer
Procedure DeleteOnServer()
	
	SettingsToDelete = GetSelectedSettingsArray();
	
	Processor = FormDataToValue(Object, Type("DataProcessorObject.FormSettingsManagement"));
	Processor.DeleteFormSettings(SelectedUser, SettingsToDelete);
	
EndProcedure

// Applies the filter to the settings list
&AtServer
Procedure ApplyFilter()
	
	FilteredForms.Clear();
	
	For Each FormItem In Forms Do
		
		If SearchText = "" OR Find(Upper(FormItem.Presentation), Upper(SearchText)) <> 0 Then
			
			FilteredForms.Add(FormItem.Value, FormItem.Presentation, FormItem.Check, FormItem.Picture);
			
		EndIf;
		
	EndDo;
	
	AppliedSearch = SearchText;
	
EndProcedure

//////////////////////////////////////////////////////////////////////
// Command handlers

// Refresh command handler
&AtClient
Procedure RefreshExecute()
	
	RefreshFormsList();
	ApplyFilter();
	
EndProcedure

// Copy to another user command handler
&AtClient
Procedure CopyExecute()
	
	If Items.FilteredFormsTable.SelectedRows.Count() = 0 Then
		
		ShowMessageBox( ,
			NStr("en = 'Select the settings you want to copy.'", "en"));
		Return;
		
	EndIf;
	
	UsersChoiceList = Items.User.ChoiceList.Copy();
	UsersChoiceList.Delete(
		UsersChoiceList.FindByValue(SelectedUser));
	
	Notification = New NotifyDescription(
		"CopyCommandCheckCompletion",
		ThisObject, UsersChoiceList);
	UsersChoiceList.ShowCheckItems(Notification,
		NStr("en = 'Check the users you want to copy the settings to.'", "en"));
EndProcedure

&AtClient
Procedure CopyCommandCheckCompletion(Result, UsersList) Export
	
	If Result <> Undefined Then
	
		TargetUsers = New Array;

		For Each Item In UsersList Do
			
			Items.User.ChoiceList.FindByValue(Item.Value).Check = Item.Check;
			If Item.Check Then
				
				TargetUsers.Add(Item.Value);
				
			EndIf;
			
		EndDo;
		
		If TargetUsers.Count() = 0 Then
			
			ShowMessageBox( ,
				NStr("en = 'Check the users you want to copy the settings to.'", "en"));
			Return;
			
		EndIf;
		
		Action = "ExecuteCopy";
		Buttons = New ValueList;
		Buttons.Add(Action, NStr("en = 'Execute copy'", "en"));
		Buttons.Add(DialogReturnCode.Cancel);
		Context = New Structure("Action, TargetUsers", Action, TargetUsers);
		Notification = New NotifyDescription(
			"CopyCommandQuestionCompletion",
			ThisObject, Context);
		ShowQueryBox(Notification,
			NStr("en = 'After copying, the form will open for the user with the copied settings, and the user's own settings will be lost.'", "en"),
			Buttons, , Action);
	EndIf;
EndProcedure

&AtClient
Procedure CopyCommandQuestionCompletion(Result, Context) Export
	If Result = Context.Action Then
		CopyOnServer(Context.TargetUsers);
		ShowUserNotification(NStr("en = 'Settings copied'", "en"));
	EndIf;
EndProcedure

// Delete command handler
&AtClient
Procedure DeleteExecute()
	
	If Items.FilteredFormsTable.SelectedRows.Count() = 0 Then
		
		ShowMessageBox( ,
			NStr("en = 'Select the settings you want to delete.'", "en"));
		Return;
		
	EndIf;
	
	Action = "ExecuteDeletion";
	Buttons = New ValueList;
	Buttons.Add(Action, NStr("en = 'Execute deletion'", "en"));
	Buttons.Add(DialogReturnCode.Cancel);
	Notification = New NotifyDescription(
		"DeleteCommandQuestionCompletion", ThisObject, Action);
	ShowQueryBox(Notification,
		NStr("en = 'After deletion, the form will open with the default settings.'", "en"),
		Buttons, , Action);
	
EndProcedure

&AtClient
Procedure DeleteCommandQuestionCompletion(Result, Action) Export
	If Result = Action Then
		DeleteOnServer();
		RefreshFormsList();
		ApplyFilter();
		
		ShowUserNotification(NStr("en = 'Settings deleted'", "en"));
	EndIf;
EndProcedure


// Search command handler
&AtClient
Procedure FindExecute()
	
	ApplyFilter();
	
EndProcedure

//////////////////////////////////////////////////////////////////////
// Form event handlers

// Form creation event handler
&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	FillUsersList();
	SelectedUser = UserName();
	RefreshFormsList();
	ApplyFilter();
	
EndProcedure

//////////////////////////////////////////////////////////////////////
// Control event handlers

// User name change handler
&AtClient
Procedure SelectedUserOnChange(Element)
	
	RefreshFormsList();
	ApplyFilter();
	
EndProcedure

// Search string change handler
&AtClient
Procedure SearchOnChange(Element)
	
	ApplyFilter();
	
EndProcedure
