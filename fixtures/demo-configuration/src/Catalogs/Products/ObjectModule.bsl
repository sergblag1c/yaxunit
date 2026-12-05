// Generates a barcode picture for the current object.
//
// Returns:
//  Picture - Picture - the generated barcode, or Undefined if it cannot be generated.
Function GetBarcodePicture()

	// Attach the external component that matches the platform type
	SystemInfo = New SystemInfo;
	If SystemInfo.PlatformType = PlatformType.Windows_x86 Then

		AttachAddIn("CommonTemplate.BarcodePrintComponentWindows32", "BarcodePicture", AddInType.Native);

	ElsIf SystemInfo.PlatformType = PlatformType.Windows_x86_64 Then

		AttachAddIn("CommonTemplate.BarcodePrintComponentWindows64", "BarcodePicture", AddInType.Native);

	ElsIf SystemInfo.PlatformType = PlatformType.Linux_x86 Then

		AttachAddIn("CommonTemplate.BarcodePrintComponentLinux32", "BarcodePicture", AddInType.Native);		

	Else

		AttachAddIn("CommonTemplate.BarcodePrintComponentLinux64", "BarcodePicture", AddInType.Native);

	EndIf;

	// Create the external component object
	Component = New("AddIn.BarcodePicture.Barcode");

	// If drawing is not available
	If NOT Component.ГрафикаУстановлена Then

		// Then no picture can be generated
		Return Undefined;

	EndIf;

	// If the Tahoma font is installed in the system
	If Component.НайтиШрифт("Tahoma") = True Then

		// Use it as the font for the picture
		Component.Шрифт = "Tahoma";

	Else

		// The Tahoma font is not available in the system

		// Walk through all the fonts available to the component
		For Index = 0 To Component.КоличествоШрифтов - 1 Do

			// Get the next font available to the component
			CurrentFont = Component.ШрифтПоИндексу(Index);

			// If the font is available
			If CurrentFont <> Undefined Then

				// It becomes the font for the barcode
				Component.Шрифт = CurrentFont;
				Break;

			EndIf;

		EndDo;

	EndIf;

	// Set the font size
	Component.РазмерШрифта = 12;

	// Set the picture size
	Component.Ширина = 100;
	Component.Высота = 90;

	// Let the component determine the code type on its own
	Component.АвтоТип = True;
	// OR set the EAN-13 code explicitly
	// Component.ТипКода = 1;
	//
	// See the external component documentation for the type values

	// If the code contains a check character, it must be specified
	Component.СодержитКС = StrLen(ThisObject.Barcode) = 13;

	// If the check character should not be displayed
	// Component.ВидимостьКС = False;

	// Generate the barcode picture
	Component.ЗначениеКода = ThisObject.Barcode;

	// If the width we set is less than the minimum allowed for this barcode
	If Component.Ширина < Component.МинимальнаяШиринаКода Then

		// Adjust the width
		Component.Ширина = Component.МинимальнаяШиринаКода + 10;

	EndIf;

	// Generate the picture
	PictureBinaryData = Component.ПолучитьШтрихкод();

	// If the picture was generated
	If NOT PictureBinaryData = Undefined Then

		// Build the picture from the binary data
		Return New Picture(PictureBinaryData);

	EndIf;

	Return Undefined;

EndFunction

// Forms the barcode print form.
//
// Parameters:
//  SpreadsheetDocument - SpreadsheetDocument - the document the barcode is output into.
//
// Returns:
//  SpreadsheetDocument - SpreadsheetDocument - the same document with the barcode.
Function BarcodePrintForm(SpreadsheetDocument) Export
	
	// Get the barcode template
	Template = Catalogs.Products.GetTemplate("BarcodePrintTemplate");
	
	// Fill the object parameters
	Header = Template.GetArea("Header");
	Header.Parameters.Fill(ThisObject);
	
	// Generate the barcode picture
	BarcodePicture = GetBarcodePicture();
	
	// If it was generated
	If NOT BarcodePicture = Undefined Then
	
		// Output it into the tabular document
		PictureArea = Header.Area("Picture");
		PictureArea.Picture = BarcodePicture;
	
	EndIf;
	
	// Output the result into the resulting tabular document
	SpreadsheetDocument.Put(Header);
	
	Return SpreadsheetDocument;
	
EndFunction
