SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

-- =============================================
-- Author:		Jarod Hardouin
-- Create date: 2023/11/27
-- Description:	Base logic for calculating radioactive Decay
-- =============================================
CREATE PROCEDURE [dbo].[SP_Custom_Decay_Base_Calc] 
	@CurieFactor float, 
	@MeasurementDate date
AS
BEGIN
	SET NOCOUNT ON;

Declare @EndOfChartDate date = Dateadd(day,251,@MeasurementDate) 
Declare @IridiumFactor float = 74

Declare @DayOrder varchar(100) = 
	'[' + DateName(weekday, Dateadd(day,0,@MeasurementDate)) + '],'+
	'[' + DateName(weekday, Dateadd(day,1,@MeasurementDate)) + '],'+
	'[' + DateName(weekday, Dateadd(day,2,@MeasurementDate)) + '],'+
	'[' + DateName(weekday, Dateadd(day,3,@MeasurementDate)) + '],'+
	'[' + DateName(weekday, Dateadd(day,4,@MeasurementDate)) + '],'+
	'[' + DateName(weekday, Dateadd(day,5,@MeasurementDate)) + '],'+
	'[' + DateName(weekday, Dateadd(day,6,@MeasurementDate)) + ']'

Declare @DynamicSql nvarchar(max) = 
N'

Declare @CurieFactor float = ' + Cast(@CurieFactor as nvarchar(10)) + ' 
Declare @MeasurementDate date = ''' + CONVERT(varchar(10),@MeasurementDate,112) + ''' 
Declare @EndOfChartDate date = ''' + CONVERT(varchar(10),@EndOfChartDate,112) + ''' 
Declare @IridiumFactor float = ' + Cast(@IridiumFactor as nvarchar(10)) + ' 

Declare @DateRange Table
(
	DateToProcess date
)


insert into @DateRange
SELECT  
	TOP (DATEDIFF(DAY, @MeasurementDate, @EndOfChartDate) + 1) Date = DATEADD(DAY, ROW_NUMBER() OVER(ORDER BY a.object_id) - 1, @MeasurementDate)
FROM    sys.all_objects a
        CROSS JOIN sys.all_objects b


Declare @DecayValues Table
(
  DateValue date,
  NameOfDay varchar(10),
  ActivityValue float,
  GroupNumber int
)


insert into @DecayValues
SELECT  
	dRange.DateToProcess,
	DateName(weekday, dRange.DateToProcess),
	ROUND(@CurieFactor * EXP((((-1)*DateDiff(day,@MeasurementDate,dRange.DateToProcess)) * LOG(2))/CAST(ISNULL(@IridiumFactor,0) as money)),2),
	DateDiff(day, @MeasurementDate, dRange.DateToProcess) / 7
FROM @DateRange dRange

select 
	DateValue as [Date],' + @DayOrder + '
from 
(
	SELECT		   
	    decVal1.NameOfDay, 
	    decVal1.ActivityValue,
		decVal2.DateValue,
		decVal2.GroupNumber
	FROM   
		@DecayValues decVal1 left join (select min(DateValue) as DateValue, GroupNumber from @DecayValues group by GroupNumber) decVal2 on decVal1.GroupNumber = decVal2.GroupNumber
) p
PIVOT 
( 
  Sum(ActivityValue) for NameOfDay in (' + @DayOrder + 
')  
) as pivotTable ';

EXEC sp_executesql @dynamicSql

SET NOCOUNT OFF;

END
GO