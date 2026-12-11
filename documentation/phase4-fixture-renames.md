# Phase 4 — Fixture translation checklist (`fixtures/demo-configuration`)

Base configuration of the whole test bench: `tests` and `smoke` are extensions of it, so an
adopted object **must carry the base object's name**. Renaming in the extension breaks the
adoption link (SU248 on every `&Around`/`&Before`/`&After`, no metadata marker). Therefore
every rename below happens **in this project first**, followed by `updateAdoptedObject` in
`tests` / `smoke`.

Measured 2026-11-29: `Glob "**/*.mdo"` over `src` → **214 objects**, `truncated: false`.
*Superseded 2026-11-30:* the `**/*.mdo` glob also counted nested objects, so the real top-level count is
**213** (210 entries in `Configuration.mdo` + 3 nested subsystems) — see the arithmetic check below.

## Progress

| Group | Done / Total |
|---|---|
| Constants | **43 / 43** (40 renamed, 3 already Latin) |
| Catalogs | **21 / 21** |
| Documents | **8 / 8** |
| Document journals | **2 / 2** |
| Registers (accumulation / accounting / information) | **10 / 10** |
| Reports | **4 / 4** |
| Data processors | **12 / 12** |
| Enums | **8 / 8** |
| Common modules | **22 / 22** (`Интеграция`→`Integration` incl. the extension; `ПодпискиНаСобытия`→`EventSubscriptions`; `Пользователи`→`Users`) |
| Charts (accounts / characteristic types / calculation types) | **4 / 4** (`Основной`→`Main` ×2, `ВидыСубконто`→`ExtDimensionTypes`, `ВидыХарактеристик`→`CharacteristicTypes`) |
| Subsystems | **9 / 9** (incl. 3 nested: `Finance.Bank`, `Inventory.Characteristics`, `Inventory.Prices`) |
| Common commands | **6 / 6** |
| Common forms | **8 / 8** |
| Common templates / pictures | **22 / 22** (5 templates + 17 pictures) |
| Everything else | **34 / 34** (5 roles, 2 session parameters, 6 scheduled jobs, 3 functional options + 1 parameter, 2 event subscriptions, 1 common attribute, 2 command groups, 5 style items, 1 settings storage, 1 exchange plan, 1 filter criterion, 1 XDTO package, 2 HTTP services, 1 web service) |
| **Total** | **213 / 213** |

### Adopted objects — verified recipe (corrects the plan's 4.6)

`updateAdoptedObject` is **not** the right tool after a base rename and actually fails:
`CommonModule.Интеграция is not in the base configuration` — by the time the extension is
touched, the base object already carries the new name, so the old FQN cannot be resolved.

What works, verified on `Интеграция` → `Integration` on 2026-11-29:

1. `renameObject` in the **base** project.
2. `renameObject` in the **extension** to the **same new name**.

Result: `inspectObject` in `tests` reports `objectBelonging: Adopted` and the **same `uuid`**
(`7e34f160-4332-4df7-a375-d89af6ab4777`), so the adoption link survives the rename. The earlier
revert of these three modules happened for a different reason — the base still had the Russian
name, so renaming only the extension made the two names diverge.

**Separate sub-item — form-item names (not counted in the table above).** The object/attribute table above counts metadata children; the *form item and column* names are tracked separately. Measured 2026-11-30 (before the sweep): `name>\p{IsCyrillic}+` over every `*.form` in `src` returned **2660 hits across 60+ forms**. **The item sweep is now closed for every form in `src`**: each form was renamed item-by-item and verified through `GetMarkers` on its `.form`/`Module.bsl`, the last two large ones being `EventLog/EventLogForm` (40 real items, 1 baseline `SU113`) and `Report.SettlementsReport/VariantForm` (66 real items across the five DCS-settings pages, 4 `Items.*` references fixed in the module, module markers all warnings). **Standard form names `Объект` / `Список` — closed 2026-11-30** (was deferred as its own pass). `Объект`→`Object` in **36 forms**; `Список`→`List` in **28 forms**; both text sweeps (`name>Объект`, `name>Список<` over `*.form`) now return **0**. Recipe: `renameFormElement` renames the item on the first call and the attribute on a second identical call, which returns the false error *"the form has no attribute named X"* while actually applying — always confirm by text search, never by the reply. Renaming the table item auto-renames all generated children (`СписокКоманднаяПанель`→`ListCommandBar`, `СписокСтрокаПоиска`→`ListSearchString`, `СписокСостояниеПросмотра`→`ListViewStatus`, `СписокУправлениеПоиском`→`ListSearchControl`, plus `…ExtendedTooltip`/`…ContextMenu`), but the item's `<segments>` paths keep the old attribute name until the attribute call is made — both calls are mandatory. Sampled forms (`Products.StockBalanceListForm`, `Banks.ManagedItemForm`, `Order.ListForm`) = 0 errors; project-wide markers show only the pre-existing baseline. **Form attributes / ValueTable-DynamicList columns — closed 2026-11-30.** Started from **66** residual `Items.<Cyrillic>` references in 12 form modules; the audit now returns **2**, both the same generated name in `VariantForm`. Renamed: `Meetings.ItemForm` (`StartTime`/`EndTime`, module-only fix — the item had already been renamed), `Products.ItemForm` (`EditingGroup`/`ViewGroup`), `StoredFiles.CertificateList` (`PerformSelection`, `ShowListButton`, `Cancel`), `MobileDeviceSettings` (`ProviderNameConstantsSet`), `ActiveUsersList` (`UsersList`), `DocumentPosting` (`SelectedDocuments`, `DocumentsList`), `Email` (`IncomingList`, `OutgoingList`), `FormSettingsManagement` (`FilteredForms`), `MarkedObjectsDeletion` (`MarkedForDeletionList`, `NonDeletedObjectsTree`), the nine mobile command buttons of `Counterparties.ItemForm` and the two of `Order.DocumentForm`. The refactoring rewrites `Items.<old>` in the modules automatically; all 11 affected modules report **0 errors**. `ФормаПозвонить`-style buttons turned out to be renameable (the "predefined item" refusal covers only `ФормаКоманднаяПанель`/`ФормаОК`/`ФормаОтмена`). **Documented exception:** `SettlementsReport.VariantForm` — `Items.КомпоновщикНастроекНастройки` plus five Russian string literals are settings-composer generated names; renaming the attribute would rename the 67 generated children but leave the literals stale, and no marker sees a wrong literal.

**Phase 4.4 — `en` synonyms and tooltips: closed 2026-11-30.** The fixture's `Configuration.mdo` declares **only `Language.English`** (`defaultLanguage = Language.English`, one `<languages>` entry), so every `<key>ru</key>` synonym is dead metadata: the platform reads `en`, and an object without an `en` synonym displays by name. The pass therefore adds missing `en` keys rather than translating `ru` in place. Result: `en` keys **280 → 523**; **files with `ru` but no `en` = 0**; 726 `ru` keys remain, harmless. Covered: `Documents` 8/8 (76 values), `Catalogs` 21/21 (84), `DataProcessors` 1/1 (3), `InformationRegisters` 6/6 (27), `AccumulationRegisters` 3/3 (11), `AccountingRegisters` 1/1 (2), `DocumentJournals` 2/2 (11), `ChartsOfAccounts` 1/1 (3), `ChartsOfCharacteristicTypes` 1/1 (1), all 8 `Enums` (object synonyms + 20 enum values), and the 23 objects that had no `en` key at all (22 common modules + `WebService.MAExchange`). Mechanism: `setChildProperty` with `child_kind` = `object_attribute`/`tabular_section`/`tabular_section_attribute`/`dimension`/`resource`/`journal_column`/`enum_value`, `property_name` = `synonym`|`toolTip`, `language_code=en`; object level via `setObjectProperty`; the tool appends a second `<synonym><key>en</key>…</synonym>` block and keeps `ru`. Sampled `.mdo` files from every group report **0 errors**. Per-form progress lives in the session plan.

> **Superseded 2026-12-01 by Phase 9.** The line above ("726 `ru` keys remain, harmless") is **historical and no longer true as a statement of policy**: the user added a hard requirement that **no Russian word may remain in any project source file**, so every `ru` synonym/explanation/toolTip/comment is now in scope and is being rewritten in English in Phase 9-A2. The Phase 4 counts above (213/213 objects, 82/82 forms, 523 `en` keys) are unaffected — they describe renames and `en` coverage, which remain complete. Phase 9 progress is tracked in the session plan, not here.

**Metadata `.mdo` Cyrillic `<name>` sweep — closed 2026-11-30, with a documented exception list.** `SearchText "name>[А-Яа-яЁё]"` over `*.mdo` in `src`: **126 → 62 → 59 → 58** hits (the last drop is the 2026-12-01 predefined-item rename). The 9 renames that closed it: templates `Catalog.Products.МакетПечатиШтрихкода`→`BarcodePrintTemplate`, `Catalog.Products.МакетПрайсЛиста`→`PriceListTemplate`, `Document.GoodsIssue.МакетПечати`→`PrintTemplate`, `Document.GoodsIssue.БланкДоставки`→`DeliveryForm`, and `ОсновнаяСхемаКомпоновкиДанных`→`MainDataCompositionSchema` in `Report.PaymentDocuments`, `Report.SalesGoodsRelation`, `Report.SettlementsReport`; forms `Catalog.Banks.ФормаЭлемента`→`ItemForm`, `.ФормаСписка`→`ListForm`, `.ФормаВыбора`→`ChoiceForm`. **Correction:** those three `Banks` forms were previously dismissed as "referencing forms that do not exist" — they do exist, as legacy `Form.oform` files with `formType=Ordinary`, and rename cleanly. The 58 remaining hits are all deliberate exceptions: 37 `Guide` spreadsheet-template area names; 7 `Отбор.*` filter keys plus `Characteristics.ОбъектОтбораВидовХарактеристик`; 3 `TradeEquipmentSettings` scanner keys; 1 predefined item (`Warehouses.НеИспользовать`; `PriceTypes.Закупочная`→`Purchase` closed 2026-12-01); 8 object commands (no `command` kind in any rename operation); 1 dangling `GoodsIssue` choice-parameter link.

Arithmetic check, re-derived on 2026-11-30 from `Configuration.mdo` instead of trusting the earlier totals:
43 + 21 + 8 + 2 + 10 + 4 + 12 + 8 + 22 + 4 + 9 + 6 + 8 + 22 + 34 = 213.
The old denominator 214 was an over-count by one. Measured inventory: **210 top-level entries** in
`Configuration.mdo` plus **3 nested subsystems** = **213** (a naive `^  <tag>Type.Name` grep over
`Configuration.mdo` reports 213 lines only because three `default*Form` references match the same
shape). All 213 now carry English names, and the configuration root is `DemoApplication` as well (renamed by the
user in EDT on 2026-11-30) — no Cyrillic name survives in `src` at any depth
(`Glob */*[А-Яа-я]*` → 0, `^  <name>[А-Яа-я]` in `src/*/*/*.mdo` → 0).

Forms are tracked separately and are **not** part of the 213 top-level objects: **82 / 82 renamed**
(8 common forms + 74 object forms). No `.form` folder in `src` carries a Cyrillic name any more —
`Glob **/Forms/*[А-Яа-я]*/Form.form` returns 0.

Constants group is closed. All 40 renames verified at 0 markers on their own `.mdo` path; the
last one (`УчетПоСкладам` → `AccountingByWarehouse`) was verified with `verify=true` and also
returned 0.

Renamed: `АдресIMAPСервера`→`IMAPServerAddress`, `АдресPOP3Сервера`→`POP3ServerAddress`,
`АдресSMTPСервера`→`SMTPServerAddress`, `ВоспроизводитьТекстУведомления`→`PlayNotificationText`,
`ВыборПровайдераГеопозиционирования`→`GeolocationProviderSelection`,
`ИдентификаторПриложенияWNS`→`WNSAppIdentifier`,
`ИмяОтправителяПочтовогоСообщения`→`MailSenderName`, `ИмяПровайдера`→`ProviderName`,
`ИспользоватьAPNS`→`UseAPNS`, `ИспользоватьGCM`→`UseGCM`, `ИспользоватьIMAP`→`UseIMAP`,
`ИспользоватьPushУведомления`→`UsePushNotifications`, `ИспользоватьWNS`→`UseWNS`,
`ИспользоватьСетьПередачиДанных`→`UseDataNetwork`,
`ИспользоватьСотовуюСеть`→`UseCellularNetwork`, `ИспользоватьСпутники`→`UseSatellites`,
`КлючCервераОтправителяGCM`→`GCMSenderServerKey`, `КлючПриложенияWNS`→`WNSAppKey`,
`КодНовогоУзлаПланаОбмена`→`NewExchangePlanNodeCode`,
`ЛогинСервисаПередачиPushУведомлений`→`PushNotificationServiceLogin`,
`МаркерДоступаWNS`→`WNSAccessToken`, `НомерПриложенияGoogleCloud`→`GoogleCloudAppNumber`,
`ПарольIMAP`→`IMAPPassword`, `ПарольPOP3`→`POP3Password`, `ПарольSMTP`→`SMTPPassword`,
`ПериодПроверкиНеотработанныхЗаказов`→`UnprocessedOrdersCheckPeriod`, `ПортIMAP`→`IMAPPort`,
`ПортPOP3`→`POP3Port`, `ПортSMTP`→`SMTPPort`, `ПользовательIMAP`→`IMAPUser`,
`ПользовательPOP3`→`POP3User`, `ПользовательSMTP`→`SMTPUser`,
`РаботаСТорговымОборудованием`→`TradeEquipmentUsage`,
`СертификатМобильногоПриложенияIOS`→`IOSMobileAppCertificate`,
`ТаймаутИнтернетПочты`→`InternetMailTimeout`, `ТолькоБесплатные`→`FreeOnly`,
`ТолькоЗащищеннаяАутентификацияIMAP`→`IMAPSecureAuthenticationOnly`,
`ТолькоЗащищеннаяАутентификацияPOP3`→`POP3SecureAuthenticationOnly`,
`ТолькоЗащищеннаяАутентификацияSMTP`→`SMTPSecureAuthenticationOnly`,
`УчетПоСкладам`→`AccountingByWarehouse`.
Unchanged (already Latin): `SSLSMTP`, `SSLIMAP`, `SSLPOP3`.

## Marker baseline of `configuration` (measured 2026-11-29 after the constants group)

Project-wide `GetMarkers(marker_type=1c)` → **1156 markers**. This is a pre-existing
metadata-quality baseline of the demo configuration, not a consequence of the renames. In the
first 200 the composition is `SU193` (server common module has incorrect type settings),
`SU199` (client common module name lacks the `Клиент/Client` suffix), `SU202` (privileged common
module lacks the `ПолныеПрава/FullAccess` suffix), `SU119` (legacy `mainFilterOnPeriod` on
`ЦеныТоваров`), `SU260`/`SU261` (role rights set for predefined data), `SU282` (web client right on the configuration root, which was still `ДемонстрационноеПриложение` at the time of measurement and is now `DemoApplication`).

**Correction to an earlier inference in this document.** I first wrote that the renamed constants
"each report 0 markers on their own `.mdo` path — so `renameObject` propagated the references".
That reasoning is **invalid** and is withdrawn: a `.mdo`-path marker set carries metadata markers
only and **never** code markers, so a clean `.mdo` says nothing about broken references inside
`.bsl` files. The only evidence actually obtained is that the first 200 entries of the
project-wide scan contain no marker about a renamed constant. Reference propagation is therefore
**not proven** and must be verified by a full pass over the `.bsl` paths once the renames are
complete.

Caveat, recorded honestly: only the first 200 of 1156 markers were inspected, and no
pre-rename baseline was captured for comparison. A like-for-like comparison is deferred to the
end of Phase 4, when all 213 objects are renamed and a single full pass is meaningful.

Scope decision (user, 2026-11-29): objects **and** attributes are renamed to English, all BSL
modules are rewritten to English syntax, and `scriptVariant` is switched to `English` at the end.

---

## Naming rules for this fixture

It is a *demo trade configuration*, so names must read as domain English, not as transliterations.
Singular for object types that represent a single entity (documents, registers), plural for
catalogs and collections.

## Known name collisions (legal — 1C names are unique per type, not globally)

These pairs intentionally receive the same English name and must not be "disambiguated":

| Russian name | English | Types sharing it |
|---|---|---|
| `Пользователи` | `Users` | Catalog, CommonModule |
| `Интеграция` | `Integration` | Subsystem, CommonModule |
| `Характеристики` | `Characteristics` | InformationRegister, Subsystem (nested) |
| `ТоварныеЗапасы` | `Inventory` | Subsystem, AccumulationRegister |
| `Продажи` | `Sales` | Subsystem, AccumulationRegister |
| `ОбщиеНастройки` | `CommonSettings` | CommonForm, CommonCommand |
| `УчетПоСкладам` | `AccountingByWarehouse` | Constant, FunctionalOption |
| `ХранилищеВариантовОтчетов` | `ReportVariantsStorage` | Catalog, SettingsStorage |
| `Основной` | `Main` | ChartOfAccounts, ChartOfCalculationTypes, AccountingRegister |
| `Организация` | `Organization` | CommonAttribute, FunctionalOptionsParameter |

One deliberate divergence: the common module `РаботаСТорговымОборудованием` becomes
`TradeEquipment`, while the constant and the functional option of the same name become
`TradeEquipmentUsage` — otherwise the module name would read like a flag.

---

## Configuration root

- [x] `Configuration` — the root's own name is **`DemoApplication`**: renamed by the user in EDT on
      2026-11-30 (the tool cannot do it — `renameObject` rejects the type `Configuration`). Synonym is
      already `Demo application`, and EDT's refactoring rewrote the three `Rights.rights` entries to
      `Configuration.DemoApplication`.
- [ ] `brief_information` / `detailed_information` — their `ru` values still read
      "Демонстрационное приложение"; to be switched to English in Phase 4.4 together with the other
      presentations. Keep `vendor`/`version` as they are (vendor branding is not a name to translate).

---

## Subsystems (9, incl. 3 nested)

| # | Russian | English | Notes |
|---|---|---|---|
| 1 | `Финансы` | `Finance` | |
| 2 | `Финансы.Банк` | `Finance.Bank` | nested — rename via move → rename → move back |
| 3 | `ТоварныеЗапасы` | `Inventory` | |
| 4 | `ТоварныеЗапасы.Характеристики` | `Inventory.Characteristics` | nested |
| 5 | `ТоварныеЗапасы.Цены` | `Inventory.Prices` | nested |
| 6 | `Продажи` | `Sales` | |
| 7 | `Предприятие` | `Enterprise` | |
| 8 | `Интеграция` | `Integration` | |
| 9 | `Закупки` | `Purchasing` | |

Nested subsystems cannot be renamed directly (`renameObject` takes a top-level FQN only,
`renameChild` has no `subsystem` kind). Recipe per nested subsystem: `moveSubsystem` to top
level → `renameObject` → `moveSubsystem` back under the parent.

## Catalogs (21)

| # | Russian | English |
|---|---|---|
| 1 | `Банки` | `Banks` |
| 2 | `Валюты` | `Currencies` |
| 3 | `ВидыЦен` | `PriceTypes` |
| 4 | `Встречи` | `Meetings` |
| 5 | `ВходящиеПисьма` | `IncomingEmails` |
| 6 | `ЗначенияХарактеристик` | `CharacteristicValues` |
| 7 | `ИсходящиеПисьма` | `OutgoingEmails` |
| 8 | `Контрагенты` | `Counterparties` |
| 9 | `НастройкиИнтеграции` | `IntegrationSettings` |
| 10 | `МобильныеУстройства` | `MobileDevices` |
| 11 | `НастройкиТорговогоОборудования` | `TradeEquipmentSettings` |
| 12 | `Организации` | `Organizations` |
| 13 | `ПочтовыеВложения` | `MailAttachments` |
| 14 | `Пользователи` | `Users` |
| 15 | `РасчетныеСчета` | `BankAccounts` |
| 16 | `РасчетныеСчетаКонтрагентов` | `CounterpartyBankAccounts` |
| 17 | `Регионы` | `Regions` |
| 18 | `Склады` | `Warehouses` |
| 19 | `Товары` | `Products` |
| 20 | `ХранилищеВариантовОтчетов` | `ReportVariantsStorage` |
| 21 | `ХранимыеФайлы` | `StoredFiles` |

## Documents (8)

| # | Russian | English | Note |
|---|---|---|---|
| 1 | `ДокументРассчета` | `SettlementDocument` | original name has a typo (`Рассчета` → `Расчета`); English uses the correct sense |
| 2 | `Заказ` | `Order` | |
| 3 | `ОперацияПоУчетуТоваров` | `GoodsAccountingOperation` | |
| 4 | `Оплата` | `Payment` | |
| 5 | `ПоступлениеДенег` | `CashReceipt` | |
| 6 | `ПриходТовара` | `GoodsReceipt` | |
| 7 | `РасходТовара` | `GoodsIssue` | |
| 8 | `УстановкаЦен` | `PriceSetting` | |

## Document journals (2)

| # | Russian | English |
|---|---|---|
| 1 | `ДокументыПродаж` | `SalesDocuments` |
| 2 | `ФинансовыеДокументы` | `FinancialDocuments` |

## Registers (10)

| # | Russian | English | Type |
|---|---|---|---|
| 1 | `ТоварныеЗапасы` | `Inventory` | AccumulationRegister |
| 2 | `Продажи` | `Sales` | AccumulationRegister |
| 3 | `Взаиморасчеты` | `Settlements` | AccumulationRegister |
| 4 | `Основной` | `Main` | AccountingRegister |
| 5 | `ЦеныТоваров` | `GoodsPrices` | InformationRegister |
| 6 | `Характеристики` | `Characteristics` | InformationRegister |
| 7 | `КурсыВалют` | `CurrencyRates` | InformationRegister |
| 8 | `МобильныеОтчеты` | `MobileReports` | InformationRegister |
| 9 | `СостояниеВходящихПисем` | `IncomingEmailsState` | InformationRegister |
| 10 | `СостояниеИсходящихПисем` | `OutgoingEmailsState` | InformationRegister |

## Reports (4)

| # | Russian | English |
|---|---|---|
| 1 | `ВзаимосвязьПродажТоваров` | `SalesGoodsRelation` |
| 2 | `ДокументыОплата` | `PaymentDocuments` |
| 3 | `ОстаткиТоваровНаСкладах` | `GoodsStockByWarehouse` |
| 4 | `ОтчетПоВзаиморасчетам` | `SettlementsReport` |

## Data processors (12)

| # | Russian | English |
|---|---|---|
| 1 | `АдминистративныйСервис` | `AdministrativeService` |
| 2 | `ЖурналРегистрации` | `EventLog` |
| 3 | `НастройкиПользователя` | `UserSettings` |
| 4 | `ПроведениеДокументов` | `DocumentPosting` |
| 5 | `Путеводитель` | `Guide` |
| 6 | `СписокАктивныхПользователей` | `ActiveUsersList` |
| 7 | `УдалениеПомеченныхОбъектов` | `MarkedObjectsDeletion` |
| 8 | `УправлениеАгрегатамиПродаж` | `SalesAggregatesManagement` |
| 9 | `УправлениеНастройкамиФорм` | `FormSettingsManagement` |
| 10 | `УправлениеПолнотекстовымПоиском` | `FullTextSearchManagement` |
| 11 | `УправлениеСистемойВзаимодействия` | `CollaborationSystemManagement` |
| 12 | `ЭлектроннаяПочта` | `Email` |

## Enums (8)

| # | Russian | English |
|---|---|---|
| 1 | `ВидНастройкиАутентификацииSMTP` | `SMTPAuthenticationSettingType` |
| 2 | `ВидСодержимогоВходящегоПисьма` | `IncomingEmailContentType` |
| 3 | `ВидыМобильныхОтчетов` | `MobileReportTypes` |
| 4 | `ВидыТоваров` | `ProductTypes` |
| 5 | `ИспользоватьПровайдерГеопозиционирования` | `UseGeolocationProvider` |
| 6 | `НазначениеХарактеристик` | `CharacteristicPurpose` |
| 7 | `PushУведомления` | `PushNotifications` |
| 8 | `СостоянияЗаказов` | `OrderStates` |

## Common modules (22)

