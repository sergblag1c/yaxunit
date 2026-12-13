// Tests of CommonModule.Yodlee

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Banking")
		.AddTestSuite("Common module Yodlee. Constants and container types")
			.AddServerTest("StatusStrings", "ActiveStatusString() and InactiveStatusString(). Return the Yodlee status names")
			.AddServerTest("GetYodleeContainerType", "GetYodleeContainerType(). Yodlee type, enumeration value")
				.WithParameters("bank", "Bank")
				.WithParameters("BANK", "Bank")
				.WithParameters("credits", "Credit_Card")
			.AddServerTest("GetYodleeContainerType_Unknown", "GetYodleeContainerType(). Raises an exception for an unknown type")
	;

EndProcedure

Procedure StatusStrings() Export

	YAxUnit.ExpectThat(Yodlee.ActiveStatusString()).Equal("ACTIVE");
	YAxUnit.ExpectThat(Yodlee.InactiveStatusString()).Equal("INACTIVE");

EndProcedure

Procedure GetYodleeContainerType(ContainerType, ExpectedName) Export

	YAxUnit.ExpectThat(Yodlee.GetYodleeContainerType(ContainerType)).Equal(Enums.YodleeContainerTypes[ExpectedName]);

EndProcedure

Procedure GetYodleeContainerType_Unknown() Export

	YAxUnit.ExpectThat(Yodlee).Method("GetYodleeContainerType").Parameter("stocks").ThrowsException("Illegal FI container type");

EndProcedure

#EndRegion
