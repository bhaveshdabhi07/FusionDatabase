SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create  FUNCTION [dbo].[GetNoDaysTakenLeave](@StaffID INT, @LeaveTypeID INT)
	RETURNS float
AS
BEGIN

	DECLARE @Return FLOAT
	DECLARE @Division FLOAT
	DECLARE @Line CURSOR

--SET @EntityContactID = 105736
SET @Return = ''

SET @Line = CURSOR FAST_FORWARD FOR SELECT
  L.NoDaysTaken
FROM Leave L
WHERE L.UserID = @StaffID AND L.LeaveTypeID = @LeaveTypeID

OPEN @Line

FETCH NEXT FROM @Line INTO @Division

WHILE @@FETCH_STATUS = 0 BEGIN
SET @Return = @Return + @Division
FETCH NEXT FROM @Line INTO @Division
END

CLOSE @Line
DEALLOCATE @Line

RETURN @Return
END
GO