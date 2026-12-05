# Vocabulary mapping — merged pass 2.6.2 + 2.9

Purpose: one agreed Russian → English mapping for the entire remaining Russian identifier
vocabulary of `exts/yaxunit`, so that each identifier is renamed **atomically in all three
access forms** at once.

## Why the three forms must move together

| Form | Example | Seen by markers? | Seen by string search? |
|---|---|---|---|
| string literal key | `.Insert("Режим", …)`, `Property("Режим")`, `StructureValue(x, "Режим")`, `New Structure("Режим, Тест")` | no | yes |
| dot access to a structure key | `Suite.Режим`, `Test.Статус` | no | yes (but indistinguishable from platform property access) |
| platform vocabulary | `.Вставить(`, `.Добавить(`, `.Количество(` | no (valid in the English variant) | yes |

Measured 2026-11-29 over `exts/yaxunit/src`:
- `.Insert("Key", …)` — 631 sites, 471 with a Cyrillic key;
- `New Structure("…")` — 95; `Property("…")`/`Свойство("…")` — 40; `StructureValue(…, "…")` — 36;
- distinct Cyrillic keys — **355**;
- Cyrillic dot accesses that are not calls — **2318**.

Renaming a key without renaming its dot accesses breaks silently: no marker and no
compiler check covers either form.

## Procedure

1. Process identifiers in **descending length order**, so that a short key never eats a
   longer one as a prefix (`.Имя` must not touch `.ИмяФайла`).
2. For each identifier apply, in one step: `"Key"` in key positions, `.Key` dot access.
3. Verify after each batch: `recheckObject` → `GetMarkers` on the `.bsl` path must stay at
   0 errors; the control text search `\.[А-Яа-яЁё]` must strictly decrease.
4. Never rename a Russian string that is a **target-configuration name** (`"Номенклатура"`,
   `"ПометкаУдаления"`, `"Предопределенный"`) or a UI string — only key positions.

## Measured limit of the mechanical method (2026-11-29) — READ BEFORE APPLYING

The dot-access universe is **larger than the key table**, so a blind `\.Key` replace is unsafe:

- distinct Cyrillic identifiers after a dot (excluding calls): **533**, over **2965** occurrences;
- distinct structure keys: **355**.

The 178 identifiers outside the key table fall into three classes that must be handled by
*different* rules:

| Class | Examples found in the scan | Rule |
|---|---|---|
| platform properties | `Ссылка`, `Пометка`, `Проведен`, `Отметка`, `Движения`, `Регистратор`, `Период` | translate to the **platform's** English name (`Ref`, `Check`, `Posted`, `Mark`, `RegisterRecords`, `Registrar`, `Period`) — confirm each by marker, not by analogy |
| target-configuration names | `Номенклатура`, `Товары`, `ФизическиеЛица`, `Пользователи`, `КурсыВалют`, `Хозрасчетный`, `ПриходТовара`, `ТоварыНаСкладах`, `СуммаРегл` | **keep Russian** — they address the demo configuration |
| form element names | `Страницы`, `Иконка`, `Картинка`, `ТекущийЭлемент`, `УсловноеОформление` | keep until Phase 1.2 renames the form objects |

**Consequence for the merged pass:** it cannot be one uniform replace. The correct order is:

1. Classify the 533 identifiers into the four buckets (key / platform / target-config / form element).
2. Apply per identifier, in **descending length order**, all forms at once (key literals + dot access).
3. Verify after each batch: markers unchanged at 0 errors, and the control count
   `\.[А-Яа-яЁё][А-Яа-яЁё0-9]*` strictly decreasing.

Applying key literals alone, ahead of the classification, would leave the code inconsistent in
exactly the way the merged approach was chosen to avoid — do not do it.

## Collision resolutions (one Russian key → exactly one English name)

