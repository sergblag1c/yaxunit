///////////////////////////////////////////////////////////////
// Event handlers

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	DeletionMode = "Full";
	Items.NextCommand.Visible = False;
EndProcedure

&AtClient
Procedure DeletionModeOnChange(Element)
	If DeletionMode = "Full" Then
		Items.NextCommand.Visible   = False;
		Items.DeleteCommand.Visible = True;
		Items.DeleteCommand.DefaultButton = True;
	ElsIf DeletionMode = "Selective" Then
		Items.NextCommand.Visible = True;
		Items.DeleteCommand.Visible = False;
		Items.NextCommand.DefaultButton = True;
	EndIf;
EndProcedure

&AtClient
Procedure MarkedFlagOnChange(Element)
	CurrentRow = Items.MarkedForDeletionList.CurrentData;
	If CurrentRow = Undefined Then 
		Return;
	EndIf;
	
	SetCheckInList(CurrentRow, CurrentRow.Marked, True);
EndProcedure

&AtClient
Procedure CheckAll()
	ListItems = MarkedForDeletionList.GetItems();
	For Each Item In ListItems Do
		SetCheckInList(Item, True, True);
	EndDo;
EndProcedure

&AtClient
Procedure UncheckAll()
	ListItems = MarkedForDeletionList.GetItems();
	For Each Item In ListItems Do
		SetCheckInList(Item, False, True);
	EndDo;
EndProcedure

&AtClient
Procedure NonDeletedObjectsTreeSelection(Element, SelectedRow, Field, StandardProcessing)
	CurrentRow = Items.NonDeletedObjectsTree.CurrentData;
	If CurrentRow = Undefined Then 
		Return;
	EndIf;
	
	If CurrentRow.GetItems().Count() = 0 Then
		// This row displays the object that prevented the marked and selected one from being deleted
		StandardProcessing = False;
		ShowValue( ,CurrentRow.Value);
	EndIf;
EndProcedure

&AtClient
Procedure MarkedForDeletionListSelection(Element, SelectedRow, Field, StandardProcessing)
	// Insert the handler content.
	CurrentRow = Items.MarkedForDeletionList.CurrentData;
	If CurrentRow = Undefined Then 
		Return;
	EndIf;
	
	If CurrentRow.GetItems().Count() = 0 Then
		// This row displays the object marked for deletion
		StandardProcessing = False;
		ShowValue( ,CurrentRow.Value);
	EndIf;
EndProcedure

&AtClient
Procedure ExecuteNext()
	CurrentPage = Items.FormPages.CurrentPage;
	If CurrentPage = Items.DeletionModeSelection Then
		Status(NStr("en = 'Searching for objects marked for deletion'", "en"));
		FillMarkedForDeletionTree();
		Items.NextCommand.Visible           = False;
		Items.DeleteCommand.Visible         = True;
		Items.DeleteCommand.DefaultButton = True;
		Items.FormPages.CurrentPage = Items.MarkedForDeletion;
	ElsIf CurrentPage = Items.DeletionResults Then
		Items.NextCommand.Visible    = False;
		Items.DeleteCommand.Visible  = False;
		Items.Close.DefaultButton = True;
		Items.FormPages.CurrentPage = Items.NonDeletionReasons;
	EndIf;
EndProcedure

&AtClient
Procedure ExecuteDeletion()
	If DeletionMode = "Full" Then
		Status(NStr("en = 'Searching for and deleting the marked objects'", "en"));
	Else
		Status(NStr("en = 'Deleting the selected objects'", "en"));
	EndIf;
	
	DeleteSelectedOnServer();
EndProcedure

/////////////////////////////////////////////////////////////////////////
// Helper procedures

&AtServer
Function FindOrAddTreeBranch(TreeRows, Value, Presentation, Check)
	// Try to find an existing branch in TreeRows without nested items
	Branch = TreeRows.Find(Value, "Value", False);
	If Branch = Undefined Then
		// There is no such branch, so create a new one
		Branch = TreeRows.Add();
		Branch.Value      = Value;
		Branch.Presentation = Presentation;
		Branch.Marked       = Check;
	EndIf;

	Return Branch;
EndFunction

&AtServer
Function FindOrAddTreeBranchWithPicture(TreeRows, Value, Presentation, PictureNumber)
	// Try to find an existing branch in TreeRows without nested items
	Branch = TreeRows.Find(Value, "Value", False);
	If Branch = Undefined Then
		// There is no such branch, so create a new one
		Branch = TreeRows.Add();
		Branch.Value      = Value;
		Branch.Presentation = Presentation;
		Branch.PictureNumber = PictureNumber;
	EndIf;

	Return Branch;
EndFunction

&AtServer
Procedure FillMarkedForDeletionTree()
	// Fill the tree of objects marked for deletion
	MarkedTree = FormAttributeToValue("MarkedForDeletionList");
	// Process the marked objects
	MarkedArray = FindMarkedForDeletion();
	For Each MarkedItem In MarkedArray Do
		MetadataObjectValue = MarkedItem.Metadata().FullName();
		MetadataObjectPresentation = MarkedItem.Metadata().Presentation();
		MetadataObjectRow = FindOrAddTreeBranch(MarkedTree.Rows, MetadataObjectValue, MetadataObjectPresentation, True);
		FindOrAddTreeBranch(MetadataObjectRow.Rows, MarkedItem, String(MarkedItem) + " - " + MetadataObjectPresentation, True);
	EndDo;
	MarkedTree.Rows.Sort("Value", True);
	For Each MetadataObjectRow In MarkedTree.Rows Do
		// Build a presentation for the rows displaying the metadata object branch
		MetadataObjectRow.Presentation = MetadataObjectRow.Presentation + " (" + MetadataObjectRow.Rows.Count() + ")";
	EndDo;
	
	ValueToFormAttribute(MarkedTree, "MarkedForDeletionList");
