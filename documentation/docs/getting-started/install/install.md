---
sidebar_position: 0
tags: [Getting started]
---

# Installation

YAxUnit is a 1C:Enterprise extension that has to be added to your project.

## Requirements

* 1C:Enterprise version 8.3.10 or later

## Installing into 1C:Enterprise Development Tools (EDT)

### Initial installation of the test engine into the workspace

1. Download the [release](https://github.com/bia-technologies/yaxunit/releases/latest) archive
  ![Release page](images/gh-release.png)

2. Copy the extension located in the `exts/yaxunit/` directory from the archive into your sources directory (not into the workspace)
  ![Archive contents](images/gh-release-content.png)
3. Import the extension project into the workspace
  ![Project import](images/project-import.png)
4. Link the imported extension project to the configuration
  ![Link to the base project](images/link-base-project.png)
5. Update the configuration
6. In Designer, clear the **safe mode** and **protection against dangerous actions** flags of the extension
7. Done - you can start writing tests.

  :::tip advice
  For convenient test development it is recommended to [install the plugin](install-plugin.md)
  :::

### Updating the test engine

1. Download the [release](https://github.com/bia-technologies/yaxunit/releases/latest) archive
2. If you have modified the engine, also download the archive of the original installed engine version
3. Unpack them into a temporary directory
4. Use the EDT compare-and-merge mechanism
   ![Compare and merge](images/compare.png)
  * The second source is the directory of the new test engine version
  * The third source is needed for a three-way comparison and is used when the engine has been modified
5. Click "Merge"
6. Done.

## Installing into Designer

1. Download the extension (cfe) from the [release](https://github.com/bia-technologies/yaxunit/releases/latest)
     ![Release page](images/gh-release.png)
2. Load it into Designer
3. Clear the **safe mode** and **protection against dangerous actions** flags of the extension
4. Done
