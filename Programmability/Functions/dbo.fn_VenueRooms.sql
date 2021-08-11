SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fn_VenueRooms](@EntityID INT)
	RETURNS VARCHAR(8000)
AS 
BEGIN 

DECLARE @Value VARCHAR(255)
DECLARE @Line Cursor
DECLARE @Return VARCHAR(8000)


SET @Line = CURSOR FAST_FORWARD FOR
	SELECT 

[RoomName]
FROM  [VenueRoom]  V
Left join courseScheduleDays C on C.RoomID=V.[VenueRoomID]
where isnull(CourseScheduleDaysID,'')<>'' and   CourseScheduleID= @EntityID 

SET @Return = ''

OPEN @Line
FETCH NEXT FROM @Line INTO @Value

WHILE @@FETCH_STATUS = 0
BEGIN 
	Set @Return = @Return + @Value + ', '
	FETCH NEXT FROM @Line INTO @Value
END
CLOSE @Line
DEALLOCATE @Line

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