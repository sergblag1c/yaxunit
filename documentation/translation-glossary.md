# Translation glossary (RU → EN)

Working glossary for the full localization of YAxUnit. One Russian identifier maps to
exactly one English identifier (no two-to-one collisions). Whole-token replacement only
(never inside string literals or comments).

Status: **draft — pending review**. Names marked `(?)` are judgement calls.

## Conventions

- Prefix `ЮТ` → `YAx`.
- `Служебный` → `Internal`, `Клиент` → `Client`, `Сервер` → `Server`,
  `КлиентСервер` → `ClientServer`, `ВызовСервера` → `ServerCall`,
  `Глобальный` → `Global`, `ПовтИсп` → `Cached`, `Переопределяемый` → `Overridable`.
- `ЮТест` → `YAxUnit`, `Мокито` → `Mockito`, `Утверждения` → `Assertions`,
  `ТестовыеДанные` → `TestData`, `Тесты` → `Tests`, `Подражатель` → `Faker` (?).

## BSL keywords

| RU | EN | RU | EN |
|---|---|---|---|
| Процедура | Procedure | КонецПроцедуры | EndProcedure |
| Функция | Function | КонецФункции | EndFunction |
| Перем | Var | Экспорт | Export |
| Знач | Val | Возврат | Return |
| Если | If | Тогда | Then |
| ИначеЕсли | ElsIf | Иначе | Else |
| КонецЕсли | EndIf | Для | For |
| Каждого | Each | Из | In |
| По | To | Цикл | Do |
| КонецЦикла | EndDo | Пока | While |
| Попытка | Try | Исключение | Except |
| КонецПопытки | EndTry | ВызватьИсключение | Raise |
| Прервать | Break | Продолжить | Continue |
| Перейти | Goto | Новый | New |
| И | And | Или | Or |
| Не | Not | Истина | True |
| Ложь | False | Неопределено | Undefined |
| ДобавитьОбработчик | AddHandler | УдалитьОбработчик | RemoveHandler |
| Асинх | Async | Ждать | Await |

Preprocessor: `#Если`→`#If`, `#ИначеЕсли`→`#ElsIf`, `#Иначе`→`#Else`,
`#КонецЕсли`→`#EndIf`, `#Область`→`#Region`, `#КонецОбласти`→`#EndRegion`,
`#Использовать`→`#Use`.

## Subsystems

| RU | EN |
|---|---|
| ЮТПубличный | YAxPublic |
| ЮТДвижок | YAxEngine |
| ЮТДвижок.ЮТУтверждения | YAxAssertions |
| ЮТДвижок.ЮТТестовыеДанные | YAxTestData |
| ЮТДвижок.ЮТТестовыеДанные.ЮТПодражатель | YAxFaker (?) |
| ЮТДвижок.ЮТСервис | YAxService |
| ЮТДвижок.ЮТКонтекст | YAxContext |
| ЮТДвижок.ЮТМокирование | YAxMocking |
| ЮТДвижок.ЮТИсполнитель | YAxRunner |
| ЮТДвижок.ПоддержкаДымовыхТестов | SmokeTestSupport |
| ЮТКодогенерация | YAxCodeGeneration |
| ЮТКодогенерация.ГенерацияКода | CodeGeneration |
| ЮТПодключаемыеМодули | YAxPlugins |
| ЮТПодключаемыеМодули.ФормированиеОтчета | ReportGeneration |
| ЮТПодключаемыеМодули.ТестовыеДанные | TestData |
| ЮТПодключаемыеМодули.ОбработчикиСобытий | EventHandlers |
| ЮТПодключаемыеМодули.ОбработчикиСобытий.ИсполнениеТестов | TestExecution |
| ЮТПодключаемыеМодули.ОбработчикиСобытий.Инициализация | Initialization |
| ЮТПодключаемыеМодули.ОбработчикиСобытий.ЗагрузкаТестов | TestLoading |
| ЮТПодключаемыеМодули.ДымовыеТесты | SmokeTests |

## Common modules

| RU | EN |
|---|---|
| Мокито | Mockito |
| МокитоОбучение | MockitoLearning |
| МокитоПерехват | MockitoInterception |
| МокитоПроверки | MockitoVerifications |
| МокитоСлужебный | MockitoInternal |
| ЮТАлюр | YAxAllure |
| ЮТАсинхроннаяОбработкаСлужебныйКлиент | YAxAsyncProcessingInternalClient |
| ЮТВнешниеОбработкиСлужебныйСервер | YAxExternalDataProcessorsInternalServer |
| ЮТВнешнийЗапускТестовСлужебныйКлиент | YAxExternalTestRunInternalClient |
| ЮТГенераторКода | YAxCodeGenerator |
| ЮТГенераторКодаСлужебныйСервер | YAxCodeGeneratorInternalServer |
| ЮТДымовыеТесты | YAxSmokeTests |
| ЮТДымовыеТестыСлужебныйКлиентСервер | YAxSmokeTestsInternalClientServer |
| ЮТест | YAxUnit |
| ЮТЗависимости | YAxDependencies |
| ЮТЗависимостиСлужебный | YAxDependenciesInternal |
| ЮТЗависимостиСлужебныйВызовСервера | YAxDependenciesInternalServerCall |
| ЮТЗависимостиСлужебныйКлиент | YAxDependenciesInternalClient |
| ЮТЗапросы | YAxQueries |
| ЮТЗапросыСлужебныйВызовСервера | YAxQueriesInternalServerCall |
| ЮТЗапросыСлужебныйКлиентСервер | YAxQueriesInternalClientServer |
| ЮТЗапросыСлужебныйСервер | YAxQueriesInternalServer |
| ЮТИсключения | YAxExceptions |
| ЮТИсполнительСлужебныйВызовСервера | YAxRunnerInternalServerCall |
| ЮТИсполнительСлужебныйГлобальный | YAxRunnerInternalGlobal |
| ЮТИсполнительСлужебныйКлиент | YAxRunnerInternalClient |
| ЮТИсполнительСлужебныйКлиентСервер | YAxRunnerInternalClientServer |
| ЮТИсполнительСлужебныйСервер | YAxRunnerInternalServer |
| ЮТКоллекции | YAxCollections |
| ЮТКомпоненты | YAxComponents |
| ЮТКомпонентыСлужебныйВызовСервера | YAxComponentsInternalServerCall |
| ЮТКомпонентыСлужебныйКлиент | YAxComponentsInternalClient |
| ЮТКонструкторВариантов | YAxVariantBuilder |
| ЮТКонструкторТестовыхДанныхСлужебный | YAxTestDataBuilderInternal |
| ЮТКонтекст | YAxContext |
| ЮТКонтекстИсполненияСлужебныйКлиентСервер | YAxExecutionContextInternalClientServer |
| ЮТКонтекстСлужебный | YAxContextInternal |
| ЮТКонтекстСлужебныйВызовСервера | YAxContextInternalServerCall |
| ЮТКонтекстСлужебныйКлиент | YAxContextInternalClient |
| ЮТКонтекстТеста | YAxTestContext |
| ЮТЛогирование | YAxLogging |
| ЮТЛогированиеСлужебный | YAxLoggingInternal |
| ЮТЛогированиеСлужебныйВызовСервера | YAxLoggingInternalServerCall |
| ЮТЛогИсполненияТестаСлужебный | YAxTestExecutionLogInternal |
| ЮТМетаданные | YAxMetadata |
| ЮТМетаданныеСлужебныйВызовСервера | YAxMetadataInternalServerCall |
| ЮТМетаданныеСлужебныйКлиентСервер | YAxMetadataInternalClientServer |
| ЮТМетаданныеСлужебныйПовтИсп | YAxMetadataInternalCached |
| ЮТМетоды | YAxMethods |
| ЮТМетодыСлужебный | YAxMethodsInternal |
| ЮТМетодыСлужебныйВызовСервера | YAxMethodsInternalServerCall |
| ЮТНастройкиВыполнения | YAxExecutionSettings |
| ЮТОбщий | YAxCommon |
| ЮТОбщийСлужебный | YAxCommonInternal |
| ЮТОбщийСлужебныйВызовСервера | YAxCommonInternalServerCall |
| ЮТОкружение | YAxEnvironment |
| ЮТОкружениеСлужебныйКлиентСервер | YAxEnvironmentInternalClientServer |
| ЮТОтчетAllureСлужебныйКлиент | YAxReportAllureInternalClient |
| ЮТОтчетCTRFСлужебныйКлиент | YAxReportCTRFInternalClient |
| ЮТОтчетJSONСлужебныйКлиент | YAxReportJSONInternalClient |
| ЮТОтчетJUnitСлужебныйКлиент | YAxReportJUnitInternalClient |
| ЮТОтчетСлужебный | YAxReportInternal |
| ЮТОтчетСлужебныйКлиентСервер | YAxReportInternalClientServer |
| ЮТПараметрыЗапускаСлужебный | YAxLaunchParametersInternal |
| ЮТПодключаемыеМодулиСлужебный | YAxPluginsInternal |
| ЮТПодключаемыеМодулиСлужебныйВызовСервера | YAxPluginsInternalServerCall |
| ЮТПодражатель | YAxFaker (?) |
| ЮТПодражатель_Банки | YAxFaker_Banks |
| ЮТПодражатель_Коммерция | YAxFaker_Commerce |
| ЮТПодражатель_Компании | YAxFaker_Companies |
| ЮТПодражатель_Локация | YAxFaker_Location |
| ЮТПодражатель_Люди | YAxFaker_People |
| ЮТПодражательСлужебный | YAxFakerInternal |
| ЮТПодражательСлужебныйВызовСервера | YAxFakerInternalServerCall |
| ЮТПодражательСлужебныйПовтИсп | YAxFakerInternalCached |
| ЮТПользовательскийИнтерфейсСлужебныйКлиент | YAxUserInterfaceInternalClient |
| ЮТПредикаты | YAxPredicates |
| ЮТПредикатыСлужебныйКлиентСервер | YAxPredicatesInternalClientServer |
| ЮТПреобразованияСлужебный | YAxConversionsInternal |
| ЮТПроверкиСлужебный | YAxChecksInternal |
| ЮТРаботаСТекстом | YAxTextUtils |
| ЮТРазрешениеЗависимостейСлужебныйВызовСервера | YAxDependencyResolutionInternalServerCall |
| ЮТРазрешениеЗависимостейСлужебныйКлиент | YAxDependencyResolutionInternalClient |
| ЮТРеактивныйКлиент | YAxReactiveClient |
| ЮТРеактивныйСервер | YAxReactiveServer |
| ЮТРегистрацияОшибок | YAxErrorRegistration |
| ЮТРегистрацияОшибокСлужебный | YAxErrorRegistrationInternal |
| ЮТСлужебныйПовторногоИспользования | YAxInternalReusable |
| ЮТСобытияСлужебный | YAxEventsInternal |
| ЮТСообщенияСлужебный | YAxMessagesInternal |
| ЮТСостояниеИсполненияТестовСлужебный | YAxTestExecutionStateInternal |
| ЮТСравнениеСлужебныйВызовСервера | YAxComparisonInternalServerCall |
| ЮТСравнениеСлужебныйКлиентСервер | YAxComparisonInternalClientServer |
| ЮТСравнениеСлужебныйСервер | YAxComparisonInternalServer |
| ЮТСтроки | YAxStrings |
| ЮТТестовыеДанные | YAxTestData |
| ЮТТестовыеДанныеПереопределяемый | YAxTestDataOverridable |
| ЮТТестовыеДанныеСлужебный | YAxTestDataInternal |
| ЮТТестовыеДанныеСлужебныйВызовСервера | YAxTestDataInternalServerCall |
| ЮТТестовыеДанныеСлужебныйСервер | YAxTestDataInternalServer |
| ЮТТесты | YAxTests |
| ЮТТестыСлужебный | YAxTestsInternal |
| ЮТТипыДанныхСлужебный | YAxDataTypesInternal |
| ЮТУтверждения | YAxAssertions |
| ЮТУтвержденияИБ | YAxAssertionsInfobase |
| ЮТФабрика | YAxFactory |
| ЮТФабрикаСлужебный | YAxFactoryInternal |
| ЮТФайлы | YAxFiles |
| ЮТФильтрацияСлужебный | YAxFilteringInternal |
| ЮТЧитательСлужебный | YAxReaderInternal |
| ЮТЧитательСлужебныйВызовСервера | YAxReaderInternalServerCall |
| ЮТЧитательСлужебныйКлиент | YAxReaderInternalClient |

## Data processors

| RU | EN |
|---|---|
| ЮТHTTPServiceRequest | YAxHTTPServiceRequest |
| ЮТHTTPОтвет | YAxHTTPResponse |
| ЮТHTTPСервисЗапрос | YAxHTTPRequest (?) |
| ЮТHTTPСоединение | YAxHTTPConnection |
| ЮТRecordSet | YAxRecordSet |
| ЮТГенераторКода | YAxCodeGenerator |
| ЮТГенераторКодаТестовыхДанных | YAxTestDataCodeGenerator |
| ЮТКонструкторДвижений | YAxMovementBuilder |
| ЮТКонструкторОбъектаXDTO | YAxXDTOObjectBuilder |
| ЮТКонструкторТекста | YAxTextBuilder |
| ЮТКонструкторТестовыхДанных | YAxTestDataBuilder |
| ЮТПомощникДляСозданияТестовыхДанных | YAxTestDataCreationAssistant |
| ЮТРедакторМакетаСТестовымиДанными | YAxTestDataTemplateEditor |
| ЮТРедакторОбработки | YAxDataProcessorEditor |
| ЮТРедакторТестов | YAxTestEditor |
| ЮТСообщениеСервисаИнтеграции | YAxIntegrationServiceMessage |
| ЮТЮнитТесты | YAxUnitTests |

## Identifiers (per module)

Names of procedures/functions, one-to-one. External calls are always qualified
(`YAxStrings.OldName`), so cross-module renames are applied as qualified replacements.

### YAxStrings

| RU | EN |
|---|---|
| ДобавитьСтроку | AppendString |
| РазделитьСтроку | SplitString |
| СтрокаСимволов | StringOfChars |
| ДополнитьСправа | PadRight |
| РусскиеБуквы | RussianLetters |
| АнглийскиеБуквы | EnglishLetters |
| Цифры | Digits |
| СравнитьВерсии | CompareVersions |
| ВерсияБольше | IsVersionGreater |
| ЭтоУникальныйИдентификаторСтрокой | IsUuidString |
| УникальныеСтроки | UniqueStrings |
| ЭтоВалидноеИмяПеременной | IsValidVariableName |
| ЛокализованноеСообщениеПлатформы | LocalizedPlatformMessage |
| ЭтоЧисловаяСтрока | IsNumericString |
| СоответствуетШаблону | MatchesPattern |

### YAxExceptions

| RU | EN |
|---|---|
| НекорректныеПараметрыМетода | IncorrectMethodParameters |
| НеподдерживаемыйПараметрМетода | UnsupportedMethodParameter |
| МетодНеДоступен | MethodNotAvailable |

### YAxCollections

| RU | EN |
|---|---|
| ЗначениеСтруктуры | StructureValue |
| ЗначениеСоответствия | MapValue |
| ДополнитьСтруктуру | AppendStructure |
| ДополнитьМассив | AppendArray |
| ОбъединитьМассивы | MergeArrays |
| СкопироватьРекурсивно | CopyRecursive |
| СкопироватьСтруктуру | CopyStructure |
| СкопироватьСоответствие | CopyMap |
| СкопироватьМассив | CopyArray |
| СкопироватьСписокЗначений | CopyValueList |
| ВыгрузитьЗначения | UnloadValues |
| ПересечениеМассивов | ArrayIntersection |
| ЗначениеВМассиве | ValueToArray |
| ВСоответствие | ToMap |
| ВСтруктуру | ToStructure |
| ПредставлениеМассива | ArrayPresentation |
| МассивВСтруктуру | ArrayToStructure |
| ОбратныйПорядок | ReverseOrder |
| МассивСтруктурИзТаблицы | ArrayOfStructuresFromTable |
| МассивСтруктурВТаблицу | ArrayOfStructuresToTable |
| ПредставлениеТаблицы | TablePresentation |
| СтрокаТаблицыЗначенийВСтруктуру | ValueTableRowToStructure |

