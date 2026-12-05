---
tags: [Test data]
sidebar_position: 5
---

# Data processor: Layout editor

## Background

When configuration templates are used to store test data,
each of the two available template types - spreadsheet or text document -
has its own set of pros and cons.

For a spreadsheet document these are:

- Convenient editing of data right in table form:
 - adding and deleting rows and columns in two mouse clicks;
 - quick positioning on the needed cells to enter data;
 - setting column widths to fit the table content, visual splitting of the template into areas.
- However:
 - when using git such a template is stored either as a "bracket file" or in xml format,
 which complicates analyzing the template change history and merging the template between branches;
 - for working with templates in EDT there is no tool at all for comparing and merging
 spreadsheet documents;
 - as a bonus, errors and freezes of EDT itself are added when working with a spreadsheet document.

Markdown data tables in text templates have strictly opposite characteristics:

- simplicity of working with templates in git, simple template merging, change history analysis...
- but terribly inconvenient editing of the tables themselves, especially when working with several tables in one template:
 - either the result will be table columns not aligned with spaces;
 - or the developer faces a lot of routine work formatting the tables.

As a result, for the sake of simple storage of test data and convenient table editing,
a dedicated built-in editor was created.

## Editor capabilities

The test data editor provides the following functionality:

- Uploading and downloading spreadsheet and text documents to an external file.
- Converting the content of a spreadsheet document into markdown tables and back, while:
 - the division of data by template areas is preserved;
 - the column widths are aligned to the content for both template types;

:::tip
There is no user-friendly validation of data entry errors.
For example, unsupported entry of multiline text will silently destroy the structure of the markdown table.
:::

## Interface

The key elements of the editor are the data editing mode switch - Table or Text -
and, depending on the switch position, the input field of a spreadsheet or text document.
![Table](images/data-layout-editor-mxl.png "Editing a spreadsheet document")
![Text](images/data-layout-editor-txt.png "Editing a text document")

:::info
Every time the editing mode is switched, the data is converted from one format to the other.
:::

The following scenario of working with the editor is assumed:

1. the editor is opened in spreadsheet document mode;
1. all the necessary test data is entered;
1. the mode is switched to a text document to convert the data;
1. via the clipboard the content of the text field is copied into the configuration template.

If an existing template is being edited, the first step is
converting the existing markdown tables into a spreadsheet document as well.
