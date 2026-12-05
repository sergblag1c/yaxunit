//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2025 BIA-Technologies Limited Liability Company
//
//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//
//©///////////////////////////////////////////////////////////////////////////©//

#Region Internal

// Test scenario registration
//
Procedure ExecutableScenarios() Export
	YAxTests
		.AddTest("Attribute")
		.AddTest("Property")
		.AddTest("Equal")
		.AddTest("NotEqual")
		.AddTest("Filled")
		.AddTest("NotFilled")
		.AddTest("Empty")
		.AddTest("GreaterThan")
		.AddTest("GreaterOrEqual")
		.AddTest("LessThan")
		.AddTest("LessOrEqual")
		.AddTest("HasType")
		.AddTest("HasTypeOtherThan")
		.AddTest("HasLength")
		.AddTest("HasLengthOtherThan")
		.AddTest("HasProperty")
		.AddTest("DoesNotHaveProperty")
		.AddTest("Contains")
		.AddTest("DoesNotContain")
		.AddTest("ContainsStringByPattern")
		.AddTest("DoesNotContainStringByPattern")
		.AddTest("InList")
		.AddTest("Between")
		.AddTest("BetweenInclusive")
		.AddTest("BetweenExclusive")
		.AddTest("BetweenIncludingStart")
		.AddTest("BetweenIncludingEnd")
		.AddTest("Get")
		.AddTest("Expressions")
		.AddTest("InitializeFromArray")
		.AddTest("InitializeFromPredicate");
EndProcedure

// Test of the Attribute method
//
Procedure Attribute() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Code")
		.Equal("001")
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].AttributeName").Equal("Code")
		.Property("[0].ComparisonType").Equal("Equal")
		.Property("[0].Value").Equal("001");
EndProcedure

// Test of the Property method
//
Procedure Property() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Property("Description")
		.Equal("Test")
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].AttributeName").Equal("Description")
		.Property("[0].ComparisonType").Equal("Equal")
		.Property("[0].Value").Equal("Test");
EndProcedure

// Test of the Equal method
//
Procedure Equal() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Code")
		.Equal("001")
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("Equal")
		.Property("[0].Value").Equal("001");
EndProcedure

// Test of the NotEqual method
//
Procedure NotEqual() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Code")
		.NotEqual("002")
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("NotEqual")
		.Property("[0].Value").Equal("002");
EndProcedure

// Test of the Filled method
//
Procedure Filled() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Code")
		.Filled()
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("Filled");
EndProcedure

// Test of the NotFilled method
//
Procedure NotFilled() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Comment")
		.NotFilled()
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("NotFilled");
EndProcedure

// Test of the Empty method
//
Procedure Empty() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Comment")
		.Empty()
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("NotFilled");
EndProcedure

// Test of the GreaterThan method
//
Procedure GreaterThan() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Quantity")
		.GreaterThan(5)
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("Greater")
		.Property("[0].Value").Equal(5);
EndProcedure

// Test of the GreaterOrEqual method
//
Procedure GreaterOrEqual() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Quantity")
		.GreaterOrEqual(10)
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("GreaterOrEqual")
		.Property("[0].Value").Equal(10);
EndProcedure

// Test of the LessThan method
//
Procedure LessThan() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Quantity")
		.LessThan(15)
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("Less")
		.Property("[0].Value").Equal(15);
EndProcedure

// Test of the LessOrEqual method
//
Procedure LessOrEqual() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Quantity")
		.LessOrEqual(10)
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("LessOrEqual")
		.Property("[0].Value").Equal(10);
EndProcedure

// Test of the HasType method
//
Procedure HasType() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Quantity")
		.HasType(Type("Number"))
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("HasType")
		.Property("[0].Value").Equal(Type("Number"));
EndProcedure

// Test of the HasTypeOtherThan method
//
Procedure HasTypeOtherThan() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Quantity")
		.HasTypeOtherThan(Type("String"))
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("NotHasType")
		.Property("[0].Value").Equal(Type("String"));