| # | Russian | English |
|---|---|---|
| 1 | `ГеопозиционированиеКлиент` | `GeolocationClient` |
| 2 | `ГеопозиционированиеСервер` | `GeolocationServer` |
| 3 | `Интеграция` | `Integration` |
| 4 | `ИнтеграцияМагазин` | `StoreIntegration` |
| 5 | `ОбменМобильныеОбщее` | `MobileExchangeCommon` |
| 6 | `ОбменМобильныеПереопределяемый` | `MobileExchangeOverridable` |
| 7 | `ПодпискиНаСобытия` | `EventSubscriptions` |
| 8 | `Пользователи` | `Users` |
| 9 | `Помощник` | `Assistant` |
| 10 | `ПомощникКлиент` | `AssistantClient` |
| 11 | `РаботаСИсториейДанных` | `DataHistoryWork` |
| 12 | `РаботаСПанельюЗадач` | `TaskPanelWork` |
| 13 | `РаботаСПолнотекстовымПоиском` | `FullTextSearchWork` |
| 14 | `РаботаСПочтой` | `MailWork` |
| 15 | `РаботаСПочтойВызовСервера` | `MailWorkServerCall` |
| 16 | `РаботаСТорговымОборудованием` | `TradeEquipment` |
| 17 | `РаботаСХранилищемОбщихНастроек` | `CommonSettingsStorageWork` |
| 18 | `РегистрацияОшибок` | `ErrorRegistration` |
| 19 | `РегламентныеЗаданияАгрегатов` | `AggregateScheduledJobs` |
| 20 | `СервисныеМеханизмы` | `ServiceMechanisms` |
| 21 | `УведомленияКлиент` | `NotificationsClient` |
| 22 | `УведомленияСервер` | `NotificationsServer` |

## Common forms (8) and common commands (6)

| # | Russian | English | Type |
|---|---|---|---|
| 1 | `ФормаПодбора` | `SelectionForm` | CommonForm |
| 2 | `ФормаПодбораМобильная` | `SelectionFormMobile` | CommonForm |
## Library runtime contract (2026-12-03)

| Old | New | Group |
|---|---|---|
| `НекорректныйКонтекстИсполнения` | `InvalidExecutionContext` | error type |
| `ТестНеРеализован` | `NotImplemented` | error type |
| `ОшибкаОбработкиСобытия` | `EventHandlingError` | error type |
| `ОшибкаСравнения` | `ComparisonError` | error type |
| `ЧтенияТестов` | `TestLoadingError` | error type |
| `МалоПараметров` | `TooFewParameters` | error type |
| `МногоПараметров` | `TooManyParameters` | error type |
| `Утверждений` | `AssertionError` | error type |
| `Исполнения` | `ExecutionError` | error type |
| `Ожидание` | `Pending` | status |
| `Исполнение` | `Running` | status |
| `Успешно` | `Success` | status |
| `Ошибка` | `Error` | status |
| `Сломан` | `Broken` | status |
| `Пропущен` | `Skipped` | status (also an error type) |
| `НеРеализован` | `NotImplemented` | status |

Statuses are produced by `YAxFactory.TestExecutionStatuses()` (`Insert("key","key")`, lines 78–84) and consumed in 10 files. A `Statuses.KEY` replacement also covers `TestExecutionStatuses.KEY`; only `TestExecutionStatuses().KEY` needs its own edit. The doc block above the function must name the new keys or the constructor-return check raises 8 errors.

Markers: `YAxFactory` 0, `YAxErrorRegistrationInternal` 0, `YAxRunnerInternalClientServer` 0; `YAxFactoryInternal` 1 (pre-existing `Идентификатор` doc-comment error). Extension total **7,839 → 7,744 hits / 301 files**.
### Description-structure keys (2026-12-03)

| Old | New | Producer |
|---|---|---|
| `Статус` | `Status` | `YAxFactory:420` |
| `Ключ` | `Key` | `YAxFactory:272`, `YAxFactoryInternal:57,71` |
| `Представление` | `Presentation` | `YAxFactory`, `YAxFactoryInternal`, `YAxMetadata` |
| `Имя` | `Name` | `YAxFactory:379,414,444`, `YAxFactoryInternal:124,160` |
| `Теги` | `Tags` | `YAxFactory:561`, `YAxFactoryInternal:659` |
| `Использовать` | `Use` | `YAxSmokeTests:53`, `YAxSmokeTestsInternalClientServer:44,47,57,61,83` |

Readers: 22 modules in `exts/yaxunit/src` plus five `tests/` modules. Two hazards that search cannot see, both caught by markers: field-list strings (`Fields = "Key, Presentation, Status"`, `Attributes = "Name,Presentation"`) must be edited by hand, and every description builder's doc block must name the new keys or the constructor-return check raises errors (`YAxFactoryInternal` 8, `YAxMetadata` 4, `YAxFactory` 2).

Extension total **7,744 → 7,516 hits / 300 files** (`*.bsl` 3,130).
### Nested description keys (2026-12-03)

`Метаданные`→`Metadata`, `НаборыТестов`→`TestSets`, `Тесты`→`Tests`, `Ошибки`→`Errors`, `Сообщения`→`Messages`, `Сообщение`→`Message`, `Модуль`→`Module`, `Набор`→`Set`, `Тест`→`Test`, `Значение`→`Value`, `Успешно`→`Success`, `Уровень`→`Level`, `КонтекстВызова`→`CallContexts`, `НомерВНаборе`→`NumberInSet`.

35 files, 142 code edits plus a doc-block pass. Ordering rule: replace the longest key first (`Сообщения` before `Сообщение`, `Тесты` before `Тест`, `НаборыТестов` before `Набор`), otherwise the short key corrupts the long one. Four `New Structure("…")` field-list strings needed hand edits — no `.X` replacement can reach them.

Extension total **7,516 → 7,187 hits / 300 files**.
### Last description keys (2026-12-03)

`Параметры`→`Parameters`, `Форматы`→`Formats`, `Идентификатор`→`Id`, `ЗаписьВКаталог`→`WriteToDirectory`, `ФильтрВыбораФайла`→`FileSelectionFilter`, `ИмяФайлаПоУмолчанию`→`DefaultFileName`, `ПроверяемоеЗначение`→`CheckedValue`, `ОжидаемоеЗначение`→`ExpectedValue`, `ИмяСвойства`→`PropertyName`, `СохраняемыйКонтекст`→`SavedContext`, `Ошибка`→`Error`.

29 files, 128 code edits. Three `New Structure("…")` field lists needed hand edits, plus `Result.Insert("Ошибка")`.

Snippet budget note: 19 sequential edits exceed the 30 s sandbox limit and the run is terminated part-way — the snippet is **not** atomic. Recovery is a leftover search followed by a small finishing snippet.

Extension total **7,187 → 7,050 hits / 298 files**. Runtime contract fully English.
### Identifier sweep — first modules (2026-12-03)

Keys of `YAxFilteringInternal`: `ЕстьФильтр*`→`Has*Filter` (6). Metadata: `ЭтоКлюч`→`IsKey`, `КлючТипаЗначения`→`ValueTypeKey`. Runtime: `ТекущийМодуль`→`CurrentModule`, `ИмяМодуля`→`ModuleName`, `ИспользоватьПоиск`→`UseSearch`, `ФактическоеЗначение`→`ActualValue`.

Mockito trio (`MockitoInternal`, `MockitoLearning`, `MockitoVerifications`): ~35 identifiers translated, zero Cyrillic left in code lines, 0 markers each.

Safe bare-rename test: collect all Cyrillic identifiers of the target file first and confirm none of them starts with the token — `Тип` is safe only after `ТипДействия` is already gone.

`YAxMetadataInternalServerCall`: 45 metadata-description identifiers translated (type/register/plan families, `Дт`→`Debit`, `Кт`→`Credit`), module now 0 Cyrillic lines and 0 markers.

`YAxTestDataInternalServer`: 65 identifiers translated, 0 Cyrillic lines, 0 markers. Extension total **6653 hits / 296 files**. Modules finished after it: `YAxPredicates` (25 predicate names: `ИмеетСвойство`→`HasProperty`, `НеИмеетТип`→`NotHasType`, `ВСписке`→`InList`, `БольшеРавно`→`GreaterOrEqual`, `МеждуВключаяГраницы`→`BetweenIncludingBounds`, `СодержитСтрокуПоШаблону`→`ContainsStringByPattern`…), `YAxFactory` (29: `ВыполнятьМодульноеТестирование`→`RunUnitTests`, `ДымовыеТесты`→`SmokeTests`, `НаборТестов`→`TestSet`, `ВТранзакции`→`InTransaction`, `ВидСравнения`→`ComparisonType`…), `YAxAssertions` (27, same predicate vocabulary as `YAxPredicates` plus `ТекстИсключения`→`ExceptionText`, `ГлубокийАнализ`→`DeepAnalysis`, `ПрефиксОшибки`→`ErrorPrefix`, `Утверждение`→`Assertion`; the separator literal `" и "` became `" and "`), `YAxRunnerInternalClient` (31: `КлиентскиеТесты_*`→`ClientTests_*`, `СерверныеТесты_*`→`ServerTests_*`, `ЭтоОсновнаяЦепочкаИсполнения`→`IsMainExecutionChain`; note `Клиентские`/`Клиент` were deliberately given **different** English names — `ClientTests` and `Client` — because collapsing both to `Client` would have produced duplicate structure keys), `YAxCodeGeneratorInternalServer` (52: `КвалификаторыСтроки`→`StringQualifiers`, `ОписаниеТипов`→`TypeDescription`, `НайтиПоНаименованию`→`FindByDescription`, `ДопустимыйЗнак`→`AllowedSign`, `ПометкаУдаления`→`DeletionMark`…). All five: 0 Cyrillic code lines, 0 markers. **PARKED, needs a decision — 7 `Format()` calls in `YAxCodeGeneratorInternalServer` (lines 1260, 1268, 1272, 1321, 1330, 1334, 1374) still carry Russian format codes** (`ДФ='гггг.ММ.дд ЧЧ:мм:сс'`, `БЛ=False; БИ=True`, `ЧРД=.; ЧН=0; ЧГ=;`). These are locale-dependent platform format strings: rewriting them to `DF`/`yyyy`/`BF`/`BT`/`ND`/`NZ`/`NG` changes *rendered output*, not just a name, and the English code table could not be confirmed from the documentation in this session (`Fetch_Documentation` could not resolve the «Функции форматирования» path). They must not be guessed. Extension total **6,337 hits / 295 files**. **Format strings RESOLVED — the parked item is closed.** `Fetch_Documentation` on `Платформа 1C/Объекты/Глобальный контекст/Методы/Функции форматирования.md` (path must be given **without** the `v8.5.1.1646 — ` prefix that `Search_Documentation` prints, otherwise the fetch reports «Документ не найден») gave the official code table: `ЧЦ`=ND, `ЧДЦ`=NFD, `ЧРД`=NDS, `ЧРГ`=NGS, `ЧН`=NZ, `ЧГ`=NG, `ДФ`=DF (`гггг`=yyyy, `ММ`=MM, `дд`=dd, `ЧЧ`=HH, `мм`=mm, `сс`=ss), `ДЛФ`=DLF, `БЛ`=BF, `БИ`=BT. All 11 lines rewritten in `YAxCodeGeneratorInternalServer` and `YAxTestDataCreationAssistant/ManagerModule` (`"BF=False; BT=True"`, `"NG=;NDS='.'"`, `"DF='yyyy.MM.dd HH:mm:ss';"`, `"NDS=.; NZ=0; NG=;"`, `"NG=0"`). `YAxTestDataCreationAssistant/ManagerModule` finished: 101 identifiers plus the generated-code templates (`"For Each TSRow Из … Do"`→`"… In … Do"`, `|ТЧ = %1`→`|TS = %1`) — module now **0 Cyrillic lines**. Remaining in `YAxCodeGeneratorInternalServer`: two trailing comments only. Extension total **6186 hits / 294 files**.





| 3 | `ОбщиеНастройки` | `CommonSettings` | CommonForm + CommonCommand |
| 4 | `НастройкиМобильногоУстройства` | `MobileDeviceSettings` | CommonForm |
| 5 | `НастройкаПочты` | `MailSettings` | CommonForm |
| 6 | `НастройкаПомощникаНеотработанныхЗаказов` | `UnprocessedOrdersAssistantSettings` | CommonForm |
| 7 | `НастройкаPushУведомлений` | `PushNotificationsSettings` | CommonForm |
| 8 | `Звонок` | `Call` | CommonForm |
| 9 | `УстановитьСканерШтрихкодов` | `InstallBarcodeScanner` | CommonCommand |
| 10 | `УстановитьРасширениеРаботыСФайлами` | `InstallFileWorkExtension` | CommonCommand |
| 11 | `УстановитьРасширениеРаботыСКриптографией` | `InstallCryptographyWorkExtension` | CommonCommand |
| 12 | `УстановитьВидимостьОбъектовЧерезODataAPI` | `SetObjectVisibilityViaODataAPI` | CommonCommand |
| 13 | `НастроитьСканерШтрихКодов` | `ConfigureBarcodeScanner` | CommonCommand |

Note: `НастроитьСканерШтрихКодов` spells `Кодов` with a capital `К` in the original; the English
name drops the difference.

## Constants (43)

| # | Russian | English |
|---|---|---|
| 1 | `АдресIMAPСервера` | `IMAPServerAddress` |
| 2 | `АдресPOP3Сервера` | `POP3ServerAddress` |
| 3 | `АдресSMTPСервера` | `SMTPServerAddress` |
| 4 | `ВоспроизводитьТекстУведомления` | `PlayNotificationText` |
| 5 | `ВыборПровайдераГеопозиционирования` | `GeolocationProviderSelection` |
| 6 | `ИдентификаторПриложенияWNS` | `WNSAppIdentifier` |
| 7 | `ИмяОтправителяПочтовогоСообщения` | `MailSenderName` |
| 8 | `ИмяПровайдера` | `ProviderName` |
| 9 | `ИспользоватьAPNS` | `UseAPNS` |
| 10 | `ИспользоватьGCM` | `UseGCM` |
| 11 | `ИспользоватьIMAP` | `UseIMAP` |
| 12 | `ИспользоватьPushУведомления` | `UsePushNotifications` |
| 13 | `ИспользоватьWNS` | `UseWNS` |
| 14 | `ИспользоватьСетьПередачиДанных` | `UseDataNetwork` |
| 15 | `ИспользоватьСотовуюСеть` | `UseCellularNetwork` |
| 16 | `ИспользоватьСпутники` | `UseSatellites` |
| 17 | `КлючCервераОтправителяGCM` | `GCMSenderServerKey` | original contains a Latin `C` in `Cервера` |
| 18 | `КлючПриложенияWNS` | `WNSAppKey` |
| 19 | `КодНовогоУзлаПланаОбмена` | `NewExchangePlanNodeCode` |
| 20 | `ЛогинСервисаПередачиPushУведомлений` | `PushNotificationServiceLogin` |
| 21 | `МаркерДоступаWNS` | `WNSAccessToken` |
| 22 | `НомерПриложенияGoogleCloud` | `GoogleCloudAppNumber` |
| 23 | `ПарольIMAP` | `IMAPPassword` |
| 24 | `ПарольPOP3` | `POP3Password` |
| 25 | `ПарольSMTP` | `SMTPPassword` |
| 26 | `ПериодПроверкиНеотработанныхЗаказов` | `UnprocessedOrdersCheckPeriod` |
| 27 | `ПортIMAP` | `IMAPPort` |
| 28 | `ПортPOP3` | `POP3Port` |
| 29 | `ПортSMTP` | `SMTPPort` |
| 30 | `ПользовательIMAP` | `IMAPUser` |
| 31 | `ПользовательPOP3` | `POP3User` |
| 32 | `ПользовательSMTP` | `SMTPUser` |
| 33 | `РаботаСТорговымОборудованием` | `TradeEquipmentUsage` |
| 34 | `СертификатМобильногоПриложенияIOS` | `IOSMobileAppCertificate` |
| 35 | `SSLIMAP` | `SSLIMAP` | already Latin |
| 36 | `SSLPOP3` | `SSLPOP3` | already Latin |
| 37 | `SSLSMTP` | `SSLSMTP` | already Latin |
| 38 | `ТаймаутИнтернетПочты` | `InternetMailTimeout` |
| 39 | `ТолькоБесплатные` | `FreeOnly` |
| 40 | `ТолькоЗащищеннаяАутентификацияIMAP` | `IMAPSecureAuthenticationOnly` |
| 41 | `ТолькоЗащищеннаяАутентификацияPOP3` | `POP3SecureAuthenticationOnly` |
| 42 | `ТолькоЗащищеннаяАутентификацияSMTP` | `SMTPSecureAuthenticationOnly` |
| 43 | `УчетПоСкладам` | `AccountingByWarehouse` |

Constants 35–37 already consist of Latin letters only — they are listed for completeness, not
because they need a change.

## Templates, pictures, styles, other collections

**Common templates (5)**

| Russian | English |
|---|---|
| `ДрайверСканераШтрихкодов` | `BarcodeScannerDriver` |
| `КомпонентаПечатиШтрихкодовLinux32` | `BarcodePrintComponentLinux32` |
| `КомпонентаПечатиШтрихкодовLinux64` | `BarcodePrintComponentLinux64` |
| `КомпонентаПечатиШтрихкодовWindows32` | `BarcodePrintComponentWindows32` |
| `КомпонентаПечатиШтрихкодовWindows64` | `BarcodePrintComponentWindows64` |

**Common pictures (17)**

| Russian | English |
|---|---|
| `ВыделитьВажное` | `MarkImportant` |
| `КоллекцияВидыАктивныхПользователей` | `ActiveUserTypesCollection` |
| `КоллекцияВидыСобытийЖурналаРегистрации` | `EventLogEventTypesCollection` |
| `КоллекцияДляПомеченныхНаУдалениеОбъектов` | `MarkedForDeletionObjectsCollection` |
| `ОткрытьХранимыйФайл` | `OpenStoredFile` |
| `ОтправитьСМС` | `SendSMS` |
| `ПодсистемаЗакупки` | `SubsystemPurchasing` |
| `ПодсистемаПредприятие` | `SubsystemEnterprise` |
| `ПодсистемаПродажи` | `SubsystemSales` |
| `ПодсистемаТоварныеЗапасы` | `SubsystemInventory` |
| `ПодсистемаФинансы` | `SubsystemFinance` |
| `Позвонить` | `Call` |
| `ПолнотекстовыйПоискДалее` | `FullTextSearchForward` |
| `ПолнотекстовыйПоискНазад` | `FullTextSearchBack` |
| `ПроверитьПочту` | `CheckMail` |
| `СписокЗаказов` | `OrderList` |
| `ШтрихКод` | `Barcode` |

**Style items (5)**

| Russian | English |
|---|---|
| `ЦветТекстаВажнойИнформации` | `ImportantInfoTextColor` |
| `ЦветТекстаНормальногоСостояния` | `NormalStateTextColor` |
| `ЦветТекстаОшибочногоСостояния` | `ErrorStateTextColor` |
| `ЦветТекстаСущественныхИзмененийДанных` | `SignificantDataChangesTextColor` |
| `ШрифтВажнойИнформации` | `ImportantInfoFont` |

**Remaining collections**

| Russian | English | Type |
|---|---|---|
| `Организация` | `Organization` | CommonAttribute |
| `Информация` | `Information` | CommandGroup |
| `Печать` | `Print` | CommandGroup |
| `ТекущийПользователь` | `CurrentUser` | SessionParameter |
| `ЯщикIMAP` | `IMAPMailbox` | SessionParameter |
| `ХранилищеВариантовОтчетов` | `ReportVariantsStorage` | SettingsStorage |
| `Организация` | `Organization` | FunctionalOptionsParameter |
| `ВалютныйУчет` | `CurrencyAccounting` | FunctionalOption |
| `РаботаСТорговымОборудованием` | `TradeEquipmentUsage` | FunctionalOption |
| `УчетПоСкладам` | `AccountingByWarehouse` | FunctionalOption |
| `ДокументыКонтрагента` | `CounterpartyDocuments` | FilterCriterion |
| `Мобильные` | `Mobile` | ExchangePlan |
| `ПередЗаписьюДокумента` | `DocumentBeforeWrite` | EventSubscription |
| `ПередЗаписьюСправочника` | `CatalogBeforeWrite` | EventSubscription |
| `ВидыХарактеристик` | `CharacteristicTypes` | ChartOfCharacteristicTypes |
| `ВидыСубконто` | `ExtDimensionTypes` | ChartOfCharacteristicTypes |
| `Основной` | `Main` | ChartOfAccounts |
| `Основной` | `Main` | ChartOfCalculationTypes |
| `ОбменСМобильнымУстройством` | `MobileDeviceExchange` | XDTOPackage |
| `MAExchange` | `MAExchange` | WebService — already Latin, no change |
| `СлияниеИндексаППД` | `MergeFullTextSearchIndex` | ScheduledJob |
| `ПомощникНеотработанныеЗаказы` | `AssistantUnprocessedOrders` | ScheduledJob |
| `ПерестроениеАгрегатовПродаж` | `RebuildSalesAggregates` | ScheduledJob |
| `ОбновлениеАгрегатовПродаж` | `UpdateSalesAggregates` | ScheduledJob |
| `ОбновлениеИндексаППД` | `UpdateFullTextSearchIndex` | ScheduledJob |
| `ОбновлениеИсторииДанных` | `UpdateDataHistory` | ScheduledJob |
| `Администратор` | `Administrator` | Role |
| `МенеджерПоЗакупкам` | `PurchasingManager` | Role |
| `МенеджерПоПродажам` | `SalesManager` | Role |
| `Помощник` | `Assistant` | Role |
| `Продавец` | `Seller` | Role |
| `Товары` | `Products` | HTTPService |
| `ОписанияТоваров` | `ProductDescriptions` | HTTPService |

---

## Attributes — work list, not a pre-filled map

Attributes are **not** enumerated here. Each object's attributes are translated when that object
is opened, because attribute names are contextual (`Товар` → `Product` in a catalog but
`Goods` in a register resource) and a pre-made global map would produce wrong names on half of
them. Per object: `inspectObject` → list attributes, tabular sections and their attributes,
dimensions/resources, enum values, predefined items → translate → `renameChild` /
`renameObject` → `GetMarkers` on the object's `.mdo` path.

Recurring attribute names and their decided English forms (extend this list as objects are done):

| Russian | English |
|---|---|
| `Наименование` | `Description` (standard attribute — no rename needed, only the synonym) |
| `Код` | `Code` (standard) |
| `ПометкаУдаления` | `DeletionMark` (standard) |
| `ЭтоГруппа` | `IsFolder` (standard) |
| `Родитель` | `Parent` (standard) |
| `Владелец` | `Owner` (standard) |
| `Товар` | `Product` |
| `Номенклатура` | `Product` |
| `Количество` | `Quantity` |
| `Сумма` | `Amount` |
| `Цена` | `Price` |
| `Валюта` | `Currency` |
| `Организация` | `Organization` |
| `Контрагент` | `Counterparty` |
| `Склад` | `Warehouse` |
| `Дата` | `Date` (standard) |
| `Номер` | `Number` (standard) |
| `Комментарий` | `Comment` |
| `Ответственный` | `Responsible` |
| `Проведен` | `Posted` (standard) |
| `Активность` | `Active` |
| `Курс` | `Rate` |
| `Кратность` | `Multiplicity` |
| `Период` | `Period` |

---

## Order of execution (hard constraint)

1. Top-level object names (this document), one object per `renameObject` call.
2. Attributes / tabular sections / register fields / enum values / predefined items / form and
   template names, per object, immediately after its rename.
3. `en` synonyms for everything renamed (cheap, no code impact).
4. `updateAdoptedObject` in `tests`, then `smoke` — per object, in lockstep with 1–2.
5. Base-config BSL modules rewritten to English syntax.
6. `scriptVariant` → `English` (only when the project has zero Russian keywords left).
7. String-literal sweep in `tests`/`smoke` for the old fixture names.
8. `GetMarkers` on `configuration`, `tests`, `smoke`.

Steps 5–6 must not be started before 1–2 for the objects those modules touch, otherwise the
modules get rewritten twice.

---

## Phase 5 — documentation and Guide help templates (CLOSED 2026-11-30)

Not a rename pass, recorded here because it is the last translation surface of the fixture.

