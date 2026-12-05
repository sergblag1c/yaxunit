# Phase 1 — Metadata renames (checklist)

Детальный план Фазы 1: переименование объектов метаданных расширения `YAXUNIT` (проект `yaxunit`).

## Правила

- Переименовываем **по одному** объекту за вызов `1C_EditMetadata renameObject`, с отчётом после каждого.
- **Не прерывать** вызов переименования (прерывание оставляет `Module.bsl` в старой папке — проверено).
- Имена берутся из `documentation/translation-glossary.md`; `(?)` — на согласование.
- После переименования EDT сам обновляет ссылки внутри проекта `yaxunit` (в `tests`/`smoke` — отдельно, Фаза 3).
- Подсистемы: переименовывать **снизу вверх** (сначала вложенные, потом родительские), чтобы FQN не «плыли».
- Вложенные подсистемы `renameObject` не берёт (только верхний уровень), а `renameChild` подсистемы не поддерживает. Рецепт: `moveSubsystem` на верхний уровень → `renameObject` → `moveSubsystem` обратно под родителя.
- Статус обновляем здесь: `[ ]` → `[x]` сразу после успешного переименования.

## Прогресс

- Всего объектов: **190**
- Переименовано: **190** (20 подсистем + 112 общих модулей + 17 обработок + 14 картинок + 26 макетов)

## Подсистемы (20)

- [x] `Subsystem.ЮТПубличный` → `YAxPublic`
- [x] `Subsystem.YAxPublic.ГенерацияКода` → `CodeGeneration`
- [x] `Subsystem.ЮТКодогенерация` → `YAxCodeGeneration`
- [x] `Subsystem.ЮТПодключаемыеМодули.ОбработчикиСобытий.ИсполнениеТестов` → `TestExecution`
- [x] `Subsystem.ЮТПодключаемыеМодули.ОбработчикиСобытий.Инициализация` → `Initialization`
- [x] `Subsystem.ЮТПодключаемыеМодули.ОбработчикиСобытий.ЗагрузкаТестов` → `TestLoading`
- [x] `Subsystem.ЮТПодключаемыеМодули.ОбработчикиСобытий` → `EventHandlers`
- [x] `Subsystem.ЮТПодключаемыеМодули.ФормированиеОтчета` → `ReportGeneration`
- [x] `Subsystem.ЮТПодключаемыеМодули.ТестовыеДанные` → `TestData`
- [x] `Subsystem.ЮТПодключаемыеМодули.ДымовыеТесты` → `SmokeTests`
- [x] `Subsystem.ЮТПодключаемыеМодули` → `YAxPlugins`
- [x] `Subsystem.ЮТДвижок.ЮТТестовыеДанные.ЮТПодражатель` → `YAxFaker` (?)
- [x] `Subsystem.ЮТДвижок.ЮТТестовыеДанные` → `YAxTestData`
- [x] `Subsystem.ЮТДвижок.ЮТУтверждения` → `YAxAssertions`
- [x] `Subsystem.ЮТДвижок.ЮТСервис` → `YAxService`
- [x] `Subsystem.ЮТДвижок.ЮТКонтекст` → `YAxContext`
- [x] `Subsystem.ЮТДвижок.ЮТМокирование` → `YAxMocking`
- [x] `Subsystem.ЮТДвижок.ЮТИсполнитель` → `YAxRunner`
- [x] `Subsystem.ЮТДвижок.ПоддержкаДымовыхТестов` → `SmokeTestSupport`
- [x] `Subsystem.ЮТДвижок` → `YAxEngine`

## Общие модули (112; 112 сделано)