### YAxDataTypesInternal

| RU | EN |
|---|---|
| ПредставлениеТипа | TypePresentation |
| ИдентификаторТипа | TypeId |
| ТипПоИдентификатору | TypeById |
| ЭтоСсылочныйТип | IsRefType |
| СодержитСсылочныйТип | ContainsRefType |
| ЭтоМенеджер | IsManager |
| ЭтоМенеджерЗаписи | IsRecordManager |
| ЭтоТипОбъекта | IsObjectType |
| ЭтоТипНабораЗаписей | IsRecordSetType |
| ЭтоТипОбъектаОбработкиОтчета | IsDataProcessorOrReportObjectType |
| ЭтоТипМенеджера | IsManagerType |
| ТипОбъектаСсылки | RefObjectType |
| ЭтоТипПеречисления | IsEnumType |
| ОписаниеТиповЛюбаяСсылка | AnyRefTypeDescription |
| ЭтоСистемноеПеречисление | IsSystemEnum |
| ТипыСистемныхПеречислений | SystemEnumTypes |
| ИмяСистемногоПеречисления | SystemEnumName |
| ЭтоКоллекцияПримитивныхТипов | IsPrimitiveTypesCollection |
| ЭтоПримитивныйТип | IsPrimitiveType |
| ЭтоСтруктура | IsStructure |
| ЭтоМассив | IsArray |
| ЭтоСоответствие | IsMap |
| ЭтоКлючЗначение | IsKeyValue |
| НовыйТипСсылки | NewRefType |
| НовыйТипМенеджера | NewManagerType |
| НовыйТипОбъекта | NewObjectType |
| НовыйТипНабораЗаписей | NewRecordSetType |
| НовыйТип | NewType |

### YAxCommon

| RU | EN |
|---|---|
| ЗначениеСвойства | PropertyValue |
| ДобавитьКДате | AddToDate |
| ПараметрыЗаписи | WriteParameters |
| Инкремент | Increment |
| ЧислоВСтроку | NumberToString |
| ПредставлениеПродолжительности | DurationPresentation |
| ПредставлениеУниверсальнойДаты | UniversalDatePresentation |
| ДанныеТекстовогоФайла | TextFileData |
| ЗначениеИзJSON | ValueFromJSON |
| ПеременнаяСодержитСвойство | VariableContainsProperty |
| СвойствоПеременной | VariableProperty |
| СообщитьПользователю | MessageToUser |
| СтрокаJSON | JSONString |
| ПредставлениеЗначения | ValuePresentation |
| УстановленБезопасныйРежим | SafeModeEnabled |
| МестноеВремяПоВременнойМетке | LocalTimeByTimestamp |
| ПродолжительностьВСекундах | DurationInSeconds |
| Модуль | Module |
| Менеджер | Manager |
| ТипСтруктуры | StructureType |
| ЭтаСтруктураИмеетТип | ThisStructureHasType |
| УказатьТипСтруктуры | SetStructureType |
| Пауза | Sleep |
| ВывестиВКонсоль | ConsoleOutput |
| Макет | Template |
| ЧастиПути | PathParts |
| РазложитьСтрокуВМассивПодстрок (deprecated) | SplitStringToArray |
| СформироватьСтрокуСимволов (deprecated) | BuildCharString |
| ОбъединитьВСтруктуру (deprecated) | MergeToStructure |
| МетодМодуляСуществует (deprecated) | ModuleMethodExists |
| МетодОбъектаСуществует (deprecated) | ObjectMethodExists |
| ВыполнитьМетод (deprecated) | ExecuteMethod |
| ВычислитьБезопасно (deprecated) | EvaluateSafely |

Deprecated wrappers duplicating another module's API reuse that module's English name
(`AppendString`, `StructureValue`, `CopyRecursive`, `CopyStructure`, `CopyMap`, `CopyArray`,
`CopyValueList`, `UnloadValues`, `ArrayIntersection`, `ValueToArray`, `AppendArray`, `ToMap`,
`ToStructure`, `TypePresentation`, `AnyRefTypeDescription`).

### YAxInternalReusable

| RU | EN |
|---|---|
| АдресСерверногоКонтекста | ServerContextAddress |
| МетодМодуляСуществует | ModuleMethodExists |
| ПараметрыТиповОшибок | ErrorTypeParameters |
| ОписаниеТиповЛюбаяСсылка | AnyRefTypeDescription |
| ПодключитьКомпоненту | ConnectComponent |
| СоздатьКомпоненту | CreateComponent |
| ПримитивныеТипы | PrimitiveTypes |
| МножителиИнтервалов | IntervalMultipliers |
| ВерсияПлатформы | PlatformVersion |
| ОбработчикиСобытий | EventHandlers |

`IntervalMultipliers` returns a structure keyed by English interval words only
(`second(s)`, `minute(s)`, `hour(s)`, `day(s)`, `week(s)`); the Russian keys and the
Russian alternatives in `YAxCommon.IsMonth`/`IsQuarter`/`IsYear` were removed.

### YAxContextInternalServerCall

| RU | EN |
|---|---|
| ИнициализироватьКонтекст | InitializeContext |
| ДанныеКонтекста | ContextData |
| УстановитьЗначениеКонтекста | SetContextValue |
| ВставитьЗначениеКонтекста | InsertContextValue |
| ЗначениеКонтекста | ContextValue |
| КлючНастроекКонтекста | ContextSettingsKey |
| АдресСерверногоКонтекста | ServerContextAddress |
| УдалитьКонтекст | DeleteContext |

The settings key literal `"ЮТ%1.Контекста"` became `"YAx%1.Context"`; the storage
value key `"АдресХранилища"` became `"StorageAddress"`.

### YAxComponents

| RU | EN |
|---|---|
| Пауза | Sleep |
| Консоль | Console |
| РегулярныеВыражения | RegularExpressions |
| СоздатьКомпоненту | CreateComponent |
| ПодключитьКомпоненту | ConnectComponent |
| ОписаниеКомпоненты | ComponentDescription |
| ОписаниеКомпонентыСервисногоЗначения | ServiceComponentDescription |
| ОписаниеКомпонентыРегулярныхВыражений | RegularExpressionComponentDescription |
| ОписаниеКомпонентыВебСокет | WebSocketComponentDescription |

The add-in description structure keys changed: `ИмяМакета` → `TemplateName`,
`ИмяКомпоненты` → `ComponentName`, `ИмяКласса` → `ClassName`. Consumers updated in
`YAxComponentsInternalClient`.

### YAxMethodsInternal

| RU | EN |
|---|---|
| ВызовУстаревшегоМетода | DeprecatedMethodCall |
| МетодМодуляСуществует | ModuleMethodExists |
| МетодОбъектаСуществует | ObjectMethodExists |
| ВыполнитьМетодОбъекта | ExecuteObjectMethod |
| ВыполнитьМетодОбъектаСПерехватомОшибки | ExecuteObjectMethodWithErrorHandling |
| ВыполнитьМетодКонфигурации | ExecuteConfigurationMethod |
| ВыполнитьМетодКонфигурацииСПерехватомОшибки | ExecuteConfigurationMethodWithErrorHandling |
| ВычислитьБезопасно | EvaluateSafely |
| ВызватьФункциюКонфигурации | CallConfigurationFunction |
| ВызватьФункциюКонфигурацииНаСервере | CallConfigurationFunctionOnServer |
| ВызватьФункциюОбъекта | CallObjectFunction |
| ВыполнитьВыражение | ExecuteExpression |
| СтрокаВызоваМетода | MethodCallString |
| ВыполнитьВыражениеСПерехватомОшибки | ExecuteExpressionWithErrorHandling |
| ВычислитьВыражение | EvaluateExpression |
| ВерсияЗапретаИспользованияУстаревших | DeprecatedUsageProhibitionVersion |
| СтрокаПараметровМетода | MethodParametersString |

Nested regions renamed to `MethodChecks` and `MethodCalls`.

### YAxFactoryInternal

| RU | EN |
|---|---|
| ТипыОшибок | ErrorTypes |
| ПараметрыТиповОшибок | ErrorTypeParameters |
| ОписаниеТестовогоМодуля | TestModuleDescription |
| ОписаниеТестовогоНабора | TestSetDescription |
| ОписаниеТеста | TestDescription |
| НовоеОписаниеИсполняемогоТестовогоМодуля | NewExecutableTestModuleDescription |
| НовоеОписаниеИсполняемогоНабораТестов | NewExecutableTestSetDescription |
| НовоеОписаниеИсполняемогоТеста | NewExecutableTestDescription |
| ОписаниеВозникшейОшибки | OccurredErrorDescription |
| ОписаниеОшибкиСравнения | ComparisonErrorDescription |
| ОписаниеОшибкиПропуска | SkipErrorDescription |
| ОписаниеСобытияИсполненияТестов | TestExecutionEventDescription |
| ОписаниеПроверяемогоЗначения | CheckedValueDescription |
| ОписаниеПроверки | CheckDescription |
| РезультатРазрешенияЗависимости | DependencyResolutionResult |
| НовыйКонтекстИсполнения | NewExecutionContext |
| ОписаниеРезультатаПроверки | CheckResultDescription |
| КонтекстыМодуля | ModuleContexts |
| КонтекстыПриложения | ApplicationContexts |
| КонтекстИсполнения | ExecutionContext |
| ПредставлениеТеста | TestPresentation |
| ПараметрыЗаполненияТаблицыЗначений | ValueTableFillParameters |
| ПараметрыГенератораОтчета | ReportGeneratorParameters |
| ОписаниеФорматаОтчета | ReportFormatDescription |
| СвойстваAllure | AllureProperties |
| БазовоеОписаниеРегистрируемогоОбъекта | BaseRegisteredObjectDescription |
| ЗаполнитьБазовоеОписаниеИсполняемогоОбъекта | FillBaseExecutableObjectDescription |

Regions: `Перечисления` → `Enums`, `СтруктурыДанных` → `DataStructures`,
`КонструкторыКонтекстов` → `ContextConstructors`, nested `Зависимости` → `Dependencies`.

**Structure keys are NOT translated yet** (decision: separate global pass at the end):
`Ключ`, `Представление`, `Статус`, `Имя`, `Теги`, `Тесты`, `Ошибки`, `Метаданные`,
`НаборыТестов`, `НастройкиВыполнения`, `Зависимости`, `КонтекстВызова`, `Параметры`,
`НомерВНаборе`, `Сообщение`, `Стек`, `ТипОшибки`, `Лог`, `ПроверяемоеЗначение`,
`ОжидаемоеЗначение`, `Модуль`, `Набор`, `Тест`, `Значение`, `ИмяСвойства`, `ОбъектПроверки`,
`ПрефиксОшибки`, `ОписаниеПроверки`, `Успешно`, `Ошибка`, `СохраняемыйКонтекст*`,
`ДоступностьНаКлиенте`, `ДоступностьНаСервере`, `Уровень`, `Сообщения`,
`СозданиеОбъектовМетаданных`, `Форматы`, `Идентификатор`, `ЗаписьВКаталог`,
`ФильтрВыбораФайла`, `ИмяФайлаПоУмолчанию`, `СамостоятельнаяЗаписьОтчета`,
`СвойстваОтчета`, `СвойстваAllure`, plus the error-type keys
(`ТестНеРеализован`, `ОшибкаСравнения`, `ОшибкаОбработкиСобытия`, `Утверждений`,
`Исполнения`, `ЧтенияТестов`, `МалоПараметров`, `МногоПараметров`,
`НекорректныйКонтекстИсполнения`, `Пропущен`) and the Allure property keys.

Doc-comment links to `YAxFactory.*` still use the Russian names of that module (it is not
translated yet); they must be updated when `YAxFactory` is done.

### Modules translated after the tables above

Kept compact (comma-separated) so the file stays readable. The code is the source of truth;
this list exists to keep the RU→EN mapping one-to-one.

- **YAxTestData**: `CreateItem`, `CreateDocument`, `CreateFolder`, `RandomNumber`,
  `RandomPositiveNumber`, `RandomNegativeNumber`, `RandomString`, `RandomIdentifier`,
  `RandomDate`, `RandomTime`, `RandomFutureDate`, `RandomPastDate`, `RandomDateAfter`,
  `RandomDateBefore`, `RandomIPAddress`, `RandomValueFromList`, `RandomBoolean`,
  `RandomEnumValue`, `RandomPredefinedValue`, `RandomPhoneNumber`, `UniqueString`, `NewFile`,
  `NewTempFileName`, `MarkdownTable`, `MarkdownStructure`, `ParameterVariants`, `ObjectBuilder`,
  `MovementsBuilder`, `XDTOObjectBuilder`, `Delete`, `MarkForDeletion`, `Faker`,
  `LoadFromTemplate`, `TemplateLoadParameters`, `LoadMovementsFromTemplate`,
  `LoadFromTemplateToTable`, `HTTPServiceRequest`, `HTTPConnection`, `HTTPResponse`,
  `ADORecordSet`, `SetBackgroundLock`, `SetAttributeValue`, `SetAttributeValues`, `Fake`,
  `IntegrationServiceMessage`, `RefByAttribute`, `RandomRef`, `Ref`; private `AddVariants`,
  `GeneratorMaximum`, `PadWithZeros`.
- **YAxTests**: `AddTestSuite`, `Tag`, `AddTest`, `AddClientTest`, `AddServerTest`,
  `ExecutionSetting`, `InTransaction`, `DeleteTestData`, `Before`, `After`, `WithParameters`,
  `WithClientParameters`, `WithServerParameters`, `Presentation`, `DependsOn`, `Configure`,
  `ReportProperty`, `ReportProperties`, `Call`.
- **YAxQueries**: `AttributeValues`, `AttributeValue`, `Record`, `RefByConditions`, `Records`,
  `RecordAttributeValues`, `RecordAttributeValue`, `TableContainsRecords`, `RecordCount`,
  `QueryResult`, `ResultIsEmpty`, `QueryDescription`, `DocumentMovements`, `RandomRecord`.
- **YAxMetadata**: `MetadataObjectDescription`, `AttributeTypes`, `NormalizedTableName`,
  `IsCatalog`, `IsDocument`, `IsChartOfCharacteristicTypes`, `IsChartOfAccounts`,
  `IsChartOfCalculationTypes`, `IsExchangePlan`, `IsBusinessProcess`, `IsTask`, `IsConstant`,
  `IsEnum`, `IsInformationRegister`, `IsAccountingRegister`, `IsRegister`,
  `SynchronousCallsAllowed`, `DocumentMovementRegisters`, `DocumentMovementRegisterDescription`,
  `EngineVersion`, `MetadataTypeDescription`, `MetadataObjectDescriptionStructure`,
  `AttributeDescription`, `MetadataTypes`; private `IsMetadataObjectOfExpectedType`.
- **YAxFiles**: `Exists`, `IsFolder`, `CombinePaths`, `DeleteTempFiles`, `CopyFolder`,
  `CreateFolderRecursively`, `CreateParentFolder`, `TextFileData`, `WriteTextToFile`;
  private `AttributeRetrievalHandler`, `GetFileAttribute`, `AppendPath`.
  Deviation: global `CopyFile` is not resolved by EDT, so `CopyFolder` copies via
  `New BinaryData(path).Write(target)` under `#If Not WebClient` and raises on the web client.
- **YAxDependencies**: `ProjectFiles`, `XDTOFactory`.
  Note: the two `МетодРеализации` strings are dispatched by name at run time and still point at
  the Russian method names of `YAxDependencyResolutionInternal*` (those modules are not
  translated yet) — update the strings together with them.
- **YAxExecutionSettings**: `InTransaction`, `DeleteTestData`, `Before`, `After`,
  `TestSettingValue`, `GlobalExecutionSettings`, `ProjectFolder`.
- **YAxLogging**: `Debug`, `Info`, `Warning`, `Error`, `Enabled`, `LogLevels`.
  Parameters renamed for platform collisions: `Сообщение` → `MessageText`,
  `Ошибка` → `ErrorDetails`.
- **YAxSmokeTests**: `UseSmokeTests`, `SmokeTestParameters`, `SmokeTestTypeParameters`,
  `ExcludeTest`, `BaseSettingItemDescription`, `RandomItem`; private `SelectionConditions`.

