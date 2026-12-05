// Refreshes the full-text search index
&AtServer
Procedure UpdateIndex()
	FullTextSearch.UpdateIndex();
	RefreshStatus();
EndProcedure

// RefreshIndex command handler
&AtClient
Procedure UpdateIndexExecute(Command)
	Status(NStr("en = 'Please wait!'", "en") 
		+ Chars.LF 
		+ NStr("en = 'The full-text index is being updated...'", "en"));
	UpdateIndex();
	Status(NStr("en = 'The full-text index has been updated'", "en"));
EndProcedure
        

// Clears the full-text search index
&AtServer
Procedure ClearIndexOnServer() Export
	FullTextSearch.ClearIndex(); 
	RefreshStatus();
EndProcedure	

// ClearIndex command handler
&AtClient
Procedure ClearIndexExecute(Command)
	ClearIndexOnServer();	
EndProcedure

// Refreshes the index information and controls the availability of the buttons
&AtServer
Procedure RefreshStatus()
	Items.UpdateIndex.Enabled = False;
	Items.ClearIndex.Enabled = False;
	
	FullTextSearchEnabled = FullTextSearch.GetFullTextSearchMode() = FullTextSearchMode.Enable;
	IndexActualDate = '00010101';
	IndexStatus = "";
	
	If FullTextSearch.GetFullTextSearchMode() = FullTextSearchMode.Enable Then
		IndexActualDate = FullTextSearch.UpdateDate();
		
		If FullTextSearch.IndexTrue() Then
			IndexStatus = New FormattedString(NStr("en = 'The index is up to date'", "en"), , StyleColors.NormalTextColor);
		Else                                                 
			IndexStatus = New FormattedString(NStr("en = 'The index needs to be updated'", "en"), , StyleColors.ErrorTextColor);
		EndIf;
		
		If AccessRight("Administration", Metadata) Then
			Items.ClearIndex.Enabled = True;
			Items.UpdateIndex.Enabled = True;
		EndIf;
	EndIf;
EndProcedure


// Sets the full-text search mode
&AtServer
Procedure SetFullTextSearchEnabled(Enabled) Export
	If Enabled Then
		FullTextSearch.SetFullTextSearchMode(FullTextSearchMode.Enable);
	Else
		FullTextSearch.SetFullTextSearchMode(FullTextSearchMode.Disable);
	EndIf;
	RefreshStatus();
EndProcedure

&AtClient
Procedure FullTextSearchEnabledOnChange(Item)
	Try
		SetFullTextSearchEnabled(FullTextSearchEnabled);
	Except
		FullTextSearchEnabled = NOT FullTextSearchEnabled;
		ErrorDetails = ErrorInfo();
		ExceptionText = ErrorDetails.Description 
		+ "." 
		+ Chars.LF 
		+ NStr("en = 'An index update job may be running. Please try again later.'", "en");
		Raise ExceptionText;
	EndTry;
EndProcedure

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	RefreshStatus();
EndProcedure
