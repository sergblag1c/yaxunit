# Fluent interface

Most of the public functionality of the YAxUnit test engine is implemented using [fluent interface](https://ru.wikipedia.org/wiki/Fluent_interface) expressions.

Their main purpose is to improve code readability and simplify working with the engine. Fluent expressions have proven themselves well and are widely used in other languages (examples: [C#: builder pattern](https://metanit.com/sharp/patterns/6.1.php), [java: stream-api](https://javarush.com/groups/posts/2203-stream-api), [php: dsl](https://ru.hexlet.io/courses/php-object-oriented-design/lessons/fluent-interface/theory_unit), [C#: test assertions](https://fluentassertions.com/introduction), [1C: fluent assertions](https://habr.com/ru/articles/260013/), [1C: Element](https://its.1c.ru/db/pubelementlang/content/18/hdoc), [1C: query object model](https://infostart.ru/1c/articles/1991009/)).
A fluent expression is a chain of methods united by a single context that they configure/process. It simplifies multiple calls of methods of the same object.
For example:

```bsl title="Creating a document with fluent expressions"
   Document = YAxUnit.TestData().ObjectBuilder(Documents.GoodsReceipt)
       .Set("Supplier", Supplier)               // Sets the value of a document attribute.
       .Fake("Date")                            // Generates a random date.
       .Fake("Number")                          // Generates a random number.
       .FakeAttributes("Warehouse, Currency")   // Creates "dummy" warehouse and currency.
       .TabularSection("Products")              // Switches the context to the "Products" tabular section.
           .AddRow()                            // Adds a tabular section row.
           .Fake("Product", New Structure("Supplier", Supplier)) // Creates a "dummy" product of a specific supplier.
           .Fake("Price")                       // Generates a random price.
       .Post();
```

```bsl title="Checking a document with fluent expressions"
   YAxUnit.ExpectThat(Document)
       .Property("Date").Filled()               // Checks that the document date is filled.
       .Property("Number").Filled()             // Checks that the document number is filled.
       .Property("Warehouse").Filled()          // Checks that the document warehouse is filled.
       .Property("Currency").Filled()           // Checks that the document currency is filled.
       .Property("Products").HasLength(1)       // Checks that the "Products" tabular section has length 1.
       .Property("Products[0].Product").Filled() // Checks that the product of the first row is filled
       .Property("Products[0].Product.Supplier").Equal(Supplier); // and has the expected supplier
```

The examples above could be implemented without fluent expressions, for example:

```bsl title="Creating a document filling random values"
Document = Documents.GoodsReceipt.CreateDocument();
Document.Supplier = Supplier;
Document.Date = YAxUnit.TestData().RandomDate();
Document.Number = YAxUnit.TestData().RandomString();
Document.Warehouse = YAxUnit.TestData().Fake(Type("CatalogRef.Warehouse"));
Document.Currency = YAxUnit.TestData().Fake(Type("CatalogRef.Currencies"));

ProductRow = Document.Products.Add();
ProductRow.Product = YAxUnit.TestData().Fake(Type("CatalogRef.Products"), New Structure("Supplier", Supplier));
ProductRow.Price = YAxUnit.TestData().RandomPositiveNumber();

Document.Write(DocumentWriteMode.Posting);
Ref = Document.Ref;
```

```bsl title="Or the builder variant, but without a call chain"
Builder = YAxUnit.TestData().ObjectBuilder(Documents.GoodsReceipt);
Builder.Set("Supplier", Supplier);
Builder.FakeAttributes("Date, Number, Warehouse, Currency");
Builder.TabularSection("Products");
Builder.AddRow();
Builder.Fake("Product", New Structure("Supplier", Supplier));
Builder.Fake("Price");
Document = Builder.Post();
```

The first variant (with fluent expressions) contains no "utility" code (access to the document or the builder), so the concentration of useful code is higher, there are fewer distractions and more focus on what really matters.

However, fluent expressions also have a number of drawbacks:

* Debugging problems: you cannot put a breakpoint inside the chain, only step through it.
* No code completion in Designer (although it rarely works anyway).
* Requires habit and "correct" formatting (indentation).

## How fluent expressions work in YAxUnit

Fluent expressions work by passing context between calls; this is achieved by the object implementing the fluent interface:

* keeping the context (state) inside itself
* returning itself from methods
* or returning a new object with the current context passed into it.

In languages that support OOP, a separate class is created for each fluent interface, storing the context and providing the required API. In 1C this can be implemented as a set of data processors.
So in YAxUnit the following have been created:

* Infobase object builder, `YAxUnit.TestData().ObjectBuilder`.
* XDTO object builder, `YAxUnit.TestData().XDTOObjectBuilder`.
* ADO.RecordSet data selection emulator, `YAxUnit.TestData().ADORecordSet`.
* HTTP service request emulator, `YAxUnit.TestData().HTTPServiceRequest`.

There is also another part of the API built on fluent expressions, implemented through common modules with the state stored in the global context.  
Unlike data processors, common modules allow you to:

* create an API available both on the client and on the server
* avoid code duplication that leads to divergence of the api logic
* avoid cluttering code completion with data processor (or client form) properties
* optimize execution time (no cost of creating data processors)

Additionally, since the context is global, you do not have to pass the object around to access the configured context.  
For example:

* When registering a test, no information about the tests is returned anywhere; after calling the `ExecutableScenarios` method the engine simply reads the result from the global context.
* Or the mockito settings made in a test method are immediately available in methods of other (intercepted) modules.
