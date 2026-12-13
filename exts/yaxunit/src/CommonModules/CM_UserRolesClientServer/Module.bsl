// Tests of CommonModule.UserRolesClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Administration and access")
		.AddTestSuite("Common module UserRolesClientServer. GetMetadataObjectGroupMapping()")
			.AddServerTest("GetMetadataObjectGroupMapping", "GetMetadataObjectGroupMapping(). Different groups, the default group is one of them")
	;

EndProcedure

Procedure GetMetadataObjectGroupMapping() Export

	Result = UserRolesClientServer.GetMetadataObjectGroupMapping();
	Groups = New Array;
	For Each Item In Result Do
		YAxUnit.ExpectThat(Groups.Find(Item.Value), Item.Key).IsUndefined();
		Groups.Add(Item.Value);
	EndDo;

	YAxUnit.ExpectThat(Groups.Count()).Equal(5);
	YAxUnit.ExpectThat(Groups.Find(UserRolesClientServer.GetDefaultGroup())).IsNotUndefined();

EndProcedure

#EndRegion
