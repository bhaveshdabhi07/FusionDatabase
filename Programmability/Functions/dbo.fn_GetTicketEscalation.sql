SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
--DECLARE @Severity VARCHAR(255)
--SET @Severity = 'Medium'

CREATE FUNCTION [dbo].[fn_GetTicketEscalation](@Severity VARCHAR(255)) 
	RETURNS VARCHAR(8000)
AS 
BEGIN

	DECLARE @Esc VARCHAR(8000)
	DECLARE @Line CURSOR
	DECLARE @StaffID VARCHAR(8000)
	DECLARE @TempID TABLE (ID INT)
	DECLARE @Name VARCHAR(500)

	SET @StaffID = (SELECT stafflist FROM Ticketescalations WHERE Severenity = @Severity)

	WHILE CHARINDEX(',', @StaffID) > 0
	BEGIN
		INSERT INTO @TempID (ID)
		SELECT SUBSTRING(@StaffID, 1,CHARINDEX(',', @StaffID) - 1)
		SET @StaffID = SUBSTRING(@StaffID, CHARINDEX(',', @StaffID) + 1, 8000)
	END
	INSERT INTO @TempID (ID)
	SELECT @StaffID

	SET @Line = CURSOR FAST_FORWARD FOR 
		SELECT ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '') as [Name] FROM Staff WHERE StaffID IN (SELECT ID FROM @TempID)
		ORDER BY ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '')

	OPEN @Line
	SET @Esc = ''
	FETCH NEXT FROM @Line INTO @Name

	WHILE @@FETCH_STATUS = 0
	BEGIN 
		SET @Esc = @Esc + @Name + ', '
		FETCH NEXT FROM @Line INTO @Name
	END

	CLOSE @Line
	DEALLOCATE @Line

	IF @Esc <> ''
	BEGIN
		SET @Esc = LEFT(@Esc, LEN(@Esc) - 1)
	END

	RETURN @Esc
END
GO