**Docusaurus site (`documentation/`).** All `docs/**/*.md`, `lessons/**/*.md` and `*.js` translated.
Last ten documents: `docs/features/smoke/opening-forms.md`,
`docs/features/mocking/mockito/{Examples.md (new; `Примеры.md` deleted), how-to.md, mockito.md}`,
`docs/features/test-data/data-generation/{index.md, object-builder.md, register-records-builder.md}`,
`docs/features/assertions/assertions-base.md`, `docs/features/test-registration.md`,
`docs/features/test-data/load-from-templates.md`. Every quoted API name was verified against the
engine exports, not guessed.

Acceptance measurement: `SearchText "[А-Яа-яЁё]"` over `documentation/`, patterns
`["docs/**/*.md","lessons/**/*.md","*.js"]`, `output_mode=count` → **12 files / 215 matches**, all
deliberate: smoke test-kind names and settings JSON keys (`ДымовыеТесты`, `ОткрытиеФорм`,
`Использовать`, `Исключения`, …), the `ДТ` prefix, `YAxFactory.TestExecutionStatuses()` keys,
`#Область`/`#КонецОбласти`, the `ПриСозданииНаСервере` handler, `&Вместо`/`ПродолжитьВызов`, the
`"Пропущен"` literal. No `.js` file appears → all `sidebars*.js` are Cyrillic-free.
The four process documents (`translation-glossary.md`, `vocabulary-mapping.md`, this file,
`phase1-metadata-renames.md`) stay Russian by decision.

**Guide help templates — all 34 `Templates/*/ru.html` translated** (`Агрегаты`, `БыстрыйВыборИВводПоСтроке`,
`ВнешниеКомпоненты`, `ГлавнаяСтраница`, `ДемонстрационнаяКонфигурация`, `ДинамическийСписок`,
`ЗаполнениеНачальнымиДанными`, `ИнтерфейсПриложения`, `ИнтерфейсныеСвойстваМетаданных`, `ИсторияДанных`,
`КартинкиВТабличномДокументе`, `КомандныйИнтерфейс`, `КомандыОбъектовМетаданных`, `Криптография`,
`МеханизмХарактеристик`, `МобильноеПриложение`, `МобильныйКлиент`, `НачальнаяСтраница`,
`ОписаниеСтандартныхРеквизитовВМетаданных`, `Отчеты`, `ПечатьДокумента`, `Планировщик`, `Подбор`,
`ПраваДоступа`, `ПроведениеДокументов`, `ПроверкаЗаполнения`, `ПрограммноеИзменениеОписанияФормы`,
`ПроизвольныеПредставленияОбъектов`, `РаботаСФайламиИКартинками`, `СистемаВзаимодействия`,
`СообщенияИСостояние`, `ТиповыеПриемыРазработки`, `Форма`, `ФорматированныйДокумент`,
`ФункциональныеОпции`, `ХранилищеНастроекПользователей`).