EndProcedure

&AtServer
Procedure DeleteSelectedOnServer()
	ObjectsToDelete = New Array;
	If DeletionMode = "Full" Then
		// On full deletion take the whole list of objects marked for deletion
		ObjectsToDelete = FindMarkedForDeletion();
	Else
		// Fill the array with references to the selected objects marked for deletion
		MetadataRows = MarkedForDeletionList.GetItems();
		For Each MetadataObjectRow In MetadataRows Do
			ReferenceRows = MetadataObjectRow.GetItems();
			For Each ReferenceRow In ReferenceRows Do
				If ReferenceRow.MarkedFlag Then
					ObjectsToDelete.Add(ReferenceRow.Value);
				EndIf;
			EndDo;
		EndDo;
	EndIf;
	
	SourcePage = Items.FormPages.CurrentPage;
	Items.FormPages.CurrentPage = Items.DeletionResults;
	
	// Perform the deletion
	Found = New ValueTable;
	Try
		ExclusiveAccess = ExclusiveMode();
		If NOT ExclusiveAccess Then 
			SetExclusiveMode(True);
		EndIf;
		DeleteObjects(ObjectsToDelete, True, Found);
		If NOT ExclusiveAccess Then 
			SetExclusiveMode(False);
		EndIf;
	Except
		Items.FormPages.CurrentPage = SourcePage;
		Raise;
	EndTry;
	
	// Build the table of objects that were not deleted
	NonDeletedObjectsTree.GetItems().Clear();
	Tree = FormAttributeToValue("NonDeletedObjectsTree");
	For Each FoundRow In Found Do
		NotDeleted = FoundRow[0];
		Referrer = FoundRow[1];
		ReferrerMetadataPresentation = FoundRow[2].Presentation();
		NotDeletedMetadataValue = NotDeleted.Metadata().FullName();
		NotDeletedMetadataPresentation = NotDeleted.Metadata().Presentation();
		// Metadata branch
		MetadataObjectRow = FindOrAddTreeBranchWithPicture(Tree.Rows, NotDeletedMetadataValue, NotDeletedMetadataPresentation, 0);
		// Branch of the object that was not deleted
		NotDeletedObjectRow = FindOrAddTreeBranchWithPicture(MetadataObjectRow.Rows, NotDeleted, String(NotDeleted), 2);
		// Branch of the reference to the object that was not deleted
		FindOrAddTreeBranchWithPicture(NotDeletedObjectRow.Rows, Referrer, String(Referrer) + " - " + ReferrerMetadataPresentation, 1);
	EndDo;
	Tree.Rows.Sort("Value", True);
	ValueToFormAttribute(Tree, "NonDeletedObjectsTree");
	
	// Check whether the deletion operation is complete
	// Count the objects that were not deleted by counting the second-level branches in the tree
	NotDeletedCount = 0;
	For Each MetadataObjectRow In Tree.Rows Do
		NotDeletedCount = NotDeletedCount + MetadataObjectRow.Rows.Count();
	EndDo;
	
	DeletedCount = ObjectsToDelete.Count() - NotDeletedCount;
	
	ResultText = String(DeletedCount) 
		+ NStr("en = ' objects deleted!'", "en");
	If NotDeletedCount > 0 Then
		ResultText = ResultText + Chars.LF + Chars.LF;
		ResultText = ResultText 
			+ NotDeletedCount 
			+ NStr("en = ' objects cannot be deleted because in the infobase'", "en") 
			+ Chars.LF;
		ResultText = ResultText 
			+ NStr("en = 'other objects refer to them.'", "en");
	EndIf;
	
	If NonDeletedObjectsTree.GetItems().Count() = 0 Then
		// If everything was deleted, finish here: let the user see the result and leave only Close enabled
		Items.NextCommand.Visible         = False;
		Items.DeleteCommand.Visible       = False;
		Items.Close.DefaultButton	    = True;
	Else
		// Some objects were not deleted: allow moving to the failure reasons page
		Items.NextCommand.Visible         = True;
		Items.DeleteCommand.Visible       = False;
		Items.NextCommand.DefaultButton	= True;
	EndIf;
EndProcedure

&AtClient
Procedure SetCheckInList(RowData, Check, CheckParent)
	RowData.Marked = Check;
	
	// Set the check for the child items
	ChildItems = RowData.GetItems();
	For Each Item In ChildItems Do
		SetCheckInList(Item, Check, False);
	EndDo;
	// Check the parent
	Parent = RowData.GetParent();
	If CheckParent And Parent <> Undefined Then 
		ParentCheck = True;
		ChildItems = Parent.GetItems();
		For Each Item In ChildItems Do
			If NOT Item.Marked Then
				ParentCheck = False;
				Break;
			EndIf;
		EndDo;
		If ParentCheck <> Parent.Marked Then
			Parent.Marked = ParentCheck;
		EndIf;
	EndIf;
EndProcedure



