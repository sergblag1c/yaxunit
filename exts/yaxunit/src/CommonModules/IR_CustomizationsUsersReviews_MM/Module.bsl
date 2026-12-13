// Tests of the manager module of InformationRegister.CustomizationsUsersReviews

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Customizations and extensions")
		.AddTestSuite("Information register CustomizationsUsersReviews. User ratings")
			.AddServerTest("UserRatingTitle", "UserRatingTitle(). Rating of 10, has been rated, title")
				.WithParameters(9, False, "4.5")
				.WithParameters(10, True, "5.0")
				.WithParameters(0, False, "not rated yet")
				.WithParameters(0, True, "0.0")
			.AddServerTest("UserRatingPicture", "UserRatingPicture(). Has a picture for every rating, rounds a fractional one")
	;

EndProcedure

Procedure UserRatingTitle(Rating, Rated, ExpectedTitle) Export

	YAxUnit.ExpectThat(InformationRegisters.CustomizationsUsersReviews.UserRatingTitle(Rating, Rated)).Equal(ExpectedTitle);

EndProcedure

Procedure UserRatingPicture() Export

	For Rating = 0 To InformationRegisters.CustomizationsUsersReviews.MaxRating() * 2 Do
		YAxUnit.ExpectThat(InformationRegisters.CustomizationsUsersReviews.UserRatingPicture(Rating), Rating).IsNotUndefined();
	EndDo;
	YAxUnit.ExpectThat(InformationRegisters.CustomizationsUsersReviews.UserRatingPicture(8.5) = PictureLib.Rating_9).IsTrue();

EndProcedure

#EndRegion