- `Write` is refused for a 1C template body (*"belongs to the body of a 1C form or template, which
  EDT owns"*); `Edit` works on the same files and is the only way in. Paragraph-level edits are the
  reliable granularity — several source paragraphs contain **double spaces** that must be reproduced
  verbatim in `old_content`.
- Only visible text was translated. `v8:` navigation hrefs, the heading anchor `id="<TemplateName>"`,
  `__STYLE__` and the MSHTML meta are preserved; `ГлавнаяСтраница` also keeps its internal ids
  (`Правая`, `Центр`, `СтрелкаЛев`, `СтрелкаПрав`, `ГлавноеМеню`, `ПолеИнформации`).
- Object names inside the templates were mapped to the renamed metadata (`Товары`→Products,
  `ПриходТовара`→GoodsReceipt, `РасходТовара`→GoodsIssue, `ХранимыеФайлы`→StoredFiles,
  `Взаиморасчеты`→Settlements, `ОстаткиТоваровНаСкладах`→GoodsStockByWarehouse, …); forms
  `ФормаСпискаСОстатками`→ListFormWithBalances, `ФормаПодбора`→DeliveryArrangement,
  `ФормаЭлемента`→ItemForm, `ФормаСписка`→ListForm.
- **Russian kept on purpose, because the identifier is Russian in the code:** `НовыйРасчетныйСчет`,
  `ПечатьРасходнойНакладной`, `КомандаПодбор`, `ПередЗакрытием`, `Открыть файлы`/`Загрузить файлы`,
  the form attribute `СуммаИзменена`, the collaboration literals (`ПомощникНеОтработанныеЗаказы`,
  discussion title «Неотработанные заказы» / key `НеотработанныеЗаказы`, the `Настройка` link), and
  the `UserSettings` label `"Краткий заголовок приложения"`.
- Post-translation audit: **34 files / 129 matches**, each inside a `v8:` href, an internal `id=`, or
  one of the identifiers above. No untranslated prose remains.

**Still open (optional, not part of Phase 5):** the Guide template *names* (folder names
`Templates/Агрегаты`, `МобильныйКлиент`, …) are metadata template names and would need a
`renameChild child_kind=template` pass plus an update of
`DataProcessors/Guide/Commands/ПутеводительПоКонфигурации/CommandModule.bsl`.

## Form-module pass — `Catalogs/Meetings` (2026-12-01)

Closed at **0 Cyrillic**: `Meetings/Forms/Calendar/Module.bsl` (175 → 0, 0 errors — the single
`SU95 «Loop has query»` is pre-existing), `Meetings/ManagerModule.bsl` (0), `Meetings/Forms/ItemForm/Module.bsl`
(8 → 0). `CommonSettingsStorageWork` is closed as well: its last hit was the period-variant default
`"День"`, which had to move together with the calendar's `"День"/"Неделя"/"Месяц"` comparisons
(`"Day"/"Week"/"Month"`).

Renamed with their bindings: `ДатаОтображенияПриИзменении`→`DisplayDateOnChange`,
`ВариантПериодаПриИзменении`→`PeriodVariantOnChange`,
`ОтображатьВстречиДругихПользователейПриИзменении`→`ShowOtherUsersMeetingsOnChange`,
`Обновить`→`Refresh`; in `ItemForm` — `ПриСозданииНаСервере`→`OnCreateAtServer`,
`ПриЗаписиНаСервере`→`OnWriteAtServer`, `ПослеЗаписи`→`AfterWrite`,
`НачалоОбработкаВыбора`/`ОкончаниеОбработкаВыбора`→`StartTimeOnChoiceProcessing`/`EndTimeOnChoiceProcessing`.

Keys that had to move producer **and** consumer together: `"Встреча"`→`"Meeting"` and
`"ПометкаУдаления"`→`"DeletionMark"` (the calendar writes them, `ManagerModule.SaveChanges` reads them),
`"Пользователь"`→`"User"` (planner dimension name used in `Dimensions.Add`, `ValueMapping` and
`DimensionValues.Get`), `"Начало"/"Конец"`→`"Start"/"End"` (the `LoadWindow` structure), the
`GetDataPeriod` result `"ДатаНачала, ДатаОкончания"`→`"StartDate, EndDate"`, and the open-form
parameter keys `"ЗначенияЗаполнения"`→`"FillingValues"`, `"Ключ"`→`"Key"` (English names from the
platform documentation).

**Tool defect recorded:** `addFormEventHandler` on a form **item** writes the binding into the item's
own `<handlers>` section, while the pre-existing bindings live inside
`<extInfo xsi:type="form:…ExtInfo"><handlers>`. Both end up in the file, and the `extInfo` copy becomes
invisible to the model, so `removeFormEventHandler` afterwards answers `changed:false` and the old
Cyrillic binding stays. `inspectForm` shows only the English one, `FormValidationChecker` keeps reporting
the Cyrillic ones. Same residue in `ItemForm` (`ПослеЗаписи`, `ПриЗаписиНаСервере`). Needs a GUI pass or
a tool fix — recorded as blocked, not as done.

**Blocked in this unit:** the auto command bar item `ФормаКоманднаяПанель` in both forms —
`renameFormElement` answers *"Forbidden to change the name of predefined item"*.

---

## Forms pass (opened 2026-12-01)

A separate pass over the **85 `.form` files** of the fixture, independent of the object-group table above —
the group rows and the `Total`/`Arithmetic check` lines still describe objects and are unaffected by it.
Starting measurement: **2358** Cyrillic hits, split by tag as **1173** `<name>`, **844** `<value>`,
**85** predefined `ФормаКоманднаяПанель` (one per form), the remainder in `<segments>`,
`<userSettingsGroup>` and inline attributes.

**Current measurement (2026-12-02, after the latest batch: `LoadForm`, `StoredFiles/ListForm`, `GoodsIssue/ListForm`, `MailSettings`, `Order/ListForm`, `Settlements/ListForm`, `UserSettings/Form`, `CommonForms/Call`, `CommonSettings`, `GoodsPrices/ListForm`, `GoodsReceipt/ListForm`, `CurrencyRates/ListForm`, `AccountingRegisters/Main/RecordSetForm`, `AccountingRegisters/Main/ListForm`, `InformationRegisters/IncomingEmailsState/ListForm`, `Catalogs/Meetings/ItemForm`, `Catalogs/Meetings/ListForm` and `DataProcessors/AdministrativeService/Form` and `Reports/GoodsStockByWarehouse/ReportForm` and `Reports/SettlementsReport/ReportForm`, `CommonForms/PushNotificationsSettings`, `Catalogs/Counterparties/ChoiceForm` and `Catalogs/Products/ChoiceForm` and `Catalogs/StoredFiles/ChoiceForm` and `Catalogs/OutgoingEmails/ItemForm` and `Catalogs/IncomingEmails/ListForm` and `Catalogs/Products/StockBalanceListForm` and `Catalogs/Products/ListForm` and `Catalogs/StoredFiles/CertificateList`, `Catalogs/Counterparties/ItemForm` and `Documents/Order/DocumentForm`, `Catalogs/Products/ItemForm`, `Reports/SettlementsReport/VariantForm` and `DataProcessors/Email/Form`, `DataProcessors/Guide/GuideForm` and `DataProcessors/EventLog/EventForm` and `DataProcessors/EventLog/EventForm`, `ChartsOfAccounts/Main/ListForm`, `ChartsOfCharacteristicTypes/ExtDimensionTypes/ChoiceForm`, `Documents/CashReceipt/ListForm`, `Documents/Payment/ListForm`, `DataProcessors/MarkedObjectsDeletion/MainForm` and `Catalogs/ReportVariantsStorage/ListForm`, `Enums/ProductTypes/ChoiceForm`, `DocumentJournals/SalesDocuments/ListForm`, `Catalogs/StoredFiles/PasswordForm` and `Reports/SettlementsReport/SettingsForm`):** **252** Cyrillic hits across the same 85 `.form` files (re-measured directly with a project-wide search over `*.form`, not by arithmetic). The residue is structural, and three checks closed the remaining "maybe fixable" questions: `renameFormElement` on the predefined auto command bar `ФормаКоманднаяПанель` passes `dry_run` and is then refused by the real call with *Forbidden to change the name of predefined item* (one such bar per form — 85 of the 252 are exactly this); `setFormAttributeType` with the attribute's own type leaves a ValueTable's columns untouched, so a ValueTable cannot be rebuilt in place; and no operation renames a ValueTable column at all — `addValueTableColumn` only adds, `renameFormElement` resolves items, attributes, commands and parameters but not columns.

## Full-surface measurement (2026-12-02)

Every earlier count covered only `*.form`, `*.bsl` and `*.html`. A project-wide scan of `src/` shows the remaining Cyrillic is spread over ten file types, 933 hits in total:

| Surface | Hits | Reachable by a tool? |
|---|---|---|
| `*.form` | 140 | columns **and handler bindings** closed; residue is 85 predefined bar names, 49 column titles, 2 item names, 1 command, 1 query alias, 2 data paths |
| `*.dcsat` (mobile report appearance template) | 0 | closed — appearance scope names translated |
| `*.dcs` (data composition schemas) | 195 | template field/query operations |
| `*.bsl` | 42 | partly — 19 add-in member names and 2 marker lines are permanent; 15 are spreadsheet area names tied to `.mxlx` |
| `*.oform` (ordinary forms, `Catalog.Banks`) | 44 | no — binary |
| `*.mxlx` (spreadsheet templates) | 31 | no — areas cannot be renamed or removed |
| `*.dcssca` (conditional appearance) | 1 | only the dead `IncomingList.Прочитано` path |
| `*.mdo` | 5 | 2 command synonyms + 3 filter criteria |
| `*.rights` | 0 | closed |
| `*.cmi` (command interfaces) | 0 | closed |
| `*.html` | 0 | closed |
| `*.dcss`, `*.pnrs` | 2 | extInfo payloads |

Earlier passes closed: `.rights` 57 → 0, `.mdo` 34 → 5, `.dcssca` 21 → 1, `.dcsat` 238 → 0, `.cmi` 9 → 0, `.html` 4 → 0, `.bsl` 109 → 42, `.form` 252 → 140. Current total: **460 hits across 110 files** (2026-12-02, re-measured).
### Item 4 closed, and the duplicate-binding regression it left (2026-12-02)

All 25 extInfo handler bindings from table A item 4 are English — a search for the six former Russian handler names over every .form and .bsl returns **0**. .form fell 165 → 140.

The GUI rebinding wrote each handler **twice**: EDT added a form-level handlers block while the pre-existing copy inside extInfo stayed, and both now name the English procedure. Six forms therefore carried 12 SU110 errors ("The handler X is already assigned to DocumentForm.X"): CashReceipt, GoodsAccountingOperation, GoodsIssue, GoodsReceipt, Order, Payment. Cleared with removeFormEventHandler without a name — that drops one of the two copies and keeps the binding; all six are back to 0 errors / 0 warnings. **Rule: after a GUI rebinding, run GetMarkers on the form — SU110 is the doubled-binding signature and the Cyrillic counter cannot see it.**

One error stays, pre-existing: SettlementsReport/Forms/VariantForm — "The handler GoToReport is already assigned to GoToReportSelectedFields.Click". The ten LabelDecoration Click bindings and the field share one procedure; decorations have no events in the EDT model, so the split is a GUI pass.

**Column titles proved tool-unreachable.** setFormItemProperty(title, language_code=en) on EventLogForm.Data answered changed:true and only added an en title ("Data") beside the ru title ("Данные"); a second call with language_code=ru again answered changed:true and left "Данные" in place. Counts unchanged (460 / EventLogForm 29). A title is written per language and the existing entry is never replaced — the 49 column titles remain GUI work.
### Tool-side pass over the reachable residue (2026-12-02)

460 → **456 hits / 108 files**.

- `GoodsIssue/DocumentForm`: `renameFormElement` `ОстаткиПоСкладу` → `StockBalance` (a `CommandBarHyperlink` running `Report.GoodsStockByWarehouse.Command.StockBalance`); its Cyrillic-named tooltip followed automatically → `StockBalanceExtendedTooltip`. 0 markers.
- `Catalogs/Meetings/Forms/Calendar/Attributes/Planner/ExtInfo/PlannerSettings.pnrs`: text `Встреча` → `Meeting`.
- `AdministrativeService/Form/Module.bsl`: removed the call `ИсторияРаботыПользователя.ОчиститьВсе()` — that common module does not exist in the configuration (22 common modules, all English; a metadata search for `*История*` returns nothing), so the command could only throw.

**Both dynamic-list alias chains are blocked by a non-scalar property.** In `StockBalanceListForm` the alias `AS Вид` and the attribute property `notDefaultUseAlwaysAttributes` (`List.Вид`) have to move together: `setDynamicListQuery` accepted `Products.ProductType AS ProductType`, but the DataPath did not follow — `SU100 "2 segment Вид referred to unknown object"` — and `setFormItemProperty` on that property is refused (*"not a scalar. It holds a collection. Valid scalar properties: adopted, comment, fillChecking, id, main, name, savedData, unchanged"*). Reverted the alias; the form is back to 0 errors. `DataProcessors/Email/Forms/Form` has the identical structure (`IncomingList` is a DynamicList with `notDefaultUseAlwaysAttributes` = `IncomingList.Прочитано`), so its chain (query + segments + `ConditionalAppearance.dcssca`) is blocked the same way. Unblock: a GUI edit of that attribute property, or a tool operation for the DataPath collection.
### CBK_Review as the naming oracle (2026-12-03)

CBK_Review spells the auto command bar `FormCommandBar` (confirmed across ten of its forms), so the target spelling was never in question. `renameFormElement` `ФормаКоманднаяПанель` → `FormCommandBar` on `Enum.ProductTypes.Form.ChoiceForm` is nevertheless refused — *"Forbidden to change the name of predefined item"* — and `setFormItemProperty(property_name=name)` refuses with *"A form element is renamed with renameFormElement (name, new_name)"*. The guard sits on the predefined **item**, not on the target name, so the oracle cannot move this class of 85 hits.

The same oracle did expose a real defect: `Catalog.Products.ItemForm` declares `<command>InformationRegister.Characteristics.StandardCommand.OpenByValue.Объект</command>`, but the register field is `Object` (`Characteristics.mdo:133`) and CBK_Review shows the parameter is the field name (`OpenByValue.StagingObject`, `OpenByValue.StagingRef`). The reference is stale — a dead standard command in the navigation panel, with 0 markers on the form. No operation edits a form command-interface record, so it needs a GUI edit.

The last step was done from the EDT GUI by the user: seven object commands renamed (`PrintGoodsIssueNote`, `OpenCalendar`, `SendEmailToCounterparty`, `OpenReport`, `OpenAdministrativeService`, `OpenConfigurationGuide`, `StockBalance`) and the additional columns `СуммаИзменена`/`ЭтоУслуга` renamed to `ChangedAmount`/`IsService`. The tool-side follow-up closed every reference those renames invalidated: 12 `Row.*` accesses in the two `DocumentForm` modules, 4 `Object.Products.*` paths in their `.dcssca`, and 4 guide-prose mentions in `.html` (including `НовыйРасчетныйСчет` → `NewBankAccount`, a *form* command of `Catalog.Counterparties.Form.ItemForm`).

### Defect found: role rights pointed at attributes that no longer exist

All 57 Cyrillic hits in the three role files were object-member paths still spelling the pre-rename Russian names — `Document.GoodsIssue.Attribute.Склад`, `Document.GoodsIssue.TabularSection.Товары.Attribute.Цена`, `InformationRegister.GoodsPrices.Dimension.ВидЦен`, `AccumulationRegister.Inventory.Dimension.Склад`, `Catalog.BankAccounts.Attribute.Номер`, `WebService.MAExchange.Operation.ЗаписатьДанные` and so on. None of those members exists any more (`Warehouse`, `Products.Price`, `PriceType`, `Inventory.Warehouse`, `AccountNumber`, `WriteData`), so every such field-level right was dangling — a real authorization defect introduced by the Phase 1 renames, invisible to markers because `.rights` files are not validated against the model. All were rewritten to the current English FQNs. What is left in `.rights` is only the four object command names, which close together with Blocker 9.

### `.mdo`: what is left and why

`WebService.MAExchange` carried 17 Cyrillic strings — synonyms of its six operations and of their twelve parameters. All are now English (`Start exchange`, `Node code`, `Mobile computer name`, `Sent number`, `Received number`, `Version`, `Get data`, `Write data`, `Mobile application data`, `Get report`, `Settings`, `Deciphering info`, `New notification subscriber ID`, `XDTO identifier`), set with `setChildProperty` and `child_kind` = `web_service_operation` / `operation_parameter`. The latter requires `object_name` in the shape `WebService.<Name>.Operation.<Name>`, not the plain operation FQN.

The 17 hits that remain sit in nine `.mdo` files and are six object commands (`ОткрытьКалендарь`, `КомандаОтправитьПисьмоКонтрагенту`, `ОткрытьОтчет`, `АдминистративныйСервис`, `ПутеводительПоКонфигурации`, `ПечатьРасходнойНакладной`), each contributing its name and its synonym, plus three names that are not commands: `Отбор.Владелец` in `Catalog.Products` and `InformationRegister.Characteristics`, `ОбъектОтбораВидовХарактеристик` in the latter, and the report variant `ОстаткиПоСкладу` of `Report.GoodsStockByWarehouse`. `setChildProperty` has no `object_command` child kind, so a command's synonym cannot be set while its name stays Russian — the pair closes only through Blocker 9.

### `.dcssca` conditional appearance: 21 → 5

Three files. The appearance parameter names turned out to be script-variant dependent — proven against `CBK_Review`, whose `.dcssca` files carry `<dcscor:parameter>Font</dcscor:parameter>`, `TextColor`, `Visible`, `Show`, `MarkIncomplete`. Translated: `ЦветТекста`→`TextColor`, `Шрифт`→`Font`, `Видимость`→`Visible`, `Доступность`→`Enabled`, `Отображать`→`Show`.

All three files also referenced pre-rename names and were dangling, like the role rights:

- `GoodsIssue` and `Order` `DocumentForm`: selection `ТоварыСумма`/`ТоварыКоличество` → `ProductsAmount`/`ProductsQuantity` (the real column items of the `Products` table), filter paths `Объект.Товары.*` → `Object.Products.*`.
- `Email.Form`: `СписокВходящие` → `IncomingList` (the dynamic-list attribute).

What is left (5 hits): `СуммаИзменена` and `ЭтоУслуга` in both document forms (additional-column names, Blocker 8) and `IncomingList.Прочитано` in `Email.Form`.

### Defect found: `Email.Form` highlights a field that does not exist

The "unread incoming mail in bold" rule filters on `IncomingList.Прочитано`, and the form itself binds `<segments>IncomingList.Прочитано</segments>` (line 1435). `Catalog.IncomingEmails` has no read flag at all — its attributes are `Date`, `Sender`, `Text`, `ContentType`, `MessageID`, `Mailbox` — and the dynamic list's custom query aliases nothing as `Прочитано`. Both the rule and the bound item have been dead since before the translation; reviving the behaviour means deciding what the flag should be, which is a functional change, not a localization one.

### `*.dcsat` mobile report appearance: 238 → 0

`Reports/GoodsStockByWarehouse/Templates/MobileReportAppearance` was the single largest Cyrillic block in the project, and every one of its 238 hits was a `<dcscor:parameter>` value — a DCS appearance scope name or appearance property name. Those identifiers are script-variant dependent (confirmed against `CBK_Review`'s own `.dcsat`/`.dcs` files, which spell the same vocabulary in English), so all 37 distinct tokens were translated:

| Russian | English |
|---|---|
| `ЗаголовокГруппировки` / `ПодвалГруппировки` | `GroupHeader` / `GroupFooter` |
| `ЗаголовокИерархическойГруппировки` / `ПодвалИерархическойГруппировки` | `HierarchicalGroupHeader` / `HierarchicalGroupFooter` |
| `…ГруппировкиСписка` (заголовок/подвал, обычная/иерархическая) | `ListGroupHeader`, `ListGroupFooter`, `ListHierarchicalGroupHeader`, `ListHierarchicalGroupFooter` |
| `…ГруппировкиКолонки` (те же четыре) | `ColumnGroupHeader`, `ColumnGroupFooter`, `ColumnHierarchicalGroupHeader`, `ColumnHierarchicalGroupFooter` |
| `ДетальныеЗаписи` | `Detail` |
| `РесурсыЗаголовка/Подвала/…ДетальныхЗаписей` | `ResourcesGroupHeader`, `ResourcesGroupFooter`, `ResourcesHierarchicalGroupHeader`, `ResourcesHierarchicalGroupFooter`, `ResourcesDetail` |
| `ИтогПоРесурсам…` (те же пять) | `ResourcesTotalGroupHeader`, `ResourcesTotalGroupFooter`, `ResourcesTotalHierarchicalGroupHeader`, `ResourcesTotalHierarchicalGroupFooter`, `ResourcesTotalDetail` |
| `ОбщиеИтогиПоВертикали` / `…Списка` | `VerticalOverall` / `ListVerticalOverall` |
| `ЗаголовокТаблицы`, `ПоУмолчанию`, `Заголовок`, `Информация` | `TableHeader`, `Default`, `Title`, `Information` |
| `ЦветТекста`, `ЦветФона`, `ЦветГраницы`, `СтильГраницы`, `Шрифт` | `TextColor`, `BackColor`, `BorderColor`, `BorderStyle`, `Font` |
| `РежимИзмененияРазмераКолонки`, `ВертикальноеПоложение`, `МинимальнаяВысота` | `ColumnSizeChangeMode`, `VerticalAlign`, `MinimumHeight` |

`MinimumHeight` and `BackColor` were the only two tokens without a direct sibling in `CBK_Review`; both were confirmed independently (`MinimumHeight` appears in `CBK_Review`'s DCS templates, `BackColor` in the documented appearance-property list of the conditional-appearance tool). The file now holds no Cyrillic at all.

### `*.dcs` data composition schemas: 195 hits, unreachable — verified, not assumed

Four schemas carry the whole block:

| Schema | Hits |
|---|---|
| `Reports/SettlementsReport/Templates/MainDataCompositionSchema` | 100 |
| `Reports/PaymentDocuments/Templates/MainDataCompositionSchema` | 47 |
| `Reports/SalesGoodsRelation/Templates/MainDataCompositionSchema` | 41 |
| `Reports/GoodsStockByWarehouse/Templates/MainDataCompositionSchema` | 7 |

69 distinct tokens in five categories: query keywords (`ВЫБРАТЬ`, `ИЗ`, `КАК`), field aliases (`dataPath`/`field`), period fields carrying a `<role>`, total expressions using the Russian aggregate `Сумма(...)`, parameters whose value is an `<expression>` over another parameter, plus the data source name `ИсточникДанных1`, the data set name `НаборДанных1`, the settings variant `Основной`, a `balanceGroupName` and presentation texts.

A faithful rename is impossible through the metadata API, and each reason was checked against the operation itself rather than inferred:

1. `.dcs` is a structural file — a direct edit is rejected by design, so everything must go through the template operations.
2. No operation renames a **data source**, a **data set** or a **settings variant**. `setTemplateSettingsVariant` creates or updates a variant *by* `variant_name`; there is no remove and no rename, so a call with `Main` would leave `Основной` in place as a second variant.
3. `setTemplateParameter` accepts `type`, `length`, `precision`, `date_fractions`, `non_negative`, `title` — but not an expression. `НачалоПериода` and `КонецПериода` derive their value from `<expression>&amp;Период.ДатаНачала</expression>` / `&amp;Период.ДатаОкончания`, so renaming them through remove + add would silently drop the derivation and leave two parameters that no longer track the period.
4. `addTemplateField` accepts `data_path`, `type`, qualifiers and `title` — but not the field's `<role>`. The eleven `ПериодСекунда … ПериодГод` fields carry `<dcscom:periodNumber>` + `<dcscom:periodType>Additional`, and the dimension fields carry `dcscom:dimension`; removing and re-adding them would break period grouping in the report with no marker to show it.
5. `importConfigurationXml` imports a Designer dump as a **new project** (`project_name` names the project it creates) — it is not a per-file patch channel for an existing project.

The only reachable fragment is the query text itself (`setTemplateQuery`), and changing its aliases is exactly what invalidates the field list. So the schemas stay untouched: a half-rename here would produce reports that open, validate clean and return wrong data.

## GUI-debt register — what only the EDT form/property editor can finish

Everything below is Cyrillic that no metadata operation can move. Each row is one action in the EDT editor; the English names are the ones the surrounding already-translated code expects.

**1. ValueTable / ValueTree columns** — form editor: select the attribute, rename each column in its column list (or F2 on the column).

| Form | Attribute | Columns → English |
|---|---|---|
| `DataProcessors/EventLog/Forms/EventLogForm` | `JournalTable` (22) | ВспомогательныйIPПорт→AdditionalIPPort, Данные→Data, Дата→Date, ИмяПользователя→UserName, ИмяПриложения→ApplicationName, Комментарий→Comment, Компьютер→Computer, Метаданные→Metadata, ОсновнойIPПорт→MainIPPort, Пользователь→User, ПредставлениеДанных→DataPresentation, ПредставлениеМетаданных→MetadataPresentation, ПредставлениеПриложения→ApplicationPresentation, ПредставлениеСобытия→EventPresentation, РабочийСервер→WorkServer, Сеанс→Session, Событие→Event, Соединение→Connection, СтатусТранзакции→TransactionStatus, Транзакция→Transaction, Уровень→Level, НомерРисунка→PictureNumber |
| `DataProcessors/MarkedObjectsDeletion/Forms/MainForm` | `MarkedForDeletionList`, `NonDeletedObjectsTree` | Пометка→Mark, Значение→Value, Представление→Presentation, НомерКартинки→PictureNumber |
| `Catalogs/StoredFiles/Forms/CertificateList` | `SelectionTable` | Выбран→Selected, СертификатПредставление→CertificatePresentation, ТипХранилища→StorageType |
| `CommonForms/SelectionForm` | `Products` | Товар→Product, Количество→Quantity |
| `Catalogs/Products/Forms/ItemForm` | `CharacteristicsDescription` | ВидХарактеристики→CharacteristicType, ИмяРеквизита→AttributeName |
| `DataProcessors/Guide/Forms/GuideForm` | `SectionData`, `ConfigurationSections` | Название→Name, Описание→Description |
| `Documents/GoodsIssue/Forms/DocumentForm`, `Documents/Order/Forms/DocumentForm` | `<additionalColumns>` of the table data | СуммаИзменена→AmountChanged, ЭтоУслуга→IsService |

The module code already uses the Russian names in exactly these places (`Row.Пометка`, `Row.ЭтоУслуга`, `NewRow.СертификатПредставление`, …), so a column rename must be mirrored there in the same pass.

**2. Predefined auto command bar** — 85 forms, one each. `ФормаКоманднаяПанель` is a predefined item; the editor shows it read-only. Only a form-level rename in the editor (or leaving it) is possible.

**3. Event handlers bound inside `<extInfo>`** — property palette → Events → change the handler name and let EDT create/rename the procedure: `ПослеЗаписи` (`Organizations/ItemForm`, `Meetings/ItemForm`, `CommonSettings`), `ПослеЗаписиНаСервере` / `ПриЧтенииНаСервере` / `ПередЗаписьюНаСервере` (`OutgoingEmails/ItemForm`, `Products/ItemForm`, `GoodsIssue/DocumentForm`, `GoodsReceipt/DocumentForm`, `Order/DocumentForm`, `CashReceipt/DocumentForm`, `Payment/DocumentForm`, `GoodsAccountingOperation/DocumentForm`, `UnprocessedOrdersAssistantSettings`), `ПриЗаписиНаСервере` (`PushNotificationsSettings`, `Meetings/ItemForm`), `ПолеHTMLДокументСформирован` / `ПолеHTMLПриНажатии` (`GuideForm`), `ПерейтиКОтчету` ×10 (`SettlementsReport/VariantForm`, decoration `Click`).

**4. Object command names** — `Document.GoodsIssue.Command.ПечатьРасходнойНакладной` → `PrintShipmentNote` (the ListForm button already carries that name), plus the other eight recorded in the blocker list. Rename with F2 in the object's Commands node so the UUID, parameter type, use mode and every form reference survive.

**5. Spreadsheet template area names** — spreadsheet editor, area list: Шапка→Header, Заголовок→Title, Товары→Products, ТоварыШапка→ProductsHeader, Картинка→Picture, ОбластьНоменклатура→ProductsArea, ДатаОформления→DocumentDate, СрокДоставки→DeliveryTerm, ДатаДоставки→DeliveryDate, Адрес→Address (`Products/Commands/PrintPriceList`, `Products/ObjectModule`, `GoodsIssue/ObjectModule`, `GoodsIssue/Forms/DeliveryArrangement`).

**6. Add-in members** — `AddIn.Scanner.BarcodeReader` exposes `Шрифт`, `НайтиШрифт`, `КоличествоШрифтов`, `ШрифтПоИндексу`, `РазмерШрифта`, `Ширина`, `Высота`, `АвтоТип`, `ТипКода`, `СодержитКС`, `ВидимостьКС`, `ЗначениеКода`, `МинимальнаяШиринаКода`, `ГрафикаУстановлена`, `ПолучитьШтрихкод` (`Catalogs/Products/ObjectModule`, 19 hits). These names belong to the compiled component; they change only with a component version that ships an English API, and substituting invented names would turn working code into a silent runtime failure.

**7. Two non-translatable residues** — `Documents/PriceSetting/ObjectModule` keeps `//{{__КОНСТРУКТОР_ДВИЖЕНИЙ_РЕГИСТРОВ` (the Designer's register-movements constructor looks for that exact marker), and `DataProcessors/AdministrativeService/Forms/Form` calls `ИсторияРаботыПользователя.ОчиститьВсе()` on an object that no longer exists anywhere in the project — it needs a decision (drop the dead call or restore the attribute), not a translation.

**8. `.html`** — the four remaining hits are command names from items 3–4 quoted in guide prose (`DocumentPrinting`, `TypicalDevelopmentTechniques`, `InitialDataFilling`) and the `СуммаИзменена` column of item 1 (`Form`); they close automatically once those names change.
`*.bsl` stands at **109** hits across 18 files, and the script-variant sweep inside the modules is
**finished**: no Russian keyword or compiler directive (`Функция`, `Процедура`, `Если`, `КонецЕсли`,
`Возврат`, `Новый`, `Неопределено`, `&НаСервере`, `&НаКлиенте`, `ОбработкаКоманды`) is left in any
module, so what remains in the BSL figure is Cyrillic identifiers, string literals and
template/HTML contract names — the final `scriptVariant` flip has nothing left to turn into an error.

`*.html` (all `Help/ru.html` pages and the 34 guide templates) is down to **4 hits across 4 files**:
`DocumentPrinting` and `TypicalDevelopmentTechniques` spell the object command
`Document.GoodsIssue.Command.ПечатьРасходнойНакладной`, `InitialDataFilling` spells the command
`НовыйРасчетныйСчет`, and `Form` names the additional column `СуммаИзменена`. Nothing else is left —
every `v8:OpenForm=`/`v8:OpenLink=` payload now carries English paths.

| Form | Before | Now | Notes |
|---|---|---|---|
| `Catalogs/Counterparties/Forms/ItemForm` | module 90 / form 87 | **0 / 14** | 11 commands converted with matching module procedures, event `ПриОткрытии`→`OnOpen`, 9 captions, 3 group renames, attribute `ТаблицаСертификатовКриптографии`→`CryptographyCertificatesTable` |
| `Reports/SettlementsReport/Forms/VariantForm` | 301 | **201** | 16 captions of the settings composer |
| `DataProcessors/EventLog/Forms/EventLogForm` | form 129 / module 73 | **68 / 2** | 5 attributes (`Журнал`→`JournalTable`, `ПредставлениеОтбора`→`FilterView`, `ОтборЖурналаРегистрации`→`EventLogFilter`, `КоличествоПоказываемыхСобытий`→`EventCountToShow`, `ИнтервалДат`→`DateInterval`), parameter `Пользователь`→`User`, 7 commands converted with their buttons and handlers, form title, 4 group captions, 3 attribute titles, choice list and edit format `ЧГ=0`→`NG=0`, event rebindings (`OnCreateAtServer`, `Journal` `Selection`, `EventsToShowCount` `OnChange`). Filter keys were realigned to the English set the `EventLogFilter` form actually produces (`StartDate`, `EndDate`, `Event`, `User`, `Level`, `ApplicationName`); the module previously mixed Russian and English keys and could not have matched. Residue: the 22 ValueTable columns of `JournalTable` — 19 `data_path` segments, 22 names and 22 captions — no operation renames a form-attribute column (`renameFormElement` resolves only item/attribute/command/parameter, proven on `Уровень` and `JournalTable.Уровень`), plus 5 auto-generated tooltip captions and the predefined bar. Baseline `SU113` unchanged: 0 errors, 1 warning |
| `Catalogs/Products/Forms/ItemForm` | form 88 / module 80 | **18 / 12** | 5 attributes, 5 commands converted with buttons and handlers, 10 group captions, 2 item handlers rebound, 5 attribute titles; module: 12 procedures, catalog contracts repaired (`StoredFile.ИмяФайла`/`.ДляОписания`/`.ДанныеФайла` → `.FileName`/`.ForDescription`/`.FileData`, also in both queries and in the `GetURL` argument), query aliases `ВидыХарактеристик`→`Types` and `Характеристики`→`Characteristics`, dynamic attribute prefix `"Характеристика"`→`"Characteristic"`. Residue: the `CharacteristicsDescription` ValueTable columns `ВидХарактеристики`/`ИмяРеквизита` (9 module refs + 4 form hits), 3 object events bound inside `CatalogFormExtInfo` (`ПослеЗаписиНаСервере`, `ПриЧтенииНаСервере`, `ПередЗаписьюНаСервере`), 9 auto-generated tooltip captions, the predefined bar and one `<commandInterface>` path `InformationRegister.Characteristics.StandardCommand.OpenByValue.Объект`. 0 errors; 25 `SU72` warnings are pre-existing (the module declares no standard regions) |
| `DataProcessors/MarkedObjectsDeletion/Forms/MainForm` | form 88 / module 34 | **17 / 19** | 4 commands converted (`Next`/`ExecuteNext`, `CheckAll`, `UncheckAll`, `Delete`/`ExecuteDeletion`) with buttons `NextCommand`/`DeleteCommand` in `FormCommands` and `CheckAll`/`UncheckAll` in `MarkButtonsGroup`; 5 attributes and 7 items renamed; 5 event rebindings (`OnCreateAtServer`, two `OnChange`, two table `Selection`); radio choice list retargeted to `Full`/`Selective` so it matches the module's `DeletionMode` literals; 15 captions and 9 tooltips. **Defect fixed:** renaming the items `Пометка`/`Представление` propagated into the module and rewrote genuine ValueTree **column** references (`Branch.Пометка`, `Branch.Представление`, `RowData.Пометка`, `Item.Пометка`, `Parent.Пометка`, `MetadataObjectRow.Представление`) — reverted, because a column cannot be renamed. Residue: the ValueTree columns of `MarkedForDeletionList` (`Пометка`, `Значение`, `Представление`) and `NonDeletedObjectsTree` (`НомерКартинки`, `Значение`, `Представление`) with their names and captions, 4 `data_path` segments, and the predefined bar. 0 errors; 17 pre-existing style warnings in the module (no standard regions) |
| `DataProcessors/Email/Forms/Form` | module 43 / form 43 | **0 / 15** | 6 commands converted with matching module procedures; attributes `ИспользоватьIMAP`→`UseIMAP`, `ПочтовыйЯщикIMAP`→`IMAPMailbox`, `СписокИсходящие`→`OutgoingList`; 16 items renamed; 2 form events and 1 item `OnChange` rebound; 17 captions; struct keys `ПоШаблону`→`ByTemplate`, `ВходящееПисьмо`→`IncomingEmail` swept through `IncomingEmails/ItemForm` and `OutgoingEmails/ItemForm`; query alias `Дата`→`MaxDate` |
| `CommonForms/SelectionForm` | form 76 / module 20 | **9 / 4** | 7 attributes (`СписокТоваров`→`ProductsList`, `ДеревоТоваров`→`ProductsTree`, `Склад`→`Warehouse`, `АдресТоваровДокумента`→`DocumentProductsAddress`, `СтрокаПоиска`→`SearchString`, `ВидЦенИСклад`→`PriceTypeAndWarehouse`) and all 3 parameters rebuilt (`Warehouse`, `PriceType`, `DocumentProductsAddress`); command `ОК`→`OK`/`OKExecute`, button `Отмена`→`Cancel`; 6 handlers rebound (`OnCreateAtServer`, `ProductsTreeOnActivateRow`, `ProductsListValueChoice`, `ProductsListDragStart`, `ProductsDragCheck`, `ProductsDrag`); both dynamic-list queries rewritten with English aliases and `&Warehouse`/`&PriceType` parameters — the `ProductsTree` query was **broken** (`Товары.Наименование` and `Товары.ЭтоГруппа` no longer exist in `Catalog.Products`) and is repaired; the four list fields were recreated with `removeFormItem`+`addFormField` because `data_path` cannot be rewritten on an existing field. **Contract fixed:** the module read `Parameters.Warehouse` while the form declared parameter `Склад` (a silent `Undefined`), and `FormOwner.ОбработатьПодбор()` was renamed to `ProcessSelection` in both `Order`/`GoodsIssue` `DocumentForm` modules and in the `SelectionFormMobile` call. **Defect fixed:** `Row.Quantity` named a non-existent ValueTable column — the column is `Количество`. Residue: the `Products` ValueTable columns `Товар`/`Количество`/`Цена` (names, titles, 2 `data_path` segments) and the predefined bar. 0 errors; baseline `SU114`/`SU115`/`SU117` unchanged (3 warnings) |
| `CommonForms/PushNotificationsSettings` | form 70 / module 22 | **5 / 1** | 2 attributes (`АдресСертификата`→`CertificateAddress`, `СертификатЗагружен`→`CertificateLoadedFlag`, given a distinct name so the same-named item could take `CertificateLoaded` and avoid the item-vs-attribute trap) plus the `Object` title; 9 items renamed (`UseGCM`, `AppNumber`, `SenderKey`, `UseAPNS`, `Group1`, `UseWNS`, `WNSAppIdentifier`, `WNSAppKey`, `ServiceLogin`); 2 commands rebuilt (`ЗагрузитьСертификат`→`LoadCertificate`, `ПолучитьЛогин`→`GetLogin`) with their buttons; form event `OnCreateAtServer` and `UsePushNotifications.OnChange`→`UsePushNotificationsOnChange` rebound; 8 field captions and all page/pages titles+tooltips translated; module procedures `LoadCertificate`, `OnCreateAtServer`, `UsePushNotificationsOnChange`, `GetLogin`, variables `CertificateAddress`/`CertificateLoadedFlag`. **Blocked, with the mechanism named:** the three generated `*РасширеннаяПодсказка` children answer "Forbidden to change the name of predefined item"; the predefined bar is likewise predefined; `OnWriteAtServer` is bound inside `<extInfo xsi:type="form:ConstantsFormExtInfo">`, which `removeFormEventHandler` does not reach (answers `changed:false`) while `addFormEventHandler` appends a *second*, form-level binding instead of rewriting it — so the procedure keeps its Russian name `ПриЗаписиНаСервере`, because renaming it breaks the only binding that fires and raises `SU123`. Form 0 markers; the module's single error `Deprecated method` at `BeginPutFile` is **pre-existing and deliberately left**: the documented replacement `НачатьПомещениеФайлаНаСервер` changes the callback contract (`ОписаниеПомещенногоФайла` instead of `Адрес`), which is a behavioural change, not a rename |
| `DataProcessors/ActiveUsersList/Forms/ActiveUsersListForm` | form 70 / module 22 | **1 / 0** | 3 attributes (`КоличествоАктивныхПользователей`→`ActiveUsersCount`, `ИмяКолонкиСортировки`→`SortColumnName`, `НаправлениеСортировки`→`SortDirection`) and the form event `OnCreateAtServer`; 5 commands rebuilt (`EventLog`/`OpenEventLog`, `UserWork`/`OpenEventLogByUser`, `Refresh`/`RefreshExecute`, `SortAscending`/`SortAscendingExecute`, `SortDescending`/`SortDescendingExecute`) with 9 buttons, including the 4 context-menu ones re-added after the table rebuild; form title, group `SortingGroup` title+toolTip, and 3 attribute titles (the `ActiveUsersCount` one through the temp-item-rename trick). **The `UsersList` ValueTable was rebuilt rather than renamed** — the table item and attribute were removed and recreated with 7 English columns (`UserPictureNumber`, `User`, `Application`, `WorkStart`, `Computer`, `Session`, `UserName`), the table re-added with `create_columns=true`, the 2 auto fields not previously displayed dropped and the remaining 5 renamed to their column names so that `Items.UsersList.CurrentItem.Name` equals the column that `ValueTable.Sort` receives. Module rewritten to English identifiers and column names; the latent sort defect is gone (`SortColumnName` now defaults to `"WorkStart"`, a column that exists — it previously named `WorkStart` while the columns were Russian, so sorting could never have matched). Residue: the predefined bar `ФормаКоманднаяПанель` only. Form 0 markers; module 0 errors and 10 warnings (9 `SU72` regions + unused local `EventLogForm`), both pre-existing |
| `CommonForms/SelectionFormMobile` | form 64 / module 14 | **1 / 0** | attribute `СписокТоваров`→`ProductsList` (DynamicList) and `АдресТоваровДокумента`→`DocumentProductsAddress` (the same-named parameter followed automatically); commands `ОК`→`OK`/`OKExecute` and `НачатьСканирование`→`StartScanning`/`StartScanningExecute` (both recreated, which also dropped their Russian tooltips), buttons `ОК`→`OK` and `Отмена`→`Cancel`; the `Products` ValueTable rebuilt with English columns `Product`/`Quantity` — attribute and table recreated, fields renamed, and `OnChange` rebound to `ProductsQuantityOnChange` because the rebuild dropped the original binding; the dynamic-list query rewritten in English (`Goods.Code AS Code`, `Goods.Description AS Description`, `Goods.Article AS Article`, `Goods.IsFolder`, `Catalog.Products AS Goods`) with both list fields recreated under the new aliases; handlers `ProductsListValueChoice` and `OnCreateAtServer`; form title, both group titles and `format`s, attribute titles, command titles. Module: 5 procedures renamed, struct key `"Товар"`→`"Product"`, columns `Row.Товар`/`Row.Количество`→`Row.Product`/`Row.Quantity`, local `АдресТоваровДокумента`→`DocumentProductsAddress`. Residue: the predefined bar only. Form 0 errors (2 pre-existing dynamic-list `Ref` warnings); module 0 errors and 11 warnings (`SU72` regions, `ThisForm`, unused-method warning for `ProductsQuantityOnChange` despite the live binding) |
| `CommonForms/MobileDeviceSettings` | form 54 / module 21 | **1 / 0** | attribute `НаборКонстант`→`ConstantsSet` (ConstantsSet) plus 6 fields (`GeolocationProviderSelectionField`, `FreeOnlyField`, `UseCellularNetworkField`, `UseDataNetworkField`, `UseSatellitesField`, `PlayNotificationTextField`); page/group titles, toolTips and `format`s (`Pages`, `Location`, `Other`, `Provider selection settings`, `Sound notifications`), field titles and the attribute title; 10 handlers rebound (`OnOpen`, `OnCreateAtServer`, `GeolocationProviderSelectionOnChange`, `ProviderNameOnChange`, `ProviderNameStartChoice`, `FreeOnlyOnChange`, `UseCellularNetworkOnChange`, `UseDataNetworkOnChange`, `UseSatellitesOnChange`, `PlayNotificationTextOnChange`); module: attribute refs, 10 procedures, and the provider interface `Provider.ИспользуетСотовуюСеть`/`.ИспользуетСетьПередачиДанных`/`.ИспользуетСпутники` → `.UsesCellNetwork`/`.UsesDataNetwork`/`.UsesSatellites` (doc-confirmed against `LocationProviderInformation`; note the platform name is `UsesCellNetwork`, not `UsesCellularNetwork` as the config constant is called). **Defect found and fixed:** the `ProviderNameConstantsSet` field carried two `StartChoice` handler blocks after the rebinding, and `removeFormEventHandler` answered `changed:false` for the stale one — the field was removed and recreated with both bindings. Residue: the predefined bar. Form 0 markers; module 0 errors, 12 `SU72` region warnings |
| `DataProcessors/CollaborationSystemManagement/Forms/Form` | form 53 / module 39 | **1 / 0** | 5 attributes (`КодРегистрации`→`RegistrationCode`, `АдресЭлектроннойПочты`→`EmailAddress`, `АдресСервера`→`ServerAddress`, `ИмяИБ`→`InfoBaseName`, `ПодтверждениеОтключения`→`DisconnectionConfirmation`); 3 commands rebuilt (`Register`, `CancelRegistration`, `GetRegistrationCode`) with their `UsualButton`s and English handlers; 10 handlers rebound (`OnCreateAtServer`, `DisconnectionConfirmationOnChange`, and the four `EditTextChange` handlers `EMailOnTextEdit`/`ServerAddressOnTextEdit`/`InfobaseNameOnTextEdit`/`RegistrationCodeOnTextEdit`); page/group titles, `format`s and toolTips, 5 attribute titles (four through the temp-item-rename trick) and the two field toolTips; module: 9 procedures, local variables, and the `AccessRight` literal. **Defect found and fixed:** the four `EditTextChange` handlers sat inside `<extInfo xsi:type="form:InputFieldExtInfo">`, where `removeFormEventHandler` answers `changed:false`; the fields were removed and recreated with the new bindings (same class of defect as the `StartChoice` duplicate in `MobileDeviceSettings`). **Pre-existing dead reference noted:** `AccessRight("РегистрацияИнформационнойБазыСистемыВзаимодействия", Metadata)` names a right that exists nowhere in the configuration — translated to `RegistrationInCollaborationSystem` and now flagged by EDT as `Possible wrong string literal content`. Residue: the predefined bar. Form 0 markers; module 0 errors, 17 warnings (`SU72` regions, unused `Caption`, `AssistantClient.OnSystemStart` undefined, dead-right literal) |
| `Catalogs/StoredFiles/Forms/ItemForm` | module 28 / form 85 | **0 / 2** | 13 commands converted, hyperlinks and positions preserved (`addFormButton` + `type=Hyperlink`); 16 module procedures renamed; platform names `BeginPuttingFiles`, `UUID`, `CopyingValue`, `CallbackDescriptionOnClose`, `PutFiles[0].Name`/`.Storage`; contracts swept into `CertificateList` (`Setup`, parameter `MultipleChoice`) and `PasswordForm` (`CertificatesManager`); 5 group titles + 5 tooltips. Residue: predefined bar, one `BeforeWrite` binding inside `CatalogFormExtInfo` unreachable by `removeFormEventHandler` |
| `Catalogs/StoredFiles/Forms/CertificateList` | module 12 / form 26 | **3 / 10** | attributes `ТаблицаДляВыбора`→`SelectionTable`, `ВыбранныеСертификаты`→`SelectedCertificates` (propagated into the module); commands rebuilt for their handlers `PerformSelection`/`ShowList`; table `Selection` event → `SelectionTableChoice`; `OnOpen`/`OnCreateAtServer` rebound; 3 captions + 1 tooltip |
| `Catalogs/StoredFiles/Forms/PasswordForm` | module 4 / form 13 | **0 / 2** | command `ОК`→`OK`, button `ФормаОК`→`FormOK`, `Отмена`→`Cancel`; `МенеджерСертификатов`→`CertificatesManager`; `ПарольДоступаКЗакрытомуКлючу`→`PrivateKeyAccessPassword` (doc-confirmed); form title and `OnOpen` |
| `DataProcessors/EventLog/Forms/EventForm` | form 69 (no module, no commands) | **16** | 15 attribute renames, 12 group titles + 12 group tooltips, form title. Residue: predefined bar and 15 attribute titles whose attribute shares its name with a field, so `setFormItemProperty` lands on the field |
| `Reports/SettlementsReport/Forms/VariantForm` | form 290 / module 13 | **11 / 6** | root composer table → `SettingsTable` (data_paths followed), 5 attributes → `Local*`, 4 page titles, 8 module procedures; 143 generated child names renamed by a longest-first fragment map with duplicate-token collapse (`КомпоновщикНастроекНастройкиВыборДоступныеПоляВыбора` → `SettingsTableSelectionAvailableFields`); 54 captions (32 groups/pages/tables, 19 decorations/checkboxes, 3 late hyperlinks); 4 form-attribute `ru` titles set through a temporary item rename. Residue: 10 decoration `Click` refs + the module procedure `ПерейтиКОтчету` (EDT's Decoration model exposes no handler property at all — `LabelDecorationExtInfo` carries only `horizontalAlign`, `hyperlink`, `titleHeight`, `verticalAlign`, and `addFormDecoration` takes no handler), predefined bar `ФормаКоманднаяПанель`, 5 runtime settings-tree node-name literals. Baseline `SU110` (one handler on ten hyperlinks) unchanged: 1 error, 0 warnings |
| `Documents/Order/Forms/DocumentForm` | form 47 / module 23 | **9 / 6** | attributes were already English; 3 commands rebuilt (`КомандаПодбор`→`SelectProducts`, `SendSMS` handler `ОтправитьСМС`→`SendSMS`, `Call` handler `Позвонить`→`Call`) with their buttons (`SelectProducts` into `ProductsCommandBar`, `Call`/`SendSMS` back into `ФормаКоманднаяПанель` at positions 1/2) — `addFormCommand` required a `SelectProducts(Command)` header, so the module procedure gained the `Command` parameter; attribute `СостояниеЗаказаПриСоздании`→`OrderStateOnCreate` (+title); button `ОстаткиПоСкладу`→`StockByWarehouse`, whose generated `StockByWarehouseExtendedTooltip` followed automatically; titles of `Header`/`LeftColumn`/`RightColumn`/`CustomerGroup`/`ProductsGroup`/`Totals` with the same six `format`s and the four group **toolTips** (the residue there was `toolTip`, not `title`); the `Object` attribute title. Module: 14 procedures renamed, `Parameters.Ключ`→`Parameters.Key`, struct key `"АдресТоваровДокумента"`→`"DocumentProductsAddress"`, and the two mobile-visibility lines retargeted from the deleted `Items.CallButton`/`Items.SendSMSButton` to the re-added `Items.Call`/`Items.SendSMS`. Residue, four categories and none of them a policy exemption: the predefined bar; the two external command references `Report.GoodsStockByWarehouse.Command.ОстаткиПоСкладу` and `Document.GoodsIssue.Command.ПечатьРасходнойНакладной` (blocker 9); the two additional columns `ЭтоУслуга`/`СуммаИзменена` (blocker 10, 4 form lines + 6 module refs); and the two legacy `DocumentFormExtInfo` handler entries (blocker 7). Form 2 `SU123` warnings (the legacy entries); module 0 errors and 39 pre-existing style warnings |
| `Catalogs/OutgoingEmails/Forms/ItemForm` | form 46 / module 21 | **5 / 1** | 5 commands rebuilt (`SendAndClose`, `Send`, `FillByTemplate`, `InsertContact`, `MarkImportant`) with their buttons (`SendAndClose`/`Send`/`FillByTemplate` into `ФормаКоманднаяПанель` at 0/1/2, `MarkImportant`/`InsertContact` into `SubjectTextGroup`) — `setFormItemProperty` exposes no `handler` for a `FormCommand` (the reply lists the valid scalars) and `renameFormElement` does not rewrite the handler, so a rebuild is the only route. The command `ВыделитьВажное` carried `<picture>CommonPicture.MarkImportant</picture>` plus `representation=TextPicture`, both lost with the rebuild; the icon was restored on the button (`picture=CommonPicture.MarkImportant`, `representation=PictureAndText`, since `ButtonRepresentation` accepts only Text/Picture/PictureAndText/Auto) and `SendAndClose` got `defaultButton=true` back. Attribute `Содержимое`→`MailContent` — deliberately not `Content`, which is already the item name (the item-vs-attribute trap) — with its `<segments>` and the module references following; button `ФормаИсторияИзменений`→`FormChangeHistory`; captions `Выбрать`→"Choose" and three group title+toolTip pairs. **Contract defect fixed:** the module read `Parameters.IncomingEmail` while the form declared `ВходящееПисьмо`, so the value was always `Undefined`; the parameter is now `IncomingEmail`. Handlers: `BeforeClose`/`OnCreateAtServer` rebound, `Counterparty.OnChange`→`CounterpartyOnChange`, and `AfterWriteAtServer`/`OnReadAtServer`/`BeforeWriteAtServer` added at form level — the module procedures were already English while `CatalogFormExtInfo` still bound the Russian names, so those three events had never fired. Module: 9 procedures, `Object.Дата`→`Object.Date`. Residue: predefined bar, parameter `Адресаты` (blocker 10), the three legacy extInfo entries (blocker 7); `Commands/КомандаОтправитьПисьмоКонтрагенту/CommandModule.bsl` keeps `Procedure ОбработкаКоманды` + `"Адресаты"` + its Cyrillic folder name (blockers 9 and 10). **Defect noted, not fixed:** `ElsIf Not ValueIsFilled(IncomingEmail) Then` reads inverted — behavioural. Form 3 `SU123` warnings; module 0 errors and 24 warnings |
| `DataProcessors/FormSettingsManagement/Forms/Form` | form 46 / module 17 | **1 / 0** | 7 attributes renamed with their `ru` titles (`Формы`→`Forms`, `Пользователь`→`SelectedUser` — distinct from the field `User`, `Поиск`→`SearchText` — distinct from the field `Search`, `ПредыдущийПоиск`→`PreviousSearch`, `ВызваноОбработчиковПослеИзменения`→`HandlersCalledAfterChange`, `ПоискВПоследнемОжидании`→`SearchInLastPending`, `ПримененныйПоиск`→`AppliedSearch`); column `Значение`→`Value` with its generated children; 4 commands rebuilt (`Refresh`/`RefreshExecute`, `Copy`/`CopyExecute`, `Delete`/`DeleteExecute`, `Find`/`FindExecute`) with buttons at the original positions and `defaultButton=true` restored on `Find`; group toolTip, table title, handlers `OnCreateAtServer`, `SelectedUserOnChange`, `SearchOnChange`. The table item became `FilteredFormsTable` because a same-named item shadows the attribute and blocks its `ru` title — the three `Items.FilteredForms` references in the module followed automatically. The renames answered that EDT **could not** update the module ("it cannot in a module with syntax errors") and listed every stale line; the module was rewritten by hand (7 procedures + 4 identifiers). Residue: the predefined bar. Form 0 markers; module 0 errors, 20 warnings + 3 infos. Cosmetic losses of the rebuild, recorded as blocker 11: the `StdPicture.Refresh` icon and the four command tooltips. |
| `DataProcessors/EventLog/Forms/EventLogFilter` | form 45 / module 0 | **1 / 0** | The module was already English, so the unit was captions, titles and two defect classes. The 12 Cyrillic captions were **`toolTip`s**, not titles (`MainPropertiesGroup`, `MainStringPropertiesGroup`, the four `Importance*` and four `TransactionStatus*` groups/labels, `DataPropertiesGroup`, `OtherPropertiesGroup`). All 18 attribute `ru` titles were Russian: 16 needed the **temp-item-rename trick** (a same-named item shadows the attribute, so `setFormItemProperty` returns the item's own title with `changed:false`), only `Severity` and `ConnectionString` were reachable directly. **Duplicate command fixed:** the form declared **two commands named `OK`** — one with title `ОК` and handler `ОК` (dead, the module only has `Procedure OK(Command)`), one English; the Russian one was removed, taking `OKButton` with it, and the button was re-added into `FormButtonsGroup` at position 0 bound to the surviving `OK`. **Contract defect fixed:** parameter `Отбор` (untyped `<valueType/>`) rebuilt as `Filter` typed `Structure` — the module reads `Parameters.Filter` and `EventLogForm` opens the form with `New Structure("Filter", EventLogFilter)`, so the filter was **always `Undefined`**; this also shows an untyped parameter *can* be recreated when the caller passes a structure (`addFormParameter` accepts `Structure`). **Eight dead `StartChoice` bindings cleared:** `Users`, `Events`, `Computers`, `Applications`, `Metadata`, `WorkingServers`, `MainIPPorts`, `AdditionalIPPorts` each carried `<handlers><event>StartChoice</event><name>ИсполнениеВыбора</name></handlers>` inside `form:InputFieldExtInfo` — invisible to `inspectForm` and unreachable by `removeFormEventHandler`; every field was removed and recreated (`removeFormItem` → `addFormField`, same data path and position → `addFormEventHandler StartChoice=ChoiceProcessing`), which drops the extInfo block and is the first proven workaround for the legacy-extInfo blocker on *item-level* extInfo. Side effect to watch: the temporary item renames made EDT rewrite `Items.Users` → `Items.UsersField` in the module and the rename-back did not revert it (two lines) — fixed by hand. Residue: the predefined bar `ФормаКоманднаяПанель`. Form 7 `SU110` errors, the same 7 the Russian form had (one `ChoiceProcessing` is deliberately shared by the eight fields, the checker demands a unique handler per event); module 0 errors, 14 warnings (`SU72` regions + non-recommended `GetForm`). |
| `DataProcessors/DocumentPosting/Forms/Form` | form 40 / module 20 | **1 / 0** | All four attributes were Russian while the field items were already English: `ДатаНачала`→`StartDate`, `ДатаОкончания`→`EndDate`, `ДатаВосстановленияПоследовательностей`→`SequenceRestoreDate`, `ВосстановлениеПоследовательностейДатойНеОграничивать`→`DoNotLimitSequenceRestoreDate` (data paths, `settingsSavedData` and the module followed); the two table columns named after the old attributes (`СписокДокументовСписокДокументов`, `ВыбранныеДокументыВыбранныеДокументы`) → `DocumentListValue`/`SelectedDocumentsValue`. 3 commands rebuilt (`Провести`→`PostDocuments`/`PostDocumentsExecute`, `Исключить`→`RemoveFromSelected`/`RemoveFromSelectedExecute`, `Добавить`→`AddToSelected`/`AddToSelectedExecute`) with the `ExecutePosting` button restored into `ФормаКоманднаяПанель` at position 0 and `defaultButton=true` re-set — the rebuild lost the three `StdPicture` icons (`Post`/`MoveLeft`/`MoveRight`) and the three command tooltips; the two move commands had no buttons (their context menus are auto-filled). Handler `ПриСозданииНаСервере`→`OnCreateAtServer` rebound. Captions: three group title+toolTip pairs (`DatesGroup`, `Header`, `Lists`) and 5 attribute titles, the `StartDate`/`EndDate` ones through the temp-item-rename trick because the attributes now share the name with their fields. **Defect fixed:** `ПровестиВыполнить` was declared with **no parameters**, so as a form-command handler it could never have been called — now `PostDocumentsExecute(Command)`. Residue: the predefined bar. Form 0 markers; module 0 errors, 15 warnings (`SU72` regions, two pre-existing `BegOfDay`/`EndOfDay` non-recommended-method warnings, the pre-existing dead local `PostingMode` and two unreferenced `*Choice` procedures). |
| `DataProcessors/EventLog/Forms/PropertyCompositionEditor` | form 37 / module 6 | **1 / 0** | **The ValueTree `List` was rebuilt** — no operation renames a form-attribute column, so `removeFormItem`(table) → `removeFormAttribute` → `addFormAttribute type=ValueTree` → `addValueTableColumn` ×3 produced `Check`/`Value`/`Presentation` (the old columns were `Пометка`/`Значение`/`Представление`). That **fixed a live defect**: the module already read `NewItem.Check`/`.Value`/`.Presentation` and `TreeItem.Check`, addressing columns that did not exist. The table was re-created with `addFormTable` (which auto-creates one field per column — `ListList`, `ListList1`, `ListList2`), the `Value` field dropped (never displayed), the other two renamed, `Presentation` switched to `LabelField`, both moved into a new `ColumnsGroup` (`ColumnGroup`), and `Check.OnChange` bound to `CheckedOnChange`. 2 commands rebuilt (`SetAll`/`SetAllChecks`, `ClearAll`/`ClearAllChecks`) with buttons re-added into a new `MarkButtonsGroup` (`ButtonGroup` inside `ListCommandBar`). Button `Отмена`→`Cancel`; captions `Круппа кнопок отметки`→"Mark buttons", `Кнопки формы`→"Form buttons" (title+toolTip), form title →"Filter value selection". Module: 3 procedures renamed and the **dead Russian comparison literals removed** (`"Событие"`, `"Метаданные"`, `"Пользователь"` — every caller passes `"Event"`/`"Metadata"`/`"User"`). The generated `OKРасширеннаяПодсказка` was cleared by removing and re-adding the `OK` button, which regenerates its tooltip child with the English suffix — a cheap way past the generated-suffix blocker when the parent is a plain button. Residue: the predefined bar. Form 0 markers; module 0 errors, 15 warnings (`SU72` regions + one non-recommended `TrimAll`). |
| `Catalogs/StoredFiles/Forms/FileUploadForm` | form 35 / module 17 | **1 / 0** | Attributes `Владелец`→`Owner`, `СписокФайлов`→`FilesList`, `СписокЗагруженныхФайлов`→`UploadedFiles` — the field `Владелец` was renamed first so the attribute's `ru` title could be set before the attribute took the same name; the table's data paths (`FilesList`, `FilesList.Value`, and `FilesList.Picture` in `rowPictureDataPath`) followed. 3 commands rebuilt (`AddFiles`/`AddFilesExecute`, `AddFolder`/`AddFolderExecute`, `Upload`/`UploadExecute`) with all six buttons re-added (`AddFiles`/`AddFolder` into `FilesListCommandBar`, `AddFiles1`/`AddFolder1`/`Upload1` into `FilesListContextMenu`, `Upload` into `ФормаКоманднаяПанель` with `defaultButton=true`). The Cyrillic context-menu button `КонтекстноеМенюСписокФайловУдалить` (with its generated `…РасширеннаяПодсказка`) was removed and re-added as `ContextMenuDelete` bound to the table's standard command, which is addressed as **`FilesList.Delete`** — not `Delete` ("Pass a command of the form … or of a table or field as <Item>.<Command>"). Table event rebound `СписокФайловПередНачаломДобавления`→`FilesListBeforeAddRow` with the corrected 6-parameter header (the old one had 5 and could never have matched). Module: 3 procedures plus `AddFilesExecute`/`AddFolderExecute`/`UploadExecute` wrappers, `НачатьПомещениеФайлов`→`BeginPuttingFiles`, identifiers `FilesList`/`UploadedFiles`/`Owner`. **Cross-object contract renamed in the same step:** the result structure keys `"СписокЗагруженныхФайлов"`/`"Владелец"` → `"UploadedFiles"`/`"Owner"`, read in `Catalogs/StoredFiles/Forms/ListForm/Module.bsl` (`Form.Владелец`→`Form.Owner`, `Result.СписокЗагруженныхФайлов`/`Result.Владелец`→`Result.UploadedFiles`/`Result.Owner`). Residue: the predefined bar. Form 0 markers; module 1 pre-existing `Deprecated method` error at `BeginPuttingFiles` (line 103), same class as the `BeginPutFile` one in `StoredFiles/ItemForm` and untouched for the same reason (the replacement changes the callback contract). |

| `Catalogs/Meetings/Forms/Calendar` | form 33 / module 0 | **1 / 0** | Every attribute was already English, so the unit was **two field rebuilds that removed Russian handler copies hidden in `extInfo`**, plus captions. `DisplayDate` carried `<handlers><event>OnActivateDate</event><name>ДатаОтображенияПриАктивизацииДаты</name></handlers>` inside `form:CalendarFieldExtInfo`, and `Planner` carried **six** duplicated Russian bindings inside `form:PlannerFieldExtInfo` while its root already held the six English ones; `removeFormEventHandler` answered `changed:false` for the first (only the extInfo copy exists, invisible to `inspectForm`) and removed only the root copy for the second, so both fields were removed and re-created (`removeFormItem` → `addFormField` same data path/type/parent/position → re-add the handlers) — the second proven use of the blocker-7 workaround, this time on field-level extInfo. The `OnActivateDate` binding was then re-established on the new field against the existing English `DateDisplayOnDateActivation(Item)`, so no behaviour was lost. Button `ФормаОбновить`→`FormRefresh` kept its `<commandName>Form.Command.Refresh</commandName>` binding through the rename. Captions: 7 title+toolTip pairs (`LeftGroup`, `SettingsGroup`, `FormCommandPanel`, `SettingsPanel`, `RightGroup`, `HorizontalGrouping`, button `FormCalendarRecordsList`) and 8 attribute `ru` titles — `LoadWindow`/`Dimensions`/`CurrentInfoBaseUser` directly, the other five (`Planner`, `DisplayDate`, `PeriodPresentation`, `PeriodVariant`, `ShowOtherUsersMeetings`) through the temp-item-rename trick because each attribute shares its name with a field. **Live defect fixed:** the `PeriodVariant` radio list held the string values `"День"`/`"Неделя"`/`"Месяц"` while the module compares `PeriodVariant` against `"Day"`/`"Week"`/`"Month"` (`GetDataPeriod`, `SetPlannerPresentation`), so the calendar could never have matched a variant; `setFormFieldChoiceList` set `Day`/`Week`/`Month`. Residue: the predefined bar `ФормаКоманднаяПанель`. Form 3 `SU109` warnings (role-based visibility/edit for `ShowOtherUsersMeetings`, pre-existing class); module 0 Cyrillic, 1 pre-existing `SU95` error (`Query in loop`, line 487, untouched) plus `SU72` region and `New Color` style warnings. |

| `DocumentJournals/FinancialDocuments/Forms/ListForm` | form 32 / module 0 (no module) | **1 / 0** | The form is an auto-generated journal list, so the unit was the root table plus its stale field data paths. `ЖурналДокументовСписок` is both the dynamic-list attribute and the table item, so the **item was renamed to a temp name first**, then the attribute was renamed to `DocumentsList` (which rewrote every `<segments>` prefix and `data_path`), then the item took `DocumentsList`. The rename immediately exposed **5 pre-existing `SU100` errors**: the fields pointed at `Контрагент`/`РасчетныйСчет`/`Организация`/`Сумма`/`Валюта` while the journal declares `Counterparty`/`BankAccount`/`Organization`/`Amount`/`Currency` — the segments had survived the earlier rename of the journal metadata, so the form had been rendering five dead columns; those five fields were removed and re-added with the real data paths. The table's generated children (`…КоманднаяПанель`, `…СтрокаПоиска` with tooltip and context menu, `…СостояниеПросмотра`, `…УправлениеПоиском`, `…РасширеннаяПодсказка`, `…КонтекстноеМеню`) **followed the parent rename automatically** here, unlike `Reports/SettlementsReport/VariantForm` where they stayed stale. Captions: group `Settings` title+toolTip "Настройки", column group `DocumentAmount` title+toolTip "Сумма документа". Residue: the predefined bar `ФормаКоманднаяПанель`. Form 0 errors, 2 pre-existing warnings (`SU115` Ref attribute not on the table, `SU114` UseAlways off for Ref). |

| `DataProcessors/FullTextSearchManagement/Forms/Form` | form 31 / module 13 | **1 / 0** | Attributes `РазрешитьПолнотекстовыйПоиск`→`FullTextSearchEnabled`, `СтатусИндекса`→`IndexStatus`, `ДатаАктуальностиИндекса`→`IndexActualDate`. Their `ru` titles were set **before** the renames, while the attribute names were still Russian and no field carried them — the cheap order that avoids the temp-item-rename trick; the two renames that would then collide with an existing field name used the temp-item dance. 2 commands rebuilt (`ОбновитьИндекс`→`UpdateIndex`/`UpdateIndexExecute`, `ОчиститьИндекс`→`ClearIndex`/`ClearIndexExecute`) with both buttons restored into `ButtonsGroup` at 1/2, and the module procedures gained the required `(Command)` parameter. Button `Справка`→`Help`; its generated tooltip followed automatically (the old Cyrillic-suffixed name no longer existed afterwards). Handlers rebound: form `ПриСозданииНаСервере`→`OnCreateAtServer` — a form-level event is addressed by `removeFormEventHandler` **without** a `name` — and field `AllowFullTextSearch.OnChange`→`FullTextSearchEnabledOnChange`. Captions: 3 group title+toolTip pairs and the form title. Module: 3 procedures, 3 identifiers. Residue: the predefined bar. Form 0 errors; module 0 errors, 11 pre-existing warnings (`SU72` regions, `SU59` doc-comment parameter, `SU89` export in a form module). |

| `CommonForms/UnprocessedOrdersAssistantSettings` | form 30 / module 13 | **3 / 0** | Attributes `КоличествоДней`→`DaysCountValue`, `КоличествоДнейСтрока`→`DaysCountText`, `ИнтервалПроверкиСтрока`→`CheckIntervalText` — deliberately distinct from the field names `DaysCount`/`DaysCountString`/`CheckIntervalString`, which would otherwise shadow them and block their `ru` titles; all four titles (incl. `Object`) were set **before** the renames, while nothing collided. Buttons `ФормаЗаписатьИЗакрыть`→`FormWriteAndClose` (title `ОК`→"OK") and `ФормаОтмена`→`FormCancel`; their generated tooltips followed the rename automatically. 3 group title+toolTip pairs, the field title "Сообщать о заказах, незакрытых более"→"Report orders unclosed for more than", form title "Настройка помощника"→"Assistant settings". **Four form handlers existed only inside `form:ConstantsFormExtInfo`** (`AfterWriteAtServer`/`BeforeWriteAtServer` bound to `ПослеЗаписиНаСервере`/`ПередЗаписьюНаСервере`); `removeFormEventHandler` answers `changed:false` for them, so the English `OnOpen`/`OnCreateAtServer`/`BeforeWriteAtServer`/`AfterWriteAtServer` were added at the form root instead and the extInfo copies stay dead. Field handlers `КоличествоДнейПриИзменении`→`DaysCountOnChange`, `ИнтервалПроверкиИнтервалПроверкиЗаказовПриИзменении`→`CheckIntervalOnChange`. Module: 5 procedures and 3 identifiers renamed, plus **three stale literals fixed** — `AccessRight("Администрирование")`→`"Administrator"`, `ScheduledJobs.FindPredefined("ПомощникНеОтработанныеЗаказы")`→`"AssistantUnprocessedOrders"` (the old name matched no job, so `FindPredefined` returned `Undefined` and `Job.Schedule` would throw — the settings form could not open for an administrator at all), and `Object.ПериодПроверкиНеотработанныхЗаказов`→`Object.UnprocessedOrdersCheckPeriod`; the two `NumberInWords` plural strings were translated to their English forms. Residue 3: the two legacy `ConstantsFormExtInfo` handler copies (blocker 7 — a *form-level* extInfo has no rebuild route, unlike item-level) and the predefined bar; the 2 resulting `SU123` warnings are the price of those duplicates (the events still fire through the root bindings). Form 0 errors; module 0 errors. |

| `Catalogs/Counterparties/Forms/ListForm` | form 27 / module 0 (no module) | **1 / 0** | All 27 hits were the table's **stale generated children** — 12 column tooltips and 12 column context menus still named `Список<Field>…` although the table had long been renamed to `List` — plus the `Settings` group caption. **`renameFormElement` refuses them**: a dry run answers `success:true`, but the real call fails with "Forbidden to change the name of predefined item" (a generated child of a column is predefined, and the old parent name no longer resolves). **Working route:** rename the column itself to a temp name and back (`Region`→`RegionTmp`→`Region`) — its `extendedTooltip`/`contextMenu` children are then regenerated from the current field name, so `СписокRegionExtendedTooltip`/`СписокRegionContextMenu` became `RegionExtendedTooltip`/`RegionContextMenu` with no rebuild and no loss of the field's `extInfo`; applied to all 12 columns (Region, PostalCode, Country, City, Street, House, Phone, Email, Fax, WebSite, PriceType, AdditionalInfo). Residue: the predefined bar. Form 0 errors, 2 pre-existing warnings (`SU114`/`SU115` on the Ref field). |

| `AccumulationRegisters/Settlements/Forms/CurrentSettlements` | form 25 / module 12 | **1 / 0** | The table attribute was a `ValueTable` whose columns carried the Russian names, and no operation renames a form-attribute column, so the attribute was **rebuilt**: `removeFormItem`(table) → `removeFormAttribute` → `addFormAttribute type=ValueTable` → `addValueTableColumn` ×4 (`Counterparty: CatalogRef.Counterparties`, `Currency: CatalogRef.Currencies`, `OurDebt: Number(15,2)`, `DebtToUs: Number(15,2)`) → `addFormTable data_path=Balances create_columns=true`, which auto-created the four fields as `BalancesTableBalancesTable`, `…1`, `…2`, `…3`, each then renamed one call at a time to `BalancesTableCounterparty`/`…Currency`/`…OurDebt`/`…DebtToUs`. Table event `Selection` rebound to `BalancesTableSelection`. Command `Обновить`→`Refresh`/`RefreshExecute` with the `Refresh` command-bar button re-added at position 0 (the rebuild took it with the command), button `Справка`→`Help` (tooltip followed automatically), form handler `ПриСозданииНаСервере`→`OnCreateAtServer`. Module: 3 procedures (`OnCreateAtServer`, `BalancesTableSelection`, `RefreshExecute(Command)`), the attribute reference, the two column writes (`NewRow.НашДолг`→`.OurDebt`, `.ДолгНам`→`.DebtToUs`) and `Balances.FindByID(SelectedRow).Counterparty`. Residue: the predefined bar. The form's `Help/ru.html` template still carries one Russian sentence — part of the deferred templates pass, not this unit. Form 0 errors; module 0 errors. |

| `Catalogs/IncomingEmails/Forms/ItemForm` | form 24 / module 8 | **1 / 0** | The `HTML` name was carried by **both** the attribute and its `HTMLDocumentField`, and the field's generated children were stale (`HTMLРасширеннаяПодсказка`, `HTMLКонтекстноеМеню`); a three-step order solved both at once — item `HTML`→`HTMLField` (children regenerate), attribute `HTML`→`HTMLContent` (reachable only while unshadowed), item `HTMLField`→`HTML` (children then regenerate as `HTMLExtendedTooltip`/`HTMLContextMenu`). Attribute `Текст`→`Body` and `БылоПрочитано`→`WasReadFlag` — deliberately **not** `WasRead`, which is the module's `&AtClient Var WasRead`, so the attribute would have shadowed the variable; all three `ru` titles were set before the renames. **Parameter rebuilt:** `ВходящееПисьмо`→`IncomingEmail` (`removeFormParameter` + `addFormParameter type=CatalogRef.IncomingEmails` — a parameter has no rename op, but a typed one can be recreated). Command `Ответить`→`Reply`/`ReplyExecute` with the `Reply` command-bar button re-added at position 0; button `Справка`→`Help`; form handlers `ПриОткрытии`→`OnOpen`, `ПриСозданииНаСервере`→`OnCreateAtServer`; captions "Группа"→"Content", "Группа HTML"→"HTML group", "Группа текст"→"Text group" (title+toolTip each). Module: 3 procedures renamed and `HTML = Object.Text` → `HTMLContent = Object.Text`. Residue: the predefined bar. Form 0 errors; module 0 errors. |

| `SettingsStorages/ReportVariantsStorage/Forms/SaveForm` | form 24 / module 26 | **1 / 0** | Titles first, while nothing was shadowed: field `SavedSettingsName` → "Saved variant name", attribute `ИмяСохраняемойНастройки` → "Saved settings name", `ObjectKey` → "Object key", `Initialization` → "Initialization", table → "Previously saved variants", form title → "Report variant saving". The `SettingsList` name is carried by **both** the dynamic-list attribute and the table item, so the attribute's title was reached with the temp-item dance (item→`SettingsListTable`, set the attribute title, item→`SettingsList`); EDT did **not** rewrite the module's `Items.SettingsList`/`SettingsList.Parameters` references this time — verified afterwards. Attribute `ИмяСохраняемойНастройки`→`SavedName`; command `Сохранить`→`Save`/`SaveExecute` with the `Save` button re-added into the `Group` command bar at position 0; button `Справка`→`Help` (tooltip regenerated); form handler `ПриСозданииНаСервере`→`OnCreateAtServer`; five table bindings → `SettingsListSelection`, `SettingsListBeforeAddRow`, `SettingsListBeforeDeleteRow`, `SettingsListOnActivateRow`, `SettingsListBeforeRowChange`. **Parameter defect fixed:** the form declared `КлючОбъекта` while the module reads `Parameters.ObjectKey`, so the value was always `Undefined`; the parameter is now `ObjectKey` (`removeFormParameter` + `addFormParameter type=String` — a parameter has no rename op). Module: 6 procedures renamed, `КлючТекущихНастроек`→`CurrentSettingsKey`, 9 × `ИмяСохраняемойНастройки`→`SavedName`. Residue: the predefined bar. Form 0 errors; module 0 errors. |

| `Catalogs/Products/Commands/ПечатьПрайсЛиста` + `ПечатьШтрихкода` + `PriceListTemplate` | module 23 + 2 / template 13 | **module 0 / template 2** | Two object commands were **replaced, not renamed** — `addObjectCommand` has no rename route and rejects the `type` argument its own help advertises, so `ПечатьПрайсЛиста`→`PrintPriceList` and `ПечатьШтрихкода`→`PrintBarcode` were created fresh and the old ones removed **after** their module text was written into the new `Commands/<Name>/CommandModule.bsl` (nothing lost; the orphaned old modules were deleted, the empty Cyrillic folders remain on disk because `Delete` handles files only). This route is safe here only because neither command carries a `<commandInterface>` record in the three subsystems holding `Products` (Inventory/Purchasing/Sales) — the same route stays blocked for the commands listed under blocker 9. `Role.PurchasingManager` held `Catalog.Products.Command.ПечатьШтрихкода`; `setRoleRight` refuses a command target, so the `.rights` file (freely editable) was edited directly to `Catalog.Products.Command.PrintBarcode`. Template: all 6 header cells and 5 parameter cells translated (`setTemplateCellText`/`setTemplateCellParameter`) to `Code`/`Art.`/`Picture`/`Name`/`Description`/`Retail price, RUB` and parameters `Code`/`Article`/`Picture`/`Name`/`Description`/`Price`. **Two live defects fixed:** the module set `Parameters.ПараметрКартинки`, a parameter the template never declared (a product with a picture would have thrown) — the template now has `Picture` and the module sets it; and `Selection.Picture.ДанныеФайла` named no attribute of `Catalog.StoredFiles` — now `.FileData`. Query rewritten with English aliases (`Code`/`Name`/`Article`/`PictureFile`/`Description`/`ProductType`/`Price`, `Products`/`GoodsPrices`, `&PriceType`) so `Параметры.Заполнить(Selection)` matches the new parameter names; the picture alias is `PictureFile`, not `Picture`, so `Fill` cannot overwrite the picture parameter with a catalog reference. Literal `FindByDescription("Розничная")`→`"Retail"` (semantics kept; `PriceTypes` has only the predefined `Purchase`, so it returned `Undefined` before as well). **Residue 2 — new blocker:** the spreadsheet **area names** `Шапка`/`ОбластьНоменклатура` cannot be renamed (only `addTemplateArea` exists, no remove/rename; rebuilding the template would drop its `formatIndex` formatting, and `Template.mxlx` is structural). `ОбработкаКоманды` left in both modules: it is a script-variant name and flips with the keywords at the final step. Module markers 0 errors / 2 pre-existing `SU72` warnings each; `Products.mdo` 0 markers. |
| `Documents/GoodsIssue/Forms/DocumentForm` | form 38 / module 24 | **13 / 6** | Form events rebound (`ПриСозданииНаСервере`→`OnCreateAtServer`, `ОбработкаЗаписиНового`→`NewWriteProcessing`) and `OnReadAtServer`/`AfterWriteAtServer` added at form root because their only bindings sat in `form:DocumentFormExtInfo` (blocker 7). Seven item `OnChange` handlers rebound. Commands: `КомандаПодбор`→`SelectProducts` (no button existed), `Пересчитать`→`Recalculate`/`RecalculateExecute` with its `Recalculate` button re-added into `ФормаКоманднаяПанель` at 0, `ArrangeDelivery` kept its name and changed only the handler to `ArrangeDeliveryExecute` and the titles to "Arrange delivery". Captions: `CustomerGroup` title+toolTip, `Totals`, `ProductsGroup`, `Other`, attribute `Object`. Module: 14 procedures, `Parameters.Ключ`→`Parameters.Key`, `"АдресТоваровДокумента"`→`"DocumentProductsAddress"` (matching the key the selection forms now produce), `Object.Дата`→`Object.Date`, `Object.Ссылка`→`Object.Ref`, `"ДатаДокумента,Документ"`→`"DocumentDate,Document"`. **Side unit — `Forms/DeliveryArrangement` parameters rebuilt** (`ДатаДокумента`→`DocumentDate`, `Документ`→`Document`), fixing two live defects: the module read `Parameters.DocumentDate` while the parameter was `ДатаДокумента` (the delivery-note date was always `Undefined`), and `Документ` was used in `PrintDocumentPackageOnServer` without ever being assigned (`undefined-variable` **error**) — now `Parameters.Document.GetObject()`. Residue 13 + 6: predefined bar; `ОстаткиПоСкладу` button + generated tooltip + `Report.GoodsStockByWarehouse.Command.ОстаткиПоСкладу` (blocker 9); `Document.GoodsIssue.Command.ПечатьРасходнойНакладной` in `<commandInterface>` (blocker 9); the `СуммаИзменена`/`ЭтоУслуга` additional columns and their 6 module references (blocker 8); two extInfo handler copies now reporting `SU123` (blocker 7). Form 0 errors / 2 `SU123`; module 0 errors / 36 warnings; `DeliveryArrangement` module 0 errors / 6 warnings. |
| `Documents/GoodsReceipt/Forms/DocumentForm` | form 15 / module 15 | **3 / 0** | Same pattern as `GoodsIssue`: form events `ПриОткрытии`→`OnOpen`, `ВнешнееСобытие`→`ExternalEvent`, `ПриСозданииНаСервере`→`OnCreateAtServer`, plus `OnReadAtServer`/`AfterWriteAtServer` added at the form root over the dead `form:DocumentFormExtInfo` copies (blocker 7); four item `OnChange` handlers rebound. Captions: `Totals`, `ProductsGroup` title+toolTip, attributes `Object` and `TradeEquipmentEnabled`. Module: 9 procedures, `Parameters.Ключ`→`Parameters.Key`, `Object.Дата`→`Object.Date`. **Two live defects fixed:** `AddGoods` used the struct key `"Товар"` and wrote `Row.Товар` although the tabular section attribute is `Product` (every barcode scan reaching `AddGoods` would have failed on a non-existent column); and `ExternalEvent` tested `Source = "СканерШтрихкода"` while `CommonModule.TradeEquipment` attaches the add-in as `"Scanner"` and sets the event name `"BarcodeScanner"`, so the branch could never match and the scanner never added goods — now `Event = "BarcodeScanner"` (doc-confirmed `ExternalEvent(<Источник>, <Событие>, <Данные>)`). Residue 3: predefined bar and the two extInfo handler copies. Form 0 errors / 2 `SU123`; module 0 errors / 17 warnings, 0 Cyrillic. |
| `Documents/CashReceipt/Forms/DocumentForm` | form 5 / module 5 | **3 / 0** | The smallest member of the `Parameters.Ключ` family: `ОрганизацияПриИзменении`→`OrganizationOnChange`, `ПриСозданииНаСервере`→`OnCreateAtServer`, `OnReadAtServer`/`AfterWriteAtServer` added at the form root over the dead `form:DocumentFormExtInfo` copies (blocker 7); module `Parameters.Ключ`→`Parameters.Key`. No defects — the four procedures are plain functional-option refreshes. Residue 3: predefined bar and the two extInfo copies. Form 0 errors / 2 `SU123`; module 0 errors / 4 warnings, 0 Cyrillic. |
| `Documents/GoodsAccountingOperation/Forms/DocumentForm` | form 7 / module 6 | **3 / 0** | `ОрганизацияПриИзменении`→`OrganizationOnChange`, `ПриСозданииНаСервере`→`OnCreateAtServer`, the fill-check event `ОбработкаПроверкиЗаполненияНаСервере`→`FillCheckProcessingAtServer`; `OnWriteAtServer`/`AfterWriteAtServer` added at the form root over the dead `form:DocumentFormExtInfo` copies (blocker 7 — the extInfo binds the canonical `OnWriteAtServer`, not `BeforeWriteAtServer`); group `GoodsGroup` title "Товарные запасы"→"Goods group" (its `en` title already said that); module `Parameters.Ключ`→`Parameters.Key` plus the five procedures. No defects. Residue 3: predefined bar and the two extInfo copies. Form 0 errors / 2 `SU123`; module 0 errors / 5 warnings, 0 Cyrillic. |
| `Documents/Payment/Forms/DocumentForm` | form 5 / module 5 | **3 / 0** | Identical shape to `CashReceipt`: `ОрганизацияПриИзменении`→`OrganizationOnChange`, `ПриСозданииНаСервере`→`OnCreateAtServer`, `OnReadAtServer`/`AfterWriteAtServer` added at the form root over the dead `form:DocumentFormExtInfo` copies (blocker 7); module `Parameters.Ключ`→`Parameters.Key`. No defects. Residue 3: predefined bar and the two extInfo copies. Form 0 errors / 2 `SU123`; module 0 errors / 4 warnings, 0 Cyrillic. |
| `Documents/GoodsIssue/Forms/DeliveryArrangement` | form 18 / module 14 | **1 / 7** | Attribute `ТабличныйДокумент`→`SpreadsheetDocument` (the `renameFormElement` reply claimed the form had no such attribute although the rename **had** applied — the known misleading success, confirmed by `SearchText`; it also rewrote the module's local-variable references), unused attribute `Документ`→`DocumentValue` (it duplicated the `Document` parameter), titles `DocumentDate`→"Document date", `DocumentValue`→"Document", `DeliveryFormCommands` title+toolTip→"Delivery form commands", field title "Заявка на доставку"→"Delivery request". Form events `ПриОткрытии`→`OnOpen`, `ПриСозданииНаСервере`→`OnCreateAtServer`; command `ПечатьПакетаДокументов`→`PrintDocumentPackage`/`PrintDocumentPackage(Command)` with its `PrintDocumentPackage` button re-added into `DeliveryFormCommands` at 4. The `SpreadsheetDocument` field carried its `OnChangeAreaContent` binding inside `form:SpreadSheetDocFieldExtInfo` (blocker 7), so it was rebuilt twice — once to drop the extInfo copy and once to reach the attribute's own title, which the same-named item shadowed; the attribute is now titled "Spreadsheet document" and the field "Delivery request". **Defect fixed:** the handler was declared `(Item, Area)` while `OnChangeAreaContent` passes `(Area, AdditionalParameters)`, so the area could never be read correctly — now `SpreadsheetDocumentOnChangeAreaContent(Area, AdditionalParameters)`. Residue 1 + 7: predefined bar, and the spreadsheet **area names** `ДатаОформления`/`ДатаДоставки`/`СрокДоставки`/`Адрес` of the `GoodsIssue` template `DeliveryForm` (the template-area blocker — no rename/remove op, `.mxlx` is structural). Form 0 markers; module 0 errors / 6 warnings. |

| `SettingsStorages/ReportVariantsStorage/Forms/LoadForm` | form 21 / module 6 | **1 / 0** | The sibling of the already-closed `SaveForm`, and the same `SettingsList` shape: the attribute title "Список вариантов" was reached with the temp-item dance (item→`SettingsListTable`, set the attribute title to "Variant list", item→`SettingsList`), and this time EDT did **not** rewrite the module's `Items.SettingsList` references (verified afterwards). Form title "Выбор варианта отчета"→"Report variant selection"; attribute titles `Стандартные настройки`→"Standard settings", `Ключ объекта`→"Object key", `Ключ текущих настроек`→"Current settings key" (set directly — no item shares those names). Command `Загрузить`→`Load`/`LoadExecute` with its `Load` button re-added into the `Group` command bar at position 0, title `Выбрать`→"Choose", toolTip "Выбрать вариант отчета"→"Choose report variant"; button `Справка`→`Help` (its generated `…РасширеннаяПодсказка` child followed the rename automatically). Form event `ПриСозданииНаСервере`→`OnCreateAtServer`; four table bindings rebound: `Selection`→`SettingsListOnSelection`, `BeforeAddRow`→`SettingsListOnBeforeAddRow`, `BeforeDeleteRow`→`SettingsListOnBeforeDeleteRow`, `BeforeRowChange`→`SettingsListOnBeforeRowChange`. **Three-parameter contract defect fixed:** the module already read `Parameters.ObjectKey`, `Parameters.CurrentSettingsKey` and `Parameters.StandardSettings` while the form declared `КлючОбъекта`/`КлючТекущихНастроек`/`СтандартныеНастройки`, so all three values were `Undefined` at open time (nothing else in `src` opens the form, so no caller had to be touched); the parameters were rebuilt as `ObjectKey`/`CurrentSettingsKey` (`String`) and `StandardSettings` (`ValueList`) with `removeFormParameter` + `addFormParameter`, which also closes the GUI-debt note the attribute audit carried for this form. Module: all 6 procedures renamed, 0 Cyrillic. Residue 1: the predefined bar. Form 0 markers; module 0 errors / 10 pre-existing `SU72` region warnings. |

| `Catalogs/StoredFiles/Forms/ListForm` | form 21 / module 10 | **1 / 0** | Groups `Settings` (title+toolTip "Настройки"→"Settings"), `Advanced` ("Расширенные") and `Main` ("Основные") — title+toolTip each; button `Справка`→`Help` (generated `…РасширеннаяПодсказка` followed the rename); column titles `ListDescription` "Наименование"→"Description" and `ListCode` "Код"→"Code". Two commands rebuilt: `ЗагрузитьФайлы`→`UploadFiles`/`UploadFiles(Command)` and `ОткрытьФайл`→`OpenFile`/`OpenFile(Command)`, each with its existing button (`UploadFiles`, `OpenFile`) re-added into the `Advanced` button group at position 0/1, title+toolTip set while the name was unshadowed ("Upload files", "Open file"). **Defect fixed:** both handlers were declared with **no parameters** (`Procedure ЗагрузитьФайлы()`, `Procedure ОткрытьФайл()`), so as form-command handlers they could never have been called — same class as `DocumentPosting/ПровестиВыполнить`; they now take `(Command)`. Module: `List.Отбор.Элементы`→`List.Filter.Items`; the `"Владелец"` branch of the owner lookup dropped, since the catalog attribute is `Owner` (the `OR … = "Owner"` twin stays as the only comparison); `Form.ОписаниеОповещенияОЗакрытии`→`Form.CallbackDescriptionOnClose`; `ВыполнитьОбработкуОповещения`→`RunCallback`; and the permission-call pair `"НачатьЗапускПриложения"`→`"BeginRunningApplication"` plus `НачатьЗапускПриложения(…)`→`BeginRunningApplication(…)` — all three names doc-confirmed (`BeginRunningApplication`, **not** `BeginLaunchingApplication`; `RunCallback`; `CallbackDescriptionOnClose`). Residue: the predefined bar. Form 0 errors, 2 pre-existing `SU114`/`SU115` warnings; module 0 Cyrillic, **2 pre-existing `Deprecated method` errors** (`GetFile` and `BeginGettingFiles`, both untouched by this unit and left for the same reason as the `BeginPuttingFiles`/`BeginPuttingFile` ones: the documented replacement changes the callback contract) plus `SU72`/style warnings. |

| `Documents/GoodsIssue/Forms/ListForm` | form 18 / module 0 (no module) | **2** | Group `Settings` title+toolTip "Настройки"→"Settings"; column titles `Date` "Дата"→"Date" and `Number` "Номер"→"Number"; button `ОтборНаСервере`→`ServerFilter` (a button with **no** `commandName` at all, so nothing else had to follow; its generated `…РасширеннаяПодсказка` followed the rename). Five stale generated child pairs (`СписокOrganization…`, `СписокCustomer…`, `СписокWarehouse…`, `СписокCurrency…`, `СписокPriceType…` — `ExtendedTooltip` and `ContextMenu` each) were regenerated with the temp-rename route proven on `Counterparties/ListForm`: column → `<Name>Tmp` → back, which re-derives the children from the current field name. Residue 2: the external command reference `Document.GoodsIssue.Command.ПечатьРасходнойНакладной` on the context-menu button `PrintShipmentNote` (blocker 9 — no operation renames a command, and a rebuild would drop the `<commandInterface>` record) and the predefined bar. Form 0 errors, 2 pre-existing `SU114`/`SU115` warnings. |

| `CommonForms/MailSettings` | form 21 / module 0 (no module) | **1** | Parameter `ТекущийПользователь`→`CurrentUser` (`Boolean`) rebuilt with `removeFormParameter`+`addFormParameter` — the form is opened by name at three call sites (`OutgoingEmails/ItemForm`, `Email/Form` ×2) and none passes parameters, so nothing had to follow. Captions: "Адрес SMTP сервера"→"SMTP server address"; the three page titles "Настройка SMTP/POP3/IMAP сервера"→"SMTP/POP3/IMAP server settings" with their toolTips "Группа настройка SMTPСервера"/"…POP3 сервера"/"…IMAPСервера"→"… settings group"; "Защищенная аутентификация"→"Secure authentication only" ×3; the three port toolTips "0 - устанавливать порт автоматически"→"0 - set the port automatically". Six stale generated children (`SMTPSSL`/`POP3SSL`/`IMAPSSL` × `РасширеннаяПодсказка`/`КонтекстноеМеню`) were regenerated with the temp-rename route (field → `<Name>Tmp` → back). Residue: the predefined bar. Form 0 markers. |

| `Documents/Order/Forms/ListForm` | form 17 / module 0 (no module) | **1** | Group `Settings` title+toolTip "Настройки"→"Settings"; seven stale generated child pairs (`СписокOrganization…`, `СписокCustomer…`, `СписокWarehouse…`, `СписокCurrency…`, `СписокPriceType…`, `СписокOrderStatus…`, `СписокAuthor…` — `ExtendedTooltip` and `ContextMenu` each) regenerated with the temp-rename route (field → `<Name>Tmp` → back). The columns themselves and all their titles were already English, so no caption work was needed. Residue: the predefined bar. Form 0 errors, 2 pre-existing `SU114`/`SU115` warnings. |

| `AccumulationRegisters/Settlements/Forms/ListForm` | form 16 / module 2 | **1 / 0** | Column titles "Период"→"Period", "Регистратор"→"Recorder", "Номер строки"→"Line number"; command `ВсеВзаиморасчеты`→`AllSettlements`/`AllSettlementsExecute(Command)` with its `AllSettlements` button re-added into `ФормаКоманднаяПанель` at position 0 and title+toolTip "Все взаиморасчеты"→"All settlements"; three stale generated child pairs (`СписокCounterparty…`, `СписокAmount…`, `СписокCurrency…`) regenerated with the temp-rename route. **Contract repaired:** the module re-opened its own form with `New Structure("ТекущаяСтрока", CurrentRow)` while the form declared **no parameters at all**, so the key matched nothing — it is now `"CurrentRow"` and the form declares a `CurrentRow` (`Number`) parameter, which keeps the original intent (pass the current row) instead of silently dropping the argument. Residue: the predefined bar. Form 0 markers; module 0 Cyrillic, 1 pre-existing `SU72` region warning. |

| `DataProcessors/UserSettings/Forms/Form` | form 16 / module 10 | **1 / 0** | Attributes `ПутьКРабочемуКаталогу`→`WorkingDirectoryPath` and `КраткийЗаголовок`→`ShortCaption`; their titles were set **before** the renames ("Folder for storing files on the user's computer", "Short application caption"), while nothing was shadowed. The field items were already English (`WorkingDirectoryPath`, `ShortTitle`) and were renamed to `WorkingDirectoryPathField`/`ShortCaptionField` first, because the attribute's new name would otherwise collide with the item's. Command `Сохранить`→`Save`/`SaveExecute(Command)` — title "Сохранить и закрыть"→"Save and close", toolTip "Сохранить"→"Save", button `Save` re-added into `ФормаКоманднаяПанель` at position 0; form handler `ПриСозданииНаСервере`→`OnCreateAtServer`. **Two defects fixed:** (1) the field's `StartChoice` binding lived **only** inside `form:InputFieldExtInfo` (blocker 7) — `removeFormEventHandler` answered `changed:false`, so the field was rebuilt (`removeFormItem` → `addFormField` same data path/type/position → re-add the binding), which also dropped the dead Russian copy; (2) the handler was declared `(Item, ChoiceData, StandardProcessing)` while a field's `StartChoice` passes **four** parameters (`Item, ChoiceData, ChoiceByAdding, StandardProcessing`), so it could never be called and the folder-selection dialog never opened — now four parameters. Residue: the predefined bar. Form 0 markers; module 0 Cyrillic, 9 warnings (5 pre-existing `Property (method) of object is not defined` on the `CommonSettingsStorageWork` calls, plus `SU72` regions). |

| `CommonForms/Call` | form 14 / module 5 | **1 / 0** | Attributes `Текст`→`Text` and `Данные`→`Data` (titles set first, while unshadowed); the item `Text` was renamed to `TextField` **before** the attribute took that name. Command `Позвонить`→`Call`/`CallExecute(Command)` — title+toolTip "Позвонить"→"Call", button `Call` re-added into `ФормаКоманднаяПанель` at position 0; form handler `ПриСозданииНаСервере`→`OnCreateAtServer`. **Contract defect fixed:** the form declared **no parameters** while the module read `Parameters.Данные` and `Parameters.Text`, and its only caller (`CommonModules/NotificationsClient:25`) passes `New Structure("Text, Data", …)`, so both values were `Undefined` at open time — the form now declares `Text` and `Data` (`String`). Watch-out recorded: the item rename rewrote the module's `Parameters.Text` into `Parameters.TextField` (EDT cannot distinguish a parameter reference from an item one) — corrected by hand to `Parameters.Text`. Residue: the predefined bar. Form 0 markers; module 0 Cyrillic, 2 pre-existing `SU72` warnings. |

| `CommonForms/CommonSettings` | form 11 / module 1 | **2 / 0** | Attribute `Константы`→`Constants`, which rewrote all four `Константы.<Constant>` segments (two field data paths and the two `notDefaultUseAlwaysAttributes` entries); the two multi-line toolTips translated ("Select this if trade equipment (a barcode scanner) is used.", "Select this if goods are accounted for by warehouse."); form event `ПослеЗаписи`→`AfterWrite`. **Defect fixed:** the handler was declared with **no parameters** while `AfterWrite` passes `ПараметрыЗаписи`, so it could never be called — now `AfterWrite(WriteParameters)`. The binding lives **only** inside `form:ConstantsFormExtInfo` (blocker 7, a form-level extInfo has no rebuild route), so a root `AfterWrite` binding was added and the extInfo copy is now dead: it keeps its Russian name and reports `SU123`. Residue 2: the predefined bar and that dead extInfo copy. Form 1 `SU123` warning; module 0 Cyrillic, 1 pre-existing `SU72` warning. |

| `InformationRegisters/GoodsPrices/Forms/ListForm` | form 11 / module 0 (no module) | **1** | The settings-composer item `СписокКомпоновщикНастроекПользовательскиеНастройки`→`ListSettingsComposerUserSettings` with its caption "Настройки пользователя"→"User settings" (its generated `…РасширеннаяПодсказка` child followed the rename), and the `<userSettingsGroup>` reference in the form's settings block was rewritten by the same rename — verified on disk. Three stale generated child pairs (`СписокProduct…`, `СписокPriceType…`, `СписокPrice…`) regenerated with the temp-rename route. Residue: the predefined bar. Form 0 markers. |

| `Documents/GoodsReceipt/Forms/ListForm` | form 13 / module 0 (no module) | **1** | Group `Settings` title+toolTip "Настройки"→"Settings"; column titles `Date` "Дата"→"Date" and `Number` "Номер"→"Number"; four stale generated child pairs (`СписокSupplier…`, `СписокWarehouse…`, `СписокOrganization…`, `СписокCurrency…`) regenerated with the temp-rename route. Residue: the predefined bar. Form 0 errors, 2 pre-existing `SU114`/`SU115` warnings. |

| `InformationRegisters/CurrencyRates/Forms/ListForm` | form 8 / module 0 (no module) | **1** | Same shape as `GoodsPrices/ListForm`: the settings-composer item `СписокКомпоновщикНастроекПользовательскиеНастройки`→`ListSettingsComposerUserSettings` (its generated `…РасширеннаяПодсказка` child followed, and the `<userSettingsGroup>` reference in the settings block was rewritten — verified on disk), plus two stale generated child pairs (`СписокCurrency…`, `СписокRate…`) regenerated with the temp-rename route. No captions were Russian, so no title work was due. Residue: the predefined bar. Form 0 markers. |

| `AccountingRegisters/Main/Forms/RecordSetForm` | form 12 / module 0 (no module) | **1** | The record-set attribute `НаборЗаписей`→`RecordSet` — one rename rewrote all six segments (`RecordSet`, `RecordSet.LineNumber`, `.Recorder`, `.Period`, `.Organization`, `.Amount`) **and** regenerated the table's own generated children (`RecordSetCommandBar`, `RecordSetSearchString…`, `RecordSetViewStatus…`, `RecordSetSearchControl…`, `RecordSetExtendedTooltip`). Two field children stayed stale (`НаборЗаписейOrganization…`, `НаборЗаписейAmount…`) and were regenerated with the temp-rename route. Note the rename replied `EDT's rename refactoring finished, but the form has no attribute named RecordSet` — the known misleading failure: `SearchText` proved it had applied, and the four remaining operations were then resent alone. Residue: the predefined bar. Form 0 markers. |

| `AccountingRegisters/Main/Forms/ListForm` | form 8 | **1** | Settings-composer item `СписокКомпоновщикНастроекПользовательскиеНастройки`→`ListSettingsComposerUserSettings` (generated `…РасширеннаяПодсказка` followed, `<userSettingsGroup>` rewritten — verified); two stale child pairs (`СписокOrganization…`, `СписокAmount…`) regenerated via the temp-rename route. **Residue 1:** predefined bar. 0 markers. |
| `InformationRegisters/IncomingEmailsState/Forms/ListForm` | form 8 | **1** | Same composer-item rename, `<userSettingsGroup>` followed; two stale child pairs (`СписокEmail…`, `СписокIsRead…`) regenerated. **Residue 1:** predefined bar. 0 markers. |

| `Catalogs/Meetings/Forms/ItemForm` | form 8 | **3** | 5 item tooltips translated (`PeriodDate`, `PeriodTime`, `Period`, `DescriptionCode`, `SimpleForm`); form event bindings verified English at root (`OnCreateAtServer`, `OnWriteAtServer`, `AfterWrite`). **Residues 3:** the predefined bar and the two legacy `<handlers>` inside `form:CatalogFormExtInfo` (`ПослеЗаписи`, `ПриЗаписиНаСервере`) — blocker 7, unreachable by any operation; they carry the 2 `SU123` warnings. Module 0 hits. |

| `Catalogs/Meetings/Forms/ListForm` | form 7 | **1** | Three stale child pairs (`СписокStartTime…`, `СписокEndTime…`, `СписокNotes…`) regenerated via the temp-rename route. **Residue 1:** predefined bar. 0 markers. |

| `DataProcessors/AdministrativeService/Forms/Form` | form 6 / module 3 | **form 1 / module 2** | Command `ОчиститьИсторию` converted to `ClearHistory` (title "Clear user work history", tooltip "Clear history") with its button restored; module procedure `ОчиститьИсториюВыполнить`→`ClearHistory(Команда)`. **Residues:** predefined bar; module keeps `&НаКлиенте` and the platform global `ИсторияРаботыПользователя.ОчиститьВсе()` until the scriptVariant flip. Form 0 markers; module 1 style warning (`should be placed in one of the standard regions`, pre-existing class). |

| `Reports/GoodsStockByWarehouse/Forms/ReportForm` | form 6 | **1** | Attribute `Результат`→`Result` (item temporarily `ResultField` to free the name; `<segments>`, `<reportResult>` and the item's generated children followed), attribute title and group `MainCommandBar` caption translated. **Residue 1:** predefined bar. 0 markers. |

| `Reports/SettlementsReport/Forms/ReportForm` | form 6 | **1** | Same recipe as `GoodsStockByWarehouse/ReportForm`: attribute `Результат`→`Result` (item temporarily `ResultField`), attribute title and group `MainCommandBar` caption translated; `<segments>`/`<reportResult>` followed. **Residue 1:** predefined bar. 0 markers. |

| `CommonForms/PushNotificationsSettings` | form 5 | **2** | Three generated children with Russian suffixes (`GCMРасширеннаяПодсказка`, `APNSРасширеннаяПодсказка`, `WNSРасширеннаяПодсказка`) regenerated by the temp-rename of their groups. **Residues 2:** predefined bar and the form-level extInfo handler `ПриЗаписиНаСервере` (blocker 7). 0 markers. |
| `Catalogs/Counterparties/Forms/ChoiceForm` | form 5 | **1** | `Settings` group title/tooltip and the `Description`/`Code` field titles translated. **Residue 1:** predefined bar. 2 pre-existing dynamic-list warnings (`Ref attribute…`, `UseAlways flag…`). |
| `Catalogs/Products/Forms/ChoiceForm` | form 5 | **1** | Same three caption sets as `Counterparties/ChoiceForm`. **Residue 1:** predefined bar. Same 2 pre-existing dynamic-list warnings. |

| `Catalogs/StoredFiles/Forms/ChoiceForm` | form 5 | **1** | Settings-composer item `СписокКомпоновщикНастроекПользовательскиеНастройки`→`ListSettingsComposerUserSettings` (child regenerated, `<userSettingsGroup>` followed) and its caption → "User settings group". **Residue 1:** predefined bar. 2 pre-existing dynamic-list warnings. |

| `Catalogs/OutgoingEmails/Forms/ItemForm` | form 5 / module 1 | **form 4 / module 0** | Untyped form parameter `Адресаты`→`Addressees` (renameFormElement handled a `<valueType/>` parameter; the module reference `Parameters.Адресаты` followed), and the call site in `Commands/КомандаОтправитьПисьмоКонтрагенту/CommandModule.bsl` `New Structure("Адресаты", …)` updated by hand. **Residues 4:** predefined bar + three form-level extInfo handler duplicates (`ПослеЗаписиНаСервере`, `ПриЧтенииНаСервере`, `ПередЗаписьюНаСервере`) — blocker 7, they carry the 3 `SU123` warnings; root bindings are English. |

| `InformationRegisters/CurrencyRates/Forms/CurrentCurrencyRates` | form 5 | **1** | Two stale child pairs (`СписокCurrency…`, `СписокRate…`) regenerated via the temp-rename route. **Residue 1:** predefined bar. 0 markers. |

| `Catalogs/IncomingEmails/Forms/ListForm` | form 4 | **1** | Settings-composer item `СписокКомпоновщикНастроекПользовательскиеНастройки`→`ListSettingsComposerUserSettings` (child regenerated, `<userSettingsGroup>` followed). **Residue 1:** predefined bar. 2 pre-existing dynamic-list warnings. |

| `Catalogs/Products/Forms/StockBalanceListForm` | form 4 / module 3 | **form 3 / module 0** | Handler `ПриСозданииНаСервере` rebound to `OnCreateAtServer` and the module procedure renamed with it; the two `Parameters.ОстаткиПоСкладу` references became `Parameters.Warehouse`, and a form parameter `Warehouse` (CatalogRef.Warehouses) was declared so the reference is valid (module keeps 1 `Optional form parameter Warehouse access` warning and 1 standard-regions style warning). **Residues 3:** predefined bar, the query alias `Products.ProductType AS Вид` and the `notDefaultUseAlwaysAttributes` path `List.Вид` — no operation renames a dynamic-list field or edits that DataPath; changing only the query alias leaves the DataPath pointing at an unknown field and raises an error, so the alias was deliberately left in place. Form error-free (2 pre-existing dynamic-list warnings). |

| `Catalogs/Products/Forms/ListForm` | form 9 | **1** | `Settings` group title/tooltip translated; three stale child pairs (`СписокArticle…`, `СписокSupplier…`, `СписокProductType…`) regenerated via the temp-rename route. **Residue 1:** predefined bar. 2 pre-existing dynamic-list warnings. |

| `Catalogs/StoredFiles/Forms/CertificateList` | form 10 / module 3 | **form 9 / module 3** | The `SelectionTable` attribute title was already English ("Selection table" — nothing written). **Residues 9, all blocker 4:** the three ValueTable columns `Выбран`/`СертификатПредставление`/`ТипХранилища`, their three data-path segments, their two column titles (`Сертификат`, `Хранилище сертификатов`), the predefined bar, and the three module references (`ValueTableRow.Выбран`, `NewRow.СертификатПредставление`, `NewRow.ТипХранилища`). Verified physically: `renameFormElement` on `Выбран` answers *"Form item, attribute, command or parameter not found"* — no operation addresses a ValueTable column, and the only add-side operation is `addValueTableColumn`. Unblock: rename the columns in the GUI's table-columns editor, then the item data paths and module references follow. Form and module both 0 markers. |

| `Catalogs/Counterparties/Forms/ItemForm` | form 14 | **3** | 11 group tooltips translated (`PriceTypeAndNewBankAccountGroup`, `MainGroup`, `Address`, `PhoneGroup`, `PhoneFaxGroup`, `Contacts`, `Coordinates`, `Other`, `CallGroup`, `GeolocationGroup`, `MultimediaGroup`) plus four legacy `UsualGroupExtInfo/format` strings (`Основные`→Main, `Адрес`→Address, `Контакты`→Contacts, `Прочее`→Other — a `setFormItemProperty property_name=format` write, reported as `written_on: UsualGroupExtInfo`). **Residues 3:** predefined bar and the ValueTable column `ПредставлениеСертификатаКриптографии` with its title (blocker 4). 0 markers. |
| `Documents/Order/Forms/DocumentForm` | form 9 | **9** (unchanged) | Fully blocked on this unit: the two Cyrillic `ЭтоУслуга`/`СуммаИзменена` are `<additionalColumns>` of the `Object.Products` tabular-section attribute (blocker 8 — no operation touches additionalColumns), `Report.GoodsStockByWarehouse.Command.ОстаткиПоСкладу` and `Document.GoodsIssue.Command.ПечатьРасходнойНакладной` are foreign command references (blocker 9), the two form-level extInfo handlers are blocker 7, plus the predefined bar. The 6 module references (`Row.ЭтоУслуга`, `Row.СуммаИзменена`) follow the column names and cannot move first. |

| `Catalogs/Products/Forms/ItemForm` | form 18 | **9** | 9 group tooltips translated (`PictureWithCommandGroup`, `CharacteristicCommands`, `CharacteristicsGroup`, `ViewGroup`, `DocumentCommandBar`, `EditingGroup`, `DescriptionEditingGroup`, `DescriptionGroup`, `Pages`). **Residues 9:** predefined bar, the two ValueTable columns `ВидХарактеристики`/`ИмяРеквизита` with their titles (blocker 4), the foreign command reference `…StandardCommand.OpenByValue.Объект` (blocker 9) and three form-level extInfo handlers (blocker 7). 0 markers. |
| `Reports/SettlementsReport/Forms/VariantForm` | form 3 / module 6 | **form 3 / module 6** (unchanged) | Blocked: the three `ПерейтиКОтчету` are `Click` handlers stored in the `LabelDecorationExtInfo` of hyperlink decorations — `removeFormEventHandler` refuses with *"Form item … is a Decoration and has no events of its own"*, and re-creating the decoration would drop the click behaviour. The module procedure name and its five `"SettingsTableНаличие…"` item-name strings hang off the same naming layer. Unblock: rename the decorations' handlers in the GUI form editor. |

| `DataProcessors/Email/Forms/Form` | form 15 | **5** | 10 group tooltips translated (`NewEmailGroup`, `ReceiveEmailsGroup`, `CommandBarGroup`, `IncomingSearchCommandBar`, `IncomingSearchGroup`, `IncomingGroup`, `OutgoingSearchCommandBar`, `OutgoingSearchGroup`, `OutgoingGroup`, `PagesGroup`). **Residues 5:** predefined bar, the stale `notDefaultUseAlwaysAttributes` path `IncomingList.Прочитано` (the query already aliases that column `AS IsRead`, so the path is dead — blocker 13, and it is the source of a **pre-existing** `error` marker that this unit did not introduce and cannot remove), and the three attribute `title` ru values (`IncomingList`, `OutgoingList`, `IMAPMailbox`) that `setFormItemProperty` refuses to rewrite — it answers *"already held this value for language ru"* (or writes another language variant) while the file keeps the Cyrillic ru `<value>`. |

| `DataProcessors/Guide/Forms/GuideForm` | form 17 / module 25 | **form 7 / module 23** | Decoration caption translated; form-level handler `ПриСозданииНаСервере`→`OnCreateAtServer` (module procedure renamed with it); item `ПолеHTML`→`HTMLField` (generated children followed; two event children regenerated by temp-rename); attribute `ПолеHTML`→`HTMLField` and `РазделыКонфигурации`→`ConfigurationSections`. **Residues 7:** predefined bar, the two `HtmlFieldExtInfo` handler names (`ПолеHTMLДокументСформирован`, `ПолеHTMLПриНажатии` — blocker 7, item-level extInfo) and the four `Название`/`Описание` ValueTable column lines (blocker 4). Module keeps its Cyrillic identifiers/strings (`SectionData.Название`, `Metadata.Roles.Администратор`, HTML element ids) for the BSL pass. Form 0 errors. |
| `DataProcessors/EventLog/Forms/EventForm` | form 16 | **16** (unchanged) | The 15 Cyrillic `<value>` are **form-attribute** ru titles (`DateTime`, `Computer`, `Event`, …). `setFormItemProperty title` reports `changed:true` but writes nothing to disk for them — verified twice (this form and `GuideForm.HTMLField` before disambiguation). Cause found: the operation resolves `name` to a **form item** first, and when an item shadows the attribute (or an `en` twin already holds the requested text) the write lands elsewhere or is skipped. Unblock: temp-rename the shadowing item, write the attribute title, rename it back (recipe proven on `GuideForm.HTMLField`). |

| `DataProcessors/EventLog/Forms/EventForm` | form 16 | **1** | 15 attribute ru titles translated. Every attribute was shadowed by a same-named field, so the field of each was renamed permanently to `<Attribute>Field` (`ComputerField`, `EventField`, … — matching the project's existing `ResultField`/`HTMLField` convention), which unshadowed the attribute; the 14 remaining title writes then landed on the attributes in one pass. **Residue 1:** predefined bar. 0 markers. |

| `DataProcessors/MarkedObjectsDeletion/Forms/MainForm` | form 17 | **17** (unchanged) | Blocked by blocker 4 in full: the four Cyrillic data paths (`NonDeletedObjectsTree.Представление`, `.НомерКартинки`, `MarkedForDeletionList.Пометка`, `.Представление`) and the twelve column names/titles behind them belong to two **ValueTree** attributes (`MarkedForDeletionList`, `NonDeletedObjectsTree`). No operation renames a ValueTree column; only `addValueTableColumn` exists on the add side. Unblock: GUI column rename, or a deliberate attribute rebuild (remove + re-add with English columns + re-add the fields), which risks the layout. |
| `CommonForms/SelectionForm` | form 9 | **9** (unchanged) | Blocked by blocker 4: the `Products` attribute is a **ValueTable** with columns `Товар`/`Количество`/`Цена`; its data paths and the field names follow those columns. Same unblock as above. |

| `Catalogs/BankAccounts/Forms/ChoiceForm` | form 3 | **1** | `Settings` group title/tooltip translated. **Residue 1:** predefined bar. |
| `Catalogs/ReportVariantsStorage/Forms/ListForm` | form 3 | **1** | Stale child pair (`СписокVariantName…`) regenerated by the temp-rename of `VariantName`. **Residue 1:** predefined bar. |
| `ChartsOfAccounts/Main/Forms/ListForm` | form 4 | **1** | Settings-composer item → `ListSettingsComposerUserSettings` (child and `<userSettingsGroup>` followed). **Residue 1:** predefined bar. |
| `ChartsOfCharacteristicTypes/ExtDimensionTypes/Forms/ChoiceForm` | form 4 | **1** | Same settings-composer rename. **Residue 1:** predefined bar. |
| `Documents/CashReceipt/Forms/ListForm` | form 4 | **1** | Same settings-composer rename. **Residue 1:** predefined bar. |
| `Documents/Payment/Forms/ListForm` | form 4 | **1** | Same settings-composer rename. **Residue 1:** predefined bar. |

| `Enums/ProductTypes/Forms/ChoiceForm` | form 4 | **1** | Settings-composer item → `ListSettingsComposerUserSettings` (child + `<userSettingsGroup>` followed). **Residue 1:** predefined bar. |
| `DocumentJournals/SalesDocuments/Forms/ListForm` | form 3 | **1** | `Settings` group title + toolTip translated (SU114/SU115 on the Ref field are pre-existing). **Residue 1:** predefined bar. |
| `Catalogs/StoredFiles/Forms/PasswordForm` | form 2 | **1** | Attribute `Password` title translated through the temp-rename of the shadowing item `Password`. **Residue 1:** predefined bar. |
| `Reports/SettlementsReport/Forms/SettingsForm` | form 2 | **1** | `SettingsComposerUserSettings` group title translated. **Residue 1:** predefined bar. |
| `CommonForms/UnprocessedOrdersAssistantSettings` | form 3 | **3** | **Blocked (7):** the two residues are `<handlers>` copies inside `<extInfo xsi:type="form:ConstantsFormExtInfo">` whose `<name>` still reads `ПослеЗаписиНаСервере`/`ПередЗаписьюНаСервере` while the root `<handlers>` and the module procedures are already `AfterWriteAtServer`/`BeforeWriteAtServer`. `removeFormEventHandler`/`addFormEventHandler` report `changed:true` but only touch the **root** copy — the extInfo duplicate survives. Same pattern in `Documents/{CashReceipt,GoodsReceipt,Payment,GoodsAccountingOperation}/Forms/DocumentForm` (bar + `ПослеЗаписиНаСервере` + `ПриЧтенииНаСервере`), `Catalogs/{Organizations,StoredFiles,TradeEquipmentSettings}/Forms/ItemForm` and `CommonForms/CommonSettings`. |

Standing recipe for the rest: per command one `operations` batch of `removeFormCommand` →
`addFormCommand`(name+handler+title) → `addFormButton`(button name and parent from `details.removed.buttons`),
then rename the module procedure; captions via `setFormItemProperty property_name=title`; a form event needs
`removeFormEventHandler` before `addFormEventHandler` (it refuses to overwrite); form title via
`setFormProperty property_name=title`. A real caption change returns `old_value`; a silent no-op does not —
verify with `SearchText`, never with the reply.

Four blockers, all of the same class as the `.dcs` and spreadsheet-area residue:

1. **Generated `*ExtendedTooltip` captions** — `setFormItemProperty` answers `success:true` with `new_value`
   and no `old_value` while the file stays byte-identical (15→15 after a nine-call batch). `renameFormElement`
   cannot reach them under either the bare or the Cyrillic-suffixed name.
2. **Predefined auto command bar** `ФормаКоманднаяПанель` — forbidden to rename; 85 occurrences in total.
3. **Stale generated child names** — `СписокOrganizationExtendedTooltip` etc. in
   `AccountingRegisters/Main/Forms/ListForm`, where the table is already `List` and no `Список` element exists;
   the count stays 8 after the attempt. They derive from a parent renamed before this pass and EDT never
   regenerated them.
4. **ValueTable column names/captions** — `renameFormElement` answers "not found" both bare and qualified
   (`CryptographyCertificatesTable.ПредставлениеСертификатаКриптографии`); nothing else renames a column.
5. **Form attribute captions when a same-named item exists** — `setFormItemProperty name=IncomingList
   property_name=title` answers `success:true` with `new_value` and no `old_value`, while the `<attributes>`
   block keeps `<value>Список входящие</value>`. Measured on `Email/Form`: of four caption calls only
   `UseIMAP` (whose attribute has no same-named item) actually changed — count 16→15, not 16→12. The call
   resolves the item, and no operation sets a form attribute's title directly.
6. **Unnamed conditional-appearance rules** — `removeFormConditionalAppearance` requires a non-empty `name`,
   so a rule created without one cannot be addressed (`name=""` is rejected as missing). On `Email/Form` that
   rule is also dead: its condition `IncomingList.Прочитано` names a field absent from `Catalog.IncomingEmails`
   (`Date`, `Sender`, `Text`, `ContentType`, `MessageID`, `Mailbox`, `Description`), so it never fired.
7. **Legacy `<handlers>` inside `<extInfo xsi:type="form:DocumentFormExtInfo">`** — document forms carry their
   form-event bindings twice: in the form root `<handlers>` (managed by every operation) and in a
   `DocumentFormExtInfo/handlers` block that nothing reaches. `removeFormEventHandler` deletes the root copy and
   answers `changed:false` on the retry; emptying all five root bindings and re-adding them in English leaves the
   `extInfo` copies untouched. `inspectForm` never shows them, `FormValidationChecker` reports them as live
   (`SU123`, "The handler «ПослеЗаписиНаСервере» was set for form event «AfterWriteAtServer», but method with the
   same name not found"). Measured on `Documents/Order/Forms/DocumentForm`; `GoodsIssue/Forms/DocumentForm` has the
   identical block at lines 1200–1209. `setFormProperty` exposes no handler property. Needs a GUI pass or a tool fix.
8. **Additional columns of a form attribute (`<additionalColumns>`)** — `Document.Order.Form.DocumentForm` declares
   `ЭтоУслуга`/`СуммаИзменена` as extra columns of the `Object` attribute for path `Object.Products`.
   `renameFormElement` answers "Form item, attribute, command or parameter not found" for both the bare and the
   qualified name (checked with `dry_run`), and `help` lists no operation touching `additionalColumns` — they live
   only in the attribute's own body. The module reads them (`Row.ЭтоУслуга`, `Row.СуммаИзменена`) while
   `Document.Order.Products` has no such fields, so swapping them for real attributes means adding metadata columns
   (a data-shape change) and still leaves the declarations in place.
9. **Commands of another object referenced from a form** — `<commandName>Report.GoodsStockByWarehouse.Command.ОстаткиПоСкладу</commandName>`
   and `<command>Document.GoodsIssue.Command.ПечатьРасходнойНакладной</command>`. No operation renames a command:
   `renameObject` rejects a non-top-level FQN, `renameChild` has no `command` child kind, and
   `removeObjectCommand`+`addObjectCommand` would take the `<commandInterface>` record with it — no operation can
   recreate that record, so the Print entry would silently disappear from the Order form's command bar. Renaming
   these two commands needs a GUI refactoring (EDT → Rename on the command), which updates the form references and
   the two rights files in one step. The same gap keeps `OutgoingEmails.КомандаОтправитьПисьмоКонтрагенту` and its
  Cyrillic `Commands/<name>/` folder: the `.mdo` declares no `<handler>`, so the platform uses the script-variant
  default `ОбработкаКоманды`, and a command's handler cannot be set either.
10. **Untyped form parameters** — `Catalog.OutgoingEmails.Form.ItemForm` declares parameter `Адресаты` with an empty
    `<valueType/>`. There is no rename operation (`addFormParameter`/`removeFormParameter` only) and
    `addFormParameter` **requires a non-empty `type`** (an empty string is rejected as a missing parameter), so the
    parameter cannot be recreated as-is. It receives the array produced by the object command's
    `parameterUseMode=Multiple`, and any concrete type would make `OpenForm` reject that array. One parameter therefore
    pins three places at once: its own name, `Parameters.Адресаты` in the form module, and the
    `New Structure("Адресаты", …)` key in `Commands/КомандаОтправитьПисьмоКонтрагенту/CommandModule.bsl`. Unblock: a GUI
    rename, or a tool operation that renames a parameter (or adds one without a type).
11. **A rebuilt command loses its icon and tooltip** — `renameFormElement` cannot rewrite a form command's `handler`
    and `setFormItemProperty` exposes no `handler` for `FormCommand`, so a command whose name and handler coincide (the
    usual case) has to be removed and re-added, and the rebuild drops two things the tool cannot restore: the
    `<picture>` — `setFormItemProperty picture` accepts only a **`CommonPicture` FQN** ("Referenced picture not found:
    StdPicture.Refresh"), so a standard icon is lost; and the `toolTip` — a `Button` has only `title` and
    `userChangedProperties` as multilingual properties ("Unsupported property `toolTip` for Button"), and since the
    button carries the command's name the call resolves the button, never the command. Measured on
    `DataProcessors/FormSettingsManagement/Forms/Form` (Refresh icon + four tooltips) and `Catalog.OutgoingEmails`
    (icon restored there only because it referenced a `CommonPicture`). Unblock: set both in the GUI, or add a tool
    operation that addresses a `FormCommand` directly.

**Method correction:** attributing a caption to its element by parsing the `.form` for the nearest preceding
`<name>` is unreliable in generated forms — on `EventLogForm` it yielded names the tool could not find
(`Данные`, `Дата`, `ИмяПользователя`, `ВспомогательныйIPПорт`), because those captions belong to table columns.
Use `inspectForm` for the item tree; the file parse is only good for measuring counts.

## 2026-12-03 — after the Local History restore: 371 hits / 34 files

The restore fixed `EventLogForm` structurally: its attributes are back, `inspectForm` resolves them again, and the ten data-path errors are gone. It also brought the Russian captions back — `.form` 6 → 53, i.e. all 49 captions are Russian again — and left a **new error class on ten forms**: duplicate title keys.

| Form | Items with a duplicated title key |
|---|---|
| EventLogForm | 31 (incl. `EventsToShowCountContextMenu` with six `ru` entries) |
| MarkedObjectsDeletion/MainForm | 11 |
| SelectionForm | 10 |
| Products/ItemForm | 7 |
| Counterparties/ItemForm | 5 |
| Order/DocumentForm | 5 |
| CertificateList | 4 |
| Email/Form | 4 |
| GuideForm | 4 |
| GoodsIssue/DocumentForm | 3 |

Cause: the caption pass **added** a `<title><key>en</key>` holding the English text beside the original `<title><key>en</key>` that still held Russian text; the restore then returned the Russian block while the English one stayed, so those items carry two entries under one language key. EDT reports one `The feature 'title' has a map entry at index 1 with a key that collides` error per form — 10 errors.

`setFormItemProperty(title)` cannot repair this while the map is invalid: a call on `GoodsIssue/DocumentForm.ChangedAmount` returned `Form item, attribute or command not found`, so the model no longer resolves that item. The duplicates must be normalised in the editor first; only then can captions be written again.

Current totals: `.dcs` 195, `.form` 4, `.oform` 44, `.bsl` 41, `.mxlx` 31, `.mdo` 5, `.dcss` 1, `.dcssca` 1 — 322 hits in 24 files.

**Fourth measurement, 2026-12-03:** the EventLog tooltip, `ЧГ=0` and the two remaining menu captions are English; only the four "Группа …" context-menu captions are left in `.form`. Email's `SU100` is **fixed** — `Email/Form` now carries only the title-collision error. Duplicate title keys: 57 items across the same ten forms — EventLogForm 18 (`EventsToShowCountContextMenu` now holds **six `en`** entries, `EventsToShowCount` 2), SelectionForm 9, MarkedObjectsDeletion/MainForm 9 (`DeletionModeRadioContextMenu` three `ru`), Products/ItemForm 5, Counterparties/ItemForm 4, Email/Form 4 (`IMAPMailbox` three `en`), Order/DocumentForm 3, CertificateList 2, GuideForm 2, GoodsIssue/DocumentForm 1.

**The duplicates now block all tool work on those forms.** `setFormItemProperty(title)` on `CommonForm.SelectionForm.Product` — an item that certainly exists — returns `Form item, attribute or command not found`, because the invalid title map stops the model resolving items. Nothing can be written to those ten forms until the duplicates are normalised in the editor.

**Fifth measurement, 2026-12-03:** the duplicates are gone — **all ten forms report 0 errors**. Totals hold at **322 hits / 24 files**, `.form` 4 (the four "Группа …" context-menu captions in EventLogForm). Those four are GUI-only after all: `setFormItemProperty(title, language_code=en)` answers *"Property `title` already held this value for language `en`, so nothing was written"* (the effective `en` title is already "Filter group"), and the `ru` variant answers `changed: true` with `new_value: "Filter group"` while the file keeps `<value>Группа отбора</value>` and the Cyrillic count does not move. Same trap as the column titles: the tool compares against the effective title and never rewrites the `ru` block, and a `changed: true` on that path is not a real write.

**Update, same day (second pass):** the 26 EventLogForm column titles and the other captions are English again, so `.form` is down to 10 — but the duplicate title keys are only partly cleaned: 56 items remain across the same ten forms (EventLogForm 17, SelectionForm 9, MarkedObjectsDeletion 9, Products/ItemForm 5, Counterparties/ItemForm 4, Email/Form 4, Order/DocumentForm 3, CertificateList 2, GuideForm 2, GoodsIssue/DocumentForm 1), still one `collides` error per form. The six `.form` hits outside those are: EventLogForm 6 (the long `EventsToShowCount` tooltip, `ЧГ=0`, and the four "Группа …" context-menu captions, all item titles that the column pass does not cover), Products/ItemForm 1 (`OpenByValue.Объект`), StockBalanceListForm 2 (`List.Вид` segments + `AS Вид`), Email/Form 1 (`IncomingList.Прочитано`).

---

## Round: `exts/yaxunit` — `DataProcessor.YAxUnitTests.Form.Main`

Form-module work turned out **not** to be blocked: `renameFormElement` renames form attributes and items, so this unit is tool-side after all.

**Seven renames applied, all landed:** attribute+item `ДеревоТестов` → `TestTree` (one call renamed the *pair*, since they shared the name — `inspectForm` afterwards showed attribute `TestTree` and item `TestTree` bound to `data_path: TestTree`), `АдресОтчета` → `ReportAddress`, `ЗагрузитьТестыПриОткрытии` → `LoadTestsOnOpen`, `ИмяФайлаПараметров` → `ParametersFileName`, item `ОтображениеОшибки` → `ErrorDisplay`, item `ФорматВыводаОшибки` → `ErrorOutputFormat`.

**Propagation rule, measured precisely this time.** Renaming an *attribute* makes EDT rewrite that attribute's references inside `Module.bsl` — `АдресОтчета`, `ЗагрузитьТестыПриОткрытии` and `ИмяФайлаПараметров` each fell to **0** occurrences in the module. Renaming an *item* does not: `ErrorDisplay` 6, `ErrorOutputFormat` 8 and `TestTree` 10 occurrences stayed Russian. So a form-module unit = metadata renames for the attributes **plus** a manual code edit for every item-bound identifier.

**New constraint: an attribute cannot be renamed to a name an item already holds.** With the item already renamed to `ErrorDisplay`, `renameFormElement` on attribute `ОтображениеОшибки` → `ErrorDisplay` fails: *"EDT's rename refactoring finished, but the form has no attribute named ErrorDisplay"* — the resolver searches a namespace shared with items and gives up. The analogous `dry_run` on `ДеревоТестов` had answered `success: true, kind: attribute`, which reconfirms that `dry_run` is not trustworthy for this operation. Unblocking needs the item moved aside first (`ErrorDisplay` → `ErrorDisplayField`), then the attribute, i.e. three calls per pair.

**State:** `Module.bsl` **130 → 119** Cyrillic lines; module **0 errors / 3 warnings**, form **0 errors**. The form is consistent — the item `ErrorDisplay`'s data path still resolves to the surviving attribute `ОтображениеОшибки` — merely not yet fully English.

**Still Russian in this form:** attributes `Объект`, `ОтображениеОшибки`, `ФорматВыводаОшибки`; parameters `АдресХранилища`, `ЗагрузитьТесты`; all 10 commands; all groups/buttons; the 11 `TestTree` ValueTree columns (`Представление`, `Состояние`, `ПредставлениеВремяВыполнения`, `Иконка`, `Ошибки`, `Прогресс`, `Набор`, `Контекст`, `ТипОбъекта`, `ВремяВыполнения`, `Теги`); the seven `ДеревоТестов*` item names; and three conditional-appearance rules still spelling `ДеревоТестов.Контекст` / `ДеревоТестовКонтекст` / `ДеревоТестовВремяВыполнения`.

### Round 2 — metadata pass taken to the tool's limit

Every remaining item and parameter is now English: `MainCommandBar`, `RunGroup`, `RunMenuGroup`, `TestsGroup`, `ParametersGroup`, `MainGroup`, `ErrorDataGroup`, `CurrentTestPresentationGroup`, `ErrorDisplayCommands`, `ExecutionStatistics`, `TestTreePresentation`, `TestTreeContext`, `TestTreeTags`, `TestTreeStateGroup`, `TestTreeState`, `TestTreePicture`, `TestTreeProgress`, `TestTreeExecutionTime`, `TestTreeErrors` (+`TestTreeErrorsMessage`, `TestTreeErrorsStack`), `CurrentTestPicture`, `CurrentTestPresentation`, `StorageAddress`, `LoadTests`.

**Titles are writable in this project** — 20 `setFormItemProperty(title, language_code=en)` calls each returned a real `old_value`→`new_value`. The fixture's title trap was its dual `ru`+`en` map; `exts/yaxunit` declares only `Language.English`, so a title here is a single-language string.

**Three hard tool limits, each confirmed by an explicit refusal:**
1. **ValueTree columns cannot be addressed at all** — `renameFormElement` says "Form item, attribute, command or parameter not found: `ПредставлениеВремяВыполнения`", and `setFormItemProperty` says the same for `Представление`. Column names *and* column titles are GUI-only (11 + 6 of them).
2. **A form command's `handler` is immutable.** Rejected by `setFormItemProperty` ("Unsupported property `handler` for FormCommand. Valid scalar properties: actionPurpose, adopted, associatedTableElementId, comment, currentRowUse, id, modifiesStoredData, name, representation, selectedRowsUse, shortcut, unchanged"), unreachable by `addFormEventHandler` ("Form item not found"), and `addFormCommand` refuses an existing name while `removeFormCommand` would delete all 11 bound buttons. A `Compare`→`Сравнить`→`Compare` rename round-trip proved renames don't touch the handler either. Nine commands stay unlinked from their already-English procedures.
3. **Predefined children can't be renamed directly** — "Forbidden to change the name of predefined item" on `…РасширеннаяПодсказка` / `…КонтекстноеМеню`; they follow their parent, which is why renaming `ДеревоТестовОшибки` carried them silently.

**Batch reporting is unreliable in the other direction too:** a batch returned "Applied before it: 0 of N operations" while having applied all of them — confirmed twice by re-inspecting. Re-inspect instead of trusting that message.

**Numbers:** `Form.form` 150 → **57** Cyrillic lines, module 130 → **100**, both **0 errors** (form carries 9 handler warnings). The form's 57 = 34 column name/title lines + 12 data paths that reference those columns + 9 command handlers — all GUI-only.

**The module residue is largely downstream of the columns:** `TestRow.Состояние`/`.ВремяВыполнения`/`.ТипОбъекта`/`.Иконка`/`.Контекст`, `SetRow.Состояние`/`.Прогресс`, `ErrorRow.Лог`, `ErrorItem.Лог`/`.Стек`/`.ТипОшибки`, `ParsedStack.Линии`, `Root.Линии` cannot be translated until the columns are renamed. The independent remainder — internal structure keys (`Statistics.Insert("Всего"/"Упало"/"Сломано"/"Пропущено"/"Ожидание"/"Неизвестно"/"Продолжительность")`, `"Количество, Цвет"`, `"Tests, Наборы, Модули"` with `DataByIdentifiers.Setы`/`.Модули`, the `MeasurementParameters` keys, `"Message, Линии"`, `"Клиент"`, `ErrorTypes.Пропущен`, `Formats.Текст`, `LaunchParameters.ВыполнятьМодульноеТестирование`) — is tool-side and is what remains for this unit.

**GUI debt added by this form:** rename the 17 columns, then set the 9 command handlers to `Compare`, `EditSettings`, `RunAllTests`, `ExecutionTimeMeasurement`, `RunSelectedTests`, `RerunFailedTests`, `LoadSettings`, `ReloadSettings`, `ReloadTests`.

### Round 4 — GUI half done, `Main` form complete

The 17 columns and the 9 handlers were renamed in the editor. Verified per item instead of assumed: all 17 **new** English column names are present (`Presentation`, `State`, `PresentationExecutionTime`, `Picture`, `Errors`, `Progress`, `Set`, `Context`, `ObjectType`, `ExecutionTime`, `Tags`, `Message`, `Stack`, `ExpectedValue`, `ActualValue`, `Log`, `ErrorType`) — searched for the new name, not merely for the absence of the old one; no `<handler>` elements remain, so each command falls back to its own name and matches its module procedure, and the nine "handler not found" warnings are gone.

**`Form.form` 57 → 0 Cyrillic lines, 0 errors / 0 warnings.**

**Stale references swept afterwards.** EDT carried most column references into the module but eight survived: `PresentationВремяВыполнения`→`PresentationExecutionTime`, `ВремяВыполнения`→`ExecutionTime`, `Лог`→`Log`, `Стек`→`Stack`, `ТипОшибки`→`ErrorType`, `ParsedStack.Линии`→`ParsedStack.Lines`, `"Message, Линии"`→`"Message, Lines"`, `Root.Линии`→`Root.Lines`. Module 37 → **11**, 0 errors.

**Trap recorded:** the first batch failed on all eight edits with a truncated message; the real cause was *"was modified after it was last read"* — the editor's rename had rewritten the file. A fresh `Read` cleared it. That failure is not a locked file, and it is not a reason to fall back to JShell.

**Last GUI line, fixed by the user:** field `TestTreeErrorsMessage` held `<segments>Элементы.TestTree.ТекущиеДанные.Errors.Message</segments>`. A data path is a model object, not a scalar — `setFormItemProperty(dataPath)` refuses it ("A field's data path is set when the field is added, with addFormField") — so the editor was the only route. Now `Items.TestTree.CurrentData.Errors.Message`; form Cyrillic 0.

**Numbers:** extension 4,833 → **4,750 hits / 293 files**; `Main` module left with **11** lines, all cross-module contracts.

### Round 5 — description structures and the last contracts; `Main` unit closed

**Test/set/error description keys, ~99 dotted occurrences across 10 files:** `Режим`→`Mode`, `Выполнять`→`Execute`, `ДатаСтарта`→`StartDate`, `Длительность`→`Duration`, `Метод`→`Method`, `ПолноеMethodName`→`FullMethodName`, `ТипОшибки`→`ErrorType`, `Стек`→`Stack`, `Лог`→`Log`, `ПрефиксОшибки`→`ErrorPrefix` — in `YAxFactoryInternal` (producer), `YAxRunnerInternalClientServer`, `YAxReportAllure/CTRF/JUnitInternalClient`, `YAxErrorRegistrationInternal`, `YAxDependenciesInternalClient`, `YAxLoggingInternal`, `YAxAssertionsInfobase`, `Main`. Plus the producer's string literals (`New Structure("Стек, ТипОшибки")`→`"Stack, ErrorType"`, `Insert("Лог")`, `Insert("ПрефиксОшибки")`) and the doc comments that the constructor-return check reads — leaving those comments Russian produced two immediate "Declared property … not returning" errors, exactly as the earlier rounds showed.

**This realigned an inconsistency of my own making:** `Main` already read `ErrorItem.Stack`/`.Log`/`.ErrorType` (I had treated them as form columns) while the producer still wrote Russian keys. No marker can see a structure-key mismatch — it was a silent break until this pass fixed the writer.

**Three module-description structures, renamed with anchored prefixes:** long keys `КлиентУправляемоеПриложение`→`ManagedClientApplication`, `КлиентОбычноеПриложение`→`OrdinaryClientApplication`, `Сервер`→`Server` (`YAxFactoryInternal`, `YAxReaderInternal`, `YAxReaderInternalClient`, writer `YAxRunnerInternalClientServer` L186–188); short keys `КлиентУправляемое`→`ManagedClient`, `КлиентОбычное`→`OrdinaryClient`, `Сервер`→`Server`, `Текст`→`Text` (`YAxExternalTestRunInternalClient` L252–254, `YAxTestEditor/Form` L112–114, `YAxRunnerInternalServerCall` L62–64, `YAxRunnerInternalClientServer` L170).

**Same latent bug as `ExecutionContexts`, now fixed in the tests modules:** `YAxTests` L145/420 and `YAxTestsInternal` L69/159 read `CallContexts.Сервер`/`.КлиентУправляемоеПриложение`/`.КлиентОбычноеПриложение`, but `YAxFactory.CallContexts()` defines `Server`/`ManagedApplicationClient`/`OrdinaryApplicationClient`. Now corrected.

**Last two contracts in `Main`, each with an external counterpart named:**
- `ВыполнятьМодульноеТестирование` → `RunUnitTests` — writer `YAxLaunchParametersInternal` L328, reader L233, `SettingsCreation` L444, `Main` L844. Counterpart: **persisted test-settings JSON written by older versions** keeps the Russian key; such files will no longer be read.
- `РезультатыТестирования` → `TestResults` — writer `tests/src/CommonModules/OM_YAxRunnerInternalClient` L110/126, reader `Main` L62. Counterpart: the **`tests` project**, renamed on both sides in the same step.

**A mistake worth recording:** a bare `.Выполнять`→`.Execute` replacement also matched the prefix of `ВыполнятьМодульноеТестирование`, producing the hybrid `LaunchParameters.ExecuteМодульноеТестирование`. Caught by re-measuring, then fixed. Longest-first ordering applies to bare identifiers, not only to dotted keys.

**Verified:** every touched module 0 errors except the recorded pre-existing ones — `YAxFactoryInternal` `Id` L610, `YAxReaderInternal` L72 (`Tags`/`TestSets` doc block), `YAxTestEditor` `GetTempFileName` L46, `tests/OM_YAxRunnerInternalClient` `YAxTests`/`YAxTestContext` L23/31 (untouched lines).

**Numbers:** extension 4,734 → **4,597 hits / 291 files**; `YAxUnitTests/Form.Main` **module 130 → 0**, form 150 → 0 — the unit is fully English.

## Runtime fix cross-reference (2026-12-10)

`OM_YAxTestData.SetBackgroundLock` failed in English (thin client, file infobase): the test's `Write` ran before the background job started (job session-init latency ~3.4 s vs the engine's fixed 1 s wait). Not a fixture rename — no metadata/`.mdo` change. Engine `YAxTestDataInternalServer.SetBackgroundLock` now waits `YAxCommon.Sleep(5)` instead of a fixed `WaitForCompletion([Job], 1)`; the test was restored to its real `.Method("Write").ThrowsException(...)` assertion. Full analysis in the plan round log.