- [x] `CommonModule.Мокито` → `Mockito`
- [x] `CommonModule.МокитоОбучение` → `MockitoLearning`
- [x] `CommonModule.МокитоПерехват` → `MockitoInterception`
- [x] `CommonModule.МокитоПроверки` → `MockitoVerifications`
- [x] `CommonModule.МокитоСлужебный` → `MockitoInternal`
- [x] `CommonModule.ЮТАлюр` → `YAxAllure`
- [x] `CommonModule.ЮТАсинхроннаяОбработкаСлужебныйКлиент` → `YAxAsyncProcessingInternalClient`
- [x] `CommonModule.ЮТВнешниеОбработкиСлужебныйСервер` → `YAxExternalDataProcessorsInternalServer`
- [x] `CommonModule.ЮТВнешнийЗапускТестовСлужебныйКлиент` → `YAxExternalTestRunInternalClient`
- [x] `CommonModule.ЮТГенераторКода` → `YAxCodeGenerator`
- [x] `CommonModule.ЮТГенераторКодаСлужебныйСервер` → `YAxCodeGeneratorInternalServer`
- [x] `CommonModule.ЮТДымовыеТесты` → `YAxSmokeTests`
- [x] `CommonModule.ЮТДымовыеТестыСлужебныйКлиентСервер` → `YAxSmokeTestsInternalClientServer`
- [x] `CommonModule.ЮТест` → `YAxUnit`
- [x] `CommonModule.ЮТЗависимости` → `YAxDependencies`
- [x] `CommonModule.ЮТЗависимостиСлужебный` → `YAxDependenciesInternal`
- [x] `CommonModule.ЮТЗависимостиСлужебныйВызовСервера` → `YAxDependenciesInternalServerCall`
- [x] `CommonModule.ЮТЗависимостиСлужебныйКлиент` → `YAxDependenciesInternalClient`
- [x] `CommonModule.ЮТЗапросы` → `YAxQueries`
- [x] `CommonModule.ЮТЗапросыСлужебныйВызовСервера` → `YAxQueriesInternalServerCall`
- [x] `CommonModule.ЮТЗапросыСлужебныйКлиентСервер` → `YAxQueriesInternalClientServer`
- [x] `CommonModule.ЮТЗапросыСлужебныйСервер` → `YAxQueriesInternalServer`
- [x] `CommonModule.ЮТИсключения` → `YAxExceptions`
- [x] `CommonModule.ЮТИсполнительСлужебныйВызовСервера` → `YAxRunnerInternalServerCall`
- [x] `CommonModule.ЮТИсполнительСлужебныйГлобальный` → `YAxRunnerInternalGlobal`
- [x] `CommonModule.ЮТИсполнительСлужебныйКлиент` → `YAxRunnerInternalClient`
- [x] `CommonModule.ЮТИсполнительСлужебныйКлиентСервер` → `YAxRunnerInternalClientServer`
- [x] `CommonModule.ЮТИсполнительСлужебныйСервер` → `YAxRunnerInternalServer`
- [x] `CommonModule.ЮТКоллекции` → `YAxCollections`
- [x] `CommonModule.ЮТКомпоненты` → `YAxComponents`
- [x] `CommonModule.ЮТКомпонентыСлужебныйВызовСервера` → `YAxComponentsInternalServerCall`
- [x] `CommonModule.ЮТКомпонентыСлужебныйКлиент` → `YAxComponentsInternalClient`
- [x] `CommonModule.ЮТКонструкторВариантов` → `YAxVariantBuilder`
- [x] `CommonModule.ЮТКонструкторТестовыхДанныхСлужебный` → `YAxTestDataBuilderInternal`
- [x] `CommonModule.ЮТКонтекст` → `YAxContext`
- [x] `CommonModule.ЮТКонтекстИсполненияСлужебныйКлиентСервер` → `YAxExecutionContextInternalClientServer`
- [x] `CommonModule.ЮТКонтекстСлужебный` → `YAxContextInternal`
- [x] `CommonModule.ЮТКонтекстСлужебныйВызовСервера` → `YAxContextInternalServerCall`
- [x] `CommonModule.ЮТКонтекстСлужебныйКлиент` → `YAxContextInternalClient`
- [x] `CommonModule.ЮТКонтекстТеста` → `YAxTestContext`
- [x] `CommonModule.ЮТЛогирование` → `YAxLogging`
- [x] `CommonModule.ЮТЛогированиеСлужебный` → `YAxLoggingInternal`
- [x] `CommonModule.ЮТЛогированиеСлужебныйВызовСервера` → `YAxLoggingInternalServerCall`
- [x] `CommonModule.ЮТЛогИсполненияТестаСлужебный` → `YAxTestExecutionLogInternal`
- [x] `CommonModule.ЮТМетаданные` → `YAxMetadata`
- [x] `CommonModule.ЮТМетаданныеСлужебныйВызовСервера` → `YAxMetadataInternalServerCall`
- [x] `CommonModule.ЮТМетаданныеСлужебныйКлиентСервер` → `YAxMetadataInternalClientServer`
- [x] `CommonModule.ЮТМетаданныеСлужебныйПовтИсп` → `YAxMetadataInternalCached`
- [x] `CommonModule.ЮТМетоды` → `YAxMethods`
- [x] `CommonModule.ЮТМетодыСлужебный` → `YAxMethodsInternal`
- [x] `CommonModule.ЮТМетодыСлужебныйВызовСервера` → `YAxMethodsInternalServerCall`
- [x] `CommonModule.ЮТНастройкиВыполнения` → `YAxExecutionSettings`
- [x] `CommonModule.ЮТОбщий` → `YAxCommon`
- [x] `CommonModule.ЮТОбщийСлужебный` → `YAxCommonInternal`
- [x] `CommonModule.ЮТОбщийСлужебныйВызовСервера` → `YAxCommonInternalServerCall`
- [x] `CommonModule.ЮТОкружение` → `YAxEnvironment`
- [x] `CommonModule.ЮТОкружениеСлужебныйКлиентСервер` → `YAxEnvironmentInternalClientServer`
- [x] `CommonModule.ЮТОтчетAllureСлужебныйКлиент` → `YAxReportAllureInternalClient`
- [x] `CommonModule.ЮТОтчетCTRFСлужебныйКлиент` → `YAxReportCTRFInternalClient`
- [x] `CommonModule.ЮТОтчетJSONСлужебныйКлиент` → `YAxReportJSONInternalClient`
- [x] `CommonModule.ЮТОтчетJUnitСлужебныйКлиент` → `YAxReportJUnitInternalClient`
- [x] `CommonModule.ЮТОтчетСлужебный` → `YAxReportInternal`
- [x] `CommonModule.ЮТОтчетСлужебныйКлиентСервер` → `YAxReportInternalClientServer`
- [x] `CommonModule.ЮТПараметрыЗапускаСлужебный` → `YAxLaunchParametersInternal`
- [x] `CommonModule.ЮТПодключаемыеМодулиСлужебный` → `YAxPluginsInternal`
- [x] `CommonModule.ЮТПодключаемыеМодулиСлужебныйВызовСервера` → `YAxPluginsInternalServerCall`
- [x] `CommonModule.ЮТПодражатель` → `YAxFaker` (?)
- [x] `CommonModule.ЮТПодражатель_Банки` → `YAxFaker_Banks`
- [x] `CommonModule.ЮТПодражатель_Коммерция` → `YAxFaker_Commerce`
- [x] `CommonModule.ЮТПодражатель_Компании` → `YAxFaker_Companies`
- [x] `CommonModule.ЮТПодражатель_Локация` → `YAxFaker_Location`
- [x] `CommonModule.ЮТПодражатель_Люди` → `YAxFaker_People`
- [x] `CommonModule.ЮТПодражательСлужебный` → `YAxFakerInternal`
- [x] `CommonModule.ЮТПодражательСлужебныйВызовСервера` → `YAxFakerInternalServerCall`
- [x] `CommonModule.ЮТПодражательСлужебныйПовтИсп` → `YAxFakerInternalCached`
- [x] `CommonModule.ЮТПользовательскийИнтерфейсСлужебныйКлиент` → `YAxUserInterfaceInternalClient`
- [x] `CommonModule.ЮТПредикаты` → `YAxPredicates`
- [x] `CommonModule.ЮТПредикатыСлужебныйКлиентСервер` → `YAxPredicatesInternalClientServer`
- [x] `CommonModule.ЮТПреобразованияСлужебный` → `YAxConversionsInternal`
- [x] `CommonModule.ЮТПроверкиСлужебный` → `YAxChecksInternal`
- [x] `CommonModule.ЮТРаботаСТекстом` → `YAxTextUtils`
- [x] `CommonModule.ЮТРазрешениеЗависимостейСлужебныйВызовСервера` → `YAxDependencyResolutionInternalServerCall`
- [x] `CommonModule.ЮТРазрешениеЗависимостейСлужебныйКлиент` → `YAxDependencyResolutionInternalClient`
- [x] `CommonModule.ЮТРеактивныйКлиент` → `YAxReactiveClient`
- [x] `CommonModule.ЮТРеактивныйСервер` → `YAxReactiveServer`
- [x] `CommonModule.ЮТРегистрацияОшибок` → `YAxErrorRegistration`
- [x] `CommonModule.ЮТРегистрацияОшибокСлужебный` → `YAxErrorRegistrationInternal`
- [x] `CommonModule.ЮТСлужебныйПовторногоИспользования` → `YAxInternalReusable`
- [x] `CommonModule.ЮТСобытияСлужебный` → `YAxEventsInternal`
- [x] `CommonModule.ЮТСообщенияСлужебный` → `YAxMessagesInternal`
- [x] `CommonModule.ЮТСостояниеИсполненияТестовСлужебный` → `YAxTestExecutionStateInternal`
- [x] `CommonModule.ЮТСравнениеСлужебныйВызовСервера` → `YAxComparisonInternalServerCall`
- [x] `CommonModule.ЮТСравнениеСлужебныйКлиентСервер` → `YAxComparisonInternalClientServer`
- [x] `CommonModule.ЮТСравнениеСлужебныйСервер` → `YAxComparisonInternalServer`
- [x] `CommonModule.ЮТСтроки` → `YAxStrings`
- [x] `CommonModule.ЮТТестовыеДанные` → `YAxTestData`
- [x] `CommonModule.ЮТТестовыеДанныеПереопределяемый` → `YAxTestDataOverridable`
- [x] `CommonModule.ЮТТестовыеДанныеСлужебный` → `YAxTestDataInternal`
- [x] `CommonModule.ЮТТестовыеДанныеСлужебныйВызовСервера` → `YAxTestDataInternalServerCall`
- [x] `CommonModule.ЮТТестовыеДанныеСлужебныйСервер` → `YAxTestDataInternalServer`
- [x] `CommonModule.ЮТТесты` → `YAxTests`
- [x] `CommonModule.ЮТТестыСлужебный` → `YAxTestsInternal`
- [x] `CommonModule.ЮТТипыДанныхСлужебный` → `YAxDataTypesInternal`
- [x] `CommonModule.ЮТУтверждения` → `YAxAssertions`
- [x] `CommonModule.ЮТУтвержденияИБ` → `YAxAssertionsInfobase`
- [x] `CommonModule.ЮТФабрика` → `YAxFactory`
- [x] `CommonModule.ЮТФабрикаСлужебный` → `YAxFactoryInternal`
- [x] `CommonModule.ЮТФайлы` → `YAxFiles`
- [x] `CommonModule.ЮТФильтрацияСлужебный` → `YAxFilteringInternal`
- [x] `CommonModule.ЮТЧитательСлужебный` → `YAxReaderInternal`
- [x] `CommonModule.ЮТЧитательСлужебныйВызовСервера` → `YAxReaderInternalServerCall`
- [x] `CommonModule.ЮТЧитательСлужебныйКлиент` → `YAxReaderInternalClient`

