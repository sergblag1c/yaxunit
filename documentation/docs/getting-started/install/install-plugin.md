---
sidebar_position: 1
sidebar_label: Installing the EDT plugin
---
# Installing the test plugin

```mdx-code-block
import Tabs from '@theme/Tabs';

import TabItem from '@theme/TabItem';
```

To make writing tests easier for you and for us, we have developed a plugin for 1C:Enterprise Development Tools (EDT).

With its help you can:

* Run and debug your tests;
* View execution results.
* And [something else](https://github.com/bia-technologies/edt-test-runner/blob/develop/docs/%D0%A4%D1%83%D0%BD%D0%BA%D1%86%D0%B8%D0%B8.md)

To install the plugin you need to use the standard Eclipse (EDT) `Install New Software...` feature.

* Open EDT.
* Go to `Install New Software` (in the `Help` menu);
* Add a new repository;

````mdx-code-block
<Tabs>
 <TabItem value="master" label="Main repository">
 ```url
 https://bia-technologies.github.io/edt-test-runner/repository
 ```
 </TabItem>
 <TabItem value="develop" label="Develop">
 ```url
 https://bia-technologies.github.io/edt-test-runner/dev/repository
 ```
 </TabItem>
 <TabItem value="old-2023-02" label="For EDT versions before 2023-02">
 ```url
 https://bia-technologies.github.io/edt-test-runner/repository/updates/23.x
 ```
 </TabItem>
</Tabs>
````

 ![Plugin installation](images/plugin-install-from-rep.png)

 :::tip advice
 To speed up the installation you can clear the `Contact all update sites during install...` checkbox
 :::

* Click Next;
* Accept the license;
* Accept the security warning;
* And restart the IDE.
 :::note note
 EDT will take a long time to restart and that is normal.
 :::
