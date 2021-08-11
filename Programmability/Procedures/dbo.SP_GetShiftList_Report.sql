SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO





CREATE PROCEDURE [dbo].[SP_GetShiftList_Report]
(
	@Start AS INT,
	@Length AS INT,
	@SortColumn AS INT,
	@SortDir AS NVARCHAR(10),
	@Region As nvarchar(max),
	@StartDate datetime=null,
	@EndDate datetime=null
)
AS
/***************************************************************************
Created by : Hemanshu
Created date : 19/03/2019
Last modified by: Bhavesh Dabhi
Last modified : 27/04/2020 
Note :   Changed the calculation of overtime hours
*************************************************************************/
SELECT 
	* 
FROM(
	SELECT 
	COUNT(*)  OVER () AS ROW_COUNT,
	ROW_NUMBER() OVER (ORDER BY 
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.[DivisionName] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.[DivisionName] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.[NightShiftHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.[NightShiftHours] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.[Overtime] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.[Overtime] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.[RequiredHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.[RequiredHours] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.[TotalHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.[TotalHours] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.[SaturdayHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.[SaturdayHours] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.[SundayHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.[SundayHours] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.[Holiday] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.[Holiday] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.[TATime] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.[TATime] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN (B.[TotalHours] - B.[TATime]) END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN (B.[TotalHours] - B.[TATime]) END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.[NormalHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.[NormalHours] END desc
	) AS [RowNumber],
	*
	FROM(
	SELECT 
	BB.DivisionName,
	BB.DivisionID,
	SUM(BB.TotalHours) as TotalHours,
	SUM(BB.SaturdayHours) as SaturdayHours,
	SUM(BB.SundayHours) as SundayHours,
	SUM(BB.RequiredHours) as RequiredHours,
	SUM(BB.NightShiftHours) as NightShiftHours,
	SUM(BB.Holiday) as Holiday,
	SUM(BB.Overtime) as Overtime,
	SUM(BB.TATime) as TATime,
	SUM(BB.NormalHours) as NormalHours
	FROM
	(SELECT 
	ISNULL(L.Value,'') AS [DivisionName],
	ST.DivisionID,
	ISNULL(SUM(SS.TotalHours),0) As [TotalHours],
	CAST(SUM(CASE WHEN DATENAME(WEEKDAY,sp.StartDate) = 'Saturday' THEN ISNULL(SR.SaturdayHours * SS.TotalHours,0) ELSE 0 END) AS FLOAT) As [SaturdayHours],
	CAST(SUM(CASE WHEN DATENAME(WEEKDAY,sp.StartDate) = 'Sunday' THEN ISNULL(SR.SundayHours * SS.TotalHours,0) ELSE 0 END) AS FLOAT) AS [SundayHours],
	CAST(SUM(CAST(ISNULL((DATEDIFF(HOUR,SP.StartDate,SP.EndDate) - ISNULL(ST.BreakTime,0)),0) AS FLOAT)) AS FLOAT) AS [RequiredHours],

	CAST(SUM(CASE WHEN CAST(ss.EndDate AS TIME) > CAST(ISNULL(ST.NightShiftStart,'18:00') AS TIME)
	  THEN
	  (SR.NightShiftHours * DATEDIFF(HOUR,CAST(ISNULL(ST.NightShiftStart,'18:00') AS TIME),CAST(SS.EndDate AS TIME)))ELSE 0 END) AS FLOAT) AS [NightShiftHours],
	CAST(SUM(
	CASE WHEN DATENAME(WEEKDAY,sp.StartDate) = 'Sunday' THEN 
	0
	ELSE
	CASE WHEN ISNULL(PH.PublicHolidayID,0) > 0  THEN ISNULL((SR.HolidayHours * SS.TotalHours),0) ELSE 0 END 
	END) as FLOAT) AS [Holiday], 


	--    CAST(SUM((SS.TotalHours-(DATEDIFF(HOUR,CAST(SP.StartDate as time),CAST(SP.EndDate as TIME))-ISNULL(ST.BREAKTIME,0))) *
	--(ISNULL(SR.OvertimeHours,1))) AS FLOAT)as [Overtime],

	--CASE WHEN 
	--CAST(SUM(CAST(ISNULL((DATEDIFF(HOUR,SP.StartDate,SP.EndDate) - ISNULL(ST.BreakTime,0)),0) AS FLOAT)) AS FLOAT) > 
	--CAST(SUM(
	--(ISNULL(dbo.FN_MondaytoFridayHours(SP.StartDate,sp.EndDate),0) * ISNULL(Sr.WH_MondayToFrinday,0)) +
	--(ISNULL((DATEDIFF(ww,SP.StartDate , sp.EndDate)) * ISNULL(sr.WH_Sunday,0),0)) +
	--(ISNULL((DATEDIFF(day, -2, sp.EndDate)/7 - DATEDIFF(day, -1, SP.StartDate)/7) * ISNULL(sr.WH_Saturday,0),0))) as FLOAT)
	--THEN 
	--CAST(SUM(CAST(ISNULL((DATEDIFF(HOUR,SP.StartDate,SP.EndDate) - ISNULL(ST.BreakTime,0)),0) AS FLOAT)) AS FLOAT) - 
	--CAST(SUM(
	--(ISNULL(dbo.FN_MondaytoFridayHours(SP.StartDate,sp.EndDate),0) * ISNULL(Sr.WH_MondayToFrinday,0)) +
	--(ISNULL((DATEDIFF(ww,SP.StartDate , sp.EndDate)) * ISNULL(sr.WH_Sunday,0),0)) +
	--(ISNULL((DATEDIFF(day, -2, sp.EndDate)/7 - DATEDIFF(day, -1, SP.StartDate)/7) * ISNULL(sr.WH_Saturday,0),0))) as FLOAT)
	--ELSE 0 END as [Overtime],

	CASE WHEN 
	CAST(SUM(CAST(ISNULL(SS.TotalHours,0) AS FLOAT)) AS FLOAT) > 
	CAST(SUM(
	(ISNULL(dbo.FN_MondaytoFridayHours(SP.StartDate,sp.EndDate),0) * ISNULL(Sr.WH_MondayToFrinday,0)) +
	(ISNULL((DATEDIFF(ww,SP.StartDate , sp.EndDate)) * ISNULL(sr.WH_Sunday,0),0)) +
	(ISNULL((DATEDIFF(day, -2, sp.EndDate)/7 - DATEDIFF(day, -1, SP.StartDate)/7) * ISNULL(sr.WH_Saturday,0),0))) as FLOAT)
	THEN 
	(CAST(SUM(CAST(ISNULL(SS.TotalHours,0) AS FLOAT)) AS FLOAT) - 
	CAST(SUM(
	(ISNULL(dbo.FN_MondaytoFridayHours(SP.StartDate,sp.EndDate),0) * ISNULL(Sr.WH_MondayToFrinday,0)) +
	(ISNULL((DATEDIFF(ww,SP.StartDate , sp.EndDate)) * ISNULL(sr.WH_Sunday,0),0)) +
	(ISNULL((DATEDIFF(day, -2, sp.EndDate)/7 - DATEDIFF(day, -1, SP.StartDate)/7) * ISNULL(sr.WH_Saturday,0),0))) as FLOAT))
	* CAST(SUM(ISNULL(SR.OvertimeHours,0)) as FLOAT)
	ELSE 0 END as [Overtime],

	CAST(ISNULL(Sum(ss.TA_TotalHours),0) AS FLOAT) AS [TATime],

	CAST(SUM(
	(ISNULL(dbo.FN_MondaytoFridayHours(SP.StartDate,sp.EndDate),0) * ISNULL(Sr.WH_MondayToFrinday,0)) +
	(ISNULL((DATEDIFF(ww,SP.StartDate , sp.EndDate)) * ISNULL(sr.WH_Sunday,0),0)) +
	(ISNULL((DATEDIFF(day, -2, sp.EndDate)/7 - DATEDIFF(day, -1, SP.StartDate)/7) * ISNULL(sr.WH_Saturday,0),0))) as FLOAT) As [NormalHours]

	FROM shift_staff SS
	LEFT JOIN Shift_Planner_Details SP
	ON SP.ShiftID = SS.ShiftID
	LEFT JOIN ShiftType ST 
	ON SP.ShiftType = ST.ShiftTypeID
	LEFT JOIN Lookup L
	ON L.LookupID = ST.DivisionID
	JOIN STAFF S 
	ON SS.StaffID = S.StaffID
	LEFT JOIN PublicHoliday PH
	ON PH.thisYear = 1 AND
	isnull(PH.IsWorkDay,0) = 0
	AND CAST(PH.Date as date) = CAST(sp.StartDate as Date) 
	JOIN Shift_Rules SR on ST.DivisionID = SR.DivisionID AND ST.BusinessUnit = SR.BusinessUnitID
	WHERE ST.DivisionID IS NOT NULL and 
	(@StartDate is null or SP.StartDate > @StartDate) and(@EndDate is null or sp.EndDate <@EndDate)
	AND (@Region IS NULL OR CharIndex(',' + convert(varchar,ST.DivisionID ) +',' ,  ',' + @Region + ',') > 0) 
	GROUP BY ST.DivisionID,ST.BusinessUnit, L.Value)BB
	GROUP BY BB.DivisionID, BB.DivisionName)B
	)C
WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1)
GO