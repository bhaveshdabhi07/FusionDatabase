SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
create FUNCTION [dbo].[ServiceM](@MachineID int)
RETURNS  VARCHAR(8000)
as 
begin
	DECLARE @Period VARCHAR(100)
	DECLARE @Line CURSOR
	DECLARE @Return VARCHAR(8000)

	SET @Line = CURSOR FAST_FORWARD FOR
	SELECT [Month]  FROM MachineService MS
	Left Join MachineMonths M on MS.MonthID =M.MonthID
	 WHERE MachineID = @MachineID

	OPEN @Line

	FETCH NEXT FROM @Line INTO @Period

	SET @Return = ''

	WHILE @@FETCH_STATUS = 0
	BEGIN
		  SET @Return = @Return +' '+ @Period
		  FETCH NEXT FROM @Line INTO @Period
	END
	CLOSE @Line
	DEALLOCATE @Line

	Return @Return
end
GO