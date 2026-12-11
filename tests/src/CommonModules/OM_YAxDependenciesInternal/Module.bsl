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
	
	YAxTests.DependsOn().ProjectFiles(".gitignore")
		.AddTest("UniqueDependency")
		.AddTest("DependencyData").DependsOn().ProjectFiles(".gitignore")
		.AddTest("DependencyData_Folder").DependsOn().ProjectFiles(".github")
		.AddClientTest("DependencyData_UnknownFile").DependsOn().ProjectFiles("UnknownFile")
		.AddTest("DependencyData_NestedFolders").DependsOn().ProjectFiles("fixtures/NestedFolders")
		.AddServerTest("JUnitFactory").DependsOn().XDTOFactory("fixtures/junit");
	
EndProcedure

Procedure UniqueDependency() Export
	
	Dependencies = New Map();
	
	Dependency1 = YAxDependenciesInternal.UniqueDependency(Dependencies, NewDependency("Dependency 1"));
	Dependency2 = YAxDependenciesInternal.UniqueDependency(Dependencies, NewDependency("DepEndency 1"));
	Dependency3 = YAxDependenciesInternal.UniqueDependency(Dependencies, NewDependency("DepeNdency 1", "Module.Method"));
	Dependency4 = YAxDependenciesInternal.UniqueDependency(Dependencies, NewDependency("Dependency 1", , "Line 1"));
	Dependency5 = YAxDependenciesInternal.UniqueDependency(Dependencies, NewDependency("Dependency 1", , "Line 1"));
	
	YAxUnit.ExpectThat(Dependencies)
		.HasLength(2);
	
	YAxUnit.ExpectThat(Dependency1)
		.HasType("FixedStructure")
		.Equal(Dependency2)
		.Equal(Dependency3)
		.NotEqual(Dependency4);
	YAxUnit.ExpectThat(Dependency4, "Dependency with a parameter")
		.HasType("FixedStructure")
		.Equal(Dependency5);
	
EndProcedure

Procedure DependencyData() Export
	
	FullFileName = YAxUnit.Dependency(YAxDependencies.ProjectFiles(".gitignore")).FullName;
	
	YAxUnit.ExpectThat(YAxFiles.Exists(FullFileName), "The project directory file does not exist")
		.IsTrue();
	
	Data = YAxFiles.TextFileData(FullFileName);
	YAxUnit.ExpectThat(Data, "File content")
		.Contains("ConfigDumpInfo.xml");
	
EndProcedure

Procedure DependencyData_UnknownFile() Export
	
	Raise "The test must not be called";
	
EndProcedure

Procedure DependencyData_Folder() Export
	
	FullName = YAxUnit.Dependency(YAxDependencies.ProjectFiles(".github")).FullName;
	
	YAxUnit.ExpectThat(YAxFiles.Exists(FullName), "The project directory is not available: " + FullName)
		.IsTrue();
	
	YAxUnit.ExpectThat(YAxFiles.IsFolder(FullName), "This is not a directory")
		.IsTrue();
	
	YAxUnit.ExpectThat(YAxFiles.Exists(YAxFiles.CombinePaths(FullName, "workflows", "build-release.yml")), "The project file is not available")
		.IsTrue();
	
EndProcedure

Procedure DependencyData_NestedFolders() Export
	
	FullName = YAxUnit.Dependency(YAxDependencies.ProjectFiles("fixtures/NestedFolders")).FullName;
	YAxUnit.ExpectThat(YAxFiles.Exists(FullName), "The project directory is not available: " + FullName)
		.IsTrue();
	
	YAxUnit.ExpectThat(YAxFiles.Exists(YAxFiles.CombinePaths(FullName, "1.txt")), "The file 1.txt is not found")
		.IsTrue();
	YAxUnit.ExpectThat(YAxFiles.Exists(YAxFiles.CombinePaths(FullName, "Catalog", "2.txt")), "The file 2.txt is not found")
		.IsTrue();
EndProcedure

Procedure JUnitFactory() Export
	
	Factory = YAxUnit.Dependency(YAxDependencies.XDTOFactory("fixtures/junit")).Factory;
	
	TestSuite = YAxUnit.TestData().XDTOObjectBuilder("testsuite", "http://junit.org/MainDataCompositionSchema", Factory)
		.FakeUnfilled()
		.ObjectData();
	
	YAxUnit.ExpectThat(TestSuite)
		.HasType(Type("XDTODataObject"))
		.Exists()
		.HasProperty("properties")
		.HasProperty("testcase")
		.HasProperty("failures");
	
EndProcedure

#EndRegion

#Region Private

Function NewDependency(Identifier, Method = Undefined, Parameter1 = Undefined, Parameter2 = Undefined)
	
	Description = YAxFactory.NewDependencyDescription();
	Description.Id = Identifier;
	Description.ImplementationMethod = ?(Method = Undefined, Identifier, Method);
	
	If Parameter1 <> Undefined Then
		Description.Parameters.Add(Parameter1);
	EndIf;
	
	If Parameter2 <> Undefined Then
		Description.Parameters.Add(Parameter2);
	EndIf;
	
	Return Description;
	
EndFunction

#EndRegion
