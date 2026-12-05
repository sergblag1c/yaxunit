
/////////////////////////////////////////////////////////////////////////////////////////
// Exported procedures

&AtClient
Procedure SetEditorParameters(EditableList, FilterParameters) Export
	FilterParametersStructure = GetEventLogFilterValuesByColumn(FilterParameters);
	FilterValues = FilterParametersStructure[FilterParameters];
	
	If TypeOf(FilterValues) = Type("Array") Then
		ListItems = List.GetItems();
		For Each ArrayItem In FilterValues Do
			NewItem = ListItems.Add();
			NewItem.Check = False;
			NewItem.Value = ArrayItem;
			NewItem.Presentation = ArrayItem;
		EndDo;
	ElsIf TypeOf(FilterValues) = Type("Map") Then
		If FilterParameters = "Event" OR FilterParameters = "Metadata" Then 
			// Load as a tree
			For Each MapItem In FilterValues Do
				NewItem = GetTreeBranch(MapItem.Value);
				NewItem.Check = False;
				NewItem.Value = MapItem.Key;
			EndDo;
		Else 
			// Load as a flat list
			ListItems = List.GetItems();
			For Each MapItem In FilterValues Do
				NewItem = ListItems.Add();
				NewItem.Check = False;
				NewItem.Value = MapItem.Key;
				If FilterParameters = "User" Then
					// For users the key is the name
					NewItem.Value = MapItem.Value;
					NewItem.Presentation = MapItem.Value;
					If NewItem.Value = "" Then
						// The default user case
						NewItem.Value = "";
						NewItem.Presentation = NStr("en = '<Default user>'", "en");
					EndIf;
				Else
					NewItem.Presentation = MapItem.Value;
				EndIf;
			EndDo;
		EndIf;
	EndIf;
	
	// Check the tree items that have a match in EditableList
	CheckMatchingItems(List.GetItems(), EditableList);
	
	// If the list has no child items, switch the control into the List mode
	IsTree = False;
	For Each TreeItem In List.GetItems() Do
		If TreeItem.GetItems().Count() > 0 Then 
			IsTree = True;
			Break;
		EndIf;
	EndDo;
	If NOT IsTree Then
		Items.List.Display = TableRepresentation.List;
	EndIf;
EndProcedure

&AtClient
Procedure GetEditedList(EditableList) Export
	EditableList.Clear();
	HasUnchecked = False;
	GetSubtreeList(EditableList, List.GetItems(), HasUnchecked);
	
	If NOT HasUnchecked And EditableList.Count() <> 1 Then
		EditableList.Clear(); // everything is checked, so no filtering is needed
	EndIf;
EndProcedure

/////////////////////////////////////////////////////////////////////////////////////////
// Helper procedures
&AtClient
Function GetTreeBranch(Presentation)
	PathParts = SplitStringByDots(Presentation);
	If PathParts.Count() = 1 Then
		TreeItems = List.GetItems();
		BranchName = PathParts[0];
	Else
		// Build the path to the parent branch from the path fragments
		ParentPathPresentation = "";
		For Index = 0 To PathParts.Count() - 2 Do
			If NOT IsBlankString(ParentPathPresentation) Then
				ParentPathPresentation = ParentPathPresentation + ".";
			EndIf;
			ParentPathPresentation = ParentPathPresentation + PathParts[Index];
		EndDo;
		TreeItems = GetTreeBranch(ParentPathPresentation).GetItems();
		BranchName = PathParts[PathParts.Count() - 1];
	EndIf;
	
	For Each TreeItem In TreeItems Do
		If TreeItem.Presentation = BranchName Then
			Return TreeItem;
		EndIf;
	EndDo;
	// Not found, so it has to be created
	TreeItem = TreeItems.Add();
	TreeItem.Presentation = BranchName;
	TreeItem.Check = False;
	Return TreeItem;
EndFunction

// Splits a string into an array of strings using the dot as a separator
&AtClient
Function SplitStringByDots(Val Presentation)
	Parts = New Array;
	While True Do
		Presentation = TrimAll(Presentation);
		DotPosition = Find(Presentation, ".");
		If DotPosition > 0 Then
			Part = TrimAll(Left(Presentation, DotPosition - 1));
			Parts.Add(Part);
			Presentation = Mid(Presentation, DotPosition + 1);
		Else
			Parts.Add(TrimAll(Presentation));
			Break;
		EndIf;
	EndDo;
	Return Parts;
