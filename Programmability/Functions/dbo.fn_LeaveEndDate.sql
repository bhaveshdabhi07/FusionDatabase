SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fn_LeaveEndDate](@UserID INT)
	RETURNS VARCHAR(8000)
AS 
BEGIN 

DECLARE @EndDate VARCHAR(8000) /*value */
DECLARE @ReturnLine Cursor /*line*/
DECLARE @Return VARCHAR(8000) /*return*/

SET @ReturnLine = CURSOR FAST_FORWARD FOR
	SELECT CONVERT(VARCHAR, EndDate, 106) FROM Leave L WHERE L.UserID = @UserID AND ISNULL(L.isGranted,0) = 1

SET @Return = ''

OPEN @ReturnLine
FETCH NEXT FROM @ReturnLine INTO @EndDate

WHILE @@FETCH_STATUS = 0
BEGIN 
	Set @Return = @Return + @EndDate + ', '
	FETCH NEXT FROM @ReturnLine INTO @EndDate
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