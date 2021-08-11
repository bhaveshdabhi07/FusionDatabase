SET QUOTED_IDENTIFIER, ANSI_NULLS OFF
GO
Create Function [dbo].[EntityContactNameID] (@ID as INT) Returns Varchar(50)
AS
BEGIN
Return (Select dbo.EntityContactName(ec.Title, ec.Initials, ec.FirstName, ec.Surname) 
	From EntityContact ec Where ec.EntityContactID = @ID)
END
GO