- **YAxSmokeTests**: `UseSmokeTests`, `SmokeTestParameters`, `SmokeTestTypeParameters`,
  `ExcludeTest`, `BaseSettingItemDescription`, `RandomItem`; private `SelectionConditions`.
  Calls into `YAxSmokeTestsInternalClientServer` keep its Russian method names until that module
  is translated.
- **YAxAllure**: `SeverityLevels`, `TestCaseId`, `Description`, `DescriptionHtml`, `Severity`,
  `Owner`, `Epic`, `Feature`, `Story`, `ParentSuite`, `Suite`, `SubSuite`, `Label`, `Package`;
  private `SetProperty`.
  Forced merge: the module already had English *deprecated wrappers* with exactly these names
  (`TestCaseId`, `Description`, `Severity`, … ) delegating to the Russian functions. Since the
  Russian functions take the English names, the 13 wrappers were dropped — one function per name.
  `SeverityLevels` keeps the Russian key aliases (deferred key pass) and therefore carries
  `@skip-check constructor-function-return-section`.
- **YAxVariantBuilder**: `Variants`, `Add`, `AddCombinations`, `GetVariants`;
  private `ContextKey`, `AddVariants`.
  `СписокВариантов` → `GetVariants` (not `VariantList`) because the private recursion needs
  `VariantList` as its array parameter name, and the local `Варианты` became `VariantData` to
  stop shadowing the `Variants` function.
- **MockitoVerifications**: `Verify`, `CallCount`, `Calls`, `Equal`, `Greater`, `Less`, `Filled`,
  `Empty`; private `VerificationParameters`, `SetVerificationParameters`, `CallStatistics`,
  `CheckedObjectDescription`, `PositionOnMethod`.
  The fluent assertions now chain into the already-English `YAxAssertions`:
  `.What` / `.HavingPresentation` / `.HasLength` / `.HasLengthGreaterThan` / `.HasLengthLessThan`
  / `.Filled` / `.NotFilled`. The stale `МокитоСлужебный` module reference became `MockitoInternal`.
- **Mockito**: `Train`, `Run`, `Verify`, `Reset`, `AnyParameter`, `NumericParameter`,
  `StringParameter`, `TypedParameter`, `ParameterArray`, `DefaultParameter`, `CallAnalysis`.
  `Обучение` → `Train` (a verb, matching "starts training"), `Прогон` → `Run`.
  `Тип` parameter → `ParameterType` (a parameter named `Type` would shadow the `Type()` function).
  `Тип("Число")` → `Type("Number")`, `Тип("Строка")` → `Type("String")`.
- **MockitoLearning**: `Train`, `Observe`, `When`, `ThenReturn`, `ThenThrow`, `Skip`,
  `CallOriginalMethod`, `Run`; private `RegisterExpressionInterception`,
  `MethodInterceptionParametersDescription`, `ConditionalReactionDescription`,
  `NewConditionalReactionDescription`, `TrainedObject`, `TrainingParameters`,
  `SetTrainingParameters`, `RegisterReaction`.
  `Вернуть` → `ThenReturn` (not `Return` — reserved word); the rest follows classic Mockito naming.

- **MockitoInternal**: `Enabled`, `SetMode`, `Settings`, `ResetParameters`, `OperatingModes`,
  `ReactionActionTypes`, `CallAnalysis`, `MethodCallStructure`, `IsMethodCallStructure`,
  `ParameterConditionTypes`, `ParameterMaskDescription`, `IsParameterMask`, `CheckParameter`,
  `ConditionsFromParameters`, `InterceptionParameters`, `ObjectInterceptionSettings`,
  `InterceptionData`, `AddObjectCallInterceptionSetting`,
  `ObjectInterceptionParametersDescription`, `CallStatistics`, `ClearStatistics`;
  private `InterceptMethodCall`, `FindReaction`, `CheckReaction`, `InitializeSettings`,
  `NewSettings`, `ClearSettings`, `SettingsKey`, `ClearInternalParameters`,
  `RegisterMethodCall`, `CallStatisticsByRef`, `CallStatisticsByManager`.
  Event handlers `ПередКаждымТестом` / `ПослеКаждогоТеста` stay Russian — they are dispatched by
  a string literal from `YAxEventsInternal` and are renamed together with it (step 2.3.3).
  `InterceptionData` returns `Undefined` in its early branches, so its doc `Returns` is
  `Arbitrary` rather than a type link (otherwise SU13).
- **MockitoInterception**: `CallAnalysis` (was `АнализВызова`).

The whole Mockito group is translated. Two stale module references were repaired on the way:
`МокитоСлужебный` → `MockitoInternal` (in `MockitoVerifications` and `MockitoInterception`) — the
old name had not existed on disk since Phase 1, so both were broken at run time.

- **YAxFaker group** (9 modules: `YAxFaker`, `YAxFakerInternal`, `YAxFakerInternalCached`,
  `YAxFakerInternalServerCall`, `YAxFaker_People`, `YAxFaker_Location`, `YAxFaker_Companies`,
  `YAxFaker_Banks`, `YAxFaker_Commerce`):
  - `YAxFaker`: `Locale`, `SetLocale`, `People`, `Companies`, `Banks`.
  - `YAxFakerInternal`: `Locale`, `Dictionary`, `RandomValueFromDictionary`, `Context`;
    private `ContextKey`, `NewContext`; `ИнициализацияКонтекста` kept Russian (string dispatch).
  - `YAxFakerInternalCached`: `Dictionary`; private `DictionaryCodifier`.
  - `YAxFakerInternalServerCall`: `DictionaryData`.
  - `YAxFaker_People`: `Name`, `LastName`, `MiddleName`, `FullName`, `INN`, `SNILS`, `PersonSex`;
    private `ImplementationName`, `FemaleFirstNamesDictionary`, `FemaleLastNamesDictionary`,
    `FemaleMiddleNamesDictionary`, `MaleFirstNamesDictionary`, `MaleLastNamesDictionary`,
    `MaleMiddleNamesDictionary`, `DeterminePersonSexFromParameter`, `ZeroPad`.
  - `YAxFaker_Location`: `City`, `Street`, `Country`, `Region`, `PostalCode`; private
    `CitiesDictionary`, `StreetsDictionary`, `CountriesDictionary`, `RegionsDictionary`.
  - `YAxFaker_Companies`: `CompanyName`, `INN`, `KPP`; private `CompanyNamesDictionary`,
    `CompanyNamePrefixesDictionary`, `AddINNTaxAuthorityCode`, `AddINNTaxpayerNumber`,
    `AddINNCheckCode`, `INNWeights`, `INNCheckDigit`, `RandomINNDigit`.
  - `YAxFaker_Banks`: `AccountNumber`, `BIC`; private `AccountCheckSumWeights`, `ZeroPad`.
  - `YAxFaker_Commerce`: `Product`, `Category`; private `ProductsDictionary`, `CategoriesDictionary`.
  - **Dictionary codifiers are string-dispatched into metadata names**: `ImplementationName()` +
    the dictionary name compose the common-template name
    `YAx_FakerDictionary_<Implementation>_<Dictionary>_<locale>`. Both parts had to become English
    together with the Phase 1 template renames: `People`/`Companies`/`Location`/`Commerce` and
    `FemaleFirstNames`, `FemaleLastNames`, `FemaleMiddleNames`, `MaleFirstNames`, `MaleLastNames`,
    `MaleMiddleNames`, `Names`, `NamePrefixes`, `Cities`, `Streets`, `Countries`, `Regions`,
    `Products`, `Categories`. A wrong string here yields "Dictionary named (…) not found" at run
    time with **zero markers**.
  - Locale-dependent `Формат(…, "ЧЦ=…; ЧН=…; ЧВН=…")` / `"ЧГ="` were replaced by an explicit
    module-local `ZeroPad(Value, Width)` (or a plain `String(number)`), because format-string
    keywords are localized and would silently produce wrong output in the English variant.
  - `YAxCollections.UnloadValues(PersonSex(), "Значение")` → `"Value"`: this is a platform
    `КлючИЗначение` field name, **not** a data-contract key, so it is translated now.
  - `Мужской` → `Male`, `Женский` → `Female`: translated now, keys **and** values together
    (the `Sex` parameter is used as both value and `Property()` key, so they must move as one).
    This key set is local to `YAxFaker_People` (`PersonSex()`), unlike the cross-module keys
    deferred to the global pass. `Локализация` stays Russian (deferred key pass).

- **YAxReader group** (3 modules: `YAxReaderInternal`, `YAxReaderInternalServerCall`,
  `YAxReaderInternalClient`):
  - `YAxReaderInternal`: `ModuleExecutableScenarios`, `TestModuleDescriptionWithError`,
    `ObjectExecutableScenarios`, `IsTestModule`; private `ScenariosMethodName`.
  - `YAxReaderInternalServerCall`: `ModuleExecutableScenarios`, `IsTestModule` (thin wrappers).
  - `YAxReaderInternalClient`: `LoadTests`; private `TestModules`, `FilteredModules`, `TestScenarios`,
    `RegisteredModuleScenarios`, `ClearStateValues`, `StateKeys`.
  - **`ExecutableScenarios` is a user-facing convention**: `ScenariosMethodName()` returns it and
    test modules must define a method with exactly that name. Renaming it changes the contract for
    every test module (`tests/**`), and the string is also emitted in
    `YAxRunnerInternalClientServer` (`YAxFactoryInternal.TestDescription("ExecutableScenarios", …)`)
    and compared in `YAxUnitTests` DP form — all three must stay in sync.
  - Local variables were renamed to avoid shadowing the module's own functions:
    `TestModules` (function) vs `TestModulesList` (variable), `FilteredModules` vs
    `FilteredModulesList`, `KeysMap` (structure) vs `StateKeys()` (function),
    `ThisIsTestModule` (variable) vs `IsTestModule()` (function).
  - `For Each KeyValueItem In StateKeys()` reads the platform `КлючИЗначение` member as
    `KeyValueItem.Value` (English variant), while the structure keys themselves stay Russian.

- **YAxErrorRegistration group** (2 modules: `YAxErrorRegistrationInternal`, `YAxErrorRegistration`):
  - `YAxErrorRegistrationInternal`: `RegisterExecutionEventError`, `RegisterTestReadingError`,
    `RegisterTestExecutionError`, `RegisterSimpleExecutionError`, `RegisterExecutionModeError`,
    `RaiseExecutionError`, `RaiseComparisonError`, `RaiseAssertionError`, `Skip`, `ErrorPresentation`,
    `RaiseCheckError`, `RegisterEngineInitializationError`, `ErrorType`, `AssertionErrorPrefix`,
    `ExecutionErrorPrefix`, `SkipErrorPrefix`, `IsSkipError`, `SkipReason`, `TestExecutionStatus`,
    `ErrorStatus`, `SetComparisonErrorData`, `SetAssertionErrorData`, `AddDescriptions`,
    `AddErrorToCheckResult`, `AddComparisonErrorToCheckResult`, `AddErrorExplanation`,
    `ErrorContext`, `SetErrorContext`, `ErrorContextDescription`;
    private `ErrorDetailsContext`, `ErrorDetails`, `ErrorData`, `AssertionErrorData`, `SkipErrorData`,
    `AddTestLog`, `ErrorStack`, `ExtractErrorText`, `AssertionModules`, `ReportErrorToUser`,
    `ErrorInfoToString`, `IsServiceModuleError`, `AddUserMessages`, `RaiseExecutionErrorInternal`,
    `ErrorMessageText`, `MethodCallErrorTexts`.
  - `YAxErrorRegistration` (public wrapper) mirrors two names exactly:
    `AddErrorExplanation`, `ErrorPresentation`.
  - **Name collisions resolved inside the module**: function `ErrorType` vs local/parameter
    `ErrorTypeValue` / `ErrorTypeName`; function `ErrorStatus` vs local `ErrorStatusValue`;
    function `ErrorData` vs local `ErrorDataRecord`; function `ErrorDetails` vs local `DetailsText`;
    function `ErrorContextDescription` vs local `ErrorContextData`.
  - **Platform `ErrorInfo` members are written in English** (verified against 8.3.27 docs):
    `Description`, `Cause`, `Code`, `ModuleName`, `LineNumber`, `SourceLine`; the type check is
    `Type("ErrorInfo")` and the full text is `DetailErrorDescription(Error)`.
  - **Locale-dependent formatting removed**: `Формат(НомерПричины + 1, "ЧГ=0")` → `String(ReasonNumber + 1)`.
  - **String dispatch fixed**: `AssertionModules()` returns `ValueToArray("YAxAssertions")`
    (was `"ЮТУтверждения"`). `MethodCallErrorTexts` deliberately keeps both the English and the
    Russian platform message variants — the infobase may run on either platform locale.

- **YAxEventsInternal**: `CallEventHandlers`, `CallTestExecutionEventHandler`,
  `CallServerExecutionEventHandling`, `ServerExecutionEventHandling`, `CallTestModuleHandlers`,
  `CallTestModuleHandler`, `RegisterExecutionEventErrors`, `LogEventHandlingError`,
  `OverriddenEventName`, `IsBeforeEvent`, `IsAfterEvent`.
  - **All 20 exported procedures of this module are event names** and are passed to
    `CallEventHandlers()` as string literals, then looked up by name in plugin modules
    (`ModuleMethodExists(ModuleName, EventName)`) and in test modules. They are **deliberately kept
    Russian** here and renamed in one atomic pass (step 2.3.3) together with all plugin and test
    modules — a rename that markers cannot validate. `IsBeforeEvent`/`IsAfterEvent` check the
    Russian prefixes `Перед`/`После` and must change together with them.
  - **String dispatch fixed**: `CallConfigurationFunctionOnServer("ЮТСобытияСлужебный", …)` →
    `("YAxEventsInternal", "ServerExecutionEventHandling", …)` — both strings had to move, because
    Phase 1 renamed the module and this change renamed the method.
  - `YAxFakerInternal.ИнициализацияКонтекста` and other plugin handlers keep their Russian names
    because they implement the (still Russian) event contract.

- **YAxComparisonInternalClientServer**: `ValuesEqual`, `CheckInequality`, `CheckParameters`,
  `CheckPredicateExpression`; private `StructuresEqual`, `MapsEqual`, `ArraysEqual`,
  `CheckValueType`, `CompareByValue`, `ValueHasProperty`, `ResolveActualValue`, `ValueLength`,
  `MatchesPattern`, `FindValue`, `CallPredicateHandler`, `ProcessPredicateCheckResult`,
  `ProcessComparisonResult`, `AddComparisonErrorToCheckResult`, `CheckParameterType`,
  `CheckPropertyPresence`, `CheckLength`, `CheckContains`, `CheckMatchesPattern`, `CheckInList`,
  `CheckBetween`, `ValueTablesEqual`, `SpreadsheetDocumentsEqual`, `RecordDifferences`.
  - Function `ПараметрыПроверки` → `CheckParameters`, while the dozens of local
    `ПараметрыПроверки` variables became `CheckParams` (function/variable shadowing avoided).
    Function `ПроверяемоеЗначение` → `ResolveActualValue` for the same reason.
  - **External component boundary**: `RegexComponent.Совпадает(...)` / `.ОписаниеОшибки` stay as
    written — an add-in defines its own member names, they are not localized by `scriptVariant`.
  - `ObjectMethodExists(Value, "Find")` + `Value.Find(...)`: the probe name was `"Найти"` and is
    part of the platform member set, so it moved to English together with `ValueList.FindByValue`.
  - `New TypeDescription("TypeDescription, Type, String")` and `Type("SpreadsheetDocument")`,
    `Type("ValueTable")`, `Type("ValueStorage")`, `Type("FormattedString")`, `Type("ValueList")`
    are English platform type names.

