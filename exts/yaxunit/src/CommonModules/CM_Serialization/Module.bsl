// Tests of CommonModule.Serialization

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Common utilities")
		.AddTestSuite("Common module Serialization. All methods")
			.AddServerTest("SerializeAndDeserialize", "Serialize() and Deserialize(). Restore the value")
			.AddServerTest("TransferString", "GetTransferString() and GetDataFromString(). Restore a value table")
	;

EndProcedure

Procedure SerializeAndDeserialize() Export

	Result = Serialization.Deserialize(Serialization.Serialize(New Structure("Number", 5)));

	YAxUnit.ExpectThat(Result.Number).Equal(5);

EndProcedure

Procedure TransferString() Export

	Table = New ValueTable;
	Table.Columns.Add("Code");
	Table.Add().Code = "A";

	Result = Serialization.GetDataFromString(Serialization.GetTransferString(Table));

	YAxUnit.ExpectThat(Result.Count()).Equal(1);
	YAxUnit.ExpectThat(Result[0].Code).Equal("A");

EndProcedure

#EndRegion
