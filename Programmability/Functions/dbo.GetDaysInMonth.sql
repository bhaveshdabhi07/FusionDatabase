SET QUOTED_IDENTIFIER, ANSI_NULLS OFF
GO
CREATE FUNCTION [dbo].[GetDaysInMonth] (@Month Int)  
RETURNS INT AS  
BEGIN 
	Declare @Days INT
	set @Days =
	case @month
	when 1 then 31
	when 2 then 28
	when 3 then 31
	when 4 then 30
	when 5 then 31
	when 6 then 30
	when 7 then 31
	when 8 then 31
	when 9 then 30
	when 10 then 31
	when 11 then 30
	when 12 then 31
	end 

	Return @Days
END
GO