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

Function SafeModeEnabled() Export
	
	Return SafeMode() <> False;
	
EndFunction

Function Template(TemplateName) Export
	
	NameParts = StrSplit(TemplateName, ".");
	
	CommonTemplatePartCount = 2;
	ManagerTemplatePartCount = 3;
	
	If NameParts.Count() < CommonTemplatePartCount Then
		Raise StrTemplate("Invalid template name; to get the data of a common template specify `CommonTemplate.%1`",
									TemplateName);
	EndIf;
	
	AreaIndex = 0;
	If StrCompare(NameParts[0], "CommonTemplate") = 0 Then
		TemplateValue = GetCommonTemplate(NameParts[1]);
		AreaIndex = CommonTemplatePartCount;
	ElsIf NameParts.Count() >= ManagerTemplatePartCount Then
		Manager = YAxCommon.Manager(StrTemplate("%1.%2", NameParts[0], NameParts[1]));
		TemplateValue = Manager.GetTemplate(NameParts[ManagerTemplatePartCount - 1]);
		AreaIndex = ManagerTemplatePartCount;
	Else
		Raise StrTemplate("Invalid template name `%1`", TemplateName);
	EndIf;
	
	If NameParts.Count() > AreaIndex Then
		TemplateValue = TemplateValue.GetArea(NameParts[AreaIndex]);
	EndIf;
	
	Return TemplateValue;
	
EndFunction

Function ValueFromStorage(Val ValueStorage) Export
	
	Return ValueStorage.Get();
	
EndFunction

Function MD5Hash(StringValue) Export
	
	Hash = New DataHashing(HashFunction.MD5);
	Hash.Append(StringValue);
	Return Lower(StrReplace(Hash.HashSum, " ", ""));
	
EndFunction

#EndRegion