EndProcedure

// Test of the HasLength method
//
Procedure HasLength() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Code")
		.HasLength(3)
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("HasLength")
		.Property("[0].Value").Equal(3);
EndProcedure

// Test of the HasLengthOtherThan method
//
Procedure HasLengthOtherThan() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Code")
		.HasLengthOtherThan(2)
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("NotHasLength")
		.Property("[0].Value").Equal(2);
EndProcedure

// Test of the HasProperty method
//
Procedure HasProperty() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Data")
		.HasProperty("Code")
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("HasProperty")
		.Property("[0].Value").Equal("Code");
EndProcedure

// Test of the DoesNotHaveProperty method
//
Procedure DoesNotHaveProperty() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Data")
		.DoesNotHaveProperty("Comment")
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("NotHasProperty")
		.Property("[0].Value").Equal("Comment");
EndProcedure

// Test of the Contains method
//
Procedure Contains() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Description")
		.Contains("Test")
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("Contains")
		.Property("[0].Value").Equal("Test");
EndProcedure

// Test of the DoesNotContain method
//
Procedure DoesNotContain() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Description")
		.DoesNotContain("Error")
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("NotContains")
		.Property("[0].Value").Equal("Error");
EndProcedure

// Test of the ContainsStringByPattern method
//
Procedure ContainsStringByPattern() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Code")
		.ContainsStringByPattern("\d{3}")
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("ContainsStringByPattern")
		.Property("[0].Value").Equal("\d{3}");
EndProcedure

// Test of the DoesNotContainStringByPattern method
//
Procedure DoesNotContainStringByPattern() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Code")
		.DoesNotContainStringByPattern("[A-Z]")
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("NotContainsStringByPattern")
		.Property("[0].Value").Equal("[A-Z]");
EndProcedure

// Test of the InList method
//
Procedure InList() Export
	// Preparation
	CodeList = New Array;
	CodeList.Add("001");
	CodeList.Add("002");
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Code")
		.InList(CodeList)
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("InList")
		.Property("[0].Value").Equal(CodeList);
EndProcedure

// Test of the Between method
//
Procedure Between() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Quantity")
		.Between(5, 15)
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("BetweenIncludingBounds")
		.Property("[0].Value").Equal(5)
		.Property("[0].IntervalEnd").Equal(15);
EndProcedure

// Test of the BetweenInclusive method
//
Procedure BetweenInclusive() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Quantity")
		.BetweenInclusive(5, 15)
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("BetweenIncludingBounds")
		.Property("[0].Value").Equal(5)
		.Property("[0].IntervalEnd").Equal(15);
EndProcedure

// Test of the BetweenExclusive method
//
Procedure BetweenExclusive() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Quantity")
		.BetweenExclusive(5, 15)
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("BetweenExcludingBounds")
		.Property("[0].Value").Equal(5)
		.Property("[0].IntervalEnd").Equal(15);
EndProcedure

// Test of the BetweenIncludingStart method
//
Procedure BetweenIncludingStart() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Quantity")
		.BetweenIncludingStart(5, 15)
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("BetweenIncludingStart")
		.Property("[0].Value").Equal(5)
		.Property("[0].IntervalEnd").Equal(15);
EndProcedure

// Test of the BetweenIncludingEnd method
//
Procedure BetweenIncludingEnd() Export
	
	// Execution
	Predicate = YAxUnit.Predicate()
		.Attribute("Quantity")
		.BetweenIncludingEnd(5, 15)
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate)
		.Property("[0].ComparisonType").Equal("BetweenIncludingEnd")
		.Property("[0].Value").Equal(5)
		.Property("[0].IntervalEnd").Equal(15);
EndProcedure

