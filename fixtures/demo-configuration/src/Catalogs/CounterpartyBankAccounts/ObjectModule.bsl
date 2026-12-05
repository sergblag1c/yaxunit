
// processing the filling of a new item
Procedure Filling(FillingData, StandardProcessing)

	If TypeOf(FillingData) = Type("Structure") Then

		Value = Undefined;

		If FillingData.Property("DescriptionToFill", Value) Then

			Description = Value;

		EndIf;

	EndIf;

EndProcedure
