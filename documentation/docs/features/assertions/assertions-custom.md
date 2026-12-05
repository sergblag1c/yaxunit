---
tags: [Assertions]
sidebar_position: 4
---

# Creating your own checks

These are the basic check methods with which you can verify any (or almost any) behavior of the system. On their basis you can build a library of your own "business" assertions tailored to your solution, which will make test development easier.

## Based on YAxUnit assertions

Based on YAxUnit assertions you can create your own check methods tailored to the specifics of your solution. This helps make tests more readable and maintainable.

```bsl
// Example of a custom check
Procedure ExpectDocumentPosted(Document) Export
   
   YAxUnit.ExpectThat(Document)
       .Property("Posted").Equal(True)
       .Property("PostingDate").Filled()
       .Property("PostingUser").Filled();
   
EndProcedure

// Usage in a test
Procedure TestDocumentPosting() Export
   
   Document = CreateDocument();
   Document.Write(DocumentWriteMode.Posting);
   
   ExpectDocumentPosted(Document);
   
EndProcedure
```

## Arbitrary checks

In some cases YAxUnit assertions may not fit, for example when you need to check complex business logic with "OR" conditions. In such situations you can use [`YAxUnit.Fail`](/api/YAxUnit#fail) to explicitly fail the test with a description of the problem:

```bsl
// Check that at least one of the conditions holds ("OR" logic)
Procedure ExpectDocumentReadyForDeletion(Document) Export
   
   Condition1 = NOT Document.Posted; // Not posted
   Condition2 = Document.Posted AND Document.PostingDate < BegOfDay(CurrentSessionDate()); // Posted, but long ago
   
   If NOT (Condition1 OR Condition2) Then
       
       ActualState = StrTemplate("Posted: %1, DeletionMark: %2, PostingDate: %3",
                                  Document.Posted,
                                  Document.DeletionMark,
                                  Format(Document.PostingDate, "DF=dd.MM.yyyy HH:mm:ss"));
       
       ExpectedState = "The document must be: (not posted) OR (posted long ago)";
       
       YAxUnit.Fail("The document is not ready for deletion", ActualState, ExpectedState);
       
   EndIf;
   
EndProcedure
```

In this example the [`YAxUnit.Fail`](/api/YAxUnit#fail) method is called with the actual and expected states of the document, which allows the report to show the full picture - which state was obtained and which conditions were expected. This is especially useful for checking complex business logic, when you need to make sure that at least one of several conditions holds.

Custom checks allow you to encapsulate complex check logic and reuse it in different tests, which makes the test code cleaner and clearer.
