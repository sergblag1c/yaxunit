// Tests of CommonModule.AssemblyClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Inventory")
		.AddTestSuite("Common module AssemblyClientServer. Labor cost allocation")
			.AddServerTest("ReallocateLaborCost_ByWeight", "ReallocateLaborCost(). Distributes the cost of services by percent")
			.AddServerTest("ReallocateLaborCost_OnExpenseAccount", "ReallocateLaborCost(). Clears the cost when it goes to the expense account")
			.AddServerTest("ReallocateLaborCost_Manually", "ReallocateLaborCost(). Keeps the cost entered manually")
			.AddServerTest("AllocateLaborCostInDisassembly_NoServices", "AllocateLaborCostInDisassembly(). Zero cost without services")
	;

EndProcedure

Procedure ReallocateLaborCost_ByWeight() Export

	Document = NewDisassembly("OnMaterialsCost");

	AssemblyClientServer.ReallocateLaborCost(Document);

	YAxUnit.ExpectThat(Document.LineItems[0].LaborCost).Equal(25);
	YAxUnit.ExpectThat(Document.LineItems[1].LaborCost).Equal(75);

EndProcedure

Procedure ReallocateLaborCost_OnExpenseAccount() Export

	Document = NewDisassembly("OnExpenseAccount");

	AssemblyClientServer.ReallocateLaborCost(Document);

	YAxUnit.ExpectThat(Document.LineItems[0].LaborCost).Equal(0);
	YAxUnit.ExpectThat(Document.LineItems[1].LaborCost).Equal(0);

EndProcedure

Procedure ReallocateLaborCost_Manually() Export

	Document = NewDisassembly("OnMaterialsCost");
	Document.AllocateLaborCostManually = True;

	AssemblyClientServer.ReallocateLaborCost(Document);

	YAxUnit.ExpectThat(Document.LineItems[0].LaborCost).Equal(5);

EndProcedure

Procedure AllocateLaborCostInDisassembly_NoServices() Export

	Document = NewDisassembly("OnMaterialsCost");
	Document.Services.Clear();

	AssemblyClientServer.AllocateLaborCostInDisassembly(Document);

	YAxUnit.ExpectThat(Document.LineItems[0].LaborCost).Equal(0);

EndProcedure

#EndRegion

#Region Private

Function NewDisassembly(AllocationTypeName)

	Document = Documents.Disassembly.CreateDocument();
	Document.LaborCostAllocation = Enums.LaborCostAllocationTypes[AllocationTypeName];
	Row = Document.LineItems.Add();
	Row.CostPercent = 25;
	Row.LaborCost   = 5;
	Row = Document.LineItems.Add();
	Row.CostPercent = 75;
	Row.LaborCost   = 5;
	Document.Services.Add().LineTotal = 100;

	Return Document;

EndFunction

#EndRegion
