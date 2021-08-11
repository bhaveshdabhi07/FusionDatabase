SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[GetAppointmentContact](@TicketID INT)
	RETURNS VARCHAR(8000)
AS
BEGIN

	DECLARE @Return VARCHAR(8000)
	DECLARE @Division VARCHAR(255)
	DECLARE @Line CURSOR

	--SET @EntityContactID = 105736
	SET @Return = ''

	SET @Line = CURSOR FAST_FORWARD FOR
	select Isnull(Firstname,Surname)
	From Entitycontact EC Left Join 
	AppointmentContacts TC ON TC.EntityContactID=EC.EntityContactID
	Where apptID =  @TicketID

	OPEN @Line

	FETCH NEXT FROM @Line INTO @Division

	WHILE @@FETCH_STATUS = 0 
	BEGIN
	SET @Return = @Return + @Division + ' , '
	FETCH NEXT FROM @Line INTO @Division
	END 

	CLOSE @Line
	DEALLOCATE @Line

	--IF @Return <> ''
	--BEGIN
	-- Set @RETURN = SUBSTRING(@RETURN, 0, LEN(@Return) - 1)
	-- --SET @Return = REPLACE(@Return, '{}', CHAR(10))
	--END

	RETURN @Return
END
GO