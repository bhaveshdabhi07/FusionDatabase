SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fn_LeaveStartDateANDLeaveEndDate](@UserID INT, @NOW DATETIME)
	RETURNS VARCHAR(8000)
AS 
BEGIN 

DECLARE @StartDate VARCHAR(8000) /*value */
DECLARE @ReturnLine Cursor /*line*/
DECLARE @Return VARCHAR(8000) /*return*/

SET @ReturnLine = CURSOR FAST_FORWARD FOR
	SELECT CONVERT(VARCHAR, StartDate, 106) + ' to ' + CONVERT(VARCHAR, EndDate, 106) FROM Leave L WHERE L.UserID = @UserID AND ISNULL(L.isGranted,0) = 1 AND L.StartDate >= @NOW AND L.EndDate >= @NOW

SET @Return = ''

OPEN @ReturnLine
FETCH NEXT FROM @ReturnLine INTO @StartDate

WHILE @@FETCH_STATUS = 0
BEGIN 
	Set @Return = @Return + @StartDate + ', '
	FETCH NEXT FROM @ReturnLine INTO @StartDate
END
CLOSE @ReturnLine
DEALLOCATE @ReturnLine

IF @Return <> ''
BEGIN
	SET @Return =  LEFT(@Return, Len(@Return) - 1)
END
ELSE
BEGIN
	SET @Return = ''
END 

RETURN @Return

END
GO