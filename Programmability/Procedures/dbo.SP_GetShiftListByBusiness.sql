SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO





CREATE PROCEDURE [dbo].[SP_GetShiftListByBusiness]
@Start AS INT,
@Length AS INT,
@SortColumn AS INT,
@SortDir AS NVARCHAR(10),
@BusinessUnitId int,
@StartDate datetime=null,
@EndDate datetime=null
AS
/***************************************************************************
Created by : Hemanshu
Created date : 19/03/2019
Last modified by: Bhavesh Dabhi
Last modified : 27/04/2020 
Note :   Changed the calculation of overtime hours
*************************************************************************/

SELECT ot.*
	FROM
	(
	SELECT COUNT(*) OVER () AS ROW_COUNT, 
	ROW_NUMBER() OVER (ORDER BY 
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN AA.[StaffName] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN AA.[StaffName] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN AA.[TotalHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN AA.[TotalHours] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN AA.[SaturdayHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN AA.[SaturdayHours] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN AA.[SundayHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN AA.[SundayHours] END desc, 
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN AA.[RequiredHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN AA.[RequiredHours] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN AA.[NightShiftHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN AA.[NightShiftHours] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN (AA.[Holiday]) END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN (AA.[Holiday]) END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN AA.[Overtime] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN AA.[Overtime] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN AA.[TATime] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN AA.[TATime] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN AA.[TotalHours] - AA.[TATime] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN AA.[TotalHours] - AA.[TATime] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN AA.[NormalHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN AA.[NormalHours] END desc
	) As [Key],* from 
	(
	SELECT 
	ISNULL(L.Value,'') AS [DivisionName],
	ST.BusinessUnit,
	S.Firstname +' '+S.Surname AS [StaffName],
	S.StaffID as [StaffID],
	S.Email,
	CAST(SUM(ISNULL(SS.TotalHours,0)) AS FLOAT) As [TotalHours],
	CAST(SUM(
	CASE WHEN ISNULL(PH.PublicHolidayID,0) > 0 THEN 
	0 
	ELSE
	CASE WHEN DATENAME(WEEKDAY,sp.StartDate) = 'Saturday' THEN ISNULL((SR.SaturdayHours * SS.TotalHours),0) ELSE 0 END 
	END) AS FLOAT) As [SaturdayHours],

	CAST(SUM(CASE WHEN DATENAME(WEEKDAY,sp.StartDate) = 'Sunday' THEN ISNULL((SR.SundayHours * SS.TotalHours),0) ELSE 0 END) AS FLOAT) AS [SundayHours],
	CAST(SUM(CAST(ISNULL((DATEDIFF(HOUR,SP.StartDate,SP.EndDate) - ISNULL(ST.BreakTime,0)),0) AS FLOAT)) AS FLOAT) AS [RequiredHours],

	CAST(SUM(
	CASE WHEN CAST(ss.EndDate AS TIME) > CAST(ISNULL(ST.NightShiftStart,'18:00') AS TIME) 
	THEN 
	(SR.NightShiftHours * DATEDIFF(HOUR,CAST(ISNULL(ST.NightShiftStart,'18:00') AS TIME),CAST(SS.EndDate AS TIME)))ELSE 0 
	END) AS FLOAT) AS [NightShiftHours],

	CAST(SUM(
	CASE WHEN DATENAME(WEEKDAY,sp.StartDate) = 'Sunday' THEN 
	0
	ELSE
	CASE WHEN ISNULL(PH.PublicHolidayID,0) > 0  THEN ISNULL((SR.HolidayHours * SS.TotalHours),0) ELSE 0 END 
	END) AS FLOAT) AS [Holiday], 

	--CAST(SUM((SS.TotalHours-(DATEDIFF(HOUR,CAST(SP.StartDate as time),CAST(SP.EndDate as TIME))-ISNULL(ST.BREAKTIME,0))) * (ISNULL(SR.OvertimeHours,0))) AS FLOAT)
	--as [Overtime],

	--CASE WHEN CAST(SUM(CAST(ISNULL((DATEDIFF(HOUR,SP.StartDate,SP.EndDate) - ISNULL(ST.BreakTime,0)),0) AS FLOAT)) AS FLOAT) > 
	--CAST(SUM(
	--(ISNULL(dbo.FN_MondaytoFridayHours(SP.StartDate,sp.EndDate),0) * ISNULL(Sr.WH_MondayToFrinday,0)) +
	--(ISNULL((DATEDIFF(ww,SP.StartDate , sp.EndDate)) * ISNULL(sr.WH_Sunday,0),0)) +
	--(ISNULL((DATEDIFF(day, -2, sp.EndDate)/7 - DATEDIFF(day, -1, SP.StartDate)/7) * ISNULL(sr.WH_Saturday,0),0))) AS FLOAT)
	--THEN
	--CAST(SUM(CAST(ISNULL((DATEDIFF(HOUR,SP.StartDate,SP.EndDate) - ISNULL(ST.BreakTime,0)),0) AS FLOAT)) AS FLOAT) - 
	--CAST(SUM(
	--(ISNULL(dbo.FN_MondaytoFridayHours(SP.StartDate,sp.EndDate),0) * ISNULL(Sr.WH_MondayToFrinday,0)) +
	--(ISNULL((DATEDIFF(ww,SP.StartDate , sp.EndDate)) * ISNULL(sr.WH_Sunday,0),0)) +
	--(ISNULL((DATEDIFF(day, -2, sp.EndDate)/7 - DATEDIFF(day, -1, SP.StartDate)/7) * ISNULL(sr.WH_Saturday,0),0))) AS FLOAT)
	--ELSE 0 END as [Overtime],

	CASE WHEN CAST(SUM(CAST(ISNULL(SS.TotalHours,0) AS FLOAT)) AS FLOAT) > 
	CAST(SUM(
	(ISNULL(dbo.FN_MondaytoFridayHours(SP.StartDate,sp.EndDate),0) * ISNULL(Sr.WH_MondayToFrinday,0)) +
	(ISNULL((DATEDIFF(ww,SP.StartDate , sp.EndDate)) * ISNULL(sr.WH_Sunday,0),0)) +
	(ISNULL((DATEDIFF(day, -2, sp.EndDate)/7 - DATEDIFF(day, -1, SP.StartDate)/7) * ISNULL(sr.WH_Saturday,0),0))) AS FLOAT)
	THEN
	(CAST(SUM(CAST(ISNULL(SS.TotalHours,0) AS FLOAT)) AS FLOAT) - 
	CAST(SUM(
	(ISNULL(dbo.FN_MondaytoFridayHours(SP.StartDate,sp.EndDate),0) * ISNULL(Sr.WH_MondayToFrinday,0)) +
	(ISNULL((DATEDIFF(ww,SP.StartDate , sp.EndDate)) * ISNULL(sr.WH_Sunday,0),0)) +
	(ISNULL((DATEDIFF(day, -2, sp.EndDate)/7 - DATEDIFF(day, -1, SP.StartDate)/7) * ISNULL(sr.WH_Saturday,0),0))) AS FLOAT))
	* CAST(SUM(ISNULL(SR.OvertimeHours,0)) as FLOAT)
	ELSE 0 END as [Overtime],


	CAST(SUM(ISNULL(ss.TA_TotalHours,0)) AS FLOAT) AS [TATime],

	CAST(SUM(
	(ISNULL(dbo.FN_MondaytoFridayHours(SP.StartDate,sp.EndDate),0) * ISNULL(Sr.WH_MondayToFrinday,0)) +
	(ISNULL((DATEDIFF(ww,SP.StartDate , sp.EndDate)) * ISNULL(sr.WH_Sunday,0),0)) +
	(ISNULL((DATEDIFF(day, -2, sp.EndDate)/7 - DATEDIFF(day, -1, SP.StartDate)/7) * ISNULL(sr.WH_Saturday,0),0))) AS FLOAT)
	 As [NormalHours]

	FROM shift_staff SS
	LEFT JOIN Shift_Planner_Details SP
	ON SP.ShiftID = SS.ShiftID
	LEFT JOIN ShiftType ST 
	ON SP.ShiftType = ST.ShiftTypeID
	JOIN STAFF S 
	ON SS.StaffID = S.StaffID
	LEFT JOIN PublicHoliday PH
	ON isnull(PH.IsWorkDay,0) = 0
	AND CAST(PH.Date as Date) = CAST(sp.StartDate as Date) 
	LEFT JOIN Lookup L
	ON L.LookupID = ST.BusinessUnit
	JOIN Shift_Rules SR on ST.DivisionID = SR.DivisionID AND ST.BusinessUnit = SR.BusinessUnitID
	WHERE ST.BusinessUnit =@BusinessUnitId AND (@StartDate is null or SP.StartDate > @StartDate) and(@EndDate is null or sp.EndDate <@EndDate)
	GROUP BY ST.BusinessUnit, L.Value,S.Firstname,S.Surname,S.StaffID,S.Email
	)AA
	) ot 
WHERE ot.[Key] > @Start AND (ot.[Key] <= (@length + @Start) OR @Length = -1);
GO