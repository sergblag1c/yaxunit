---
tags: [Getting started, Test data]
sidebar_position: 4
---
# Data processor: Code generator

To generate data quickly, use the automatic code generation data processor `Code generator`.

## Features

* Code generation for creating a catalog and a document.
* Creating document movements
* Different output formats
 * `YAxUnit: Builder`
 * `YAxUnit: Markdown table`

![gen-code](./images/object-builder-generator.png)
![gen-code2](./images/object-builder-generator-2.png)

The data processor allows you to

* Quickly create the required set of test data that can then be used for writing tests.
* Cope with the "blank page" problem, when it is hard to start: generate the needed data with the data processor, then refine the resulting code for use in tests (extract it into builder methods, remove the unnecessary, and so on).

For example: you need to create a counterparty with contact information (CI). Doing it manually would take a lot of time, since many specialized CI attributes have to be filled. The data processor lets you generate the needed code right there for the selected reference, which you can then move into the test and edit there.
