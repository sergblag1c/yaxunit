// Tests of CommonModule.YodleeAPIv1_1

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Banking")
		.AddTestSuite("Common module YodleeAPIv1_1. GetDatasetInfo()")
			.AddServerTest("GetDatasetInfo", "GetDatasetInfo(). Finds a dataset by name")
	;

EndProcedure

Procedure GetDatasetInfo() Export

	Datasets = New Array;
	Datasets.Add(New Structure("name, status", "BASIC", "A"));
	Datasets.Add(New Structure("name, status", "OTHER", "B"));

	YAxUnit.ExpectThat(YodleeAPIv1_1.GetDatasetInfo(Datasets, "OTHER").status).Equal("B");
	YAxUnit.ExpectThat(YodleeAPIv1_1.GetDatasetInfo(Datasets, "MISSING")).IsUndefined();

EndProcedure

#EndRegion