| Russian | English | Note |
|---|---|---|
| `Незначительный` | `Minor` | Allure severity; `Тривиальный` takes `Trivial` |
| `Тривиальный` | `Trivial` | |
| `Установлено` | `IsSet` | `Набор` already owns `Set` |
| `Строка` | `StringValue` | key meaning "a string value"; `Строки` takes `Rows` |
| `Строки` | `Rows` | |
| `Сломан` | `Broken` | |
| `Сломано` | `BrokenCount` | |
| `Пропущен` | `Skipped` | |
| `Пропущено` | `SkippedCount` | |
| `Имя` | `Name` | matches the platform property name |
| `Представление` | `Presentation` | matches the platform property name |
| `Значение` | `Value` | matches the platform property name |
| `Владелец` | `Owner` | matches the platform property name |
| `Дата` | `Date` | matches the platform property name |
| `Номер` | `Number` | matches the platform property name |
| `Тип` | `Type` | matches the platform property name |

## Open questions — RESOLVED 2026-11-29 by checking the receivers

- **`Наименование` — two different things share one word.** Verified: the only two dot
  accesses are `Object.Наименование` in `YAxTestDataInternalServer:1122,1130`, where
  `Object` is a document/catalog object, i.e. the **platform property** `Наименование`,
  whose English name is `Description`. The key form `"Наименование"` occurs **once** and
  has no dot access.
  → Resolution: `.Наименование` (platform property) → **`.Description`**;
  `"Наименование"` (key literal) → **`"Caption"`**. The two are renamed by *different*
  rules, so they must never be handled by one blind replace.
- **`Описание`** is used both as a structure key (`Settings.Описание`,
  `AllureProperties().Описание`, `Keys.Описание`) and as a data-processor attribute
  (`Processor.Описание` in `YAxRecordSet`). Both → **`Description`**, no conflict, because
  the attribute rename belongs to the metadata pass (1.2) and the key rename is textual.
- **`Регистр`** → **`Case`** confirmed: every occurrence is a structure key
  (`ОписаниеТипа.Регистр`, `Description.Регистр`), never a platform register reference.

## Classification of the 533 dot identifiers (2026-11-29)

Buckets computed by intersecting three independent sources: the 355-key table, Cyrillic
`<name>` values of `fixtures/demo-configuration` (197), and Cyrillic `<name>` values of the
extension's `.form` files (251).

| Bucket | Count | Meaning / action |
|---|---|---|
| key only | **318** | a structure key and nothing else → rename per the table, dot form included |
| key + config name | **7** | `Владелец Дата Идентификатор Наименование НомерСтроки Описание Текст` — the same word is a key here and a demo-config attribute there → per-site decision, never one blind replace |
| key + form element | **7** | `Данные ИспользоватьМакетыРегистровДвижений ИспользоватьМакетыТабличныхЧастей КодМодуляМенеджераОбработки КодТестовогоМодуля Представление Результат` → per-site |
| config only | 7 | keep Russian |
| form element only | 37 | keep until Phase 1.2 |
| config + form | 1 | keep |
| other | **156** | mixed: platform properties (`Движения`, `Проведен`, `Отметка`, `Отбор`), target-config names (`Номенклатура`, `Товары`, `ФизическиеЛица`, `Пользователи`, `КурсыВалют`, `Хозрасчетный`, `ПриходТовара`, `ТоварыНаСкладах`, `СуммаРегл`), and **string-literal noise** |

### Caveat — the 533 is contaminated, filter before use

The regex `\.[А-Яа-яЁё][А-Яа-яЁё0-9]*` also matches inside string literals. The `other` bucket
contains obvious non-identifiers: `дд`, `ММ`, `Х`, `е`, `к`, `Д5`, `ОМ`, `ПКО` — fragments of
format strings (`"дд.ММ.гггг"`), abbreviations and test-module prefixes. So 533 is an upper
bound, not the number of real dot accesses.

**Before applying, re-extract dot accesses with string literals excluded.** The practical
filter: match `.Identifier` only when the line position is outside a quoted literal, or
intersect with the 318 `key only` set (which was derived from key positions and is clean).

### Working set for the mechanical part

**318 `key only` identifiers** — these can be renamed atomically (string forms + dot form) in
descending length order, with no per-site judgement. Everything else needs the individual
decisions recorded above.