- **YAxComparisonInternalServer** / **YAxComparisonInternalServerCall** (the server side of the
  comparison group): `ValueTablesEqual`, `ValueTableDifferences`, `SpreadsheetDocumentsEqual`,
  `SpreadsheetDocumentDifferences`; private `GetValueTableFromSpreadsheetDocument`,
  `CountedColumns` (both modules export the same four names; the `ServerCall` one is a thin
  forwarder to `YAxComparisonInternalServer`).
  - **String dispatch fixed**: `YAxChecksInternal.ПроверитьТипПараметра(…,
    "ЮТСравнениеСлужебныйСервер.ПолучитьТаблицуЗначенийИзТабличногоДокумента", …)` →
    `"YAxComparisonInternalServer.GetValueTableFromSpreadsheetDocument"` — a module+method name
    inside a plain string, invisible to markers.
  - **Locale-dependent formatting removed**: `"К" + Формат(N, "ЧН=; ЧГ=0")` →
    `"C" + String(N)` (the column-name prefix and the number format are both locale-bound).
  - Platform members translated: `ВысотаТаблицы`→`Height`, `ШиринаТаблицы`→`Width`,
    `Область(...)`→`Area(...)`, `Видимость`→`Visible`, `Текст`→`Text`, `ВГраница()`→`UBound()`,
    `Количество()`→`Count()`, `Найти`→`Find`; `Тип("ТабличныйДокумент")`→`Type("SpreadsheetDocument")`,
    `Новый ОписаниеТипов("Строка")`→`New TypeDescription("String")`.

- **YAxChecksInternal**: `CheckParameterType`, `ValueTypeMatches`.
  - **Platform name verified, not guessed**: `ОписаниеТипов.ПривестиЗначение` is
    **`TypeDescription.AdjustValue`** in the English variant — *not* `Cast` (the 1C docs pair
    `ФабрикаXDTO.Привести` with `Cast`, which is exactly the trap). Confirmed against the
    v8.3.27 documentation page for `ОписаниеТипов`.
  - `СодержитТип` → `ContainsType`; the code deliberately avoids it (always true for
    `Type("Undefined")`) and uses `Types().Find(...)` + `AdjustValue(...)` — the comment saying so
    is preserved.
  - Platform type names: `Type("String")`, `Type("TypeDescription")`, `Type("Type")`;
    `New TypeDescription(...)`.
  - Its two methods are called from 8 modules (13 references) — `YAxAssertions`,
    `YAxComparisonInternalClientServer`, `YAxComparisonInternalServer`, `YAxDataTypesInternal`,
    `YAxMethodsInternal`, `YAxTestData`, `YAxTestDataBuilderInternal`, `YAxVariantBuilder`.

- **YAxPredicatesInternalClientServer** (260 lines): `CheckPredicates`, `PredicateSet`, `IsPredicate`,
  `PredicatesPresentation` (plural) / `PredicatePresentation` (singular), `ExpressionTemplate`,
  `IsNegationExpression`, `ExpressionWithoutNegation`, `ErrorMessageParameters`, `IsBetweenPredicate`;
  private `IsCommonModulePredicate`, `IsArrayPredicate`, `IsStructurePredicate`.
  - **Assertion message templates are translated** — `"равно %1"`→`"equal to %1"`,
    `"находится в интервале [%1; %2]"`→`"is within the interval [%1; %2]"`, default property template
    `` "содержит свойство `%1`, которое" ``→`` "contains property `%1`, which" ``, default value text
    `"проверяемое значение"`→`"actual value"`, exception `"Не описан шаблон..."`→`"No message template
    is defined for predicate expression "`. These strings reach the user through assertion failure text,
    so they are UI, not contract.
  - **Negation detection stays Cyrillic**: `ExpressionTemplate`/`IsNegationExpression` test
    `StrStartsWith(Expression, "Не")` and strip `Mid(Expression, 3)`; `IsBetweenPredicate` tests
    `"Между"`/`"НеМежду"`; `IsStructurePredicate` compares `YAxCommon.StructureType(...) = "Предикат"`.
    All four are values of the comparison-kind data contract → deferred to the global key pass (§2.3.2).
    Note the coupling: the `3` in `Mid(Expression, 3)` is the byte length of the Cyrillic prefix `"Не"`
    (2 chars + 1) — when `"Не"` finally becomes `"Not "` this must become `StrLen("Not ")`.
  - Platform type names: `Type("CommonModule")`, `Type("Array")`, `Type("Structure")`; `TypeOf`; `Count()`.
  - **String dispatch fixed**: `YAxExceptions.IncorrectMethodParameters("ЮТПредикатыКлиентСервер.НаборПредикатов")`
    → `"YAxPredicatesInternalClientServer.PredicateSet"`.
  - 26 qualified call sites updated in 8 modules (`MockitoInternal`, `YAxAssertions`,
    `YAxAssertionsInfobase`, `YAxComparisonInternalClientServer`, `YAxQueries`,
    `YAxQueriesInternalClientServer`, `YAxQueriesInternalServer`, `YAxTestData`); 0 stale references.
  - `Result.Успешно` (key) kept Russian.

- **YAxFilteringInternal** (363 lines): `IsSuitableExtension`, `IsSuitableModule`, `FilterTestSuites`,
  `Filter` (constructor), `SetContext`; private `TestNameDescription`, `AvailableTestMethods`,
  `ProcessSuiteTags`, `MatchesTagsFilter`, `IsSuitableSuite`, `FilterTests`, `FilterByContext`,
  `FilterByTags`, `ArrayToMap`.
  - **`//@skip-check` directives are bsl-language-server, not EDT.** The original had
    `//@skip-check structure-consructor-too-many-keys` (with a typo) above a 6-key `New Structure(...)`,
    and EDT still reported **SU73**. A `//@skip-check` comment cannot suppress an EDT marker at all.
    Fixed properly: `New Structure("Расширения, Модули, Наборы")` + `Insert("Теги"/"Контексты"/"Тесты")`,
    and the now-dead directive removed.
  - **SU220 exposed a wrong doc comment, not wrong code.** `* Расширения - Structure` while the code
    assigns a `Map` (`ArrayToMap`). Corrected to `Map of String - Extension names`; the original doc was
    simply inaccurate. Lesson: when a type marker fires right after translation, check whether the doc
    comment or the code is the liar — here the doc was.
  - Structure keys kept Russian: `Расширения, Модули, Наборы, Теги, Контексты, Тесты`,
    `ЕстьФильтрРасширений/Модулей/Наборов/Тестов/Контекстов/Тегов`, context key `"Фильтр"`,
    state keys `"ДоступныеТестовыеМетоды"` / `"ПодходитПодФильтрТегов"`, and the item keys
    `Имя, ИмяМодуля, ИмяМетода, Контекст, КонтекстВызова, Теги, НаборыТестов, Метаданные, Расширение`.
  - Kept Russian because the target module is not translated yet: `YAxContextInternal.КонтекстЧитателя()`,
    `YAxContextInternal.УстановитьКонтекстЧитателя(...)`; event `YAxEventsInternal.ФильтрацияТестов_ПроверкаМодуля`
    (event-name contract).
  - **Name-collision resolutions** (each was a real shadowing hazard in the original):
    procedure `AvailableTestMethods` vs its local `AvailableMethods` (original reused the procedure name);
    function `MatchesTagsFilter` vs local `TagsMatch` (original reused the function name);
    function `TestNameDescription` vs `For Each` variable `TestNameInfo` (original reused the function name);
    `ArrayToMap(Values)` with loop variable `Item` (original had `Для Каждого Значение Из Значения`).
  - `Filter = Filter();` — the constructor/local shadowing of the original was kept as-is and produces
    no marker.
  - 5 qualified call sites updated in 3 modules (`YAxReaderInternal` ×2, `YAxReaderInternalClient` ×2,
    `YAxRunnerInternalClient`); 0 stale references.

- **YAxConversionsInternal** (231 lines): `SpreadsheetDocumentData`, `AdjustValueToDate`,
  `AdjustValueToNumber`; private `HasRowValues`, `DateFromString_CheckLength`,
  `DateFromString_ProcessDateArray`, `DateFromString_CheckMonth`, `ZeroPad` (new helper).
  - **`Символы.НПП` → `Chars.NBSp`** — verified in the v8.3.27 docs (`Символы.НПП (Chars.NBSp)`).
    Note the exact casing: **`NBSp`**, not `NBSP`. Guessing the acronym casing would give an
    "unknown property" that only shows up at run time.
  - **`Формат(..., "ЧЦ=…; ЧВН=; ЧГ=0; ЧН=00")` → `ZeroPad(Value, Width)`.** This is the 6th module
    where locale-dependent `Формат` had to be replaced. **Critical detail:** `Формат` with `ЧЦ=2`
    applied to a longer number *expands* the output, it does not truncate it — so the naive
    `Right("0000" + Text, Width)` implementation would silently corrupt a 4-digit year into its last
    4 digits. `ZeroPad` therefore pads only while `StrLen(Text) < Width` and never truncates.
  - `ОписаниеТипа.ПривестиЗначение` → `ExpectedType.AdjustValue(...)` (`AdjustValue`, not `Cast`);
    parameter renamed `ОписаниеТипа` → `ExpectedType`, consistent with `YAxChecksInternal`.
  - Structure keys kept Russian: `НомерКолонки`, `ИмяКолонки`.
  - `YAxTestDataInternal.ПодстрокиДляЗаменыВИменахСвойств()` was kept Russian at the time (target module
    not yet translated) and became `SubstringsToReplaceInPropertyNames` when `YAxTestDataInternal` was done.
  - **String dispatch fixed**: `IncorrectMethodParameters("ПривестиЗначениеКДате", …)` →
    `("AdjustValueToDate", …)` in 2 places; the user-visible second argument translated
    (`"Дата в строке не подходит ни под одну маску."` → `"The date string does not match any of the
    supported masks."`, `"Месяц выходит за границы диапазона."` → `"The month is outside the valid range."`).
  - **Doc-comment bug fixed**: `ColumnNumber` was described as "Number of the table *row*" and
    `RowNumber` as "Number of the table *column*" — a copy-paste swap in the original.
  - Pre-existing inconsistency left as is (documented, not changed): `DateFromString_CheckLength`
    has parameters named `LengthWithoutTime`/`LengthWithTime` with defaults 6/22 (string lengths),
    but every caller passes 3/7 (number of date parts); the check still behaves correctly.
  - Pre-existing latent bug left as is: in `SpreadsheetDocumentData` the variable `ColumnName` is
    assigned only inside `For Each Replacement In Replacements`, so it stays `Undefined` when
    `YAxTestDataInternal.SubstringsToReplaceInPropertyNames()` returns an empty collection.
  - 2 qualified call sites updated in `YAxTestDataInternalServer`; 0 stale references.

- **YAxTestDataInternal** (354 lines): `Fake`, `FakeValues`, `NewTempFileName`, `AddTempFile`,
  `AddTestRecord`, `DeleteTestData`, `SubstringsToReplaceInPropertyNames`, `RandomNumberGenerator`,
  `CreateRecord`, `WriteRegistrarMovements`, `NewObject`, `FakeInfobaseValue`, `FakeUUID`;
  private `RandomSystemEnumValue`, `TempFilesBuffer`, `TestDataBuffer`, `Buffer`, `FakeNumber`,
  `FakeString`, `FakeDate`, `RandomNumberGeneratorContextName`.
  - **Platform names verified against v8.3.27 docs, not guessed**:
    `ДопустимыйЗнак.Неотрицательный` → `AllowedSign.Nonnegative`;
    `КвалификаторыЧисла.РазрядностьДробнойЧасти` → `NumberQualifiers.FractionDigits`;
    `КвалификаторыСтроки.Длина` → `StringQualifiers.Length`;
    `ПолучитьИмяВременногоФайла` → `GetTempFileName`; `ТекущаяДата` → `CurrentDate`.
    Type literals: `Type("TypeDescription")`, `Type("Number")`, `Type("String")`, `Type("Date")`,
    `Type("Boolean")`, `Type("UUID")`; `New UUID`; `New RandomNumberGenerator`.
  - **All four exported event handlers kept Russian** — `ПослеКаждогоТеста`, `ПослеТестовогоНабора`,
    `ПослеВсехТестов`, `ИнициализацияКонтекста` (event-name contract, step 2.3.3). The doc comment
    reads `// Event handler "ИнициализацияКонтекста"` — the Russian literal is the name, so it stays.
  - Verified: exporting those event procedures from a **nested region inside the `Private` region**
    produces **no marker** (the `Private`-region export rule does not fire here). Structure kept as
    the original: `#Region Private` → nested `#Region EventHandlers` → rest of the private helpers.
  - Context keys kept Russian: `"ГенераторСлучайныхЧисел"`, `"ВременныеФайлы"`, `"ТестовыеДанные"`;
    the replacement marker `"_tchk_"` in `SubstringsToReplaceInPropertyNames` kept as is (it is part of
    the generated property-name contract consumed by `YAxConversionsInternal`).
  - **SU59 fixed properly, and it taught the rule**: `Fake` had only `// см. YAxTestData.Fake` above it,
    and EDT demanded a parameter definition for `ExpectedType` — but **not** for `FillAttributes`,
    because SU59 only requires documentation for parameters *without* a default value. Added a full
    Parameters/Returns section.
  - Identifier constraints respected: no local named `Type` (used `ValueType`), no parameter named
    `Key` (used `BufferKey`), no local shadowing the `Buffer` function (used `BufferData`).
  - Delegation calls to `YAxTestDataInternalServer` / `YAxTestDataInternalServerCall` were Russian at
    the time and were switched to English when those two modules were translated (see their entries).
  - Preprocessor translated: `#If ThinClient Then`, `#If Not WebClient Then`, `#If Server Then`.
  - 13 qualified call sites updated in 5 modules (`YAxConversionsInternal`, `YAxTestData` ×5,
    `YAxTestDataBuilderInternal` ×5, `YAxTestDataInternalServer`, `YAxTestDataInternalServerCall`);
    0 stale references. This also cleared the last Russian dependency in `YAxConversionsInternal`.

- **YAxTestDataInternalServerCall** (133 lines, thin delegating wrapper, 15 methods):
  `CreateRecord`, `WriteRegistrarMovements`, `NewObject`, `Delete`, `FakeInfobaseValue`,
  `LoadFromTemplate`, `LoadMovementsFromTemplate`, `LoadFromTemplateIntoTable`, `RandomEnumValue`,
  `RandomPredefinedValue`, `SetAttributeValues`, `SetBackgroundLock`, `FakeValues`,
  `RefByAttribute`, `Ref`.
  - The temporary asymmetry (own names English, delegated `YAxTestDataInternalServer.*` names Russian)
    was **closed** when `YAxTestDataInternalServer` was translated: all 14 delegation calls are English now.
  - **SU59 again, and now it is a confirmed pattern** — the **second** module where a
    `// see YAxTestData.X` one-liner above a function triggers SU59 "Parameter definition missed".
    Cause: EDT treats that comment as a documentation comment, and every parameter **without** a
    default must then be described. Hit `RefByAttribute` and `Ref` (both have required
    `ObjectMetadata`). Fix: extend the comment into a full Parameters/Returns section while keeping
    the `see …` line as the first line.
  - Parameter `Ссылка` → `RefValue` in `SetAttributeValues`, to avoid shadowing the module's own
    `Ref` function.
  - No string-dispatched names (`NotifyDescription(`, `МетодРеализации`) in this module — verified by
    reading it fully and by a targeted grep.
  - 15 qualified call sites updated in 2 modules (`YAxTestData` ×10, `YAxTestDataInternal` ×5);
    0 stale references.

