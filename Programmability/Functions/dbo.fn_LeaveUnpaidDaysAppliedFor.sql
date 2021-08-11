SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fn_LeaveUnpaidDaysAppliedFor](@UserID INT, @Now DATETIME)
RETURNS VARCHAR(8000)
AS
BEGIN

DECLARE @CurrentDays FLOAT
DECLARE @TotalDays FLOAT
DECLARE @ReturnLine Cursor /*line*/
DECLARE @PreviousMonth DATETIME
DECLARE @CurrentMonth DATETIME

SET @PreviousMonth = (SELECT DATEADD(m,-1,DATEADD(mm, DATEDIFF(m,0,@Now), 0)))
SET @CurrentMonth = (SELECT DATEADD(s,-1,DATEADD(mm, DATEDIFF(m,0,@Now)+1,0)))

SET @ReturnLine = CURSOR FAST_FORWARD FOR
SELECT L.NoDaysTaken FROM Leave L WHERE L.UserID = @UserID AND L.StartDate >= @PreviousMonth AND L.EndDate <= @CurrentMonth AND L.LeaveTypeID = 19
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