//////////////////////////////////////////////////////////////
// The module supports working with full-text search

// scheduled job UpdateFullTextSearchIndex
Procedure UpdateFullTextSearchIndex() Export
	FullTextSearch.UpdateIndex(False, True);
EndProcedure

// scheduled job MergeFullTextSearchIndex
Procedure MergeFullTextSearchIndex() Export
	FullTextSearch.UpdateIndex(True);
EndProcedure

// full update of the full-text search index
Procedure FullUpdateFullTextSearchIndex() Export
	FullTextSearch.UpdateIndex();
EndProcedure