- **YAxTestDataInternalServer** (1452 lines — the largest module so far): `LoadFromTemplate`,
  `LoadMovementsFromTemplate`, `LoadFromTemplateIntoTable`, `ValueTableFromSpreadsheetDocument`,
  `CreateRecord`, `WriteRegistrarMovements`, `NewObject`, `Delete`, `FakeInfobaseValue`,
  `RandomEnumValue`, `RandomPredefinedValue`, `SetAttributeValues`, `SetBackgroundLock`, `SetLock`,
  `RefByAttribute`, `Ref`, `CreateRegisterRecords`, `TableContainsPredefined`; ~30 private helpers.
  - **`ОбновитьНумерациюОбъектов` → `RefreshObjectsNumbering`.** I first wrote `UpdateObjectNumbers`
    by analogy and got a hard `undefined-function-or-procedure` **error** — the platform name is
    `RefreshObjectsNumbering` (verified in the v8.3.27 docs). A plausible-sounding guess produced a
    compile error, not a silent bug, only because EDT checks global names.
  - **Five string-dispatched names fixed** — the class of defect no marker catches
    (see `memory://yaxunit-string-dispatched-names.md`):
    `BackgroundJobs.Execute("YAxTestDataInternalServer.УстановитьБлокировку", …)` → `…SetLock`;
    `UnsupportedMethodParameter("ЮТТестовыеДанныеВызовСервера.ДанныеМакета", …)` →
    `"YAxTestDataInternalServer.TemplateData"`; `UnsupportedMethodParameter("ЮТТестовыеДанныеВызовСервера.КлючЗаписи", …)`
    → `"YAxTestDataInternalServer.RecordKey"` (both had a **module name that no longer existed** since
    Phase 1); `IncorrectMethodParameters("ЗагрузитьИзМакета", …)` ×2 → `("LoadFromTemplate", …)`.
  - **SU29** on `- Structure, Map - Set of conditions` in a doc comment: a bare `Map` needs an item
    type in English doc types → `Map of Arbitrary`. (The Russian `Соответствие` never triggered it,
    because Russian doc types are not checked the same way.)
  - Local `ValueTable` column `_________Набор` → `_________RecordSet` — a purely local implementation
    detail of `CreateRegisterRecords`, not a cross-module key, so it was translated with the code.
  - **Structure keys kept Russian** (large set): `ПараметрыСозданияОбъектов`, `КэшЗначений`,
    `ЗаменяемыеЗначения`, `ПараметрыЗаписи`, `ДополнительныеСвойства`, `УникальныйИдентификаторСсылки`,
    `ОбменДаннымиЗагрузка`, `РежимЗаписи`, `ФикцияОбязательныхПолей`, `ОписаниеТипа`, `Ссылочный`,
    `Регистр`, `Реквизиты`, `ТабличныеЧасти`, `Конструктор`, `УстановитьНовыйКод`, `Предопределенные`,
    `ИмяКоллекции`, `ЭтоКлюч`, `ОписаниеКолонок`, `ПараметрыСоздания`, `Таблица`, plus the whole
    column-description structure (`Индекс, Имя, ТипЗначения, ДополнительныеРеквизиты, Составное,
    Менеджер, КлючТипаЗначения, ОписаниеОбъектаМетаданных, ЭтоПеречисление, ЭтоСистемноеПеречисление,
    ЭтоЧисло, ЭтоДата`) and the iterator/lock structures (`ИзТекстовогоДокумента, ИзЧтенияТекста,
    ИзВыборки, ДостиглиКонца, Строка, ТекстовыйДокумент, КоличествоСтрок, ИндексСтроки, Чтение, Поток,
    Выборка`, `Область, Режим, Поля, Поле, Значение`).
  - Language-dependent attribute names kept as the original pairs: `?("Active","Активность")`,
    `?("Code","Код")`, `?("Description","Наименование")`, `?("Code,Description","Код,Наименование")`,
    `?("Number","Номер")`.
  - **Name-shadowing resolutions** (each pair existed in the original): function `WriteParameters` /
    locals `WriteParams`; `ColumnDescription` / `ColumnDesc`; `ColumnDescriptions` / `ColumnsInfo`;
    `LoadParameters` / `LoadParams`; `AttributeValues` / `AttrValues`; `TemplateData` /
    `TemplateDataValue`; `RecordKey` / `RecordKeyValue`; `LockDescription` / `LockDesc`;
    `SearchAttributes` / `SearchAttrs`; loop variable `Строка` → `Row` (no variable may be named
    `String`).
  - Pre-existing behaviour deliberately left unchanged and reported, not silently "fixed":
    `BaseSearchAttributes` returns `"Имя,Представление"` for enums **without** the
    `UsesEnglishScriptVariant()` switch that the neighbouring Code/Description branch has — on an
    English-scriptVariant infobase this would not resolve. Also `YAxComparisonInternalServer` calls
    `ValueTableFromSpreadsheetDocument(...)` and discards the result.
  - 33 references found; 29 call sites updated in 4 modules (`YAxTestData` ×10, `YAxTestDataInternal` ×4,
    `YAxTestDataInternalServerCall` ×14, `YAxComparisonInternalServer` ×1); the remaining 3 hits were
    already-correct English string literals inside this module itself. 0 stale references.
  - **The tracked debt from `YAxTestDataInternalServerCall` is now closed** — all 14 delegated names
    are English.

- **YAxTestDataBuilderInternal** (568 lines): `Set`, `SetAttributes`, `Fake`, `FakeRequiredFields`,
  `FakeAttributes`, `TabularSection`, `AddRecordSetRow`, `AddRow`, `SetAdditionalProperty`,
  `SetNewObjectRef`, `NewObject`, `TabularSectionRowData`, `CollectionRowData`, `ObjectData`, `Write`,
  `Post`, `WriteDocumentMovements`, `Initialize`, `InitializeMovementsBuilder`, `NewBuilderContext`,
  `NewMovementsBuilderContext`; private `TabularSectionData`, `IntersectTypes`, `Attributes`,
  `AttributeDescription`, `CurrentRecord`, `FakeRecordAttributes`, `IsTabularSectionFocused`,
  `IsCollectionBuilder`, `CheckContextInitialization`, `AttributeNamesArray`, `CheckMissingAttributes`.
  - **Two SU234 warnings left in place, with evidence that they are pre-existing and not a defect.**
    `Builder.Инициализировать(...)` is flagged "Property (method) of object is not defined". Reason:
    `Builder` is assigned `DataProcessors.X.Create()` in the `#If Server Or ThickClientOrdinaryApplication`
    branch and `GetForm(...)` in the `#Else` branch, so its static type is the union
    `DataProcessorObject | Form`; a managed `Form` does not statically expose form-module exports.
    **Verified at runtime**: `Инициализировать` is exported by *both*
    `DataProcessors/YAxTestDataBuilder/ObjectModule.bsl:498` and
    `Forms/КлиентскийКонструктор/Module.bsl:359`, so the call resolves in either branch. The
    `//@skip-check unknown-method-property` above it is a bsl-language-server directive and never
    suppressed EDT's SU234. Structure is identical to the original → baseline, same class as
    SU193/SU214.
  - `Builder.Инициализировать(...)` deliberately kept Russian: it is the **data processor's own**
    method, and those data processors are not translated yet. Must be updated together with them
    (tracked debt, same pattern as the earlier ServerCall entry).
  - Data-processor **form names are still Russian** (`КлиентскийКонструктор`) — kept inside the
    `GetForm("DataProcessor.YAxTestDataBuilder.Form.КлиентскийКонструктор")` strings; only the
    `Обработка.` keyword became `DataProcessor.`. Renaming them belongs to the DP phase.
  - **String dispatches fixed** (5):
    `CheckParameterType(..., "Тип, ОписаниеТипов, Строка", "Фикция", "ЮТКонструкторТестовыхДанных", True)`
    → `("Type, TypeDescription, String", "Fake", "YAxTestDataBuilder")`;
    `"ЮТКонструкторТестовыхДанныхСлужебный.ДобавитьСтрокуНабора"` →
    `"YAxTestDataBuilderInternal.AddRecordSetRow"`;
    `"ЮТест.Данные().КонструкторДвижений"` → `"YAxUnit.TestData().MovementsBuilder"` — the English
    public name was **verified in `YAxTestData`** (`Function MovementsBuilder(Document, RegisterName)`),
    not guessed; the same name appears in the user-facing error text.
  - `IntersectTypes(Val TypeDesc, Val TypeLimit, ...)` — parameters cannot be called
    `TypeDescription`, because the function itself calls `New TypeDescription(...)`; naming the
    parameter that way would shadow the platform type.
  - **Structure keys kept Russian** — the builder context is a structure contract shared with the
    client forms: `Менеджер`, `Данные`, `Метаданные`, `ТекущаяТабличнаяЧасть`,
    `ДополнительныеСвойства`, `УникальныйИдентификаторСсылки`, `Документ`; plus
    `YAxCommon.WriteParameters()` keys (`ДополнительныеСвойства`, `УникальныйИдентификаторСсылки`,
    `ОбменДаннымиЗагрузка`, `РежимЗаписи`) and the metadata-description keys (`Реквизиты`,
    `ТабличныеЧасти`, `Тип`, `Имя`, `Обязательный`, `Ключ`).
  - Platform names: `New TypeDescription(...)`, `ContainsType`, `NumberQualifiers`,
    `StringQualifiers`, `DateQualifiers`, `BinaryDataQualifiers`, `DocumentWriteMode.Posting`,
    `DataProcessors.X.Create()`, `GetForm(...)`, `Type("UUID")`, `Type("TypeDescription")`,
    `Type("Undefined")`; preprocessor `#If Server Or ThickClientOrdinaryApplication Then`.
  - 54 qualified call sites updated in 4 files (`YAxTestData` ×2, `YAxMovementBuilder` form ×11 and
    object module ×11, `YAxTestDataBuilder` form ×15 and object module ×15) plus 3 doc-comment links
    (`// см. YAxTestDataBuilderInternal.НовыйКонтекстКонструктора` → `NewBuilderContext`, which
    would otherwise be SU17 in the DP modules). 0 stale references.

**Deprecation-message strings** (rule, decided 2026-11-29): the first argument of
`YAxMethodsInternal.DeprecatedMethodCall(<deprecated name>, <replacement>, <version>)` is written in
English — `"<Module>.<EnglishNameOfTheWrapper>"` — because the old Russian name no longer exists in
the fork and a message pointing at it cannot be acted on. Applied to all 23 wrappers in `YAxCommon`.

**Mockito fluent chains** (call sites live in `tests/`, fixed in Phase 3):
`.Когда(` → `.When(`, `.Наблюдать(` → `.Observe(`, `.Вернуть(` → `.ThenReturn(`,
`.ВыброситьИсключение(` → `.ThenThrow(`, `.Пропустить(` → `.Skip(`,
`.ВыполнитьМетод(` → `.CallOriginalMethod(`, `.Равно(` → `.Equal(`, `.Больше(` → `.Greater(`,
`.Меньше(` → `.Less(`, `.Заполнено()` → `.Filled()`, `.Пусто()` → `.Empty()`.

**Pending**: identifier tables for `YAxFactory`, `YAxContext`, `YAxMethodsInternalServerCall`,
`YAxPluginsInternal`, `YAxMessagesInternal`, `YAxLaunchParametersInternal`, `YAxUnit`,
`YAxTestContext`, `YAxEnvironment`, `YAxMethods`, `YAxAssertionsInfobase`, `YAxAssertions`,
`YAxPredicates`, `YAxTextUtils` were not written down when those modules were translated;
the mapping is recoverable from git history (`git diff <base> -- <module>`).

## Common pictures

| RU | EN | RU | EN |
|---|---|---|---|
| ЮТЗапустить | YAxRun | ЮТИмпорт | YAxImport |
| ЮТНастройки | YAxSettings | ЮТНеизвестный | YAxUnknown |
| ЮТОшибка | YAxError | ЮТПерезапуститьУпавшие | YAxRerunFailed |
| ЮТПодсистема | YAxSubsystem | ЮТПропущен | YAxSkipped |
| ЮТРедактировать | YAxEdit | ЮТСравнить | YAxCompare |
| ЮТСтруктура | YAxStructure | ЮТУпал | YAxFailed |
| ЮТУспешно | YAxSuccess | ЮТЭлементыТестов | YAxTestItems |

## Common templates

| RU                                                     | EN                                              |
| ------------------------------------------------------ | ----------------------------------------------- |
| ЮТ_СловарьПодражателя_Коммерция_Категории_en           | YAx_FakerDictionary_Commerce_Categories_en      |
| ЮТ_СловарьПодражателя_Коммерция_Категории_ru           | YAx_FakerDictionary_Commerce_Categories_ru      |
| ЮТ_СловарьПодражателя_Коммерция_Товары_en              | YAx_FakerDictionary_Commerce_Products_en        |
| ЮТ_СловарьПодражателя_Коммерция_Товары_ru              | YAx_FakerDictionary_Commerce_Products_ru        |
| ЮТ_СловарьПодражателя_Компании_Наименования_ru         | YAx_FakerDictionary_Companies_Names_ru          |
| ЮТ_СловарьПодражателя_Компании_ПрефиксыНаименований_ru | YAx_FakerDictionary_Companies_NamePrefixes_ru   |
| ЮТ_СловарьПодражателя_Локация_Города_en                | YAx_FakerDictionary_Location_Cities_en          |
| ЮТ_СловарьПодражателя_Локация_Города_ru                | YAx_FakerDictionary_Location_Cities_ru          |
| ЮТ_СловарьПодражателя_Локация_Области_en               | YAx_FakerDictionary_Location_Regions_en         |
| ЮТ_СловарьПодражателя_Локация_Области_ru               | YAx_FakerDictionary_Location_Regions_ru         |
| ЮТ_СловарьПодражателя_Локация_Страны_en                | YAx_FakerDictionary_Location_Countries_en       |
| ЮТ_СловарьПодражателя_Локация_Страны_ru                | YAx_FakerDictionary_Location_Countries_ru       |
| ЮТ_СловарьПодражателя_Локация_Улицы_en                 | YAx_FakerDictionary_Location_Streets_en         |
| ЮТ_СловарьПодражателя_Локация_Улицы_ru                 | YAx_FakerDictionary_Location_Streets_ru         |
| ЮТ_СловарьПодражателя_Люди_ЖенскиеИмена_ru             | YAx_FakerDictionary_People_FemaleFirstNames_ru  |
| ЮТ_СловарьПодражателя_Люди_ЖенскиеОтчества_ru          | YAx_FakerDictionary_People_FemaleMiddleNames_ru |
| ЮТ_СловарьПодражателя_Люди_ЖенскиеФамилии_ru           | YAx_FakerDictionary_People_FemaleLastNames_ru   |
| ЮТ_СловарьПодражателя_Люди_МужскиеИмена_ru             | YAx_FakerDictionary_People_MaleFirstNames_ru    |
| ЮТ_СловарьПодражателя_Люди_МужскиеОтчества_ru          | YAx_FakerDictionary_People_MaleMiddleNames_ru   |
| ЮТ_СловарьПодражателя_Люди_МужскиеФамилии_ru           | YAx_FakerDictionary_People_MaleLastNames_ru     |
| ЮТMonacoEditor                                         | YAxMonacoEditor                                 |
| ЮТRegEx1CAddin                                         | YAxRegEx1CAddin                                 |
| ЮТWebSocketAddIn                                       | YAxWebSocketAddIn                               |
| ЮТYaxUnitAddIn                                         | YAxYaxUnitAddIn                                 |
| ЮТИнформацияОбОшибке                                   | YAxErrorInfo                                    |
| ЮТОписаниеМетаданных                                   | YAxMetadataDescription                          |

## YAxRunnerInternalClient (756 lines)

The client-side execution chain of the runner. Everything here is driven by **procedure names passed as
strings** to `NotifyDescription`, so the names and the literals must move together.

