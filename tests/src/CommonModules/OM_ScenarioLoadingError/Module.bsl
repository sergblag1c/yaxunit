//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2023 BIA-Technologies Limited Liability Company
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

Procedure ExecutableScenarios() Export

Return; // TODO Revive after passing additional parameters is implemented
YAxTests
	// Adding a test to the default test suite with the test presentation specified
	.AddTest("TestMethod3", "Test method 3")
	// Adding a client test to the default test suite
	.AddClientTest("TestMethod4")
	// Adding a client test to the default test suite
	.AddServerTest("TestMethod4")
	
	.AddTestSuite("TestSuite")
		.AddTest("TestMethod")
		.AddTest("TestMethod2")
		.AddTest("TestMethod5", , "Tag1")
	// Creating a test suite with a list of tags
	.AddTestSuite("Test suite 2", "Tag1, Tag2")
	// Adding a test to the created test suite with tags that will be merged with the suite tags
		.AddTest("TestMethod6", , "Tag5, Tag6");

Raise "Scenario loading error";

EndProcedure

#EndRegion
