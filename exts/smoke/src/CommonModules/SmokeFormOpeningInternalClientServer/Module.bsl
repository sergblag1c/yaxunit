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

Function TestTypes() Export
	
	// When the list of types changes, the method must be adjusted as well, see SmokeFormOpeningInternalServerCall.BaseSetting
	Types = New Structure;
	Types.Insert("New", "New");
	Types.Insert("NewGroup", "NewGroup");
	Types.Insert("Existing", "Existing");
	Types.Insert("ExistingGroup", "ExistingGroup");
	Types.Insert("Copied", "Copied");
	Types.Insert("CopiedGroup", "CopiedGroup");
	Types.Insert("List", "List");
	Types.Insert("Choice", "Choice");
	Types.Insert("GroupChoice", "GroupChoice");
	Types.Insert("Main", "Main");
	Types.Insert("Settings", "Settings");
	Types.Insert("Variants", "Variants");
	
	Return Types;
	
EndFunction

Function TestTypeParameters() Export
	
	Parameters = YAxTestData.MarkdownStructure("Name",
		"| Name                | Right          | FormKind            | Presentation           |
		||---------------------|----------------|---------------------|------------------------|
		|| New                 | InteractiveInsert | ObjectForm          | new object             |
		|| NewGroup            | InteractiveInsert | FolderForm          | new group              |
		|| Existing            | View           | ObjectForm          | existing object        |
		|| ExistingGroup       | View           | FolderForm          | existing group         |
		|| Copied              | Edit           | ObjectForm          | copied object          |
		|| CopiedGroup         | Edit           | FolderForm          | copied group           |
		|| List                | View           | ListForm            | list                   |
		|| Choice              | View           | ChoiceForm          | choice                 |
		|| GroupChoice         | View           | FolderChoiceForm    | group choice           |
		|| Main                | View           | Form                | main                   |
		|| Settings            | View           | SettingsForm        | report settings        |
		|| Variants            | View           | VariantForm         | variant choice         |
		|| Common              | View           | CommonForm          | common form            |");
	
	Return Parameters;
	
EndFunction

#EndRegion