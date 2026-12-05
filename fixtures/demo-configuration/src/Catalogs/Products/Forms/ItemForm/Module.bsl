//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS
//



&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)

	// Set the PictureAddress attribute value.
	PictureFile = Object.PictureFile;
	If NOT PictureFile.IsEmpty() Then
		PictureAddress = GetURL(PictureFile, "FileData");
	EndIf;
	
	FillCharacteristics();
	
	SetAttributesAvailability(ThisObject);
EndProcedure

&AtServer
Procedure AfterWriteAtServer(CurrentObject, WriteParameters)
	WriteCharacteristics();
	Installed = False;
	If WriteParameters.Property("Notification", Installed) And Installed Then
		Notification = New DeliverableNotification();
		Notification.Text = "A new product has been added";
		Notification.Data = "1";
		Problems = New Array;
        NotificationsServerCall.SendNotification(Notification, Undefined, Problems);
	EndIf;
EndProcedure

&AtServer
Procedure OnReadAtServer(CurrentObject)
	
	PicturesChanged = False;
	DescriptionPictures.Clear();
	If Items.DescriptionEditingGroup.CurrentPage = Items.EditingGroup Then
		EditDescriptionAtServer();
	EndIf;
	
EndProcedure

&AtServer
Procedure DeleteDescriptionPictures()
	
	Query = New Query;
	Query.Text = 
		"SELECT
		|	Ref
		|FROM
		|	Catalog.StoredFiles
		|WHERE
		|	Owner = &Owner
		|	AND ForDescription = TRUE";

	Query.SetParameter("Owner", Object.Ref);
	Selection = Query.Execute().Select();
	While Selection.Next() Do
		FileObject = Selection.Ref.GetObject();
		If FileObject <> Undefined Then
			FileObject.Delete();
		EndIf;
	EndDo;
	
EndProcedure
	
&AtServer
Procedure BeforeWriteAtServer(Cancel, CurrentObject, WriteParameters)
	
	Var HtmlText;
	Var Attachments;

	If Items.DescriptionEditingGroup.CurrentPage = Items.EditingGroup Then
		
		EditableDescription.GetHTML(HtmlText, Attachments);
		AddressMapping = New Map();
		
		DeleteDescriptionPictures();
		For Each Attachment In Attachments Do
			
			StoredFile = Catalogs.StoredFiles.CreateItem();
			StoredFile.Owner = CurrentObject.Ref;
			StoredFile.Description = Attachment.Key;
			StoredFile.FileName = Attachment.Key;
			StoredFile.ForDescription = True;
			BinaryData = Attachment.Value.GetBinaryData();
			StoredFile.FileData = New ValueStorage(BinaryData, New Deflation());
			StoredFile.Write();
			Address = GetURL(StoredFile.Ref, "FileData");
			AddressMapping.Insert(Attachment.Key, Address);
		EndDo;		
		
		ConvertHTML(HtmlText, AddressMapping);
		
		CurrentObject.DetailedDescription = HtmlText;
		
	ElsIf PicturesChanged Then
		
		HtmlText = CurrentObject.DetailedDescription;
		
		DeleteDescriptionPictures();
		For Each DescriptionPicture In DescriptionPictures Do
			StoredFile = Catalogs.StoredFiles.CreateItem();
			StoredFile.Owner = CurrentObject.Ref;
			StoredFile.Description = DescriptionPicture.Presentation;
			StoredFile.FileName = DescriptionPicture.Presentation;
			StoredFile.ForDescription = True;
			BinaryData = GetFromTempStorage(DescriptionPicture.Value);
			StoredFile.FileData = New ValueStorage(BinaryData, New Deflation());
			StoredFile.Write();
			DeleteFromTempStorage(DescriptionPicture.Value);
			Address = GetURL(StoredFile.Ref, "FileData");
			HtmlText = StrReplace(HtmlText, DescriptionPicture.Value, Address);
		EndDo;
		
		CurrentObject.DetailedDescription = HtmlText;
	EndIf;
	PicturesChanged = False;
	DescriptionPictures.Clear();

	If CurrentObject.IsNew() Then
		WriteParameters.Insert("Notification", True);
	EndIf;