EndFunction

&AtServer
Function GetEventLogFilterValuesByColumn(FilterParameters)
	Return GetEventLogFilterValues(FilterParameters);
EndFunction

&AtClient
Procedure GetSubtreeList(EditableList, TreeItems, HasUnchecked)
	For Each TreeItem In TreeItems Do
		If TreeItem.GetItems().Count() <> 0 Then
			GetSubtreeList(EditableList, TreeItem.GetItems(), HasUnchecked);
		Else
			If TreeItem.Check Then
				NewListItem = EditableList.Add();
				NewListItem.Value      = TreeItem.Value;
				NewListItem.Presentation = BuildPresentation(TreeItem);
			Else
				HasUnchecked = True;
			EndIf;
		EndIf;
	EndDo;
EndProcedure

&AtClient
Procedure CheckMatchingItems(TreeItems, EditableList)
	If EditableList.Count() = 0 Then
		// An empty list effectively means "All"
		SetCheckMarks(True);
		Return;
	EndIf;

	For Each TreeItem In TreeItems Do
		If TreeItem.GetItems().Count() <> 0 Then 
			CheckMatchingItems(TreeItem.GetItems(), EditableList);
		Else
			BuiltPresentation = BuildPresentation(TreeItem);
			For Each ListItem In EditableList Do
				If BuiltPresentation = ListItem.Presentation Then
					SetTreeItemCheck(TreeItem, True);
					Break;
				EndIf;
			EndDo;
		EndIf;
	EndDo;
EndProcedure

&AtClient
Procedure SetTreeItemCheck(TreeItem, Check, CheckParentState = True)
	TreeItem.Check = Check;
	// Check all the child items of the tree
	For Each ChildTreeItem In TreeItem.GetItems() Do
		SetTreeItemCheck(ChildTreeItem, Check, False);
	EndDo;
	// Verify whether the parent state has to change
	If CheckParentState Then
		CheckBranchCheckState(TreeItem.GetParent());
	EndIf;
EndProcedure

&AtClient
Procedure CheckBranchCheckState(Branch)
	If Branch = Undefined Then 
		Return;
	EndIf;
	ChildBranches = Branch.GetItems();
	If ChildBranches.Count() = 0 Then
		Return;
	EndIf;
	
	HasChecked = False;
	HasUncheckedChild = False;
	For Each ChildBranch In ChildBranches Do
		If ChildBranch.Check Then
			HasChecked = True;
			If HasUncheckedChild Then
				Break;
			EndIf;
		Else
			HasUncheckedChild = True;
			If HasChecked Then
				Break;
			EndIf;
		EndIf;
	EndDo;
	
	If HasChecked Then
		If HasUncheckedChild Then
			// Both checked and unchecked children: uncheck the branch itself if needed and check its parent
			If Branch.Check Then
				Branch.Check = False;
				CheckBranchCheckState(Branch.GetParent());
			EndIf;
		Else
			// All the children are checked
			If NOT Branch.Check Then
				Branch.Check = True;
				CheckBranchCheckState(Branch.GetParent());
			EndIf;
		EndIf;
	Else
		// All the children are unchecked
		If Branch.Check Then
			Branch.Check = False;
			CheckBranchCheckState(Branch.GetParent());
		EndIf;
	EndIf;
EndProcedure

&AtClient
Function BuildPresentation(TreeItem)
	If TreeItem = Undefined Then 
		Return "";
	EndIf;
	If TreeItem.GetParent() = Undefined Then
		Return TreeItem.Presentation;
	EndIf;
	Return BuildPresentation(TreeItem.GetParent()) + "." + TreeItem.Presentation;
EndFunction

&AtClient
Procedure SetCheckMarks(CheckValue)
	For Each TreeItem In List.GetItems() Do
		SetTreeItemCheck(TreeItem, CheckValue, False);
	EndDo;
EndProcedure

/////////////////////////////////////////////////////////////////////////////////////////
// Event handlers
&AtClient
Procedure SetAllChecks(Command)
	SetCheckMarks(True);
EndProcedure

&AtClient
Procedure ClearAllChecks(Command)
	SetCheckMarks(False);
EndProcedure

&AtClient
Procedure CheckedOnChange(Element)
	SetTreeItemCheck(Items.List.CurrentData, Items.List.CurrentData.Check);
EndProcedure
