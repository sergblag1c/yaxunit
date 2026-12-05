# Documentation for the `YAxTextBuilder` data processor module

## Purpose of the module
The module provides functionality for working with text strings, including creating, modifying and managing a collection of lines. It supports:
- Formatting lines by templates.
- Inserting, appending, indenting and breaking lines.
- Managing separators between lines.
- Call chains (chaining).

---

## Main methods

---

### `NewLine(Text, LineStart = "", LineEnd = "")`
Appends a line to the end of the collection.  
**Parameters:**
- `Text` - the main content of the line.
- `LineStart`, `LineEnd` - prefix and suffix for the text.  

**Returns:** the current object (chaining support).  
Example:
```bsl
Object.NewLine("Hello", "[", "]"); // Adds "[Hello]"
```

---

### `NewLineByTemplate(Template, P1, P2, ..., P9)`
Builds a line by a template with parameters. Escapes quotes automatically.  
**Parameters:**
- `Template` - a string with placeholders (`%1`, `%2` and so on).
- `P1-P9` - parameters for substitution (max. 9).  

**Returns:** the current object.  
Example:
```bsl
Object.NewLineByTemplate("Message: %1, code: %2", "Error", 404);
// Adds "Message: "Error", code: 404"
```

---

### `InsertLine(Position, Text, LineStart, LineEnd)`
Inserts a line at the specified position.  
**Parameters:**
- `Position` - index for insertion (starting from 0).  

Example:
```bsl
Object.InsertLine(0, "First line"); // Inserts at the beginning
```

---

### `LineBreak()`
Adds a line feed character (`Chars.LF`) to the last line.  
Example:
```bsl
Object.NewLine("Line1").LineBreak(); // "Line1\n"
```

---

### `Tabulation(Count = 1)`
Adds tabulation (the `"\t"` characters) to the beginning of the last line.  
**Parameters:**
- `Count` - number of tabs.  

Example:
```bsl
Object.NewLine("Text").Tabulation(2); // "\t\tText"
```

---

### `Text()`
Returns the combined text of all lines with the separator.  
**Returns:** `String`.  
Example:
```bsl
Text = Object.Text(); // "Line1\nLine2"
```

---

### `Separator(NewSeparator)`
Sets the separator for joining lines. The default is `Chars.LF`.  
Example:
```bsl
Object.Separator(", ").Text(); // "Line1, Line2"
```

---

## Auxiliary methods

- `LineCount()` - returns the number of lines in the collection.
- `SetText(Text)` - replaces the current lines with the lines from the passed text (the separator is taken from the context).
- `Shift(ShiftStep)` - generates a string with tabulations (internal method).

---

## Usage example
```bsl
Object = New ObjectModule;
Object.Initialize();

Object.NewLine("Title:", "# ", "")
   .LineBreak()
   .Tabulation(1)
   .NewLineByTemplate("Parameters: %1, %2", "A", "B")
   .Separator(" | ");

Result = Object.Text(); 
// "# Title:\n | \tParameters: "A", "B""
```

---

## Notes
- The methods require preliminary initialization (`Initialize()`).
- All methods except `Text()` and `LineCount()` return `ThisObject`, which allows combining calls into chains.
- In `NewLineByTemplate` the parameters are converted to strings with quote escaping.