EndProcedure

&AtClient
Procedure PictureFileOnChange(Item)

	// Track the picture change and update
	// the PictureAddress attribute accordingly.
	PictureFile = Object.PictureFile;
	If NOT PictureFile.IsEmpty() Then
		PictureAddress = GetURL(PictureFile, "FileData");
	Else
		PictureAddress = "";
	EndIf;

EndProcedure

&AtClient
Procedure ProductTypeOnChange(Item)
	SetAttributesAvailability(ThisObject);
EndProcedure

&AtClient
Procedure PictureFileStartChoice(Item, ChoiceData, StandardProcessing)
	
	If Object.Ref.IsEmpty() Then
		ShowMessageBox(, "The data is not written");
		StandardProcessing = False;
		Return;
	EndIf;

EndProcedure

//////////////////////////////////////////////////////////////////////////////// 
// Form procedures and functions

//Sets the availability of the item attributes depending on whether
//a product or a service is being edited
&AtClientAtServerNoContext
Procedure SetAttributesAvailability(Form)

	ProductAttributesAvailable = Form.Object.ProductType = PredefinedValue("Enum.ProductTypes.Good");
	Form.Items.Barcode.Enabled = ProductAttributesAvailable;
	Form.Items.Supplier.Enabled = ProductAttributesAvailable;
	Form.Items.Article.Enabled = ProductAttributesAvailable;

EndProcedure

&AtClient
Procedure AddCharacteristic(Command)
	
	// Choose the characteristic type
	Handler = New NotifyDescription(
		"AddCharacteristicCompletion",
		ThisObject);
	OpenForm("ChartOfCharacteristicTypes.CharacteristicTypes.Form",
		,,,,, Handler, FormWindowOpeningMode.BlockEntireInterface);
EndProcedure

&AtClient
Procedure AddCharacteristicCompletion(CharacteristicType, Parameters) Export
	If CharacteristicType = Undefined Then
		Return;
	EndIf;	 
	
	// Check whether it already exists
	If CharacteristicsDescription.FindRows(
		 New Structure("CharacteristicType", CharacteristicType)).Count() > 0 Then
		 ShowMessageBox(, "The characteristic already exists!");
		 Return;
	EndIf;	 
	
	// Add the characteristic type to the form
	AddCharacteristicAtServer(CharacteristicType);
EndProcedure

&AtClient
Procedure DeleteCharacteristic(Command)
	
	// Choose the type to delete
	TypeList = New ValueList;
	For Each CharacteristicDescription In CharacteristicsDescription Do
		
		ListElement = TypeList.Add();
		ListElement.Value = CharacteristicDescription.GetID();
		ListElement.Presentation = String(CharacteristicDescription.CharacteristicType);
		
	EndDo;
	Handler = New NotifyDescription(
		"DeleteCharacteristicCompletion", ThisObject);
	TypeList.ShowItemChoice(Handler, "Delete characteristic:");

EndProcedure

&AtClient
Procedure DeleteCharacteristicCompletion(SelectedItem, Parameters) Export
	// Check the selection
	If SelectedItem = Undefined Then
		Return;
	EndIf;	
	
	// Perform the deletion
	DeleteCharacteristicAtServer(SelectedItem.Value);
EndProcedure

