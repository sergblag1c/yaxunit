
&AtClient
Var TemporaryLink;

&AtServer
Function BuildGuideHTML(Section)

	Var RootElement;

	If NOT Section = "" Then

		SectionDocument = DataProcessors.Guide.GetTemplate(Section).GetHTMLDocument();
		RootElement = SectionDocument.Body;

	Else

		RootElement = DataProcessors.Guide.GetTemplate("HomePage").GetHTMLDocument();
		SectionsMenu = RootElement.GetElementByID("MainMenu");
#If MobileAppServer Then
		// A mobile device has little room for side panels
		RightPanel = RootElement.GetElementByID("RightPanel");
		LeftPanel = RootElement.GetElementByID("LeftPanel");
		Center = RootElement.GetElementByID("Center");
		RightPanel.Width = "0";
		LeftPanel.Width = "0";
		Center.Width = "100%";
#EndIf

		For Index = 0 To ConfigurationSections.Count() - 1 Do

			SectionData = ConfigurationSections.Get(Index);
			TableRow = RootElement.CreateElement("tr");
			TableRow.SetAttribute("style", "padding: 3px");
			TableCell = RootElement.CreateElement("td");
			TableRow.AppendChild(TableCell);
			SectionsMenu.AppendChild(TableRow);
			Link = RootElement.CreateElement("a");
			Link.SetAttribute("style", "color: #000000; text-decoration: none;");
			Link.Href = "#" + Index;
			Link.ID = SectionData.Name;
			TableCell.AppendChild(Link);
			TextNode = RootElement.CreateTextNode(SectionData.Description);
			Link.AppendChild(TextNode);

		EndDo;

	EndIf;

	HtmlWriterObject = New HTMLWriter;
	HtmlWriterObject.SetString();
	DOMWriterObject = New DOMWriter;
	DOMWriterObject.Write(RootElement, HtmlWriterObject);

	Return HtmlWriterObject.Close();

EndFunction

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)

	For Index = 1 To Metadata.DataProcessors.Guide.Templates.Count() - 1 Do

		TemplateMetadata = Metadata.DataProcessors.Guide.Templates.Get(Index);
		SectionRow = ConfigurationSections.Add();
		SectionRow.Name = TemplateMetadata.Name;
		SectionRow.Description = TemplateMetadata.Synonym;

	EndDo;

	HTMLField = BuildGuideHTML("");
	
	CurrentUser = InfoBaseUsers.CurrentUser();
	If CurrentUser.Roles.Contains(Metadata.Roles.Administrator) Then
		Items.NotAdministratorDecoration.Visible = False;
	Else
		Items.NotAdministratorDecoration.Visible = True;
	EndIf;

EndProcedure

&AtClient
Function GetSectionIndex(Section)

	For Index = 0 To ConfigurationSections.Count() - 1 Do

		SectionData = ConfigurationSections.Get(Index);

		If SectionData.Name = Section Then

			Return Index;

		EndIf;

	EndDo;

	Return -1;

EndFunction

&AtClient
Procedure ShowSection(Document, Section)

	SectionContent = BuildGuideHTML(Section);
	HTMLElement = Document.getElementById("InformationField");
	HTMLElement.innerHTML = SectionContent;
	Anchor = Document.getElementById(Section);
	// Depending on the browser type, different properties have to be accessed
	If NOT TemporaryLink = Undefined Then
		If Anchor.parentElement = Undefined Then
			TemporaryLink.parentNode.style.backGroundColor = "#FFFFFF";
		Else
			TemporaryLink.parentElement.style.backGroundColor = "#FFFFFF";
		EndIf;
	EndIf;
	TemporaryLink = Anchor;
	If Anchor.parentElement = Undefined Then
		Anchor.parentNode.style.backGroundColor = "#FFFFD5";
	Else
		Anchor.parentElement.style.backGroundColor = "#FFFFD5";
	EndIf;

	Index = GetSectionIndex(Section);

	LeftArrow = Document.getElementById("LeftArrow");
	LeftArrow.href = "#" + String(Index - 1);
	LeftArrow.style.display = "";
	If Index - 1 < 0 Then
		LeftArrow.style.display = "none";
	EndIf;
	
	RightArrow = Document.getElementById("RightArrow");
	RightArrow.href = "#" + String(Index + 1);
	RightArrow.style.display = "";
	If Index + 1 > ConfigurationSections.Count() - 1 Then
		RightArrow.style.display = "none";
	EndIf;

EndProcedure

&AtClient
Procedure HTMLFieldClick(Element, EventData, StandardProcessing)

	StandardProcessing = False;	
	CurrentDocument = EventData.Document;
	
#If MobileClient Then
		
	Position = Find(EventData.Href, "OpenForm=");

	If Position > 0 Then
		OpenForm(Mid(EventData.Href, Position + StrLen("OpenForm=")));
	EndIf;

	Position = Find(EventData.Href, "OpenHelp=");

	If Position > 0 Then
		OpenHelp(Mid(EventData.Href, Position + StrLen("OpenHelp=")));
	EndIf;
	
	Position = Find(EventData.Href, "OpenLink=");

	If Position > 0 Then
		GoToURL(Mid(EventData.Href, Position + StrLen("OpenLink=")));
	EndIf;

	Position = Find(EventData.Href, "#");
	If Position > 0 Then
		Index = Number(Mid(EventData.Href, Position + 1));
		ShowSection(CurrentDocument, ConfigurationSections[Index].Name);
	EndIf;
			
#Else
	
	If NOT EventData.Anchor = Undefined Then

		If EventData.Anchor.protocol = "v8:" Then

			Position = Find(EventData.Href, "OpenForm=");

			If Position > 0 Then
				OpenForm(Mid(EventData.Href, Position + StrLen("OpenForm=")));
			EndIf;

			Position = Find(EventData.Href, "OpenHelp=");

			If Position > 0 Then
				OpenHelp(Mid(EventData.Href, Position + StrLen("OpenHelp=")));
			EndIf;
			
			Position = Find(EventData.Href, "OpenLink=");

			If Position > 0 Then
				GoToURL(Mid(EventData.Href, Position + StrLen("OpenLink=")));
			EndIf;
			
		ElsIf EventData.Anchor.id = "LeftArrow" Then

			Position = Find(EventData.Href, "#");
			Index = Number(Mid(EventData.Href, Position + 1));
			ShowSection(CurrentDocument, ConfigurationSections[Index].Name);

		ElsIf EventData.Anchor.id = "RightArrow" Then

			Position = Find(EventData.Anchor.href, "#");			
			Index = Number(Mid(EventData.Anchor.href, Position + 1));
			ShowSection(CurrentDocument,
			ConfigurationSections.Get(Index).Name);

		Else;
			
			ShowSection(CurrentDocument, EventData.Anchor.id);
			
		EndIf;
	EndIf;

#EndIf

EndProcedure

&AtClient
Procedure HTMLFieldDocumentComplete(Element)
	TemporaryLink = Undefined;
	ShowSection(Element.Document, ConfigurationSections[0].Name);
EndProcedure