## Обработки (17; 17 сделано)

- [x] `DataProcessor.ЮТHTTPServiceRequest` → `YAxHTTPServiceRequest`
- [x] `DataProcessor.ЮТHTTPОтвет` → `YAxHTTPResponse`
- [x] `DataProcessor.ЮТHTTPСервисЗапрос` → `YAxHTTPRequest` (?)
- [x] `DataProcessor.ЮТHTTPСоединение` → `YAxHTTPConnection`
- [x] `DataProcessor.ЮТRecordSet` → `YAxRecordSet`
- [x] `DataProcessor.ЮТГенераторКода` → `YAxCodeGenerator`
- [x] `DataProcessor.ЮТГенераторКодаТестовыхДанных` → `YAxTestDataCodeGenerator`
- [x] `DataProcessor.ЮТКонструкторДвижений` → `YAxMovementBuilder`
- [x] `DataProcessor.ЮТКонструкторОбъектаXDTO` → `YAxXDTOObjectBuilder`
- [x] `DataProcessor.ЮТКонструкторТекста` → `YAxTextBuilder`
- [x] `DataProcessor.ЮТКонструкторТестовыхДанных` → `YAxTestDataBuilder`
- [x] `DataProcessor.ЮТПомощникДляСозданияТестовыхДанных` → `YAxTestDataCreationAssistant`
- [x] `DataProcessor.ЮТРедакторМакетаСТестовымиДанными` → `YAxTestDataTemplateEditor`
- [x] `DataProcessor.ЮТРедакторОбработки` → `YAxDataProcessorEditor`
- [x] `DataProcessor.ЮТРедакторТестов` → `YAxTestEditor`
- [x] `DataProcessor.ЮТСообщениеСервисаИнтеграции` → `YAxIntegrationServiceMessage`
- [x] `DataProcessor.ЮТЮнитТесты` → `YAxUnitTests`