| Russian | English |
|---|---|
| ВыполнитьМодульноеТестирование | RunUnitTests |
| ВыполнитьМодульноеТестированиеПоНастройке | RunUnitTestsBySettings |
| ВыполнитьТестовыеМодули | RunTestModules |
| ЗагрузитьЗарегистрированныеТесты | LoadRegisteredTests |
| ЗагрузитьИсполняемыеТесты | LoadExecutableTests |
| ВыполнитьТестыВременногоМодуля | RunTemporaryModuleTests |
| СброситьСостояниеИсполнения | ResetExecutionState |
| ОбработкаГлобальнойОшибки | HandleGlobalError |
| ОписаниеВременногоМодуля | TemporaryModuleDescription |
| ПараметрыИсполнения | ExecutionParams |
| ПараметрыИсполненияТестовВременногоМодуля | TemporaryModuleTestsParams |
| НовоеСостояниеИсполнения | NewExecutionState |
| ТекущееСостояниеИсполнения | CurrentExecutionState |
| ОбработкаОшибки | HandleError |
| ОбработчикОшибки | ErrorHandler |
| ОбработчикЗагрузитьПараметры | LoadParametersHandler |
| ОбработчикАнализПараметровЗапуска | AnalyzeLaunchParametersHandler |
| ОбработчикИнициализация | InitializationHandler |
| ОбработчикЗагрузитьЗарегистрированныеТесты | LoadRegisteredTestsHandler |
| ОбработчикСформироватьИсполняемыеТесты | BuildExecutableTestsHandler |
| ОбработчикПослеФормированияИсполняемыхНаборовТестов | AfterExecutableTestSetsBuiltHandler |
| ОбработчикРазрешитьЗависимости | ResolveDependenciesHandler |
| ОбработчикПроверкаОтложенногоЗапускаТестов | CheckDeferredTestRunHandler |
| ОбработчикВыполнитьТестирование | RunTestingHandler |
| ОбработчикСохранитьОтчет | SaveReportHandler |
| ОбработчикСохранитьКодВозврата | SaveReturnCodeHandler |
| ОбработчикЗавершить | FinishHandler |
| ОбработчикПодключитьКомпоненты | ConnectComponentsHandler |
| ОбработчикСоздатьВнешнююОбработку | CreateExternalDataProcessorHandler |
| ОбработчикЗагрузитьТестыВнешнейОбработки | LoadExternalDataProcessorTestsHandler |
| ОбработчикПодключитсяКСерверуВнешнегоУправления | ConnectToExternalControlServerHandler |
| ДобавитьОбработчикЦепочки | AddChainHandler |
| ПоказатьОтчет | ShowReport |
| ЗаписатьКодВозврата | WriteReturnCode |
| РезультатТестаСодержитОшибки | TestResultHasErrors |
| ВыполнитьИнициализацию | PerformInitialization |
| ВыполнитьТестыМодуля | RunModuleTests |
| ВыполнитьКлиентскиеТестыМодуля | RunModuleClientTests |
| ВыполнитьСерверныеТестыМодуля | RunModuleServerTests |
| НаборыТестовПоКонтекстам | TestSetsByContexts |
| ИнициализироватьСостояниеИсполнения | InitializeExecutionState |
| СброситьСостояниеТестированияМодуля | ResetModuleTestingState |

- **`ПараметрЗапуска` is a global context property, not a local variable.** It looked like an undefined
  identifier (one occurrence in the whole extension, no declaration anywhere). Verified in the v8.3.21
  docs: `Глобальный контекст.ПараметрЗапуска (LaunchParameter)` — the string passed via the `/C`
  command-line key. Translated to `LaunchParameter`. Do not "fix" it as a missing variable.
- **`ПрекратитьРаботуСистемы` → `Terminate`** — verified in the docs
  (`Глобальный контекст.ПрекратитьРаботуСистемы (Terminate)`); it is *not* `ShutDownSystem`
  (that is `ЗавершитьРаботуСистемы`) and not `TerminateSystem`.
- `ПодробноеПредставлениеОшибки` → `DetailErrorDescription`; `ПоместитьВоВременноеХранилище` →
  `PutToTempStorage`; `New TextWriter(File, "UTF-8")` + `.WriteLine()` + `.Close()` (same pattern as
  `YAxFiles`); `New NotifyDescription(...)`; `?(cond, a, b)` keeps the `?()` form in the English variant.
- **The 48 pre-existing markers of the original disappeared.** The source carried 36 SU72
  ("method should be placed in one of the standard regions") because the regions were named
  `СлужебныйПрограммныйИнтерфейс` / `СлужебныеПроцедурыИФункции`, and 12 SU27 for `_` parameters.
  Renaming regions to `Internal` / `Private` (and nested `ActionChainHandlers`) plus naming the
  previously-unused first chain parameter `PreviousResult` cleared all of them — the file now has
  **0 markers**, down from 48.
- The `//@skip-check bsl-variable-name-invalid` / `//@skip-check doc-comment-parameter-section`
  directives above six handlers were removed: they are bsl-language-server only, never suppress EDT
  markers, and the SU27 they were meant to hide is now fixed at the source.
- **Event calls stay Russian** (`YAxEventsInternal.ПередЧтениеСценариев`, `ПослеЧтенияСценариев`,
  `ПередВыполнениемТестов`, `ПослеВыполненияТестов`, `ПослеФормированияИсполняемыхНаборовТестов`,
  `НастройкаОпцийДвижка`, `Инициализация`, `ПослеИнициализации`) — confirmed by the NOTE ON EVENT NAMES
  block in `YAxEventsInternal` itself (step 2.3.3).
- Structure keys kept Russian: the execution chain (`АргументыЗапуска`, `ПараметрыЗапуска`,
  `ИсполняемыеТестовыеМодули`, `РезультатыТестирования`, `Цепочка`, `ЭтоОсновнаяЦепочкаИсполнения`,
  `ИменаМетодов`, `ОписаниеМодуля`, `ИмяВнешнейОбработки`), the temporary-module description
  (`Текст`, `ИмяМодуля`, `КлиентУправляемое`, `КлиентОбычное`, `Сервер`), the execution state
  (`ТекущийМодуль`, `КлиентскиеТесты_Выполнено`, …), `Серверные/Клиентские/Пропущенные`, and the
  factory enumerations consumed here: `YAxFactory.RunStages().ЗагрузкаТестов`/`.ПрогонТестов`/
  `.РазрешениеЗависимостей`/`.ФормированиеОтчета`, `ExecutionContexts().Клиент`/`.Сервер`,
  `YAxFactoryInternal.ErrorTypes().Пропущен`, `YAxContext.EngineOptions().ОтложенныйЗапускТестов`.
  Verified by reading the factory sources — these are `FixedStructure` keys, all still Russian.
- **Three deferred-call strings were Russian on purpose, and the debt is now CLOSED.** They used to read
  `ОтложенныйВызов("ЮТВосстановлениеРаботыПослеГлобальнойОшибки")`,
  `("ЮТОтложенныйЗапускОбработчикаИсполненияТестов")`, `("ЮТОтложенныйЗапускСледующегоОбработчикаИсполненияТестов")`
  and resolved to exported procedures of `YAxRunnerInternalGlobal`, which was not translated yet. When that
  module was done, the procedures and these strings were renamed in one step — see the
  `YAxRunnerInternalGlobal` section below.
- `MethodNotAvailable("ЮТИсполнительКлиент.ЗаписатьКодВозврата")` → `"YAxRunnerInternalClient.WriteReturnCode"`
  (module part was already dead since Phase 1; method part updated now that this module is done).
- `ОткрытьФорму("Обработка.YAxUnitTests.Форма.Основная")` → `OpenForm("DataProcessor.YAxUnitTests.Form.Основная")`
  — the form name `Основная` stays until the data-processor phase.
- 14 qualified call sites updated in 7 files: `YAxComponentsInternalClient` (×2, `ОбработкаОшибки`),
  `YAxExternalTestRunInternalClient` (×2), `ManagedApplicationModule` (×2), `OrdinaryApplicationModule`
  (×2), `YAxTestEditor/Forms/Форма` (×2), `YAxUnitTests/Forms/Основная` (×4),
  `YAxUnitTests/Forms/СозданиеНастройки` (×1). 0 stale references.
- Still-Russian callee names left untouched (target modules not translated yet): `YAxAsyncProcessingInternalClient`,
  `YAxTestExecutionStateInternal`, `YAxContextInternal`, `YAxRunnerInternalClientServer`,
  `YAxRunnerInternalServerCall`, `YAxDependenciesInternalClient`, `YAxReportInternal`,
  `YAxComponentsInternalClient`, `YAxExternalTestRunInternalClient`, `YAxLoggingInternal`.
- Found and **not** fixed (out of scope): `tests/src/CommonModules/ОМ_ЮТИсполнительСлужебныйКлиент/…mdo`
  still lists the dependency value `ЮТИсполнительКлиент` (a module that no longer exists). Handled in
  Phase 3 with the metadata tools.

## YAxRunnerInternalClientServer (433 lines)

Turns the read scenarios into executable test modules/sets/tests and runs a group of sets.

| Russian | English |
|---|---|
| ИсполняемыйТестовыйМодуль | ExecutableTestModule |
| ИсполняемыеНаборыМодуля | ExecutableModuleSets |
| ВыполнитьГруппуНаборовТестов | RunTestSetGroup |
| ИдентификаторТестовогоМодуля | TestModuleId |
| ИдентификаторТестовогоНабора | TestSetId |
| ИдентификаторТеста | TestId |
| СценарииВнешнейОбработки | ExternalDataProcessorScenarios |
| МетаданныеОбработки | DataProcessorMetadata |
| ВыполнитьНаборТестов | RunTestSet |
| ПередКаждымТестом | RunBeforeTestActions |
| ПослеКаждогоТеста | RunAfterTestActions |
| КонтекстСломан | IsContextBroken |
| ОтменитьТранзакциюТеста | RollbackTestTransaction |
| ЕстьОшибки | HasErrors |
| ВыполнитьТестовыйМетод | RunTestMethod |
| СкопироватьОшибкиВ | CopyErrorsTo |
| ОбработатьОшибкиЧтенияНабора | HandleSetReadingErrors |
| ОписаниеТестаСОшибкойЧтения | TestDescriptionWithReadingError |
| ТестовыйМодуль (функция) | TestModuleObject |
| ИсполняемыеНаборыПоКонтекстам | ExecutableSetsByContexts |

- **Two function/local name clashes had to be split apart**: the exported function
  `ИсполняемыйТестовыйМодуль` vs its local of the same name → `ExecutableTestModule` /
  `ExecutableModule`; the private function `МетаданныеОбработки` vs its local → `DataProcessorMetadata` /
  `ProcessorMetadata`; `КонтекстСломан` function vs local → `IsContextBroken` / `ContextBroken`.
- **The private `ПередКаждымТестом` / `ПослеКаждогоТеста` are NOT events** — they only wrap the calls to
  `YAxEventsInternal.ПередКаждымТестом` / `ПослеКаждогоТеста`. Named `RunBeforeTestActions` /
  `RunAfterTestActions` on purpose: keeping them as `BeforeEachTest` / `AfterEachTest` would collide with
  the English event names planned in step 2.3.3.
- Platform names verified by existing translated code, not guessed: `TransactionActive`,
  `BeginTransaction`, `RollbackTransaction` (all three already used in `YAxAssertions` /
  `YAxTestDataInternal`), `CurrentUniversalDateInMilliseconds` (`YAxCommon`), `YAxCollections.CopyArray`,
  `RefreshReusableValues`, `GetForm`, `ExternalDataProcessors.Create`.
- **Metadata type literals translated** — these are compared against `Метаданные.Тип`, which in the English
  script variant returns English names: `"ОбщийМодуль"` → `"CommonModule"` (confirmed by the already
  translated `YAxPredicates` / `YAxPredicatesInternalClientServer`), `"ВнешняяОбработка"` →
  `"ExternalDataProcessor"`. The form path string likewise: `"ВнешняяОбработка.%1.Форма"` →
  `"ExternalDataProcessor.%1.Form"`.
- **`Item.Value` for structure iteration**: `Для Каждого Элемент Из НаборыКонтекстов` iterates a
  `Structure`, so `Элемент.Значение` → `Item.Value` (not `.Meaning`).
- **One pre-existing SU1 warning kept** on `GetForm(StrTemplate("ExternalDataProcessor.%1.Form", …))` —
  "Using non-recommended method". The original called the equally deprecated `ПолучитьФорму`; the call is
  needed to obtain the form *object* synchronously on the client, and replacing it with `OpenForm` would
  be a behaviour redesign, not a translation. Inherited limitation, documented rather than chased.
- **`// BSLLS:…-off/on` directives kept** around `BeginTransaction` / `RollbackTransaction`: they are
  bsl-language-server only and suppress nothing in EDT, but they record the author's deliberate
  transaction misuse. Unlike the dead `//@skip-check` in `YAxRunnerInternalClient` there is no real marker
  behind them, so removing them would only lose information.
- Structure keys kept Russian (deferred pass): `НаборыТестов`, `Тесты`, `Режим`, `Выполнять`, `Статус`,
  `Ошибки`, `ТипОшибки`, `ДатаСтарта`, `Длительность`, `Метод`, `Параметры`, `КонтекстВызова`,
  `НомерВНаборе`, `Метаданные`, and the metadata-description keys `Тип`, `Имя`,
  `КлиентУправляемоеПриложение`, `КлиентОбычноеПриложение`, `Сервер`.
- 13 qualified call sites updated in 4 modules: `YAxEventsInternal` (3), `YAxRunnerInternalClient` (5),
  `YAxRunnerInternalServer` (3), `YAxRunnerInternalServerCall` (2). 0 stale references.

## YAxRunnerInternalServer (78 lines)

Server-side storage of the loaded test scenarios (a `Map` of id → module/set/test placed in the temp
storage, addressed through the global context).

| Russian | English |
|---|---|
| СерверноеХранилищеТестов | ServerTestStorage |
| СохранитьИнформациюОТестовыхСценариях | SaveTestScenarioInfo |
| ИмяКонтекстаХранилище | TestStorageContextName |

- **`SaveTestScenarioInfo` here is a different method from the one in `YAxRunnerInternalServerCall`** —
  same Russian name in the original, different modules. Both were translated to the same English name,
  which is fine (they are qualified), but the call-site sweep must not cross the boundary: the search
  pattern was `YAxRunnerInternalServer\.` so that `YAxRunnerInternalServerCall.` never matched.
- Local `Модуль` renamed `ModuleCopy` on purpose: it holds `CopyStructure(ОсновнойМодуль, False)` (a shallow
  copy whose `НаборыТестов` is cleared afterwards), and the original name hid that it is a copy, not the
  source module.
- The context slot name stays Russian: `Return "ХранилищеТестовыхСценариев";` — it is a context key looked
  up by name in `YAxContextInternal`, i.e. part of the deferred key pass, not an identifier.
- Platform names: `GetFromTempStorage`, `PutToTempStorage`, `New UUID`, `New Map` + `.Insert`,
  `TransactionActive`, `Raise`.
- **Two doc-comment references fixed** in `YAxRunnerInternalServerCall` (`см. YAxRunnerInternalServer.СерверноеХранилищеТестов`
  ×2) — leaving them would have produced SU17 on a renamed member. Order matters: the call with `(`
  was replaced first, then the bare name with `replace_all` hit only the doc lines.
- 5 references updated in 2 modules (`YAxEventsInternal` ×1 code, `YAxRunnerInternalServerCall` ×2 code +
  ×2 doc). 0 stale references.

## YAxRunnerInternalServerCall (80 lines)

Server-call wrappers: the client calls these, they run on the server against the server-side test storage.

| Russian | English |
|---|---|
| ВыполнитьГруппуНаборовТестов | RunTestSetGroup |
| СохранитьИнформациюОТестовыхСценариях | SaveTestScenarioInfo |
| СоздатьВнешнююОбработку | CreateExternalDataProcessor |
| СценарииВнешнейОбработки | ExternalDataProcessorScenarios |

- **`RunTestSetGroup` and `SaveTestScenarioInfo` here deliberately carry the same English names as their
  counterparts in `YAxRunnerInternalClientServer` / `YAxRunnerInternalServer`**: each pair is the client and
  the server half of one operation, and the original used one Russian name for both. They are always
  called qualified, so there is no ambiguity.
- `ВнешниеОбработки.Подключить` → **`ExternalDataProcessors.Attach`** (marker-verified: the manager method
  resolves; note it is `Attach`, not `Connect`).
- `ИнформацияОбОшибке` doc type → `ErrorInfo`; `Знач` → `Val` on all four parameters of `RunTestSetGroup`
  (kept, since these are cross-context calls).
- Doc links updated together with the code: `см. YAxRunnerInternalServer.ServerTestStorage` ×2 — the
  reference had already been fixed in the previous step, so this module validated clean immediately.
- Still-Russian callee left untouched: `YAxExternalDataProcessorsInternalServer.СкомпилироватьВнешнююОбработку`
  (target module not translated yet).
- 4 qualified call sites updated in `YAxRunnerInternalClient`. 0 stale references.

## YAxRunnerInternalGlobal (55 lines)

A **global** common module (`<global>true</global>`): its exported procedures live in the global namespace and
are dispatched by a bare name, so procedure names here are a run-time contract.

| Russian | English |
|---|---|
| ЮТОпросВебСокетСоединения | YAxWebSocketPolling |
| ЮТОтложенныйЗапускОбработчикаИсполненияТестов | YAxDeferredRunTestExecutionHandler |
| ЮТОтложенныйЗапускСледующегоОбработчикаИсполненияТестов | YAxDeferredRunNextTestExecutionHandler |
| ЮТВосстановлениеРаботыПослеГлобальнойОшибки | YAxRecoverAfterGlobalError |

