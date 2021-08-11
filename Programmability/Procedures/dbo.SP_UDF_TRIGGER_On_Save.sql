SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_UDF_TRIGGER_On_Save]
(
	@BirthDate datetime,
	@Children int,
	@EntityContactID int
)

AS

Update EntityContact
Set BirthDate = @BirthDate,
Additional3 = CONVERT(varchar,@Children)
Where EntityContactID = @EntityContactID
GO