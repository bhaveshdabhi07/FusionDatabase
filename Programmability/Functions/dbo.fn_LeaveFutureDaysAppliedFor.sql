SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fn_LeaveFutureDaysAppliedFor](@UserID INT, @NOW DATETIME)
RETURNS VARCHAR(8000)
AS
BEGIN

DECLARE @CurrentDays FLOAT
DECLARE @TotalDays FLOAT
DECLARE @ReturnLine Cursor /*line*/

SET @ReturnLine = CURSOR FAST_FORWARD FOR
SELECT L.NoDaysTaken FROM Leave L WHERE L.UserID = @UserID AND L.StartDate >= @NOW AND L.EndDate >= @NOW AND ISNULL(L.isGranted,0) = 1
SET @TotalDays = 0

OPEN @ReturnLine
FETCH NEXT FROM @ReturnLine INTO @CurrentDays

WHILE @@FETCH_STATUS = 0
BEGIN
SET @TotalDays = @TotalDays + @CurrentDays
FETCH NEXT FROM @ReturnLine INTO @CurrentDays
END
CLOSE @ReturnLine
DEALLOCATE @ReturnLine

RETURN @TotalDays

END
GO