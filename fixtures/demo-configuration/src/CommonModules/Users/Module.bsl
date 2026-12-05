
// Returns a reference to the current infobase user,
// matched by the configuration user account.
//
// Returns:
//  CatalogRef.Users
//
Function CurrentUser() Export
	
	Return SessionParameters.CurrentUser;
	
EndFunction // CurrentUser()

// Determines the user under which the session is running and tries
// to find a matching entry in the Users catalog. If no match
// is found - a new item is created. The session parameter CurrentUser
// is set to a reference to the found (created) catalog item.
//
Procedure DetermineCurrentUser() Export
	
	CurrentInfoBaseUser = InfoBaseUsers.CurrentUser();
	If CurrentInfoBaseUser.Name = "" Then
		SessionParameters.CurrentUser = Catalogs.Users.EmptyRef();
		Return; // This is a background job
	EndIf;
	
	InfoBaseUserID = CurrentInfoBaseUser.UUID;
	
	SetPrivilegedMode(True);
	
	Query = New Query;
	Query.Text = "SELECT TOP 1
	|	UsersList.Ref AS Ref,
	|	UsersList.Code AS Code,
	|	UsersList.Description AS Description
	|FROM
	|	Catalog.Users AS UsersList
	|WHERE
	|	UsersList.InfoBaseUserID = &InfoBaseUserID";
	Query.Parameters.Insert("InfoBaseUserID", InfoBaseUserID);
	
	Result = Query.Execute();
	If Result.IsEmpty() Then
		
		NewUser = Catalogs.Users.CreateItem();
		NewUser.InfoBaseUserID = InfoBaseUserID;
		NewUser.Code = CurrentInfoBaseUser.Name;
		NewUser.Description = CurrentInfoBaseUser.FullName;
		NewUser.Write();
		SessionParameters.CurrentUser = NewUser.Ref;
		
	Else
		
		Selection = Result.Select();
		Selection.Next();
		SessionParameters.CurrentUser = Selection.Ref;
		
		If Selection.Code <> CurrentInfoBaseUser.Name
			Or Selection.Description <> CurrentInfoBaseUser.FullName Then
			
			User = Selection.Ref.GetObject();
			User.Code = CurrentInfoBaseUser.Name;
			User.Description = CurrentInfoBaseUser.FullName;
			User.Write();
			
		EndIf;
	EndIf;
	
EndProcedure
