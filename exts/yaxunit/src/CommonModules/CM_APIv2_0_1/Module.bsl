// Tests of CommonModule.APIv2_0_1

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("API, webhooks and data mart")
		.AddTestSuite("Common module APIv2_0_1. Names of enumeration values")
			.AddServerTest("EnumNames", "GetEnumCIDNameByValue() and GetEnumValueByCIDName(). Restore every value of the enumeration")
				.WithParameters("AccountTypes")
				.WithParameters("AssemblyStatuses")
				.WithParameters("AutoassemblyStrategy")
				.WithParameters("BudgetTypes")
				.WithParameters("CashBasisAccountingMethod")
				.WithParameters("CashFlowSections")
				.WithParameters("CreditApplyingMethods")
				.WithParameters("CreditApplyingOperationTypes")
				.WithParameters("DiscountTaxability")
				.WithParameters("DiscountType")
				.WithParameters("FOB")
				.WithParameters("InventoryCosting")
				.WithParameters("InventoryTypes")
				.WithParameters("InvoiceStatuses")
				.WithParameters("LaborCostAllocationTypes")
				.WithParameters("LandedCostAllocationTypes")
				.WithParameters("LotsSerialNumbersStatus")
				.WithParameters("ProjectStatus")
				.WithParameters("ProjectType")
				.WithParameters("ReturnTypes")
				.WithParameters("SalesTaxAddresses")
				.WithParameters("TimeTrackStatus")
			.AddServerTest("EnumNames_AccountingMethod", "GetEnumCIDNameByValue() and GetEnumValueByCIDName(). CURRENT BEHAVIOR: do not find values of AccountingMethod")
			.AddServerTest("EnumNames_Empty", "GetEnumCIDNameByValue() and GetEnumValueByCIDName(). Empty values")
		.AddTestSuite("Common module APIv2_0_1. ProcessVoidParameters()")
			.AddServerTest("ProcessVoidParameters", "ProcessVoidParameters(). Void date, resulting date, number of errors")
				.WithParameters("2024-01-20T00:00:00", '20240120', 0)
				.WithParameters("ABC", '20240115', 1)
				.WithParameters(Undefined, '20240115', 0)
			.AddServerTest("ProcessVoidParameters_OtherObject", "ProcessVoidParameters(). Undefined for an object without voiding parameters")
	;

EndProcedure

#Region Namesofenumerationvalues

Procedure EnumNames(EnumName) Export

	For Each Item In Metadata.Enums[EnumName].EnumValues Do
		Value = Enums[EnumName][Item.Name];

		Name = APIv2_0_1.GetEnumCIDNameByValue(Value);

		YAxUnit.ExpectThat(IsBlankString(Name), Item.Name).IsFalse();
		YAxUnit.ExpectThat(APIv2_0_1.GetEnumValueByCIDName(Name, Enums[EnumName]), Item.Name).Equal(Value);
	EndDo;

EndProcedure

// The branch for AccountingMethod uses the map of another enumeration.
Procedure EnumNames_AccountingMethod() Export

	YAxUnit.ExpectThat(APIv2_0_1.GetEnumCIDNameByValue(Enums.AccountingMethod.Accrual)).IsUndefined();
	YAxUnit.ExpectThat(APIv2_0_1.GetEnumValueByCIDName("Accrual", Enums.AccountingMethod)).IsUndefined();

EndProcedure

Procedure EnumNames_Empty() Export

	YAxUnit.ExpectThat(APIv2_0_1.GetEnumCIDNameByValue(Enums.FOB.EmptyRef())).Equal("");
	YAxUnit.ExpectThat(APIv2_0_1.GetEnumValueByCIDName("", Enums.FOB)).Equal(Enums.FOB.EmptyRef());

EndProcedure

#EndRegion

#Region ProcessVoidParameters

Procedure ProcessVoidParameters(VoidDate, ExpectedDate, ExpectedErrors) Export

	JSONData = New Structure;
	If VoidDate <> Undefined Then
		JSONData.Insert("VoidDate", VoidDate);
	EndIf;
	Errors = API.GetAllertsStructure();

	Result = APIv2_0_1.ProcessVoidParameters(VoidRequest("CashReceipts"), JSONData, Errors);

	YAxUnit.ExpectThat(Result.VoidDate).Equal(ExpectedDate);
	YAxUnit.ExpectThat(Errors.Errors.Count()).Equal(ExpectedErrors);

EndProcedure

Procedure ProcessVoidParameters_OtherObject() Export

	YAxUnit.ExpectThat(APIv2_0_1.ProcessVoidParameters(VoidRequest("SalesInvoices"), New Structure, Undefined)).IsUndefined();

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function VoidRequest(BaseObject)

	VoidParameters = New Structure("UpdateObject", New Structure("Date", '20240115'));

	Return New Structure("BaseObject, VoidParameters", BaseObject, VoidParameters);

EndFunction

#EndRegion
