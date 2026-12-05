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

Procedure ExecutableScenarios() Export
	
	YAxTests.Tag("Mocking")
		.AddTest("Headers")
		.AddTest("StatusCode")
		.AddTest("Body");
	
EndProcedure

Procedure Headers() Export
	
	Headers = New Map;
	Headers.Insert("Header1", "Value1");
	Headers.Insert("Header2", "Value2");
	
	HTTPResponse = YAxUnit.TestData().HTTPResponse()
		.AddHeaders(Headers)
		.AddHeader("Header3", "Value3");
	
	YAxUnit.ExpectThat(HTTPResponse)
		.Property("Headers").HasType("Map").HasLength(3)
		.Property("Headers.Header1").Equal("Value1")
		.Property("Headers.Header2").Equal("Value2")
		.Property("Headers.Header3").Equal("Value3");
	
EndProcedure

Procedure StatusCode() Export
	
	StatusCode = 267; // Doubtful, but okay
	
	HTTPResponse = YAxUnit.TestData().HTTPResponse().SetStatusCode(StatusCode);
	
	YAxUnit.ExpectThat(HTTPResponse)
		.Property("StatusCode").Equal(StatusCode);
	
EndProcedure

Procedure Body() Export
	
	Body = "Body";
	BinaryData = GetBinaryDataFromString(Body);
	
	Description = "Body is set from a string";
	HTTPResponse = YAxUnit.TestData().HTTPResponse().SetBody(BinaryData);
	
	YAxUnit
		.ExpectThat(HTTPResponse.GetBodyAsBinaryData(), Description + ". Getting binary data").Equal(BinaryData)
		.What(HTTPResponse.GetBodyAsString(), Description + ". Getting a string").Equal(Body)
		.What(HTTPResponse.GetBodyAsString("UTF-8"), Description + ". Getting a UTF-8 string").Equal(Body)
		.What(HTTPResponse.GetBodyAsStream(), Description + ". Getting a stream").HasType("Stream")
		.What(HTTPResponse.GetBodyFileName(), Description + ". Getting a file name").IsUndefined();
	
	Description = "Body is set from binary data";
	HTTPResponse = YAxUnit.TestData().HTTPResponse().SetBody(Body);
	
	YAxUnit
		.ExpectThat(HTTPResponse.GetBodyAsBinaryData(), Description + ". Getting binary data").Equal(BinaryData)
		.What(HTTPResponse.GetBodyAsString(), Description + ". Getting a string").Equal(Body)
		.What(HTTPResponse.GetBodyAsString("UTF-8"), Description + ". Getting a UTF-8 string").Equal(Body)
		.What(HTTPResponse.GetBodyAsStream(), Description + ". Getting a stream").HasType("Stream")
		.What(HTTPResponse.GetBodyFileName(), Description + ". Getting a file name").IsUndefined();
	
	Description = "Body is set from a file";
	FileName = GetTempFileName("txt");
	BinaryData.Write(FileName);
	HTTPResponse = YAxUnit.TestData().HTTPResponse().SetBodyFileName(FileName);
	
	YAxUnit
		.ExpectThat(HTTPResponse.GetBodyAsBinaryData(), Description + ". Getting binary data").IsUndefined()
		.What(HTTPResponse.GetBodyAsString(), Description + ". Getting a string").IsUndefined()
		.What(HTTPResponse.GetBodyAsString("UTF-8"), Description + ". Getting a UTF-8 string").IsUndefined()
		.What(HTTPResponse.GetBodyAsStream(), Description + ". Getting a stream").HasType("FileStream")
		.What(HTTPResponse.GetBodyFileName(), Description + ". Getting a file name").Equal(FileName);
	
EndProcedure

#EndRegion
