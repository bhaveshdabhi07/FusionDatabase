SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[FnGetWeeks](@StartDate datetime,@EndDate datetime)
RETURNS @Result TABLE (	[WeekNumber] INT,[DateFrom] datetime,[DateTo] datetime)
AS
BEGIN
  Declare @CurrentDate datetime
  Set @CurrentDate=@StartDate  
  Declare @Counter INT
  Set @Counter = 0  
  While @CurrentDate<=@EndDate
  Begin
    Insert Into @Result Values (@Counter, DateAdd(ww,-1,@CurrentDate), @CurrentDate)
    SET @CurrentDate = DateAdd(ww,1,@CurrentDate)
    SET @Counter = @Counter + 1
  End  
	RETURN 
END;
GO