// Test of the Get method
//
Procedure Get() Export
	
	// Execution
	Predicate1 = YAxUnit.Predicate()
		.Attribute("Code")
		.Equal("001")
		.Get();
		
	Predicate2 = YAxUnit.Predicate()
		.Attribute("Code")
		.Equal("001")
		.Get();
	
	// Check
	YAxUnit.ExpectThat(Predicate1)
		.Property("[0].AttributeName").Equal(Predicate2[0].AttributeName)
		.Property("[0].ComparisonType").Equal(Predicate2[0].ComparisonType)
		.Property("[0].Value").Equal(Predicate2[0].Value);
EndProcedure

// Test of the Expressions method
//
Procedure Expressions() Export
	// Preparation
	Expressions = YAxPredicates.Expressions();
	
	// Check
	YAxUnit.ExpectThat(Expressions)
		.Property("Equal").Equal("Equal")
		.Property("NotEqual").Equal("NotEqual")
		.Property("Filled").Equal("Filled")
		.Property("NotFilled").Equal("NotFilled")
		.Property("Greater").Equal("Greater")
		.Property("GreaterOrEqual").Equal("GreaterOrEqual")
		.Property("Less").Equal("Less")
		.Property("LessOrEqual").Equal("LessOrEqual")
		.Property("HasType").Equal("HasType")
		.Property("NotHasType").Equal("NotHasType")
		.Property("HasLength").Equal("HasLength")
		.Property("NotHasLength").Equal("NotHasLength")
		.Property("HasProperty").Equal("HasProperty")
		.Property("NotHasProperty").Equal("NotHasProperty")
		.Property("Contains").Equal("Contains")
		.Property("NotContains").Equal("NotContains")
		.Property("ContainsStringByPattern").Equal("ContainsStringByPattern")
		.Property("NotContainsStringByPattern").Equal("NotContainsStringByPattern")
		.Property("InList").Equal("InList")
		.Property("BetweenIncludingBounds").Equal("BetweenIncludingBounds")
		.Property("BetweenExcludingBounds").Equal("BetweenExcludingBounds")
		.Property("BetweenIncludingStart").Equal("BetweenIncludingStart")
		.Property("BetweenIncludingEnd").Equal("BetweenIncludingEnd");
	
EndProcedure

// Test of predicate Initialization from an array
//
Procedure InitializeFromArray() Export
	
	// Preparation
	PredicateArray = New Array;
	PredicateArray.Add(YAxFactory.PredicateExpression("Equal", "Code", "001"));
	PredicateArray.Add(YAxFactory.PredicateExpression("Greater", "Quantity", 0));
	
	// Execution
	Predicate = YAxUnit.Predicate(PredicateArray);
	
	// Check
	YAxUnit.ExpectThat(Predicate.Get())
		.HasLength(2)
		.Property("[0].ComparisonType").Equal("Equal")
		.Property("[0].AttributeName").Equal("Code")
		.Property("[0].Value").Equal("001")
		.Property("[1].ComparisonType").Equal("Greater")
		.Property("[1].AttributeName").Equal("Quantity")
		.Property("[1].Value").Equal(0);
	
EndProcedure

// Test of predicate Initialization from an existing predicate
//
Procedure InitializeFromPredicate() Export
	
	// Preparation
	SourcePredicate = YAxUnit.Predicate()
		.Attribute("Code").Equal("001")
		.Attribute("Quantity").GreaterThan(0);
	
	// Execution
	NewPredicate = YAxUnit.Predicate(SourcePredicate);
	
	// Check
	YAxUnit.ExpectThat(NewPredicate.Get())
		.HasLength(2)
		.Property("[0].ComparisonType").Equal("Equal")
		.Property("[0].AttributeName").Equal("Code")
		.Property("[0].Value").Equal("001")
		.Property("[1].ComparisonType").Equal("Greater")
		.Property("[1].AttributeName").Equal("Quantity")
		.Property("[1].Value").Equal(0);
	
EndProcedure

#EndRegion
