# Additional data manipulation methods

* [`YAxUnit.TestData().Delete`](/api/YAxTestData#delete) — deletes the passed records from the infobase.
* [`YAxUnit.TestData().SetAttributeValue`](/api/YAxTestData#setattributevalue) — sets the value of a reference attribute.
* [`YAxUnit.TestData().SetAttributeValues`](/api/YAxTestData#setattributevalues) — sets the values of reference attributes.
* [`YAxUnit.TestData().SetBackgroundLock`](/api/YAxTestData#setbackgroundlock) — allows setting a background data lock.
   ```bsl
   Lock = New DataLock();
   LockItem = Lock.Add("InformationRegister.CurrencyRates");
   LockItem.LockMode = DataLockMode.Exclusive;
   LockItem.SetValue("Currency", Currency);

   YAxUnit.TestData().SetBackgroundLock(Lock);
   ```
* [`YAxQueries`](/api/YAxQueries) — extends testing capabilities; allows you to obtain data from the infobase in a simplified form, both from the server and from the client.
