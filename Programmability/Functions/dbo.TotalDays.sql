SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[TotalDays](@SDate  datetime,@Date  datetime,@USerID int)
	RETURNS int
AS 
BEGIN 

DECLARE @Value VARCHAR(255)
DECLARE @Line Cursor
DECLARE @Return VARCHAR(8000)



SET @Line = CURSOR FAST_FORWARD FOR

select 
DayTotal
From
(
select
count(developerID) as DayTotal,  developerID
from
(
select  DATEPART(day,TimesheetDate) as Days ,developerID
from timesheet
where TimesheetDate > @SDate
  and TimesheetDate < @Date
  and developerID=@USerID
group by developerID,DATEPART(day,TimesheetDate)
--order by developerID
)p
group by developerID
)S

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
	SET @Return = 0
END 

RETURN @Return

END
GO