// Tests of CommonModule.PayaIntegration

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Third-party integrations")
		.AddTestSuite("Common module PayaIntegration. Conversions")
			.AddServerTest("StringToHEX", "StringToHEX(). Text, hexadecimal text")
				.WithParameters("ABCD", "41424344")
				.WithParameters("AB", "00004142")
				.WithParameters("", "00000000")
			.AddServerTest("BinaryStrings", "ConvertNumberToBinaryString(). Number, binary text")
				.WithParameters(0, "0")
				.WithParameters(5, "101")
				.WithParameters(255, "11111111")
			.AddServerTest("ConvertBinaryStringToHex", "ConvertBinaryStringToHex(). All digits")
	;

EndProcedure

Procedure StringToHEX(Text, ExpectedText) Export

	YAxUnit.ExpectThat(PayaIntegration.StringToHEX(Text)).Equal(ExpectedText);

EndProcedure

Procedure BinaryStrings(Number, ExpectedBinary) Export

	YAxUnit.ExpectThat(PayaIntegration.ConvertNumberToBinaryString(Number)).Equal(ExpectedBinary);

EndProcedure

Procedure ConvertBinaryStringToHex() Export

	Binary = "0000000100100011010001010110011110001001101010111100110111101111";

	YAxUnit.ExpectThat(PayaIntegration.ConvertBinaryStringToHex(Binary)).Equal("0123456789ABCDEF");

EndProcedure

#EndRegion
