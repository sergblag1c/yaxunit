#Region Public

// Execute the request.
//  Executes an http request with the passed parameters
// Parameters:
//  Address - String - resource URL
//  ResponseFormat - Structure - see ResponseFormats
//  Authorization - Undefined - without authorization
//              - Structure - authorization parameters:
//                * User - String
//                * Password - String
// 
// Returns:
//  Structure - Execute the request:
// * Success - Boolean
// * Errors - Array of String - description of the errors that occurred
// * StatusCode - Number - response code
// * Body - String
//        - Structure
//        - Array of Arbitrary
Function ExecuteRequest(Address, ResponseFormat = Undefined, Authorization = Undefined) Export
	
	Result = New Structure();
	Result.Insert("Success", True);
	Result.Insert("Errors", New Array());
	Result.Insert("StatusCode", 0);
	Result.Insert("Body", "");
	AddressData = ParseURL(Address);
	
	If AddressData.SecureConnection Then 
		SecureConnection = New OpenSSLSecureConnection;
	Else
		SecureConnection = Undefined;
	EndIf;
	
	If Authorization <> Undefined Then
		AddressData.User = Authorization.User;
		AddressData.Password = Authorization.Password;
	EndIf;
	
	Connection = New HTTPConnection(AddressData.ServerName,
									  AddressData.Port,
									  AddressData.User,
									  AddressData.User,
									  ,
									  ,
									  SecureConnection);
	
	Request = New HTTPRequest(AddressData.ScriptAddress);
	
	Response = Connection.CallHTTPMethod("GET", Request);
	
	Result = New Structure();
	Result.Insert("Success", True);
	Result.Insert("Errors", New Array());
	Result.Insert("StatusCode", 0);
	Result.Insert("Body", "");
	Result.StatusCode = Response.StatusCode;
	Result.Success =  Response.StatusCode >= 200 And Response.StatusCode < 300;
	Result.Body = Response.GetBodyAsString();
	
	If Not (Response.StatusCode >= 200 And Response.StatusCode < 300) Then
		Result.Success =  False;
		Result.Errors.Add("Failed to execute the request");
	EndIf;
	
	If ResponseFormat = ResponseFormats().ObjectJSON Then
		Try
			Result.Body = ValueFromJSONString(Result.Body);
		Except
			Result.Errors.Add("Failed to parse the body");
			Result.Errors.Add(ErrorInfo().Description);
			Result.Success = False;
		EndTry;
	EndIf;
	
	Return Result;
	
EndFunction

// Returns the available response formats
//
// Returns:
//  FixedStructure - available response formats:
// * Text - String
// * ObjectJSON - String
Function ResponseFormats() Export
	
	Formats = New Structure();
	Formats.Insert("Text", "Text");
	Formats.Insert("ObjectJSON", "JSON");
	
	Return New FixedStructure(Formats);
	
EndFunction

// Returns the available HTTP methods
//
// Returns:
//  FixedStructure - available HTTP methods:
// * GET - String
// * POST - String
Function HTTPMethods() Export
	
	Methods = New Structure();
	Methods.Insert("GET", "GET");
	Methods.Insert("POST", "POST");
	
	Return New FixedStructure(Methods);
	
EndFunction

#EndRegion

#Region Internal

// Parse the URL.
// 
// Parameters:
//  URL - String - address to parse
// 
// Returns:
//  Structure - Parse the URL:
// * URL - String - the passed address
// * SecureConnection - Boolean
// * Protocol - String
// * ServerName - String
// * ScriptAddress - String 
// * Parameters - String
// * Anchor - String
// * User - String
// * Password - String
// * Port - Number
// * Authorization  - String
Function ParseURL(Val URL) Export
	
	Protocol	= "http";
	URL			= TrimAll(URL);
	Position	= StrFind(URL, "://");
	
	If Position Then
		
		Protocol	= Lower(Left(URL, Position - 1));
		URL			= Mid(URL, Position + 3);
		
	EndIf;
	
	Properties	= "URL, SecureConnection, Protocol, ServerName, ScriptAddress, Parameters, Anchor, User, Password, Port, Authorization";
	Result	= New Structure(Properties, URL, Protocol = "https", Protocol);

	PropertyNames =	"URL, /, URL, ScriptAddress
					|ScriptAddress, #, ScriptAddress, Anchor
					|ScriptAddress, ?, ScriptAddress, Parameters
					|URL, @, Authorization, ServerName
					|Authorization, :, User, Password
					|ServerName, :, ServerName, Port";

	For Each PropertyString In StrSplit(PropertyNames, Chars.LF) Do
		
		PropertyArray = StrSplit(PropertyString, ", ", False);
		FillRequestFields(Result, PropertyArray[0], PropertyArray[1], PropertyArray[2], PropertyArray[3]);
		
	EndDo;
	
	Result.Port = ?(IsBlankString(Result.Port), 80, Number(Result.Port));
		
	Return Result;
	
EndFunction

#EndRegion

#Region Private

Procedure FillRequestFields(Result, SearchString, Separator, LeftValueProperty, RightValueProperty)
	
	SearchString	= Result[SearchString];
	Position			= StrFind(SearchString, Separator);
	
	If Position Then
		
		LeftValue	= Left(SearchString,		Position - 1);
		RightValue	= Mid(SearchString,	Position + 1);
		
		Result.Insert(LeftValueProperty,	LeftValue);
		Result.Insert(RightValueProperty,	RightValue);
		
	ElsIf Separator = "@" Then
		
		Result.Insert("ServerName", SearchString);
		
	EndIf;
	
EndProcedure

Function ValueFromJSONString(Text)

	Reader = New JSONReader;
	Reader.SetString(Text);
	Value = ReadJSON(Reader);
	Reader.Close();
	
	Return Value;
	
EndFunction

#EndRegion