- **The `YAx` prefix in the procedure names is kept deliberately.** It is not decoration: these procedures
  are called by a bare string from the global context
  (`ОтложенныйВызов("YAxWebSocketPolling")`), and the prefix is what keeps them from colliding with other
  names in that namespace. Dropping it during a "cleanup" would break the dispatch silently.
- Verified `<global>true</global>` in `YAxRunnerInternalGlobal.mdo` before touching the names — that is what
  makes a bare-name string resolve at all.
- **The debt opened in `YAxRunnerInternalClient` is closed**: the three deferred-call strings there were
  renamed in the same step as these procedures.
- `ЮТОпросВебСокетСоединения` turned out to have **two more string references** in
  `YAxExternalTestRunInternalClient` (`ОтложенныйВызов("…", ЗадержкаОтложеннойОбработки)` and
  `ОтложенныйВызов("…", 1)`) — found by grepping the name across the repo, not by following qualified
  calls. Five string literals in two modules were updated in total.
- A short `NOTE ON PROCEDURE NAMES` block was added at the top of the region: without it the `YAx` prefix
  looks like a leftover and the string contract is invisible.
- Still-Russian callees kept (targets not translated yet): `YAxExternalTestRunInternalClient.ОпросСообщенийВебСокетВК`,
  `YAxTestExecutionStateInternal.ТекущееСостояние`, `YAxAsyncProcessingInternalClient.CallHandler` /
  `.ВызватьСледующийОбработчик`.
- Structure keys kept Russian: `Обработчик`, `Результат`, `ПараметрыИсполнения`.

## YAxTestsInternal (326 lines)

Test registration API: test sets, tests, dependencies, execution settings and report properties.

| Russian | English |
|---|---|
| ДобавитьТестовыйНабор | AddTestSet |
| ДобавитьТест | AddTest |
| ДобавитьКлиентскийТест | AddClientTest |
| ДобавитьСерверныйТест | AddServerTest |
| УстановитьНастройкуИсполнения | SetExecutionSetting |
| ДобавитьЗависимость | AddDependency |
| СПараметрами | WithParameters |
| УстановитьПредставление | SetPresentation |
| ДобавитьТег | AddTag |
| КонтекстыВызоваКлиента | ClientCallContexts |
| ОписаниеМодуля | ModuleDescription |
| Контекст | RegistrationContext |
| ТекущийЭлемент | CurrentItem |
| СвойствоОтчета | ReportProperty |
| СвойстваОтчета | ReportProperties |
| НовоеОписаниеТестовогоМодуля | NewTestModuleDescription |
| КонтекстыВызоваПоУмолчанию | DefaultCallContexts |
| ОписаниеТеста | TestDescription |
| ЭтоОписаниеТеста | IsTestDescription |
| ДобавитьТестВНабор | AddTestToSet |
| ИнициализироватьКонтекст | InitializeContext |
| НормализованныеКонтексты | NormalizedContexts |
| ИмяКонтекста | ContextName |

- **`ПередЧтениемСценариевМодуля` / `ПослеЧтенияСценариевМодуля` kept Russian** — they are event
  handlers resolved by `YAxEventsInternal.CallEventHandlers` via `ModuleMethodExists(Module, EventName)`,
  i.e. the same string contract as the other events (step 2.3.3). Only their region became `EventHandlers`.
- `Контекст()` / `ТекущийЭлемент()` are functions that clash with the locals of the same name used
  throughout the module → `RegistrationContext()` / `CurrentItem()` with locals `Context` / `Item`.
  Likewise the local `НормализованныеКонтексты` inside `WithParameters` → `NormalizedList`, because the
  function of that name is `NormalizedContexts`.
- `//@skip-check constructor-function-return-section` above `RegistrationContext()` / `CurrentItem()` kept:
  it is bsl-language-server only and hides nothing in EDT.

### ⚠ `.Свойство(` is invisible to markers — a real trap

`Структура.Свойство(...)` is `Property(...)` in the English variant, but when the receiver is typed
`Arbitrary` (which it is for every context structure here) **EDT validates nothing** and the module reports
0 markers while failing at run time.

Found by translating this module: 23 occurrences of `.Свойство(` in 9 common modules. Fixed in the two that
were already translated — `YAxTestsInternal` (4) and `YAxRunnerInternalClientServer` (3); the remaining 16
live in modules not yet translated (`YAxCodeGeneratorInternalServer` 2, `YAxContextInternal` 1,
`YAxMetadataInternalServerCall` 3, `YAxReportAllureInternalClient` 2, `YAxReportInternal` 3,
`YAxReportJUnitInternalClient` 4, `YAxTestExecutionLogInternal` 1) and are fixed as each is translated.
Re-grep `.Свойство(` after every module — the marker will never tell you.

### SU13/SU18/SU57 on a documented getter — what actually resolves it

`ModuleDescription()` returns `RegistrationContext().ОписаниеМодуля`, and the doc of `RegistrationContext()`
declared that member as `see YAxFactoryInternal.TestModuleDescription`. In the Russian original the link was
`см. …`, which the validator does not resolve as a type — in English `see …` **is** resolved, so EDT inferred
the exact structure from the constructor's own doc and then demanded that this function's `Returns` section
declare every inferred property with exactly matching types. Declaring them plainly (`Structure`) failed with
"not returning"; copying the constructor's declarations failed with SU17 (`YAxFactoryInternal.ModuleMetadataDescription`
does not exist — it is `YAxFactory.ModuleMetadataDescription`).

What resolved it: drop the constructor link from `RegistrationContext()` / `CurrentItem()` docs
(`* ОписаниеМодуля - Structure - Test module description`) and declare a plain
`//  Structure - Test module description` in `ModuleDescription()`. Lesson: in the English variant a `see`
link is a *type assertion*, so do not point docs at constructors unless the property list is mirrored exactly.

- 20 qualified call sites updated in 5 modules: `YAxTests` (16), `YAxReaderInternal` (2), `YAxAllure` (1),
  `YAxDependenciesInternal` (1). 0 stale references.
- Structure keys kept Russian: `ОписаниеМодуля`, `ТекущийНабор`, `ТекущийЭлемент`, `БазовыйТест`,
  `НастройкиВыполнения`, `Зависимости`, `Параметры`, `КонтекстВызова`, `СвойстваОтчета`, `Тесты`,
  `НомерВНаборе`, `Имя`, `Представление`, `Теги`; context slot name `"КонтекстРегистрацияТестов"`.

## YAxTestExecutionStateInternal (171 lines)

Holds the test-run state in an exported **application module variable**, not in a module of its own.

| Russian | English |
|---|---|
| ТекущееСостояние | CurrentState |
| УстановитьЗначениеСостоянияЭтапа | SetStageStateValue |
| УдалитьЗначениеСостоянияЭтапа | DeleteStageStateValue |
| ЗначениеСостоянияЭтапа | StageStateValue |
| ПоследняяОшибкаЭтапа | LastStageError |
| Зацикливание | IsLooping |
| ИнициализироватьСостояние | InitializeState |
| СброситьСостояние | ResetState |
| НовоеСостояниеИсполненияТестов | NewTestExecutionState |

- **`ЮТТекущееСостояниеИсполненияТестов` → `YAxCurrentTestExecutionState`** is declared in
  `Configuration/ManagedApplicationModule.bsl` and `Configuration/OrdinaryApplicationModule.bsl`
  (`Перем … Экспорт`) and is therefore visible by bare name from every module — that is why this module
  references it without a qualifier and carries `//@skip-check undefined-variable`. Both declarations were
  renamed in the same step as the uses; renaming only the uses would have made the state silently read
  `Undefined`.
- Those two application modules are deliberately **bilingual**: each event is subscribed twice, once with the
  Russian name (`&После("ПриНачалеРаботыСистемы")`) and once with the English one (`&After("OnStart")`),
  because the extension is installed into configurations of either script variant. Translating their keywords
  is a Configuration-phase decision, not a per-module one — only the variable name changed here.
- Region names: the standard English top-level regions are **`Public`, `Internal`, `Private`**.
  `#Region InternalProgramInterface` and `#Region InternalProceduresAndFunctions` both raise SU72 + SU66;
  `Internal` is for the exported service API, `Private` for internal procedures.
- SU13 on a constructor's `Returns` list has two traps, both hit here:
  1. members created by the string form `New Structure("A, B, C")` are **not** counted as returned — the check
     reports "not returning" for every one of them. Build the structure with explicit `Insert` calls instead.
  2. the declared type must literally include `Undefined` when the inserted value is Undefined — `Arbitrary`
     alone is not enough ("missing returning types Undefined"); write `Arbitrary, Undefined`.
- Structure keys kept Russian: `Обработчик`, `ПараметрыИсполнения`, `Результат`, `Состояние`,
  `СчетчикЗацикливания`, `Ошибка`.
- Call sites updated: `YAxReaderInternalClient` (15), `YAxRunnerInternalClient` (8, one of them a comment),
  `YAxRunnerInternalGlobal` (3), `YAxAsyncProcessingInternalClient` (1 — module still Russian, only the
  qualified call followed the rename).
- Open debt (Phase 3): `tests/.../ОМ_ЮТИсполнительСлужебныйКлиент` and `ОМ_ЮТСостояниеИсполненияТестовСлужебный`
  still read/write `ЮТТекущееСостояниеИсполненияТестов` — these are mocks of this very module.

## YAxTestExecutionLogInternal (84 lines)

Test log storage on top of `YAxUnit.TestContext()`.

| Russian | English |
|---|---|
| ДобавитьСообщение | AddMessage |
| ДобавитьОшибку | AddError |
| ДобавитьПредупреждение | AddWarning |
| Записи | Entries |
| ДобавитьЗапись | AddEntry |

- The log array is stored under the **Russian** key `"Лог"` (structure-keys pass) — both in
  `StructureValue(..., "Лог")` and in `Property("Лог", ...)` / `Insert("Лог", ...)`.
- `Свойство("Лог", Ошибки)` here is a **by-ref out parameter** call: the second argument is filled by the
  method, so it must stay a variable (`Property("Лог", LogEntries)`), not an expression.
- The local `Ошибки` was renamed `LogEntries` — in the original it held log entries, not errors, and the
  English name made that misnaming obvious.
- `#Если Сервер Тогда` → `#If Server Then`; `#Иначе` → `#Else`; `#КонецЕсли` → `#EndIf`.
- Still-Russian callee kept: `YAxContextInternal.КонтекстТеста(True)` (target not translated yet).
- Call sites updated: `YAxErrorRegistrationInternal.Записи` → `.Entries` (1), `YAxUnit` `.ДобавитьСообщение` /
  `.ДобавитьПредупреждение` (2). `.ДобавитьОшибку` has no call sites.

## YAxExecutionContextInternalClientServer (95 lines)

Switches the execution context (module → set → test) on engine events.

| Russian | English |
|---|---|
| УстановитьКонтекстИсполнения | SetExecutionContext |

- **Seven of the eight procedures keep their Russian names** — `ИнициализацияКонтекста`, `ПередВсемиТестами`,
  `ПередТестовымНабором`, `ПередКаждымТестом`, `ПослеКаждогоТеста`, `ПослеТестовогоНабора`, `ПослеВсехТестов`
  are event handlers looked up by name via `YAxEventsInternal` (`ModuleMethodExists(Module, EventName)`),
  not called by a qualified reference. A `NOTE ON HANDLER NAMES` block was added at the top of the region so
  the next reader does not "finish the job" by renaming them and silently break the dispatch.
- Only `УстановитьКонтекстИсполнения` is a real procedure → `SetExecutionContext`; it has exactly one
  external call site (`YAxRunnerInternalClientServer`), updated in the same step.
- Parameters `ТестовыйМодуль` / `Набор` / `Тест` → `TestModule` / `TestSet` / `Test`; local `Уровни` →
  `Levels`, `КонтекстИсполнения` → `ExecutionContext`, `ОписаниеСобытия` → `EventDescription`,
  `ДанныеКонтекста` → `ContextData`.
- Structure keys kept Russian: `Модуль`, `Набор`, `Тест`, `Уровень`, `Тест`, `НаборТестов`, `Модуль`
  (the last three are the keys of `YAxFactory.ExecutionLevels()`).
- `#Если Сервер ИЛИ ТолстыйКлиентОбычноеПриложение ИЛИ ТолстыйКлиентУправляемоеПриложение Тогда` →
  `#If Server Or ThickClientOrdinaryApplication Or ThickClientManagedApplication Then`; a wrong global
  method name (`GetUserMessages`) would have been reported, so the clean marker run confirms it.
- Still-Russian callees kept: `YAxContextInternal.КонтекстИсполнения` / `.ИмяКонтекстаИсполнения` /
  `.УстановитьКонтекстМодуля` / `.УстановитьКонтекстНабораТестов` / `.УстановитьКонтекстТеста`.

## YAxEnvironmentInternalClientServer (166 lines)

Environment snapshot: platform, configuration, extensions, script variant.

| Russian | English |
|---|---|
| ОписаниеОкружения | EnvironmentDescription |
| ОписаниеСерверногоОкружения | ServerEnvironmentDescription |
| Платформа | Platform |
| ЭтоФайловаяБаза | IsFileInfobase |

- **String dispatch repaired**: `CallConfigurationFunctionOnServer("ЮТОкружениеСлужебныйКлиентСервер",
  "ОписаниеСерверногоОкружения")` → `("YAxEnvironmentInternalClientServer", "ServerEnvironmentDescription")`.
  No static check validates either string — the phase 1 module rename had already broken it silently.
- `Инициализация(ПараметрыЗапуска)` **kept Russian** — event handler (step 2.3.3); its parameter became
  `LaunchParams`.
- Region layout changed on purpose: every exported procedure (`EnvironmentDescription`, `Инициализация`,
  `Platform`, `ServerEnvironmentDescription`) is in `Internal`, `IsFileInfobase` in `Private`. The original kept
  exported procedures inside the service region, which raises SU72 in the English variant.
- **`Формат(X, "БЛ=en; БИ=ru;")` replaced with `?(IsRussianScriptVariant, "ru", "en")`**: the boolean format
  keys are localized (`БЛ`/`БИ` vs `BF`/`BT`) and a wrong key fails at run time with no marker to warn you. The
  ternary is semantically identical and removes an unverifiable artifact.
- Platform names translated here, all confirmed by a clean marker run: `Новый СистемнаяИнформация` →
  `New SystemInfo`, `.ВерсияПриложения` → `.AppVersion`, `.ТипПлатформы` → `.PlatformType`
  (`ТипПлатформы.Linux_x86` → `PlatformType.Linux_x86`), `Метаданные` → `Metadata`,
  `Метаданные.ВариантВстроенногоЯзыка` → `Metadata.ScriptVariant`,
  `Метаданные.СвойстваОбъектов.ВариантВстроенногоЯзыка.Русский` → `Metadata.ObjectProperties.ScriptVariant.Russian`,
  `Метаданные.ОбщиеМодули` → `Metadata.CommonModules`, `.РасширениеКонфигурации()` → `.ConfigurationExtension()`,
  `РасширенияКонфигурации.Получить()` → `ConfigurationExtensions.Get()`, `Расширение.Имя` → `.Name`,
  `.БезопасныйРежим` → `.SafeMode`, `.ЗащитаОтОпасныхДействий.ПредупреждатьОбОпасныхДействиях` →
  `.DangerousActionsProtection.WarnOnDangerousActions`, `УстановитьПривилегированныйРежим` →
  `SetPrivilegedMode`, `СтрокаСоединенияИнформационнойБазы` → `InfobaseConnectionString`, `Врег` → `Upper`,
  `СтрНайти` → `StrFind`, `ТекущаяДата` → `CurrentDate`.
- Function/local collision `Платформа` split: function `Platform`, local `PlatformInfo`.
- Structure keys kept Russian: `Конфигурация`, `ВерсияКонфигурации`, `ВерсияПлатформы`, `ИнформационнаяСреда`,
  `ТестовыйДвижок`, `ВерсияТестовогоДвижка`, `ВстроенныйЯзык`, `ОперационнаяСистемаКлиент`,
  `АрхитектураКлиент`, `ОперационнаяСистемаСервер`, `АрхитектураСервер`, `ФайловаяБаза`, `Расширения`,
  `ВебКлиент`, `ОбычноеПриложение`, `ТолстыйКлиент`, `ВремяЗапуска`, `ОперационнаяСистема`, `Архитектура`,
  `Имя`, `Версия`, `БезопасныйРежим`, `ЗащитаОтОпасныхДействий`; context key `"Окружение"`.
