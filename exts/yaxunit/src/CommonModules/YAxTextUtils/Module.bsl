
#Region Public

// Returns a text builder instance.
//
// Returns:
//  DataProcessorObject.YAxTextBuilder - Text builder
Function TextBuilder() Export

	ProcessorInstance = DataProcessors.YAxTextBuilder.Create();
	ProcessorInstance.Initialize();
	
	Return ProcessorInstance;
	
EndFunction

#EndRegion
