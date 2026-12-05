
// Fills the active users list and sets the current row
&AtClient
Procedure FillList()
	// Remember the current session to restore the position
	CurrentSession = Undefined;
	CurrentData = Items.UsersList.CurrentData;
	If CurrentData <> Undefined Then
		CurrentSession = CurrentData.Session;
	EndIf;
	
	FillUserList();
	
	// Restore the current row by the remembered session
	If CurrentSession <> Undefined Then
		SearchStructure = New Structure;
		SearchStructure.Insert("Session", CurrentSession);
		FoundSessions = UsersList.FindRows(SearchStructure);
		If FoundSessions.Count() = 1 Then
			Items.UsersList.CurrentRow = FoundSessions[0].GetID();
			Items.UsersList.SelectedRows.Clear();
			Items.UsersList.SelectedRows.Add(Items.UsersList.CurrentRow);
		EndIf;
	EndIf;
EndProcedure

&AtClient
Procedure OpenEventLog()
	EventLogForm = OpenForm("DataProcessor.EventLog.Form");
EndProcedure

&AtClient
Procedure OpenEventLogByUser()
	CurrentData = Items.UsersList.CurrentData;
	If CurrentData = Undefined Then
		Return;
	EndIf;
	UserName = CurrentData.UserName;
	
	OpenForm("DataProcessor.EventLog.Form", New Structure("User", UserName));
EndProcedure

&AtClient
Procedure RefreshExecute()
	FillList();
EndProcedure

&AtClient
Procedure SortByColumn(Direction)
	Column = Items.UsersList.CurrentItem;
	If Column = Undefined Then
		Return;
	EndIf;
	
	SortColumnName = Column.Name;
	SortDirection = Direction;
	
	FillList();
EndProcedure

&AtClient
Procedure SortAscendingExecute()
	SortByColumn("Asc");
EndProcedure

&AtClient
Procedure SortDescendingExecute()
	SortByColumn("Desc");
EndProcedure

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	SortColumnName = "WorkStart";
	SortDirection = "Asc";
	FillUserList();
EndProcedure

&AtServer
Procedure FillUserList()
	UsersTable = FormAttributeToValue("UsersList");
	UsersTable.Clear();
	
	InfoBaseSessions = GetInfoBaseSessions();
	If InfoBaseSessions <> Undefined Then
		For Each Session In InfoBaseSessions Do
			UserRow = UsersTable.Add();
			If TypeOf(Session.User) = Type("InfoBaseUser") Then
				UserRow.User = Session.User.Name;
				UserRow.UserName = Session.User.Name;
			EndIf;
			UserRow.Application = ApplicationPresentation(Session.ApplicationName);
			UserRow.WorkStart = Session.StartedAt;
			UserRow.Computer = Session.ComputerName;
			UserRow.Session = Session.SessionNumber;
			If Session.SessionNumber = InfoBaseSessionNumber() Then
				UserRow.UserPictureNumber = 0;
			Else
				UserRow.UserPictureNumber = 1;
			EndIf;
		EndDo;
	EndIf;
	ActiveUsersCount = InfoBaseSessions.Count();
	UsersTable.Sort(SortColumnName + " " + SortDirection);
	ValueToFormAttribute(UsersTable, "UsersList");
EndProcedure
