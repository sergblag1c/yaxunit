# Dependencies

Suppose you have a set of server tests that require files stored in the repository on the client.
To run these tests you need to pass the files to the server before execution. In addition, the transfer must be done only once and only if the tests that need the files are executed.

The dependency mechanism can help solve this problem; it:

* Allows you to specify test dependencies
* Uses 1C code called from the client to resolve dependencies
* Resolves dependencies once, and the result can be reused in various tests
* If for some reason a dependency could not be resolved, the dependent tests will not be executed.
* YAxUnit currently implements a dependency on project files, which checks that the required files exist and transfers them to the server.

For example, you need to check that the `.gitignore` file contains an exclusion for `ConfigDumpInfo.xml`.

```bsl
Procedure ExecutableScenarios() Export
   YAxTests.
       .AddTest("CheckGitIgnoreData")
           .DependsOn().ProjectFiles(".gitignore"); // Specify the dependency
EndProcedure

Procedure CheckGitIgnoreData() Export

   FullFileName = YAxUnit.Dependency(YAxDependencies.ProjectFiles(".gitignore")).FullName; // Get the dependency result

   YAxUnit.ExpectThat(YAxFiles.Exists(FullFileName), "The project directory file does not exist")
       .IsTrue();

   Data = YAxCommon.TextFileData(FullFileName);
   YAxUnit.ExpectThat(Data, "File content")
       .Contains("ConfigDumpInfo.xml");

EndProcedure
```

In the example the engine checks that the `.gitignore` file exists in the project directory, transfers it to the server and saves the path to the file in the context (and different paths are saved for the server and the client).

Another example: in our tests we added a dependency for creating an `XDTOFactory` from files:

```bsl
Procedure ExecutableScenarios() Export
   YAxTests.
       .AddTest("PerformExchange")
           .DependsOn().AssemblyFactory();
EndProcedure

Procedure PerformExchange() Export

   Factory = YAxUnit.Dependency(YAxDependencies.AssemblyFactory()).Factory; // Get the dependency result
   ...

EndProcedure
```

Here, to test various exchanges, we create an XDTO factory based on the files stored in the repository. The factory is created only once and is available in all server tests.

## Why dependencies are needed

The main goal of creating dependencies was to provide a unified mechanism for working with "heavy" and frequently used test dependencies. In most cases it is enough to create a common method and call it in tests or events, thus preparing the test context. But in some cases, such as using "client" files in server tests, this option does not fit. Dependencies were added to avoid crutches in such situations.

## How it works

1. In your tests you specify dependencies for tests (suites or modules).
2. At startup YAxUnit analyzes which tests you want to run and builds a dependency registry for them.
3. The engine processes the dependency registry:
  * calls the methods implementing the dependencies
  * saves the success flag of the dependency processing
  * saves the data produced by the dependency.
4. Tests associated with unresolved dependencies are moved to the "Skipped" status and are not called during the run.
5. After that the tests are started.
6. Any test can access the dependency processing results using `YAxUnit.Dependency`

## Available dependency kinds

### `ProjectFiles` dependency

Test dependency on project files. If these files are missing in the project directory, the test will not be executed.

:::tip
The project directory is set in the [launch parameters](../getting-started/run/configuration.md) - `projectPath`.
:::

This dependency transfers the files to the server so that they are available in server tests, and saves the path to the transferred file/directory in the context (for a client test the path to the files on the client will be stored).

```bsl
Procedure ExecutableScenarios() Export
   YAxTests.
       .AddTest("WorkingWithFiles")
           .DependsOn().ProjectFiles("RelativePath"); // Specify the dependency
EndProcedure

Procedure WorkingWithFiles() Export

   DirectoryWithFiles = YAxUnit.Dependency(YAxDependencies.ProjectFiles("RelativePath")).FullName;
   ...

EndProcedure
```

### `XDTOFactory` dependency

Test dependency on an XDTO factory created from the project files.  
Creates a factory on the server from the files and saves it in the context.

```bsl
Procedure ExecutableScenarios() Export
   YAxTests.
       .AddServerTest("JUnitFactory").DependsOn().XDTOFactory("fixtures/junit")
EndProcedure

Procedure JUnitFactory() Export

   Factory = YAxUnit.Dependency(YAxDependencies.XDTOFactory("fixtures/junit")).Factory;

   TestSuite = YAxUnit.TestData().XDTOObjectBuilder("testsuite", "http://junit.org/schema", Factory)
       .FakeUnfilled()
       .ObjectData();

   YAxUnit.ExpectThat(TestSuite)
       .HasType(Type("XDTOObject"))
       .Exists()
       .HasProperty("properties")
       .HasProperty("testcase")
       .HasProperty("failures");

EndProcedure
```
