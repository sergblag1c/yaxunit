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

Function ResolveDependency(Val DependencyDescription) Export
	
	Try
		Result = YAxMethodsInternal.CallConfigurationFunction(DependencyDescription.ImplementationMethod, , DependencyDescription.Parameters, False);
	Except
		Result = YAxFactoryInternal.DependencyResolutionResult();
		Result.Error = ErrorInfo();
	EndTry;
	
	StoredContext = Result.SavedServerContext;
	If StoredContext = Undefined Then
		StoredContext = Result.SavedContext;
	EndIf;
	
	If StoredContext <> Undefined Then
		
		PassedValues = New Map();
		PassedValues.Insert(DependencyDescription.Key, StoredContext);
		YAxContextInternal.InsertContextValue(YAxDependenciesInternal.DependenciesDataContextName(), PassedValues);
		
	EndIf;
	
	Result.SavedContext = Undefined;
	Result.SavedServerContext = Undefined;
	
	Return Result;
	
EndFunction

#EndRegion
