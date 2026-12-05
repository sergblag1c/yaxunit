//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2024 BIA-Technologies Limited Liability Company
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
	
	YAxTests.Tag("Mocking")
		.AddTest("Constructor")
		.AddTest("SetBody");
	
EndProcedure

Procedure Constructor() Export
	
	Request = YAxUnit.TestData().HTTPServiceRequest()
		.AddHeader("Header", "Header")
		.AddQueryParameter("Parameter1", 1)
		.AddURLParameter("Parameter2", 2)
		.Method("GET");
	
	YAxUnit.ExpectThat(Request)
		.Property("HTTPMethod").Equal("GET")
		.Property("Headers.Header").Equal("Header")
		.Property("QueryOptions.Parameter1").Equal(1)
		.Property("URLParameters.Parameter2").Equal(2);
	
EndProcedure

Procedure SetBody() Export
	
	Description = "The body is not set";
	
	Request = YAxUnit.TestData().HTTPServiceRequest();
	YAxUnit.ExpectThat(Request, Description)
		.Method("GetBodyAsBinaryData").DoesNotThrowException()
		.Method("GetBodyAsStream").DoesNotThrowException()
		.Method("GetBodyAsString").DoesNotThrowException()
		.Method("GetBodyAsString", YAxCollections.ValueToArray(TextEncoding.UTF8)).DoesNotThrowException();
	YAxUnit.ExpectThat(Request.GetBodyAsString()).Equal("");
	
	Body = "Body";
	BinaryData = GetBinaryDataFromString(Body);
	
	Description = "The body is set from binary data";
	Request = YAxUnit.TestData().HTTPServiceRequest()
		.SetBodyAsBinaryData(BinaryData);
	
	YAxUnit.ExpectThat(Request.GetBodyAsBinaryData(), Description + ". Getting binary data").Equal(BinaryData);
	YAxUnit.ExpectThat(Request.GetBodyAsString(), Description + ". Getting a string").Equal(Body);
	YAxUnit.ExpectThat(Request.GetBodyAsString("UTF-8"), Description + ". Getting a UTF-8 string").Equal(Body);
	YAxUnit.ExpectThat(Request.GetBodyAsStream(), Description + ". Getting a stream").HasType("Stream");
	
	Description = "The body is set from a string";
	Request = YAxUnit.TestData().HTTPServiceRequest()
		.SetBodyAsString(Body);
	
	YAxUnit.ExpectThat(Request.GetBodyAsBinaryData(), Description + ". Getting binary data").Equal(BinaryData);
	YAxUnit.ExpectThat(Request.GetBodyAsString(), Description + ". Getting a string").Equal(Body);
	YAxUnit.ExpectThat(Request.GetBodyAsString("UTF-8"), Description + ". Getting a UTF-8 string").Equal(Body);
	YAxUnit.ExpectThat(Request.GetBodyAsStream(), Description + ". Getting a stream").HasType("Stream");
	
	Description = "The body is set from JSON";
	Request = YAxUnit.TestData().HTTPServiceRequest()
		.SetBodyAsJSONString(New Array());
	YAxUnit.ExpectThat(Request.GetBodyAsString(), Description + ". Getting a string").Equal("[]");
	
EndProcedure

#EndRegion
