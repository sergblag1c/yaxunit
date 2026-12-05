---
sidebar_position: 3
tags: [Getting started]
---

# Running and debugging tests

In the general case tests are launched by starting 1C:Enterprise with the `RunUnitTests` parameter. If necessary you can specify the path to the [launch configuration](configuration.md) file to configure the test run.

To simplify launching there are other ways.

:::caution Important
After loading the extension into the infobase you must clear its **safe mode** and **protection against dangerous actions** flags.
:::

## Running from 1C:Enterprise Development Tools (1C:EDT)

If you use 1C:EDT, then by installing the [plugin](../install/install-plugin.md) you get the ability to run tests with a single button click.

:::info
All the methods described below allow you to run tests in debug mode.
:::

### Launch configuration

The plugin adds a new application launch configuration type to 1C:EDT.

![EDT](images/run-configuration.png)

With it you can launch tests the same way as 1C:Enterprise (with a toolbar button).

![EDT](images/run-button.png)

:::caution Important
Without a created and configured unit test launch configuration, the other launch options will not work.
:::

### Running from the module side panel

The plugin also allows running tests directly from the module for the needed methods.
If you open a module with tests, you will see run icons next to every test method.

![EDT](images/run-from-module.png)

By clicking them you can run a specific test.
Clicking the icon of the `ExecutableScenarios` method runs all tests of the module.

Run commands are added to the module scheme.

![EDT](images/run-from-schema.png)

### Running from the command palette

The plugin adds a set of various commands for working with tests, including running them.

![EDT](images/run-from-command-palette.png)

The main advantage is the ability to work from the keyboard without memorizing a large number of hotkeys.
Press `Ctrl+Shift+T`, then `Enter`, and the test of the current method will be started.

### Running without restarting 1C:Enterprise

:::warning Starting from version `25.01`
To access the functionality, update YAxUnit and the 1C:EDT plugin to version 25.01 or later. Both updates are required.
:::

To speed up test debugging there is an option to run tests in an already running 1C:Enterprise.

To enable this mode you need to activate the **"Run tests without restart"** option in the launch configuration.

![EDT](images/run-configuration.png)

After configuring, run any test. 1C:Enterprise will not close after testing finishes and will be ready to accept commands from 1C:EDT.
All subsequent test runs will be executed in the already running application.

:::caution Important
Only the text of the **current test module** is passed to 1C:Enterprise. Changes in other modules or in the configuration are not taken into account.

To apply such changes you have to close and restart 1C:Enterprise.
:::

## Running from Designer

Designer capabilities are limited, so there is only one way to run tests:

1. Create a launch configuration file:
   * [Manually](configuration.md)
   * Using the [settings form](../../yaxunit-ui.md#configuration-settings-interface)
2. Specify the path to the launch configuration file in the launch parameters.

   ![Designer](images/from-configurator.png)

:::tip
When developing or debugging tests it is useful to keep the [settings form](../../yaxunit-ui.md#configuration-settings-interface) open for quick reconfiguration of the tests to run. First run the module tests, then in the same form exclude the "green" tests, save the settings to the same file and debug the needed tests by launching them from Designer.
:::

## Running from 1C:Enterprise

To run tests from the application you need to use the [Run testing](../../yaxunit-ui.md#running-tests) command.

![Running tests](../../images/ui-run-tests.png)

## Running from the editor in 1C:Enterprise

To speed up test development a [test editor](https://github.com/alkoleft/yaxunit-editor) has been added, which allows you to write and run tests in 1C:Enterprise.

![Running tests](images/monaco.png)

:::note Requirements

* Windows - 1C:Enterprise 8.3.14+
* Linux - 1C:Enterprise 8.3.24+

:::

## 1C:Enterprise command line

`[path to the 1C client] ENTERPRISE [infobase connection parameters] [authorization parameters] /C RunUnitTests=/path/to/config/file`

To build the command line you can use the [settings interface](../../yaxunit-ui.md#configuration-settings-interface).

Example:

`"C:\Program Files\1cv8\8.3.18.1698\bin\1cv8c.exe" ENTERPRISE /IBName MyInfoBase /N Admin /C RunUnitTests=C:\tmp\test-config.json`

Running tests in thin client mode on the `MyInfoBase` infobase as the `Admin` user with the configuration specified in the `C:\tmp\test-config.json` file.
