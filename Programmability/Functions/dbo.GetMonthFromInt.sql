SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[GetMonthFromInt](@month Int) Returns varchar(50) 
AS  
Begin
	Declare @Ret Varchar(50)
	select @Ret = 
	case @month
		when 1 then 'January' 
		when 2 then 'February' 
		when 3 then 'March' 
		when 4 then 'April' 
		when 5 then 'May' 
		when 6 then 'June' 
		when 7 then 'July' 
		when 8 then 'August' 
		when 9 then 'September' 
		when 10 then 'October' 
		when 11 then 'November' 
		when 12 then 'December' end

	Return @Ret
End
GO