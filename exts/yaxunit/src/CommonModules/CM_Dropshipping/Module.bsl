// Tests of CommonModule.Dropshipping

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Sales")
		.AddTestSuite("Common module Dropshipping. AdjustCheckedAttributes()")
			.AddServerTest("AdjustCheckedAttributes", "AdjustCheckedAttributes(). Dropship is used, checked attributes")
				.WithParameters(True, "Company,DropshipCompany,DropshipShipTo")
				.WithParameters(False, "Company,ShipTo")
	;

EndProcedure

Procedure AdjustCheckedAttributes(UseDropship, ExpectedNames) Export

	CheckedAttributes = StrSplit("Company,ShipTo", ",");

	Dropshipping.AdjustCheckedAttributes(UseDropship, CheckedAttributes);

	YAxUnit.ExpectThat(StrConcat(CheckedAttributes, ",")).Equal(ExpectedNames);

EndProcedure

#EndRegion
