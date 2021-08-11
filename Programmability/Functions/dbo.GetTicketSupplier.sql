SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[GetTicketSupplier](@TicketID INT)
	RETURNS VARCHAR(8000)
AS
BEGIN

	DECLARE @Return VARCHAR(8000)
	DECLARE @Division VARCHAR(255)
	DECLARE @Line CURSOR

	SET @Return = ''

	SET @Line = CURSOR FAST_FORWARD FOR
  SELECT ISNULL(Firstname,'') + ' ' + ISNULL(Surname,'')
  FROM TicketSupplierContacts TSC
  LEFT JOIN EntityContact EC ON EC.EntityContactID = TSC.EntityContactID
  WHERE TSC.TicketID = @TicketID

	OPEN @Line

	FETCH NEXT FROM @Line INTO @Division

	WHILE @@FETCH_STATUS = 0 
	BEGIN
	SET @Return = @Return + @Division + ', '
	FETCH NEXT FROM @Line INTO @Division
	END 

	CLOSE @Line
	DEALLOCATE @Line

	IF @Return <> ''
	BEGIN
	 Set @RETURN = SUBSTRING(@RETURN, 0, LEN(@Return) - 1)
	END

	RETURN @Return
END
GO