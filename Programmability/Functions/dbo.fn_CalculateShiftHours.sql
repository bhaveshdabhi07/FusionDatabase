SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fn_CalculateShiftHours]
(
	@ShiftType varchar(50),
	@Hour decimal(18,2)
)
RETURNS Float
AS
BEGIN
DECLARE @TOTALHOURS FLOAT
	-- Declare the return variable here
if(@ShiftType = 'Night Shift')
begin
  
  SET @TOTALHOURS= (select (@Hour + (NightShiftHours *  @Hour)) AS NightHour from Shift_Rules)
  
end
if(@ShiftType = 'Saturday')
begin
  
  SET @TOTALHOURS= (select (@Hour + (SaturdayHours *  @Hour)) AS NightHour from Shift_Rules)
  
end
if(@ShiftType = 'Sunday')
begin
  
  SET @TOTALHOURS= (select (@Hour + (SundayHours *  @Hour)) AS NightHour from Shift_Rules)
  
end
if(@ShiftType = 'Holiday')
begin
  
  SET @TOTALHOURS= (select (@Hour + (HolidayHours *  @Hour)) AS NightHour from Shift_Rules)
  
end
if(@ShiftType = 'OverTime')
begin
  
  SET @TOTALHOURS= (select (@Hour + (OverTimeHours *  @Hour)) AS NightHour from Shift_Rules)
  
end

return ISNULL(@TOTALHOURS,0)
END
GO