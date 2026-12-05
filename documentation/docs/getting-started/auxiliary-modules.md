# Helper modules

When writing tests do not forget that you are writing code, which means you can use the same principles as in ordinary development.

You can create common modules and exported methods that make writing tests for your product easier.  
Such as modules for creating test data, configuring mocking, shared checks and so on.  
The main thing is to think about how you will organize working with them first, so that in the future it is easier to find the needed methods and avoid conflicts during development.

## Data builders

Suppose we have a warehouse management subsystem that contains goods receipt, transfer and sales documents.
Creating a goods receipt document will be needed when testing all kinds of documents, so it is worth moving it into a separate common module.

```bsl title="CommonModule.TestDataWarehouseManagement"
Function NewGoodsReceipt(Warehouse, Product, Supplier = Undefined) Export
   Builder = YAxUnit.TestData().ObjectBuilder(Documents.GoodsReceipt)
       .FakeRequiredFields()
       .Set("Warehouse");

   If Supplier = Undefined Then
       Builder.Fake("Supplier");
   Else
       Builder.Set("Supplier", Supplier);
   EndIf

   Return Builder
       .TabularSection("Products")
           .AddRow()
           .Set("Product", Product)
           .FakeAttributes("Quantity, Price")
       .Write();
   
EndFunction
```

There are cases when customizing object creation through parameters is too complicated; then it is more convenient to return an object builder with basic filling. Or to make a set of preset methods for various cases.

```bsl title="CommonModule.TestDataWarehouseManagement"
Function GoodsReceiptBuilder(Warehouse, Supplier = Undefined) Export
   Builder = YAxUnit.TestData().ObjectBuilder(Documents.GoodsReceipt)
       .FakeRequiredFields()
       .Set("Warehouse");

   If Supplier = Undefined Then
       Builder.Fake("Supplier");
   Else
       Builder.Set("Supplier", Supplier);
   EndIf

   Return Builder;
   
EndFunction

Function NewGoodsReceipt(Warehouse, Product, Supplier = Undefined) Export
   Builder = GoodsReceiptBuilder(Warehouse, Supplier);

   Return Builder
       .TabularSection("Products")
           .AddRow()
           .Set("Product", Product)
           .FakeAttributes("Quantity, Price")
       .Write();
   
EndFunction

Function NewGoodsReceiptFromLegalEntity(Warehouse, Product) Export
   Supplier = NewLegalEntity();

   Builder = GoodsReceiptBuilder(Warehouse, Supplier);

   Return Builder
       .TabularSection("Products")
           .AddRow()
           .Set("Product", Product)
           .FakeAttributes("Quantity, Price")
       .Write();
   
EndFunction

Function NewGoodsReceiptFromIndividual(Warehouse, Product) Export
   Supplier = NewIndividual();

   Builder = GoodsReceiptBuilder(Warehouse, Supplier);

   Return Builder
       .TabularSection("Products")
           .AddRow()
           .Set("Product", Product)
           .FakeAttributes("Quantity, Price")
       .Write();
   
EndFunction
```
