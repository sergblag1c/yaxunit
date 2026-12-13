// Tests of CommonModule.Categorization

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Banking")
		.AddTestSuite("Common module Categorization. ConvertAmountConditionToAmountLimits()")
			.AddServerTest("ConvertAmountConditionToAmountLimits", "ConvertAmountConditionToAmountLimits(). Amount type, comparison, limits for 100")
				.WithParameters("ApplyToCashInflow", "Equal", 99.99, 100.01)
				.WithParameters("ApplyToCashInflow", "Greater", 100, 99999999999999.99)
				.WithParameters("ApplyToCashInflow", "Less", 0, 100)
				.WithParameters("ApplyToCashOutflow", "Equal", -100.01, -99.99)
				.WithParameters("ApplyToCashOutflow", "Greater", -99999999999999.99, -100)
				.WithParameters("ApplyToCashOutflow", "Less", -100, 0)
			.AddServerTest("ConvertAmountConditionToAmountLimits_NoType", "ConvertAmountConditionToAmountLimits(). Zero limits without an amount type")
		.AddTestSuite("Common module Categorization. ConvertAmountLimitsToAmountCondition()")
			.AddServerTest("ConvertAmountLimitsToAmountCondition", "ConvertAmountLimitsToAmountCondition(). Restores the condition from its limits: amount type, comparison")
				.WithParameters("ApplyToCashInflow", "Equal")
				.WithParameters("ApplyToCashInflow", "Greater")
				.WithParameters("ApplyToCashInflow", "Less")
				.WithParameters("ApplyToCashOutflow", "Equal")
				.WithParameters("ApplyToCashOutflow", "Greater")
				.WithParameters("ApplyToCashOutflow", "Less")
			.AddServerTest("ConvertAmountLimitsToAmountCondition_NoLimits", "ConvertAmountLimitsToAmountCondition(). Empty amount type without limits")
		.AddTestSuite("Common module Categorization. Other methods")
			.AddServerTest("FillAmountComparisonTypeList", "FillAmountComparisonTypeList(). Adds three comparison types")
			.AddServerTest("GetSplitAnalyticsFromString_Empty", "GetSplitAnalyticsFromString(). No split for an empty string")
			.AddServerTest("PutSplitAnalyticsToString_NoSplit", "PutSplitAnalyticsToString(). Empty string when there is no split")
	;

EndProcedure

#Region ConvertAmountConditionToAmountLimits

Procedure ConvertAmountConditionToAmountLimits(AmountTypeName, ComparisonName, LowerLimit, UpperLimit) Export

	Result = Categorization.ConvertAmountConditionToAmountLimits(
		Enums.CategorizationAmountType[AmountTypeName], ComparisonType[ComparisonName], 100);

	YAxUnit.ExpectThat(Result.AmountLowerLimit).Equal(LowerLimit);
	YAxUnit.ExpectThat(Result.AmountUpperLimit).Equal(UpperLimit);

EndProcedure

Procedure ConvertAmountConditionToAmountLimits_NoType() Export

	Result = Categorization.ConvertAmountConditionToAmountLimits(
		Enums.CategorizationAmountType.EmptyRef(), ComparisonType.Equal, 100);

	YAxUnit.ExpectThat(Result.AmountLowerLimit).Equal(0);
	YAxUnit.ExpectThat(Result.AmountUpperLimit).Equal(0);

EndProcedure

#EndRegion

#Region ConvertAmountLimitsToAmountCondition

Procedure ConvertAmountLimitsToAmountCondition(AmountTypeName, ComparisonName) Export

	AmountType = Enums.CategorizationAmountType[AmountTypeName];
	Comparison = ComparisonType[ComparisonName];
	Limits     = Categorization.ConvertAmountConditionToAmountLimits(AmountType, Comparison, 100);

	Result = Categorization.ConvertAmountLimitsToAmountCondition(Limits.AmountLowerLimit, Limits.AmountUpperLimit);

	YAxUnit.ExpectThat(Result.AmountType).Equal(AmountType);
	YAxUnit.ExpectThat(Result.AmountComparisonType = Comparison).IsTrue();
	YAxUnit.ExpectThat(Result.AmountLimit).Equal(100);

EndProcedure

Procedure ConvertAmountLimitsToAmountCondition_NoLimits() Export

	Result = Categorization.ConvertAmountLimitsToAmountCondition(0, 0);

	YAxUnit.ExpectThat(Result.AmountType).Equal(Enums.CategorizationAmountType.EmptyRef());
	YAxUnit.ExpectThat(Result.AmountLimit).Equal(0);

EndProcedure

#EndRegion

#Region Othermethods

Procedure FillAmountComparisonTypeList() Export

	ChoiceList = New ValueList;

	Categorization.FillAmountComparisonTypeList(ChoiceList);

	YAxUnit.ExpectThat(ChoiceList.Count()).Equal(3);
	YAxUnit.ExpectThat(ChoiceList.FindByValue(ComparisonType.Equal) <> Undefined).IsTrue();
	YAxUnit.ExpectThat(ChoiceList.FindByValue(ComparisonType.Greater) <> Undefined).IsTrue();
	YAxUnit.ExpectThat(ChoiceList.FindByValue(ComparisonType.Less) <> Undefined).IsTrue();

EndProcedure

Procedure GetSplitAnalyticsFromString_Empty() Export

	YAxUnit.ExpectThat(Categorization.GetSplitAnalyticsFromString(""))
		.Property("SplitAnalytics").IsFalse()
		.Property("SplitType").Equal(0);

EndProcedure

Procedure PutSplitAnalyticsToString_NoSplit() Export

	YAxUnit.ExpectThat(Categorization.PutSplitAnalyticsToString(False, 0, Undefined, Undefined)).Equal("");

EndProcedure

#EndRegion

#EndRegion
