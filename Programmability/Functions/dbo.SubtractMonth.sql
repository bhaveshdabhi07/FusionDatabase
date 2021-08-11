SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[SubtractMonth](@Date DateTime, @Months INT) Returns datetime 
AS  
BEGIN 
	DECLARE @dRet datetime
	DECLARE @Year INT
	DECLARE @Month INT
	DECLARE @Day INT
	Set @Year = DatePart(Year, @Date)
	Set @Month = DatePart(Month, @Date) - @Months
	Set @Day = DatePart(Day, @Date)
	WHILE @Month < 1
	BEGIN
		set @Year = @Year - 1
		set @Month = 12 + @Month
	END
	
	set @Day =
	case when @Day > dbo.GetDaysInMonth(@Month) then dbo.GetDaysInMonth(@Month) else @Day end
	
	set @dRet = Convert(datetime, Convert(varchar, @Year) + '-' + Convert(varchar, @Month) + '-' + Convert(varchar, @Day))
	RETURN @dRet
END
GO