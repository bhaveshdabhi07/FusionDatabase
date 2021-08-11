SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[AddMonth](@Date DateTime, @Months INT) Returns datetime 
AS  
BEGIN 
	DECLARE @dRet datetime
	DECLARE @Year INT
	DECLARE @Month INT
	Set @Year = DatePart(Year, @Date)
	Set @Month = DatePart(Month, @Date) + @Months
	WHILE @Month > 12
	BEGIN
		set @Year = @Year + 1
		set @Month = 0 + (@Month - 12) 
	END
	set @dRet = convert(Datetime, Convert(varchar, @Year) + '-' + Convert(varchar, @Month) + '-' + Convert(varchar, DatePart(Day, @Date)))
	RETURN @dRet
END
GO