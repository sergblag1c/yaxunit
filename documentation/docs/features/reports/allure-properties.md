---
tags: [Allure, Reports]
sidebar_position: 1
---

# Allure properties

The [`YAxAllure`](/api/YAxAllure) module provides the ability to configure test properties for generating reports in Allure format. These properties allow you to add additional information about tests, such as description, severity level, owner and other metadata.

## Available properties

### Main properties

* `TestCaseId` - Unique identifier of the test case
* `Description` - Text description of the test
* `DescriptionHtml` - HTML description of the test
* `Severity` - Severity level of the test
* `Owner` - Name of the test owner

### Severity levels

Available test severity levels:

* `Trivial` - Insignificant problems
* `Minor` - Minor problems
* `Normal` - Standard level
* `Critical` - Critical problems
* `Blocker` - Blocking problems

### Hierarchical properties

* `Epic` - Name of the epic
* `Feature` - Name of the feature
* `Story` - Name of the story
* `ParentSuite` - Name of the parent suite
* `Suite` - Name of the suite
* `SubSuite` - Name of the sub-suite
* `Package` - Name of the package

## Usage examples

### Test registration

#### Basic usage

```bsl
Procedure ExecutableScenarios() Export
   
   YAxTests
       .AddTestSuite("DocumentTests")
           .AddTest("TestDocumentCreation")
               .Configure(YAxAllure
                   .TestCaseId("TC-001")
                   .Description("Checking the creation of a new document")
                   .Severity(YAxAllure.SeverityLevels().Critical)
                   .Owner("Ivanov I.I."));
               
EndProcedure
```

#### Using an HTML description

```bsl
Procedure ExecutableScenarios() Export
   
   YAxTests
       .AddTest("TestDocumentPosting")
           .Configure(YAxAllure
               .DescriptionHtml(
                   "<h3>Checking document posting</h3>
                   |<p>The test checks the correctness of document posting and movement generation</p>
                   |<ul>
                   |<li>Creating the document</li>
                   |<li>Filling the tabular section</li>
                   |<li>Posting the document</li>
                   |<li>Checking the movements</li>
                   |</ul>"));
               
EndProcedure
```

#### Hierarchical test structure

```bsl
Procedure ExecutableScenarios() Export
   
   YAxTests
       .AddTestSuite("DocumentTests")
           .Configure(YAxAllure
               .Epic("Document management")
               .Feature("Sales documents")
               .Story("Creating and posting documents"))
           .AddTest("TestDocumentCreation")
               .Configure(YAxAllure
                   .ParentSuite("Documents")
                   .Suite("Sales documents")
                   .SubSuite("Document creation"));
               
EndProcedure
```

#### Combined usage

```bsl
Procedure ExecutableScenarios() Export
   
   YAxTests
       .AddTestSuite("DocumentTests")
           .Configure(YAxAllure
               .Epic("Document management")
               .Feature("Sales documents"))
           .AddTest("TestDocumentPosting")
               .Configure(YAxAllure
                   .TestCaseId("TC-002")
                   .Description("Checking the posting of a sales document")
                   .Severity(YAxAllure.SeverityLevels().Normal)
                   .Owner("Petrov P.P."));
               
EndProcedure
```
