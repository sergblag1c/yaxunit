---
sidebar_position: 1
tags: [Getting started]
---

# EDT plugin

> The full description and installation instructions are available on the [plugin website](https://bia-technologies.github.io/edt-test-runner/).

It provides the following features:

## Running tests

First of all, the plugin provides a new launch configuration that lets you specify test run settings.

![Extension and launch configuration](images/launch-type-and-extension.png)

Once the test launch configuration is created, you can run tests using the standard EDT menu _(just like 1C:Enterprise)_.

Besides the test launch configuration, the plugin adds test run commands for specific methods and for test modules.  
A run button appears to the right of every test method name; it runs that test or all tests of the module _(if you run tests for the `ExecutableScenarios` method)_.  

For convenience, these commands are duplicated in the context menu of the "Module scheme" panel.

![Test run commands](images/module-launch-test.png)

## Test report

When testing finishes, the plugin displays a report that shows in detail the list of executed tests, their status and information about the errors that occurred.

![Report](images/report.png)

The report allows you to:

* Get information about the test result;
* Rerun tests _(failed, all or selected)_;
* View the history of test runs;
* Go to the test and to the tested method;
* View the error stack and go to where it occurred;
* See the difference between the expected and the actual value.

## Helper commands

To help with writing tests, a "1C:Unit tests (YAxUnit)" command has been added to the context menu of the editor and of the module scheme. It allows you to:

* create test methods,
* generate test suites,
* create mocks,
* navigate between the tested method and the test,
* and run tests.

When you select this command, a window with the available actions opens. The list of actions is built dynamically and depends on the module.

For configuration modules, actions for creating tests and mocks are available, as well as navigation to tests when they exist.

For modules with tests - commands for creating tests and running them.

In order for the engine to find test modules and navigate between them, you must follow the [naming scheme](../structure.md)

![Navigation commands](images/yaxunit-commands.png)
