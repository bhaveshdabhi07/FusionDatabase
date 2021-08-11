SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE[dbo].[SP_GetShiftListByStaff]
@Start AS INT,
@Length AS INT,
@SortColumn AS INT,
@SortDir AS NVARCHAR(10),
@StaffId int,
@BusinessUnit int,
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
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN AA.ShiftName END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN AA.ShiftName END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN AA.ShiftType END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN AA.ShiftType END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN AA.StartDate END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN AA.StartDate END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN AA.EndDate END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN AA.EndDate END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN AA.[NightShiftHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN AA.[NightShiftHours] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN AA.[Overtime] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN AA.[Overtime] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN AA.[RequiredHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN AA.[RequiredHours] END desc, 
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN AA.[TotalHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN AA.[TotalHours] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN AA.[TATime] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN AA.[TATime] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN (AA.[TotalHours] - AA.[TATime]) END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN (AA.[TotalHours] - AA.[TATime]) END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN AA.[SaturdayHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN AA.[SaturdayHours] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN AA.[SundayHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN AA.[SundayHours] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN AA.[Holiday] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN AA.[Holiday] END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN AA.[NormalHours] END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN AA.[NormalHours] END desc
	) As [Key],* from 
	(
	SELECT
	ISNULL(L.Value,'') AS [DivisionName],
	L.LookupID AS [BusinessUnit],
	A.StaffID as [StaffID],
	A.ShiftName,
	A.ShiftType,
	A.StartDate,
	A.EndDate,
	CAST(SUM([Total Hours]) as float) AS [TotalHours],
	CAST(SUM([Saturday Hours]) as float) AS [SaturdayHours],
	Cast(SUM([Sunday Hours])as float) AS [SundayHours],
	Cast(SUM([Required Hours])as float) AS [RequiredHours],
	Cast(SUM([Night Shift Hours])as float) AS [NightShiftHours],
	cast(SUM([Public Holiday])as float) AS [Holiday], 
	cast(SUM(CASE WHEN [OverTime Hours] > 0 THEN [OverTime Hours] ELSE 0 END)as float) AS [Overtime],
	cast(SUM([TAT Hours])as float) AS [TATime],
	cast(SUM([NormalHours])as float) AS [NormalHours]
	FROM ( 
	SELECT 
	ST.BusinessUnit,
	SS.StaffID,
	Sp.ShiftName,
	ST.ShiftType,
	Sp.StartDate,
	sp.EndDate,
	ISNULL(SUM(SS.TotalHours),0) As [Total Hours],

	CASE WHEN ISNULL(PH.PublicHolidayID,0) > 0 THEN 
	0 
	ELSE
	CASE WHEN DATENAME(WEEKDAY,sp.StartDate) = 'Saturday' THEN ISNULL(SUM((SR.SaturdayHours * SS.TotalHours)),0) ELSE 0 END 
	END As [Saturday Hours],

	CASE WHEN DATENAME(WEEKDAY,sp.StartDate) = 'Sunday' THEN ISNULL(SUM((SR.SundayHours * SS.TotalHours)),0) ELSE 0 END AS [Sunday Hours],
	SUM(CAST(ISNULL((DATEDIFF(HOUR,SP.StartDate,SP.EndDate) - ISNULL(ST.BreakTime,0)),0) AS FLOAT)) AS [Required Hours],

	CASE WHEN CAST(ss.EndDate AS TIME) > CAST(ISNULL(ST.NightShiftStart,'18:00') AS TIME)
	THEN
	  --SUM(DATEDIFF(HOUR,CAST(ISNULL(ST.NightShiftStart,'18:00') AS TIME),CAST(SS.EndDate AS TIME)) +
	  SUM(
	  (SR.NightShiftHours * DATEDIFF(HOUR,CAST(ISNULL(ST.NightShiftStart,'18:00') AS TIME),CAST(SS.EndDate AS TIME))))ELSE 0 END
	AS [Night Shift Hours],

	CASE WHEN DATENAME(WEEKDAY,sp.StartDate) = 'Sunday' THEN 
	0
	ELSE
	CASE WHEN ISNULL(PH.PublicHolidayID,0) > 0  THEN ISNULL(SUM((SR.HolidayHours * SS.TotalHours)),0) ELSE 0 END 
	END AS [Public Holiday], 

	--SUM((SS.TotalHours-(DATEDIFF(HOUR,CAST(SP.StartDate as time),CAST(SP.EndDate as TIME))-ISNULL(ST.BREAKTIME,0))) * (ISNULL(SR.OvertimeHours,0)))
	--as [OverTime Hours],

	--CASE WHEN SUM(CAST(ISNULL((DATEDIFF(HOUR,SP.StartDate,SP.EndDate) - ISNULL(ST.BreakTime,0)),0) AS FLOAT)) > 
	--(ISNULL(dbo.FN_MondaytoFridayHours(SP.StartDate,sp.EndDate),0) * SUM(ISNULL(Sr.WH_MondayToFrinday,0))) +
	--(ISNULL((DATEDIFF(ww,SP.StartDate , sp.EndDate)) * SUM(ISNULL(sr.WH_Sunday,0)),0)) +
	--(ISNULL((DATEDIFF(day, -2, sp.EndDate)/7 - DATEDIFF(day, -1, SP.StartDate)/7)*sum(ISNULL(sr.WH_Saturday,0)),0))
	--THEN 
	--SUM(CAST(ISNULL((DATEDIFF(HOUR,SP.StartDate,SP.EndDate) - ISNULL(ST.BreakTime,0)),0) AS FLOAT)) -
	--(ISNULL(dbo.FN_MondaytoFridayHours(SP.StartDate,sp.EndDate),0) * SUM(ISNULL(Sr.WH_MondayToFrinday,0))) +
	--(ISNULL((DATEDIFF(ww,SP.StartDate , sp.EndDate)) * SUM(ISNULL(sr.WH_Sunday,0)),0)) +
	--(ISNULL((DATEDIFF(day, -2, sp.EndDate)/7 - DATEDIFF(day, -1, SP.StartDate)/7)*sum(ISNULL(sr.WH_Saturday,0)),0))
	--ELSE 0 END as [OverTime Hours],


	CASE WHEN SUM(CAST(SS.TotalHours AS FLOAT)) > 
	(ISNULL(dbo.FN_MondaytoFridayHours(SP.StartDate,sp.EndDate),0) * SUM(ISNULL(Sr.WH_MondayToFrinday,0))) +
	(ISNULL((DATEDIFF(ww,SP.StartDate , sp.EndDate)) * SUM(ISNULL(sr.WH_Sunday,0)),0)) +
	(ISNULL((DATEDIFF(day, -2, sp.EndDate)/7 - DATEDIFF(day, -1, SP.StartDate)/7)*sum(ISNULL(sr.WH_Saturday,0)),0))
	THEN 
	(SUM(CAST(SS.TotalHours AS FLOAT)) -
	(ISNULL(dbo.FN_MondaytoFridayHours(SP.StartDate,sp.EndDate),0) * SUM(ISNULL(Sr.WH_MondayToFrinday,0))) +
	(ISNULL((DATEDIFF(ww,SP.StartDate , sp.EndDate)) * SUM(ISNULL(sr.WH_Sunday,0)),0)) +
	(ISNULL((DATEDIFF(day, -2, sp.EndDate)/7 - DATEDIFF(day, -1, SP.StartDate)/7)*sum(ISNULL(sr.WH_Saturday,0)),0))) * SUM(ISNULL(SR.OvertimeHours,0))
	ELSE 0 END as [OverTime Hours],


	ISNULL(Sum(ss.TA_TotalHours),0) AS [TAT Hours],

	    --Count Normal Hours
	    (ISNULL(dbo.FN_MondaytoFridayHours(SP.StartDate,sp.EndDate),0) * SUM(ISNULL(Sr.WH_MondayToFrinday,0))) +
	(ISNULL((DATEDIFF(ww,SP.StartDate , sp.EndDate)) * SUM(ISNULL(sr.WH_Sunday,0)),0)) +
	(ISNULL((DATEDIFF(day, -2, sp.EndDate)/7 - DATEDIFF(day, -1, SP.StartDate)/7)*sum(ISNULL(sr.WH_Saturday,0)),0))
	AS NormalHours 
	FROM shift_staff SS
	LEFT JOIN Shift_Planner_Details SP
	ON SP.ShiftID = SS.ShiftID
	LEFT JOIN ShiftType ST 
	ON SP.ShiftType = ST.ShiftTypeID
	JOIN STAFF S ON SS.StaffID = S.StaffID
	LEFT JOIN PublicHoliday PH
	ON 
	isnull(PH.IsWorkDay,0) = 0
	AND CAST(PH.Date as Date) = CAST(sp.StartDate as Date) 

	JOIN Shift_Rules SR on ST.DivisionID = SR.DivisionID AND ST.BusinessUnit = SR.BusinessUnitID

	WHERE ST.BusinessUnit =@BusinessUnit and S.StaffID=@StaffId AND (@StartDate is null or SP.StartDate > @StartDate) and(@EndDate is null or sp.EndDate <@EndDate)
	GROUP BY ST.BusinessUnit, SS.StaffID, SP.StartDate, SS.EndDate, PH.PublicHolidayID ,sp.ShiftName,ST.ShiftType,sp.StartDate,sp.EndDate,ST.NightShiftStart
	)A
	LEFT JOIN Lookup L
	ON L.LookupID = A.BusinessUnit
	GROUP BY L.Value,L.LookupID,A.StaffID,A.ShiftName,A.ShiftType,A.StartDate,A.EndDate
	)AA
	) ot 
WHERE ot.[Key] > @Start AND (ot.[Key] <= (@length + @Start) OR @Length = -1);
GO