&AtServer
Procedure FillCharacteristics()

	// Add the attributes
	Query = New Query;
	Query.Text = 
		"SELECT
		|	Types.Ref,
		|	Types.Code,
		|	Types.Description,
		|	Types.ValueType,
		|	Characteristics.Object,
		|	Characteristics.CharacteristicType,
		|	Characteristics.Value
		|FROM
		|	ChartOfCharacteristicTypes.CharacteristicTypes AS Types
		|		LEFT JOIN InformationRegister.Characteristics AS Characteristics
		|		ON (Characteristics.CharacteristicType = Types.Ref)
		|WHERE
		|	Characteristics.Object = &Object
		|AUTOORDER";
	Query.SetParameter("Object", Object.Ref);
	Result = Query.Execute();
	DetailedRecords = Result.Select();
	AddedAttributes = New Array();
	While DetailedRecords.Next() Do
		
		Attribute = New FormAttribute(
			"Characteristic" + DetailedRecords.Code,
			DetailedRecords.ValueType); 
		Attribute.SavedData = True;	
		AddedAttributes.Add(Attribute);
		
	EndDo;
	ChangeAttributes(AddedAttributes);

	// Add the elements, fill the data and add the characteristic descriptions
	DetailedRecords = Result.Select();
	While DetailedRecords.Next() Do
		Element = Items.Add(
						  "Characteristic" + DetailedRecords.Code,
						  Type("FormField"), Items.CharacteristicsGroup); 	
		Element.Kind = FormFieldType.InputField;
		Element.Title = DetailedRecords.Description;
		Element.DataPath = "Characteristic" + DetailedRecords.Code;
		
		ChoiceParametersArray = New Array();
		ChoiceParametersArray.Add(New ChoiceParameter("Filter.Owner", DetailedRecords.Ref));
		Element.ChoiceParameters = New FixedArray(ChoiceParametersArray);
		
		CharacteristicDescription = CharacteristicsDescription.Add();
		CharacteristicDescription.CharacteristicType = DetailedRecords.Ref;
		CharacteristicDescription.AttributeName = "Characteristic" + DetailedRecords.Code;

		ThisObject["Characteristic" + DetailedRecords.Code] = DetailedRecords.Value;
		
		
	EndDo;

EndProcedure

&AtServer
Procedure AddCharacteristicAtServer(CharacteristicType)
	
	// Add the attribute
	AddedAttributes = New Array();
	Attribute = New FormAttribute("Characteristic" + CharacteristicType.Code,
			CharacteristicType.ValueType); 
 	Attribute.SavedData = True;	
	AddedAttributes.Add(Attribute);
	ChangeAttributes(AddedAttributes);
	
	// Add the element and fill the data
	Element = Items.Add(
					  "Characteristic" + CharacteristicType.Code,
					  Type("FormField"), Items.CharacteristicsGroup); 	
	Element.Kind = FormFieldType.InputField;
	Element.Title = CharacteristicType.Description;
	Element.DataPath = "Characteristic" + CharacteristicType.Code;
	
	ChoiceParametersArray = New Array();
	ChoiceParametersArray.Add(New ChoiceParameter("Filter.Owner", CharacteristicType));
	Element.ChoiceParameters = New FixedArray(ChoiceParametersArray);
	
	// Add the characteristic description
	CharacteristicDescription = CharacteristicsDescription.Add();
	CharacteristicDescription.CharacteristicType = CharacteristicType;
	CharacteristicDescription.AttributeName = "Characteristic" + CharacteristicType.Code;
	
	// Make the new element current
	CurrentItem = Element;
	
EndProcedure

&AtServer
Procedure DeleteCharacteristicAtServer(CharacteristicID)
	
	CharacteristicDescription = CharacteristicsDescription.FindByID(CharacteristicID);
	AttributeName = CharacteristicDescription.AttributeName;
	
	// Delete the description
	CharacteristicsDescription.Delete(CharacteristicDescription);
	
	// Delete the element
	Items.Delete(Items.Find(AttributeName));
	
	// Delete the attribute
	DeletedAttributes = New Array();
	DeletedAttributes.Add(AttributeName);
	ChangeAttributes(, DeletedAttributes);
	
	
EndProcedure

&AtServer
Procedure WriteCharacteristics()

	// Build a record set with the new characteristic values
	RecordSet = InformationRegisters.Characteristics.CreateRecordSet();
	RecordSet.Filter.Object.Set(Object.Ref);
	For Each CharacteristicDescription In CharacteristicsDescription Do
		
		Record = RecordSet.Add();
		Record.Object = Object.Ref;
		Record.CharacteristicType = CharacteristicDescription.CharacteristicType;
		Record.Value = ThisObject[CharacteristicDescription.AttributeName];
		
	EndDo;
	
	// Write the record set
	RecordSet.Write();

