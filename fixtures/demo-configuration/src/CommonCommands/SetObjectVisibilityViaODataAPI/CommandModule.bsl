
&AtClient
Procedure CommandProcessing(CommandParameter, CommandExecutionParameters)
	SetObjectsVisibilityViaODataAPI();
EndProcedure


Procedure SetObjectsVisibilityViaODataAPI()
	ObjectsArray = New Array();

	For Each CatalogItem In Metadata.Catalogs Do
		ObjectsArray.Add(CatalogItem);
	EndDo;

	For Each DocumentItem In Metadata.Documents Do
		ObjectsArray.Add(DocumentItem);
	EndDo;

	For Each EnumItem In Metadata.Enums Do
		ObjectsArray.Add(EnumItem);
	EndDo;

	For Each InformationRegisterItem In Metadata.InformationRegisters Do
		ObjectsArray.Add(InformationRegisterItem);
	EndDo;

	For Each AccumulationRegisterItem In Metadata.AccumulationRegisters Do
		ObjectsArray.Add(AccumulationRegisterItem);
	EndDo;

	For Each ChartOfCharacteristicTypesItem In Metadata.ChartsOfCharacteristicTypes Do
		ObjectsArray.Add(ChartOfCharacteristicTypesItem);
	EndDo;


	For Each ConstantItem In Metadata.Constants Do
		ObjectsArray.Add(ConstantItem);
	EndDo;

	For Each DocumentJournalItem In Metadata.DocumentJournals Do
		ObjectsArray.Add(DocumentJournalItem);
	EndDo;

	SetStandardODataInterfaceContent(ObjectsArray);
EndProcedure