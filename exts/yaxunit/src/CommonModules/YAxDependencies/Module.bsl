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

#Region Public

// Declares the dependency of a test (suite or module) on project files.
// Guarantees the files are available both on the client and on the server.
// 
// Parameters:
//  FilePaths - String - Relative path to the project file (relative to the projectPath setting)
// 
// Returns:
//  CommonModule.YAxTests - Project files
Function ProjectFiles(FilePaths) Export
	
	DependencyDescription = YAxFactory.NewDependencyDescription();
	DependencyDescription.Id = "ProjectFiles";
	DependencyDescription.ImplementationMethod = "YAxDependencyResolutionInternalClient.ProjectFiles";
	DependencyDescription.Parameters.Add(FilePaths);
	DependencyDescription.Asynchronous = True;
	
	Return YAxDependenciesInternal.AddDependencyOnRegistration(DependencyDescription);
	
EndFunction

// Declares the dependency of a test (suite or module) on an XDTO factory built from files.
// Creates and caches the factory, making it available from any server test
// 
// Parameters:
//  FilePaths - String - Relative path to the project file (relative to the projectPath setting)
// 
// Returns:
//  CommonModule.YAxTests - Project files
Function XDTOFactory(FilePaths) Export
	
	ProjectFiles(FilePaths);
	
	DependencyDescription = YAxFactory.NewDependencyDescription();
	DependencyDescription.Id = "XDTOFactory";
	DependencyDescription.ImplementationMethod = "YAxDependencyResolutionInternalServerCall.XDTOFactory";
	DependencyDescription.Parameters.Add(FilePaths);
	DependencyDescription.ServerProcessing = True;
	DependencyDescription.ClientAvailability = False;
	
	Return YAxDependenciesInternal.AddDependencyOnRegistration(DependencyDescription);
	
EndFunction

#EndRegion