EndProcedure

&AtClient
Procedure RefreshPicture(Command)

	Items.Picture.Refresh();

EndProcedure

&AtServer
Procedure EditDescriptionAtServer()
	
	HtmlText = Object.DetailedDescription;
	Attachments = New Structure();

	If PicturesChanged Then
		
		For Each DescriptionPicture In DescriptionPictures Do
			HtmlText = StrReplace(HtmlText, DescriptionPicture.Value, DescriptionPicture.Presentation);
			BinaryData = GetFromTempStorage(DescriptionPicture.Value);
			Attachments.Insert(DescriptionPicture.Presentation, New Picture(BinaryData));
		EndDo;
		
	Else
		
		Query = New Query;
		Query.Text = 
			"SELECT
			|	Ref,
			|	FileData
			|FROM
			|	Catalog.StoredFiles
			|WHERE
			|	Owner = &Owner
			|	AND ForDescription = TRUE";

		Query.SetParameter("Owner", Object.Ref);
		Selection = Query.Execute().Select();
		PictureNumber = 1;
		While Selection.Next() Do
			Address = GetURL(Selection.Ref, "FileData");
			PictureName = "img" + PictureNumber;
			PictureNumber = PictureNumber + 1;
			HtmlText = StrReplace(HtmlText, Address, PictureName);
			Attachments.Insert(PictureName, New Picture(Selection.FileData.Get()));
		EndDo;
		
	EndIf;

	EditableDescription.SetHTML(HtmlText, Attachments);

EndProcedure

&AtClient
Procedure EditDescription(Command)
	EditDescriptionAtServer();
	Items.DescriptionEditingGroup.CurrentPage = Items.EditingGroup;
EndProcedure

&AtServer
Procedure ConvertHTML(HtmlText, AddressMapping)
	
	Reader = New HTMLReader;
	Reader.SetString(HtmlText);

	Builder = New DOMBuilder;
	HtmlDocument = Builder.Read(Reader);

	// On mobile devices the description must be displayed at its real size, without scaling.
	Element = HtmlDocument.CreateElement("meta");
	Element.SetAttribute("name", "viewport");
	Element.SetAttribute("content", "initial-scale=1.0, width=device-width");
	HeadElements = HtmlDocument.GetElementsByName("head");
	Head = HeadElements.Element(0);
	Head.InsertBefore(Element, Head.FirstChild);

	// Convert the picture addresses
	ImgElements = HtmlDocument.GetElementsByName("img");
	For Each Img In ImgElements Do
		NewAddress = AddressMapping.Get(Img.Source);
		If NewAddress <> Undefined Then 
			Img.Source = NewAddress;
		EndIf;
	EndDo;

	Writer = New HTMLWriter;
	Writer.SetString();

	DomWriter = New DOMWriter;
	DomWriter.Write(HtmlDocument, Writer);

	HtmlText = Writer.Close();

EndProcedure

&AtServer
Procedure FinishEditingAtServer()
	Var HtmlText;
	Var Attachments;
	PicturesChanged = True;
	DescriptionPictures.Clear();
	EditableDescription.GetHTML(HtmlText, Attachments);
	AddressMapping = New Map();
	
	For Each Attachment In Attachments Do
		Address = PutToTempStorage(Attachment.Value.GetBinaryData());
		DescriptionPictures.Add(Address, Attachment.Key);
		AddressMapping.Insert(Attachment.Key, Address);
	EndDo;		

	ConvertHTML(HtmlText, AddressMapping);

	Object.DetailedDescription = HtmlText;
EndProcedure

&AtClient
Procedure FinishEditing(Command)
	FinishEditingAtServer();
	Items.DescriptionEditingGroup.CurrentPage = Items.ViewGroup;
EndProcedure
