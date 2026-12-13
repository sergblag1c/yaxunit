// Tests of CommonModule.Cryptography

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Common utilities")
		.AddTestSuite("Common module Cryptography. All methods")
			.AddServerTest("Hash", "Hash(). SHA-256 of a known text")
			.AddServerTest("HMAC", "HMAC(). Short key and a key longer than the block")
	;

EndProcedure

Procedure Hash() Export

	Result = Cryptography.Hash(GetBinaryDataFromString("abc"), HashFunction.SHA256);

	YAxUnit.ExpectThat(GetHexStringFromBinaryData(Result))
		.Equal("BA7816BF8F01CFEA414140DE5DAE2223B00361A396177A9CB410FF61F20015AD");

EndProcedure

// The expected values are the test cases 2 and 6 from RFC 4231.
Procedure HMAC() Export

	Result = Cryptography.HMAC(
		GetBinaryDataFromString("Jefe"), GetBinaryDataFromString("what do ya want for nothing?"), HashFunction.SHA256);
	YAxUnit.ExpectThat(GetHexStringFromBinaryData(Result))
		.Equal("5BDCC146BF60754E6A042426089575C75A003F089D2739839DEC58B964EC3843");

	LongKey = GetBinaryDataFromHexString(StringFunctionsClientServerACS.GenerateCharacterString("AA", 131));
	Result  = Cryptography.HMAC(
		LongKey, GetBinaryDataFromString("Test Using Larger Than Block-Size Key - Hash Key First"), HashFunction.SHA256);
	YAxUnit.ExpectThat(GetHexStringFromBinaryData(Result))
		.Equal("60E431591EE0B67F0D8A26AACBF5B77F8E0BC6213728C5140546040F0EE37F54");

EndProcedure

#EndRegion
