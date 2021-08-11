SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_UPDATE_LAST_CONTACTED_DATE]
(
@EntityID int = null,
@EntityContactID int = null
)
AS

IF(@EntityID IS NOT NULL)
BEGIN
	update Entity
	set LastContactedDate = GETDATE()
	where EntityID = @EntityID
END

IF(@EntityContactID IS NOT NULL)
BEGIN
	update EntityContact
	set LastContactedDate = GETDATE()
	where EntityContactID = @EntityContactID
END
GO