1. **String-literal key forms first** — `"Key"` including the quotes. Unambiguous: `"Имя"`
   cannot match `"ИмяФайла"`, so any order is safe.
2. **Dot accesses second, strictly descending by length** — `.Имя` must be processed after
   `.ИмяФайлаПоУмолчанию`, otherwise the short key eats the long one as a prefix.
3. `Наименование` is the documented exception to both rules (see above).

## Tooling constraint for the application step (found 2026-11-29)

The intended efficient mechanism — read a file, apply every key replacement in one pass, write
it back — is **not safe with the available tools**:

- `Read` inside the multi-tool returns `content` as a **string with 7-character line-number
  prefixes** (`"      1://©///…\r\n      2://…"`); there is no `plain_content` field in this
  build. Reconstructing the file text from it depends on the prefix strip being byte-exact, and
  one mistake corrupts a whole module.
- `Write` with `overwrite: true` replaces the entire file, so the blast radius of such a mistake
  is the module, not one identifier.

**Therefore apply with targeted `Edit` calls, one per access form per identifier:**

| Form | `old_content` | `new_content` |
|---|---|---|
| structure insert | `.Insert("Ключ",` | `.Insert("English",` |
| property lookup | `Property("Ключ")` | `Property("English")` |
| Russian property lookup | `Свойство("Ключ")` | `Свойство("English")` |
| dot access | `.Ключ` | `.English` |
| doc-comment declaration | `Ключ - ` | `English - ` |
| doc-comment, no space before dash | `Ключ- ` | `English - ` |
| `New Structure("К1, К2", …)` | one string literal holding a key list | replaced per site by hand — the generic form list cannot reach inside it |

Cost ≈ 4 calls per identifier, ~20 per multi-tool batch — slow, but localised and reversible,
which is the right trade for a contract with no compile-time protection.
`New Structure("Ключ1, Ключ2")` needs the whole literal replaced, so it is handled per site
after reading the line, not by the generic form list.

## Table (355 keys)

