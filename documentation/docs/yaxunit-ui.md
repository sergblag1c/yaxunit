---
sidebar_position: 5
tags: [Getting started]
---

# Graphical interface

The extension adds a new `YAxUnit` section to the configuration command interface.

From it you can interactively run tests or generate a launch configuration file.

## Running tests

To run and debug tests you can use the `Run testing` command.

All tests are loaded automatically and displayed as a tree grouped by test suites (modules).

![Running tests](images/ui-run-tests.png)

From this form you can run the tests you need.

![Run menu](images/ui-run-menu.png)

And immediately see the run result.

## Test editor

To speed up test development a [test editor](https://github.com/alkoleft/yaxunit-editor) has been added, which allows you to write and run tests in 1C:Enterprise **without restarting**.

:::warning This is experimental functionality
Please be understanding.  
If you have suggestions or have found bugs, report them in our [Telegram chat ![tg](images/telegram.svg)](https://t.me/BIAOpenTools/12).  
Keep in mind that the functionality may be significantly changed or reworked without backward compatibility.
:::

![Test editor](images/test-editor.png)

Requirements:

* For Windows 1C:Enterprise 8.3.14+
* For Linux 1C:Enterprise 8.3.24+

## Report interface

![Report](images/report-ui.png)

## Configuration settings interface

To make creating a configuration easier, a configuration form has been implemented.
To find the form, go to the `YAxUnit` section and use the `Generate testing settings` command. 
You can also use the `All functions` / `Functions for technical specialist` menu, where you will find the `Unit tests` data processor; use the `Generate settings` command there to get to the configuration interface.

![Configuration](images/config-ui.png)

It allows you to specify the tests to run and get a terminal launch string and parameters for Designer.

![Designer settings](images/configurator-settings.png)