## Общие картинки (14; 14 сделано)

- [x] `CommonPicture.ЮТЗапустить` → `YAxRun`
- [x] `CommonPicture.ЮТИмпорт` → `YAxImport`
- [x] `CommonPicture.ЮТНастройки` → `YAxSettings`
- [x] `CommonPicture.ЮТНеизвестный` → `YAxUnknown`
- [x] `CommonPicture.ЮТОшибка` → `YAxError`
- [x] `CommonPicture.ЮТПерезапуститьУпавшие` → `YAxRerunFailed`
- [x] `CommonPicture.ЮТПодсистема` → `YAxSubsystem`
- [x] `CommonPicture.ЮТПропущен` → `YAxSkipped`
- [x] `CommonPicture.ЮТРедактировать` → `YAxEdit`
- [x] `CommonPicture.ЮТСравнить` → `YAxCompare`
- [x] `CommonPicture.ЮТСтруктура` → `YAxStructure`
- [x] `CommonPicture.ЮТУпал` → `YAxFailed`
- [x] `CommonPicture.ЮТУспешно` → `YAxSuccess`
- [x] `CommonPicture.ЮТЭлементыТестов` → `YAxTestItems`

## Общие макеты (26; 26 сделано)

- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Коммерция_Категории_en` → `YAx_FakerDictionary_Commerce_Categories_en`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Коммерция_Категории_ru` → `YAx_FakerDictionary_Commerce_Categories_ru`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Коммерция_Товары_en` → `YAx_FakerDictionary_Commerce_Products_en`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Коммерция_Товары_ru` → `YAx_FakerDictionary_Commerce_Products_ru`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Компании_Наименования_ru` → `YAx_FakerDictionary_Companies_Names_ru`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Компании_ПрефиксыНаименований_ru` → `YAx_FakerDictionary_Companies_NamePrefixes_ru`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Локация_Города_en` → `YAx_FakerDictionary_Location_Cities_en`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Локация_Города_ru` → `YAx_FakerDictionary_Location_Cities_ru`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Локация_Области_en` → `YAx_FakerDictionary_Location_Regions_en`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Локация_Области_ru` → `YAx_FakerDictionary_Location_Regions_ru`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Локация_Страны_en` → `YAx_FakerDictionary_Location_Countries_en`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Локация_Страны_ru` → `YAx_FakerDictionary_Location_Countries_ru`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Локация_Улицы_en` → `YAx_FakerDictionary_Location_Streets_en`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Локация_Улицы_ru` → `YAx_FakerDictionary_Location_Streets_ru`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Люди_ЖенскиеИмена_ru` → `YAx_FakerDictionary_People_FemaleFirstNames_ru`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Люди_ЖенскиеОтчества_ru` → `YAx_FakerDictionary_People_FemaleMiddleNames_ru`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Люди_ЖенскиеФамилии_ru` → `YAx_FakerDictionary_People_FemaleLastNames_ru`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Люди_МужскиеИмена_ru` → `YAx_FakerDictionary_People_MaleFirstNames_ru`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Люди_МужскиеОтчества_ru` → `YAx_FakerDictionary_People_MaleMiddleNames_ru`
- [x] `CommonTemplate.ЮТ_СловарьПодражателя_Люди_МужскиеФамилии_ru` → `YAx_FakerDictionary_People_MaleLastNames_ru`
- [x] `CommonTemplate.ЮТMonacoEditor` → `YAxMonacoEditor`
- [x] `CommonTemplate.ЮТRegEx1CAddin` → `YAxRegEx1CAddin`
- [x] `CommonTemplate.ЮТWebSocketAddIn` → `YAxWebSocketAddIn`
- [x] `CommonTemplate.ЮТYaxUnitAddIn` → `YAxYaxUnitAddIn`
- [x] `CommonTemplate.ЮТИнформацияОбОшибке` → `YAxErrorInfo`
- [x] `CommonTemplate.ЮТОписаниеМетаданных` → `YAxMetadataDescription`

## Журнал переименований

- 2026-11-29 — `CommonModule.ЮТСтроки` → `YAxStrings` (пилот, до старта чек-листа)
- 2026-11-29 — `Subsystem.ЮТПубличный` → `YAxPublic` (вложенная `ГенерацияКода` перемещена вместе с родителем)
- 2026-11-29 — `Subsystem.YAxPublic.ГенерацияКода` → `CodeGeneration` (вынос на верхний уровень → переименование → возврат под `YAxPublic`)
- 2026-11-29 — `Subsystem.ЮТКодогенерация` → `YAxCodeGeneration`
- 2026-11-29 — `Subsystem.ЮТПодключаемыеМодули.ОбработчикиСобытий.ИсполнениеТестов` → `TestExecution` (вынос → переименование → возврат под `ОбработчикиСобытий`)
- 2026-11-29 — пакет подсистем (move → rename → move back для вложенных):
  - `ОбработчикиСобытий.Инициализация` → `Initialization`
  - `ОбработчикиСобытий.ЗагрузкаТестов` → `TestLoading`
  - `ОбработчикиСобытий` → `EventHandlers`
  - `ФормированиеОтчета` → `ReportGeneration`
  - `ТестовыеДанные` (плагины) → `TestData`
  - `ДымовыеТесты` → `SmokeTests`
  - `ЮТПодключаемыеМодули` → `YAxPlugins`
  - `ЮТДвижок.ЮТТестовыеДанные.ЮТПодражатель` → `YAxFaker`
  - `ЮТДвижок.ЮТТестовыеДанные` → `YAxTestData`
  - `ЮТДвижок.ЮТУтверждения` → `YAxAssertions`
  - `ЮТДвижок.ЮТСервис` → `YAxService`
  - `ЮТДвижок.ЮТКонтекст` → `YAxContext`
  - `ЮТДвижок.ЮТМокирование` → `YAxMocking`
  - `ЮТДвижок.ЮТИсполнитель` → `YAxRunner`
  - `ЮТДвижок.ПоддержкаДымовыхТестов` → `SmokeTestSupport`
  - `ЮТДвижок` → `YAxEngine`
- 2026-11-29 — проверка: `Configuration.mdo` и `YAxEngine.mdo` — 0 маркеров 1С (ссылки целы).
- 2026-11-29 — общие модули (по одному): `МокитоПроверки` → `MockitoVerifications`, `МокитоСлужебный` → `MockitoInternal` (применились из отменённого пакета), `ЮТАлюр` → `YAxAllure` (после обновления проекта в EDT).
- 2026-11-29 — инцидент: отменённый пакет частично применился в модели без записи на диск (модель видела `YAxAllure`, на диске — `ЮТАлюр`). Восстановлено обновлением проекта в EDT. Пакеты больше не используем.