Авто → Auto
АдресЗаголовкаФайла → FileHeaderAddress
АдресПоследнегоБлока → LastBlockAddress
АдресТелаФайла → FileBodyAddress
Архитектура → Architecture
АрхитектураКлиент → ClientArchitecture
АрхитектураСервер → ServerArchitecture
Асинхронный → Asynchronous
БезопасныйРежим → SafeMode
Блокер → Blocker
Больше → GreaterThan
БольшеРавно → GreaterOrEqual
ВСписке → InList
ВТранзакции → InTransaction
ВебКлиент → WebClient
ВернутьРезультат → ReturnResult
Версия → Version
ВерсияКонфигурации → ConfigurationVersion
ВерсияПлатформы → PlatformVersion
ВерсияТестовогоДвижка → TestEngineVersion
ВидСравнения → ComparisonKind
ВидыСубконто → AccountSubcontoTypes
Включено → Enabled
Владелец → Owner
ВремяЗапуска → StartTime
Всего → Total
ВстроенныйЯзык → ScriptVariant
ВыбираемыеПоля → SelectedFields
Выборка → Selection
ВыброситьИсключение → ThrowException
ВыводВКонсоль → ConsoleOutput
ВызватьОсновнойМетод → CallBaseMethod
ВызовСервера → ServerCall
Выполнять → Execute
ВыполнятьМодульноеТестирование → RunUnitTests
ВыраженияСсылок → ReferenceExpressions
Глобальный → Global
Группы → Groups
Данные → Data
ДанныеДвиженийОбъекта → ObjectMovementsData
ДанныеРеестра → RegistryData
Дата → Date
ДатаСтарта → StartDate
ДвиженияОбъекта → ObjectMovements
Длительность → Duration
Документ → Document
ДополнительныеДанные → AdditionalData
ДополнительныеРеквизиты → AdditionalAttributes
ДополнительныеСвойства → AdditionalProperties
ДостиглиКонца → ReachedEnd
ДоступностьНаКлиенте → ClientAvailability
ДоступностьНаСервере → ServerAvailability
ДоступныеТестовыеМетоды → AvailableTestMethods
ДымовыеТесты → SmokeTests
ЕстьФильтрКонтекстов → HasContextFilter
ЕстьФильтрМодулей → HasModuleFilter
ЕстьФильтрНаборов → HasSetFilter
ЕстьФильтрРасширений → HasExtensionFilter
ЕстьФильтрТегов → HasTagFilter
ЕстьФильтрТестов → HasTestFilter
Женский → Female
Зависимости → Dependencies
ЗагрузкаТестов → TestLoading
Задача → Task
ЗаменяемыеЗначения → ReplacementValues
Замеры → Measurements
ЗаписьВКаталог → WriteToDirectory
Заполнено → Filled
ЗарегистрированныеСценарииМодуля → RegisteredModuleScenarios
ЗащитаОтОпасныхДействий → DangerousActionsProtection
Значение → Value
ЗначениеПоУмолчанию → DefaultValue
ЗначенияПараметров → ParameterValues
ИгнорироватьКодИнициализацииПоТипам → IgnoreInitializationCodeByTypes
Ид → Id
Идентификатор → Identifier
ИзВыборки → FromSelection
ИзТекстовогоДокумента → FromTextDocument
ИзФайла → FromFile
ИзЧтенияТекста → FromTextReading
ИзмененРеестр → RegisterChanged
ИмеетДлину → HasLength
ИмеетСвойство → HasProperty
ИмеетТип → HasType
ИменаПеременных → VariableNames
Имя → Name
ИмяКоллекции → CollectionName
ИмяМетода → MethodName
ИмяПеременной → VariableName
ИмяРеквизита → AttributeName
ИмяСвойства → PropertyName
ИмяСобытия → EventName
ИмяТаблицы → TableName
ИмяФайла → FileName
ИмяФайлаПоУмолчанию → DefaultFileName
Индекс → Index
ИндексСледующегоОбработчика → NextHandlerIndex
ИндексСтроки → RowIndex
Инициализация → Initialization
ИнлайнМакетыДвижений → InlineMovementTemplates
ИнформационнаяСреда → Environment
Исключения → Exceptions
Исполнение → Execution
Использовать → Use
ИспользоватьМакетыРегистровДвижений → UseRegisterMovementTemplates
ИспользоватьМакетыТабличныхЧастей → UseTabularSectionTemplates
ИспользоватьНастройкуПостоянныеДанные → UseConstantDataSetting
ИспользоватьПоиск → UseSearch
История → History
Клиент → Client
КлиентОбычноеПриложение → ClientOrdinaryApplication
КлиентУправляемоеПриложение → ClientManagedApplication
Ключ → Key
Ключ1 → Key1
Ключ2 → Key2
КлючТипаЗначения → ValueTypeKey
КодЗаполненияДвижений → MovementFillingCode
КодИнициализации → InitializationCode
КодИнициализацииПоТипам → InitializationCodeByTypes
КодМодуляМенеджераОбработки → DataProcessorManagerModuleCode
КодТестовогоМодуля → TestModuleCode
КоличествоВыполненныхТестов → ExecutedTestCount
КоличествоИтераций → IterationCount
КоличествоСтрок → RowCount
Компоненты → Components
Конструктор → Constructor
КонтекстВызова → CallContext
Конфигурация → Configuration
КопияДанныхТЧ → TabularSectionDataCopy
Критический → Critical
КэшЗначений → ValueCache
Лог → Log
Локализация → Localization
Любой → Any
МакетыЭталонов → ReferenceTemplates
МаксимальноеЦелоеЧисло → MaxInteger
МеждуВключаяГраницы → BetweenInclusive
МеждуВключаяНачалоГраницы → BetweenIncludingStart
МеждуВключаяОкончаниеГраницы → BetweenIncludingEnd
МеждуИсключаяГраницы → BetweenExclusive
Менеджер → Manager
Меньше → LessThan
МеньшеРавно → LessOrEqual
Метаданные → Metadata
Метод → Method
МетодРеализации → ImplementationMethod
Модуль → Module
МодульОтчета → ReportModule
Мужской → Male
Набор → Set
НаборТестов → TestSet
НаборыРеквизитов → AttributeSets
НаборыТестов → TestSets
Наименование → Caption
НакопленныеЗаписи → AccumulatedRecords
НастройкиВыполнения → ExecutionSettings
НастройкиГенерации → GenerationSettings
НеЗаполнено → NotFilled
НеИмеетДлину → DoesNotHaveLength
НеИмеетСвойство → DoesNotHaveProperty
НеИмеетТип → DoesNotHaveType
НеРавно → NotEqual
НеРеализован → NotImplemented
НеСодержит → DoesNotContain
НеСодержитСтрокуПоШаблону → DoesNotContainStringByPattern
Незначительный → Minor
Неизвестно → Unknown
Номер → Number
НомерВНаборе → NumberInSet
НомерСтроки → RowNumber
НормализованныйПутьКСвойству → NormalizedPropertyPath
Нормальный → Normal
Область → Region
ОбменДаннымиЗагрузкаПриСозданииДанных → DataExchangeLoadOnCreation
Обработано → Processed
ОбработкаНаСервере → ServerProcessing
ОбработкаОтчет → ReportDataProcessor
Обработчик → Handler
Обучение → Learning
ОбщееКоличествоТестов → TotalTestCount
ОбъектПроверки → CheckedObject
Объекты → Objects
ОбычноеПриложение → OrdinaryApplication
Обязательный → Required
ОжидаемоеЗначение → ExpectedValue
Ожидание → Pending
ОкончаниеИнтервала → IntervalEnd
ОперационнаяСистема → OperatingSystem
ОперационнаяСистемаКлиент → ClientOperatingSystem
ОперационнаяСистемаСервер → ServerOperatingSystem
Описание → Description
ОписаниеHTML → HTMLDescription
ОписаниеКолонок → ColumnDescriptions
ОписаниеОбъектаМетаданных → MetadataObjectDescription
ОписаниеПроверки → CheckDescription
ОписаниеТипа → TypeDescription
ОригинальныйОбработчик → OriginalHandler
Осталось → Remaining
ОтложенныйЗапускТестов → DeferredTestRun
ОтфильтрованныеМодули → FilteredModules
Ошибка → Error
ОшибкаУтверждения → AssertionError
Ошибки → Errors
Пакет → Package
Параметры → Parameters
ПараметрыЗаписи → RecordParameters
ПараметрыЗапуска → LaunchParameters
ПараметрыИсполнения → ExecutionParameters
ПараметрыМетода → MethodParameters
ПараметрыОбучения → LearningParameters
ПараметрыПроверки → VerificationParameters
ПараметрыСоздания → CreationParameters
ПараметрыСозданияОбъектов → ObjectCreationParameters
Перед → Before
Перехват → Interception
ПланВидовХарактеристик → ChartOfCharacteristicTypes
ПоПредставлению → ByPresentation
ПоТипу → ByType
ПоТипуИПредставлению → ByTypeAndPresentation
ПодготовленныеДанные → PreparedData
ПодключатьВнешниеКомпоненты → ConnectExternalComponents
ПодключенныеКомпоненты → ConnectedComponents
ПодходитПодФильтрТегов → MatchesTagFilter
ПодчиненныйНабор → SubordinateSet
Поиск → Search
Поле → Field
ПолноеИмя → FullName
ПолноеИмяМетода → FullMethodName
ПолныйПуть → FullPath
Поля → Fields
Порядок → Order
После → After
ПостоянныеДанные → ConstantData
Поток → Stream
Пояснения → Explanations
Предикат → Predicate
Предикаты → Predicates
Предопределенные → Predefined
Представление → Presentation
ПредставлениеПроверяемогоЗначения → CheckedValuePresentation
ПрефиксОшибки → ErrorPrefix
Приоритет → Priority
Проверка → Verification
ПрогонТестов → TestRun
Продолжительность → Elapsed
ПропускатьПустыеЗначения → SkipEmptyValues
Пропустить → Skip
Пропущен → Skipped
Пропущено → SkippedCount
ПутьКФайлуПроекта → ProjectFilePath
РабочийКаталог → WorkingDirectory
Равно → Equal
Разделитель → Separator
РазделительОглавления → ContentsSeparator
РазмерБлокаОглавления → ContentsBlockSize
РазмерБлокаСодержимого → ContentBlockSize
РазмерЗаголовкаБлока → BlockHeaderSize
РазмерЗаголовкаКонтейнера → ContainerHeaderSize
РазмерОтступа → IndentSize
РазмерПоляАдресации → AddressFieldSize
РазрешениеЗависимостей → DependencyResolution
Расширение → Extension
Расширения → Extensions
Реверс → Reverse
Регистр → Case
Режим → Mode
Результат → Result
РезультатВыполнения → ExecutionResult
Реквизиты → Attributes
РодительскийНабор → ParentSet
СамостоятельнаяЗаписьОтчета → StandaloneReportRecording
СвойстваAllure → AllureProperties
СвойстваОтчета → ReportProperties
Сервер → Server
Серьезность → Severity
СимволОтступа → IndentSymbol
Сломан → Broken
Сломано → BrokenCount
Смещение → Offset
Содержит → Contains
СодержитСтрокуПоШаблону → ContainsStringByPattern
Создание → Creation
Сообщение → MessageText
Сообщения → Messages
Составное → Composite
Состояние → State
СохраняемыйКонтекст → SavedContext
СохраняемыйКонтекстКлиент → SavedClientContext
СохраняемыйКонтекстСервер → SavedServerContext
Справочник → Catalog
Ссылочный → Reference
Стандартный → Standard
Статистика → Statistics
Статус → Status
Строка → StringValue
Строки → Rows
СчетчикЗацикливания → LoopCounter
СчетчикОшибок → ErrorCounter
Таблица → Table
ТабличныеЧасти → TabularSections
Теги → Tags
Текст → Text
ТекстИсключения → ExceptionText
ТекстПроверяемоеЗначение → CheckedValueText
ТекстовыйДокумент → TextDocument
ТекущаяИтерация → CurrentIteration
ТекущаяТабличнаяЧасть → CurrentTabularSection
ТекущийМодуль → CurrentModule
ТекущийОтступ → CurrentIndent
Тело → Body
Тест → Test
Тестирование → Testing
ТестовыеМодули → TestModules
ТестовыеМодулиЗагружены → TestModulesLoaded
ТестовыйДвижок → TestEngine
Тесты → Tests
Тип → Type
ТипЗначения → ValueType
ТипОбъекта → ObjectType
ТипыПерехватываемыхОбъектов → InterceptedObjectTypes
ТолстыйКлиент → ThickClient
Тривиальный → Trivial
УдалениеТестовыхДанных → TestDataDeletion
УникальныйИдентификаторСсылки → RefUUID
Упало → Failed
УпорядоченныеСсылки → OrderedRefs
Уровень → Level
УровеньЛога → LogLevel
Условия → Conditions
Успешно → Success
УстановитьНовыйКод → SetNewCode
Установлено → IsSet
ФайлЛога → LogFile
ФайлЛогаДоступенНаСервере → LogFileAvailableOnServer
ФайловаяБаза → FileInfobase
ФильтрВыбораФайла → FileDialogFilter
ФинальныйОбработчик → FinalHandler
Формат → Format
ФорматИменованияПеременных → VariableNamingFormat
Форматы → Formats
ФормированиеОтчета → ReportGeneration
Функциональность → Functionality
Цепочка → Chain
Чтение → Reading
Эпик → Epic
ЭтоГруппа → IsFolder
ЭтоДата → IsDate
ЭтоДокумент → IsDocument
ЭтоКлюч → IsKey
ЭтоКонтейнер → IsContainer
ЭтоОсновнаяЦепочкаИсполнения → IsMainExecutionChain
ЭтоПеречисление → IsEnum
ЭтоПримитивныйТип → IsPrimitiveType
ЭтоСистемноеПеречисление → IsSystemEnum
ЭтоЧисло → IsNumber
