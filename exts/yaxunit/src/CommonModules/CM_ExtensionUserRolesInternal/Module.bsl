// Tests of CommonModule.ExtensionUserRolesInternal

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Administration and access")
		.AddTestSuite("Common module ExtensionUserRolesInternal. Access of a group")
			.AddServerTest("RowAccessLevel", "RowAccessLevel(). Levels of nested rows, level of the group")
				.WithParameters("2,2", 2)
				.WithParameters("0,0", 0)
				.WithParameters("1,2", -1)
				.WithParameters("2,-1", -1)
				.WithParameters("2,-2", 2)
				.WithParameters("", 0)
			.AddServerTest("RowAccessLevel_Required", "RowAccessLevel(). Required rows do not change the level of the group")
			.AddServerTest("RowAccessRight", "RowAccessRight(). Rights of nested rows, right of the group")
				.WithParameters("View,View", "View")
				.WithParameters("FullAccess", "FullAccess")
				.WithParameters("View,FullAccess", "Custom")
				.WithParameters("", "NoAccess")
			.AddServerTest("AccessMaps", "AccessLevelMapByAccessRight() and AccessRightMapByAccessLevel(). Are inverse to each other")
	;

EndProcedure

Procedure RowAccessLevel(Levels, ExpectedLevel) Export

	Tree  = NewTree();
	Group = Tree.Rows.Add();
	For Each Level In StrSplit(Levels, ",", False) Do
		Group.Rows.Add().AccessLevel = Number(Level);
	EndDo;

	YAxUnit.ExpectThat(ExtensionUserRolesInternal.RowAccessLevel(Group)).Equal(ExpectedLevel);

EndProcedure

Procedure RowAccessLevel_Required() Export

	Tree  = NewTree();
	Group = Tree.Rows.Add();
	Row = Group.Rows.Add();
	Row.AccessLevel      = 2;
	Row.IsRequiredAccess = True;
	Group.Rows.Add().AccessLevel = 1;

	YAxUnit.ExpectThat(ExtensionUserRolesInternal.RowAccessLevel(Row)).Equal(-2);
	YAxUnit.ExpectThat(ExtensionUserRolesInternal.RowAccessLevel(Group)).Equal(1);

EndProcedure

Procedure RowAccessRight(Rights, ExpectedRight) Export

	Tree  = NewTree();
	Group = Tree.Rows.Add();
	For Each Right In StrSplit(Rights, ",", False) Do
		Group.Rows.Add().AccessRight = Enums.AccessValue[Right];
	EndDo;

	Expected = ?(ExpectedRight = "Custom", "Custom", Undefined);
	If Expected = Undefined Then
		Expected = Enums.AccessValue[ExpectedRight];
	EndIf;
	YAxUnit.ExpectThat(ExtensionUserRolesInternal.RowAccessRight(Group)).Equal(Expected);

EndProcedure

Procedure AccessMaps() Export

	Levels = ExtensionUserRolesInternal.AccessLevelMapByAccessRight();

	For Each Item In ExtensionUserRolesInternal.AccessRightMapByAccessLevel() Do
		YAxUnit.ExpectThat(Levels[Item.Value], Item.Key).Equal(Item.Key);
	EndDo;
	YAxUnit.ExpectThat(Levels[Enums.AccessValue.EmptyRef()]).Equal(0);

EndProcedure

#EndRegion

#Region Private

Function NewTree()

	Result = New ValueTree;
	Result.Columns.Add("AccessLevel");
	Result.Columns.Add("AccessRight");
	Result.Columns.Add("IsRequiredAccess");

	Return Result;

EndFunction

#EndRegion
