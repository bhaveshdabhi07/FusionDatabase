SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[GetLastDatyOfMonth](@date AS DATETIME ) RETURNS INT
AS BEGIN
	DECLARE @Day INT
	SET @Day = DAY(EOMONTH(convert(datetime,@date,103)))
	
	IF DAY(EOMONTH(convert(datetime,getdate(),103))) < @day
	begin	
		SET @Day = DAY(EOMONTH(convert(datetime,getdate(),103)))
	end	
		RETURN @Day
	
END
GO