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
	BarcodePicture = Undefined;
	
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