- Call sites updated: `YAxEnvironment` (`.ОписаниеОкружения` → `.EnvironmentDescription`) and
  `YAxComponentsInternalClient` (`.Платформа` → `.Platform` — that module is still Russian, so only the method
  name followed the rename).
- **Found, deliberately not fixed (out of phase)**: `ЮТОкружение.*` is a stale module name left by phase 1 and
  still referenced 22 times — `ДТОткрытиеФормСлужебныйВызовСервера` (1) and the tests project (21, across
  `ОМ_ЮТГенераторКодаСлужебныйСервер`, `ОМ_ЮТМетаданные`, `ОМ_ЮТОбщий`, `ОМ_ЮТПараметрыЗапускаСлужебный`,
  `ОМ_ЮТСтроки`, `ОМ_ЮТТестовыеДанные`, `ОМ_ЮТУтверждения`). Correct targets are
  `YAxEnvironment.EnvironmentDescription`, `.UsesEnglishPlatformLocale`, `.UsesRussianPlatformLocale`,
  `.UsesEnglishScriptVariant`, `.UsesRussianScriptVariant`, `.IsWindows`. Paid in the tests / DP phases.

## YAxAsyncProcessingInternalClient (130 lines)

Handler chain for asynchronous test-run steps.

| Russian | English |
|---|---|
| ВызватьОбработчик | CallHandler |
| ВызватьСледующийОбработчик | CallNextHandler |
| СледующийОбработчик | NextHandler |
| ТекущийОбработчик | CurrentHandler |
| ДобавитьОбработчикЦепочки | AddChainHandler |
| ЦепочкаАсинхроннойОбработки | AsyncProcessingChain |
| НовыйПустойОбработчик | NewEmptyHandler |
| ПустойОбработчик1..3 | EmptyHandler1..3 |
| ОтложенныйВызов | DeferredCall |

- **String dispatch**: `New NotifyDescription("ПустойОбработчик" + КоличествоПараметров, ...)` →
  `"EmptyHandler" + ParamsCount`. The literal and the three procedure names moved in the same step; no check
  validates that pair.
- Error-handler name `"ОбработчикОшибки"` → `"ErrorHandler"` — matches
  `YAxRunnerInternalClient.ErrorHandler(ErrorDetails, StandardProcessing, AdditionalParams)`.
- Call sites: **66 references across 11 files** were still Russian and were renamed here
  (`YAxRunnerInternalClient` 5 names, `YAxRunnerInternalGlobal` 3, `YAxComponentsInternalClient` 5,
  `YAxDependencyResolutionInternalClient` 4, `YAxDependenciesInternalClient` 3, plus `YAxFiles`,
  `YAxLaunchParametersInternal`, `YAxReportInternal`, `YAxReportAllureInternalClient`, `YAxExternalTestRunInternalClient`,
  `YAxCommon`). Zero Cyrillic qualified calls left.
- Structure keys kept Russian: `ЭтоОсновнаяЦепочкаИсполнения`, `Цепочка`, `ИндексСледующегоОбработчика`.

### ⚠ Platform English names: trust EDT markers, not the documentation

The English name in parentheses in the 1C documentation (both 8.3.27 and 8.5) **does not match the real
English variant of the platform**. Verified by marker runs in this project:

| Name | Verdict |
|---|---|
| `NotifyDescription` (type `ОписаниеОповещения`) | ✓ resolves |
| `AdditionalParameters` (property `ДополнительныеПараметры`) | ✓ resolves |
| `ShowQueryBox`, `AttachIdleHandler`, `GetUserMessages`, `SetPrivilegedMode` | ✓ resolve |
| `CallbackDescription` — what the docs say the type is called | ✗ "Type is not defined" |
| `RunCallback` — what the docs say the method is called | ✗ "not defined" |

Corroboration: the real English-script configuration `CBK_Review` (platform 8.3.27) uses
`New NotifyDescription(...)` throughout and never `CallbackDescription`, so the platform's actual table is the
one EDT models, and the documentation's parenthetical names are unreliable for this era.

**Technique that produced these answers — use it instead of guessing.** A wrong property name on an
`Arbitrary` receiver is invisible to markers (same blindness class as `.Свойство(`), so to test a name, add a
*typed* probe: `H = New NotifyDescription(...); X = H.AdditionalParameters;` and read the markers — an unknown
property is reported, a known one only yields SU30 "unused variable". For a global method, put several
candidate calls in one temporary procedure and read the markers in a single run: EDT lists every candidate it
does not know, so the surviving one is the answer. `ShowQueryBox(Undefined)` is a good control — it must
report an arity error, proving the model is healthy and the test itself is sound.

**Open item:** `ВыполнитьОбработкуОповещения(Handler, Result)` — 23 candidate names rejected
(`RunCallback`, `DoNotificationProcessing`, `ExecuteNotificationProcessing`, `RunNotificationProcessing`,
`ProcessNotification`, `HandleNotification`, `RunNotification`, `RunNotifyProcessing`, `ExecuteNotifyProcessing`,
`DoNotifyProcessing`, `RunNotificationHandler`, `ProcessCallback`, `ExecuteCallback`, `RunCallbackProcessing`,
`NotifyProcessing`, `ProcessNotify`, `RunHandler`, `DoCallbackProcessing`, `ExecuteCallbackProcessing`,
`RunNotificationCallback`, `HandleCallback`, `CallCallback`, `PerformNotification`,
`ExecuteNotificationHandler`, `CallbackProcessing`). Left as `RunCallback` (documented in 8.3.27 and 8.5) with
one error marker — a known gap of the project's platform model, to be replaced as soon as the name is confirmed

## YAxReportInternal

| Russian | English |
|---|---|
| СформироватьОтчет | GenerateReport |
| ПоддерживаемыеФорматыОтчетов | SupportedReportFormats |
| СформироватьНесколькоОтчетов | GenerateSeveralReports |
| СформироватьОтчетВФормате | GenerateReportInFormat |
| ПодготовитьИмяФайлаОтчета | PrepareReportFileName |
| МодульФормирования | ReportGeneratorModule |
| ПослеФормированияИмениФайла | AfterFileNameGenerated |
| ПослеГенерацииОдиночногоОтчета | SingleReportGenerated |
| ПослеПроверкиСуществования | AfterExistenceCheck |
| ПослеПроверкиКаталога | AfterFolderCheck |
| ПослеСозданияКаталогаОтчета | removed (see below) |
| ОповеститьОСохраненииОтчета | NotifyReportSaved |
| ДанныеОтчета.Записать | ReportData.Write |

Deferred debt: `Module.ПараметрыГенерацииОтчета()`, `ГенераторОтчета.ЗаписатьОтчет`,
`ГенераторОтчета.ДанныеОтчета` and the format-description keys (`Форматы`, `Модуль`, `Формат`,
`СамостоятельнаяЗаписьОтчета`, `ЗаписьВКаталог`, `ИмяФайлаПоУмолчанию`) stay Russian until the
report-generator modules themselves are translated.

### Finding: `НачатьСозданиеКаталога` has no discoverable English name

Twelve candidates were rejected by the EDT model: BeginCreateFolder, BeginCreatingFolder,
StartCreateFolder, BeginCreateDirectory, BeginCreatingDirectory, StartCreatingFolder,
StartCreatingDirectory, BeginFolderCreation, BeginCreatingCatalog, BeginCreateCatalog,
BeginDirectoryCreating, BeginCreatingDir. The documentation section for file operations has no
heading for this method, and the English configuration CBK_Review never calls it.
Rather than guess, the call was replaced with the confirmed synchronous `CreateDirectory`
(proved by real usage in CBK_Review, CommonForms/EmailMessageForm line 520).
Consequence: `AfterReportFolderCreated` was removed — the notification chain no longer has that
hop, and report-folder creation is now synchronous on the client.

## YAxReportInternalClientServer

| Russian | English |
|---|---|
| УникальныеТеги | UniqueTags |
| Параметр Модуль / Набор / РезультатТеста | Module / Suite / TestResult |

Kept Russian: the `Теги` key read by dot access from the module, suite and test-result
structures — structure keys move in the dedicated pass.
from the English syntax assistant of the Конфигуратор.

---

## Batch 2026-11-29 — dependencies and context

### Correction: `НачатьСозданиеКаталога` DOES have an English name

The earlier finding above ("no discoverable English name") is wrong. The contents list of the
documentation file "Процедуры и функции работы с файлами" gives
`НачатьСозданиеКаталога (BeginCreatingDirectory)`, and that exact spelling was among the twelve
rejected candidates — so the rejection was an artifact of the probe, not evidence about the platform.
The replacement by synchronous `CreateDirectory` stands (it is the behaviour actually in use), but the
reason recorded above is inaccurate: the asynchronous variant exists.

### Names confirmed from the documentation contents list (do not re-derive)

| Russian | English |
|---|---|
| НачатьПоискФайлов | BeginFindingFiles |
| НачатьПомещениеФайлов | BeginPuttingFiles |
| НачатьПомещениеФайловНаСервер | BeginPutFilesToServer |
| НачатьСозданиеКаталога | BeginCreatingDirectory |
| ОписаниеПередаваемогоФайла | TransferableFileDescription |
| ОписаниеПереданногоФайла | TransferredFileDescription |
| ОписаниеПередаваемогоФайла.Хранение | TransferableFileDescription.Location |

Trap: `Передаваемого` and `Переданного` are two different platform objects with different English
names. `TransferableFileDescription` is the upload one.

### Exception to the keys-stay-Russian rule: keys that mirror platform properties

In `YAxDependencyResolutionInternalClient` the transport structure `New Structure("Имя, Хранение, ПолноеИмя")`
was translated to `"Name, Location, FullName"`. Reason: it is filled by
`FillPropertyValues(FileDescription, File)` from a platform object whose properties are English in the
English script variant (`Name`, `Location`). With Russian keys nothing is copied, the server receives an
empty storage address and the dependency fails silently — with zero markers on both sides.
Rule: a key whose only purpose is to match a platform object's property name is translated with the code;
framework data-contract keys stay Russian.

### YAxDependenciesInternal

| Russian | English |
|---|---|
| ДанныеЗависимости | DependencyData |
| ДобавитьЗависимостьПриРегистрации | AddDependencyOnRegistration |
| КлючЗависимости | DependencyKey |
| ПредставлениеЗависимости | DependencyPresentation |
| УникальнаяЗависимость | UniqueDependency |
| РезультатРазрешенияЗависимости | DependencyResolutionResult |
| КонтекстРазрешенныеЗависимости | ResolvedDependenciesContext |
| ИмяКонтекстаРазрешенныеЗависимости | ResolvedDependenciesContextName |
| ИмяКонтекстаДанныеЗависимостей | DependenciesDataContextName |
| ИнициализацияКонтекста | kept Russian (event contract) |

Context name strings (`"КонтекстРазрешенныеЗависимости"`, `"КонтекстДанныеЗависимостей"`) stay Russian —
they are context keys, pending the key pass.

### YAxDependenciesInternalServerCall

`РазрешитьЗависимость` → `ResolveDependency`; the `СохраняемыйКонтекст*` keys stay Russian.

### YAxDependenciesInternalClient

| Russian | English |
|---|---|
| РазрешитьЗависимости | ResolveDependencies |
| ДедупликацияЗависимостей | DeduplicateDependencies |
| СобратьЗависимости | CollectDependencies |
| СобратьЗависимостиОбъекта | CollectObjectDependencies |
| ДедупликацияЗависимостейОбъекта | DeduplicateObjectDependencies |
| РазрешитьЗависимостьАсинхронно | ResolveDependencyAsync |
| РазрешитьЗависимость | ResolveDependency |
| ОбработатьРезультатРазрешенияЗависимости | HandleDependencyResolutionResult |
| СохранитьРезультатРазрешенияЗависимости | StoreDependencyResolutionResult |
| ПослеОбработкиЗависимостей | AfterDependenciesProcessed |
| ПроверкаРазрешенныхЗависимостей | CheckResolvedDependencies |
| УстановитьОшибкиВ | SetErrorsTo |
| ОписаниеОшибкиПропуска | SkipErrorDescription |
| Отладка / Ошибка (helpers) | DebugLog / LogError |

`NotifyDescription` string literals were renamed together with the procedures. The `_` placeholder
parameter of the notification handlers was named `NotifyResult` — `_` triggers SU27 (length and
leading underscore).

### YAxDependencyResolutionInternalClient

| Russian | English |
|---|---|
| ФайлыПроекта | ProjectFiles |
| ОбработчикПроверкиСуществования | ExistenceCheckHandler |
| ОбработчикПроверкиКаталога | FolderCheckHandler |
| ОбработчикРезультатовПоиска | SearchResultHandler |
| ОбработчикПереместитьФайлы | MoveFilesHandler |
| ОбработчикПеремещения | TransferHandler |
| ИсключитьКаталоги | ExcludeFolders |
| ДобавитьОбработчикЦепочки | AddChainHandler |
| ПрерватьОбработку | AbortProcessing |

The chain handler names are strings passed to `AddChainHandler` and must match the procedure names.
The temp folder name `"КаталогПроекта"` became `"ProjectFolder"`.

### YAxDependencyResolutionInternalServerCall

`ПоместитьФайлыВРабочийКаталог` → `PutFilesToWorkFolder`, `ФабрикаXDTO` → `XDTOFactory`,
`ФайлыПроектаРабочийКаталог` → `ProjectFilesWorkFolder`. The `"Фабрика"` context key stays Russian.
Dependency method strings in `YAxDependencies` updated to `...InternalClient.ProjectFiles` and
`...InternalServerCall.XDTOFactory`.

### YAxContextInternal (facade) — mapping for later passes

| Russian | English |
|---|---|
| ИнициализироватьКонтекст | InitializeContext |
| ДанныеКонтекста | ContextData |
| ЗначениеКонтекста | ContextValue |
| УстановитьЗначениеКонтекста | SetContextValue |
| ВставитьЗначениеКонтекста | InsertContextValue |
| КонтекстТеста | TestContext |
| КонтекстНабора | SuiteContext |
| КонтекстМодуля | ModuleContext |
| ГлобальныеНастройкиВыполнения | GlobalExecutionSettings |
| КонтекстПроверки | CheckContext |
| КонтекстЧитателя | ReaderContext |
| КонтекстИсполнения | ExecutionContext |
| КонтекстИсполненияТекущегоУровня | CurrentLevelExecutionContext |
| ТекущийЭтапПрогона | CurrentRunStage |
| ПараметрыЗапуска | LaunchParameters |
| ОпцииДвижка | EngineOptions |
| ОписаниеКонтекста | ContextDescription |
| УстановитьКонтекстУтверждений | SetAssertionsContext |
| УстановитьКонтекстНабораТестов | SetTestSuiteContext |
| УстановитьКонтекстМодуля | SetModuleContext |
| УстановитьКонтекстТеста | SetTestContext |
| УстановитьКонтекстЧитателя | SetReaderContext |
| УстановитьГлобальныеНастройкиВыполнения | SetGlobalExecutionSettings |
| УстановитьТекущийЭтапПрогона | SetCurrentRunStage |
| УдалитьКонтекст | DeleteContext |
| ЭтоЭтапТестовогоПрогона | IsTestRunStage |
| ЭтоЭтапРегистрацииТестов | IsTestRegistrationStage |
| ИмяКонтекста* | *ContextName |

All qualified call sites across 29 modules were updated in the same step. Context key strings
(`"КонтекстУтверждения"`, `"КонтекстНабора"`, `"КонтекстМодуля"`, `"КонтекстТеста"`, `"КонтекстЧитателя"`,
`"ГлобальныеНастройкиВыполнения"`, `"КонтекстИсполнения"`, `"КонтекстПараметрыЗапуска"`,
`"КонтекстОпцииДвижка"`, `"КонтекстЭтапПрогона"`) stay Russian, pending the key pass.

`YAxContextInternal.ИнициализацияКонтекста` stays Russian — it is dispatched by `YAxEventsInternal`.
In the facade itself `.Свойство(` → `.Property(` was applied (see the earlier note on this trap).

