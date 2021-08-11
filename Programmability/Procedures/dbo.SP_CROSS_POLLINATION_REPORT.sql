SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE Procedure [dbo].[SP_CROSS_POLLINATION_REPORT](@StartDate datetime,@EndDate datetime)
AS
--created by	: hal
--created date	: ???
--modified by	: dylan
--modified date : 2021/05/13
--comments		: reworked to use staff num matching instead of staff name to fix issue at BBD where hey have 2 users with the sanme name


--DECLARE @StartDate as datetime
--DECLARE @EndDate as datetime
--SET @StartDate ='2018/01/01'
--SET @EndDate =  GETDATE()

SET NOCOUNT ON
SET ANSI_WARNINGS OFF

DECLARE @TempCP Table
(
UnitID int,
Unit varchar(500),
TotalProjHrs decimal(18,2),
StaffName varchar(1000),
StaffNum varchar(50),
ProjUnitID int,
ProjUnit varchar(500),
TotalCrossHours decimal(18,2),
TotalOverheadHours decimal(18,2),
Utilization decimal(18,2),
Division Varchar(500),
IgnoreoverheadCrossPollination bit,
LastMoveDate DATETIME,
LastMoveFrom VARCHAR(100),
LastMoveTo VARCHAR(100)
)

INSERT INTO @TempCP (UnitID,Unit,TotalProjHrs,StaffName,StaffNum,ProjUnitID,ProjUnit,TotalCrossHours,Division,IgnoreoverheadCrossPollination,LastMoveDate,LastMoveFrom,LastMoveTo)

        SELECT
        LSJobDept.Lookupid as [UnitID],
        LSJobDept.Value as [Unit],
        0 AS [Total Project Hours],
        S.[Resource Name],
		S.StaffNum,
        LJobDept.Lookupid as [ProjUnitID],
        LJobDept.Value as [Pollination Unit],
        sum(isnull(TS.[TotalHours],0)) as [Total Time],
        LDiv.Value as [Division],
        S.IgnoreoverheadCrossPollination,
        LM.DateMoved,
		LMO.Value,
		LMN.Value
        FROM ( 
            --Timesheets not yet authorised
            SELECT SUM(T1.HoursDone) AS [TotalHours], T1.DeveloperID,ProjectID, U.StaffID,U.DefaultDivisionID
            FROM Timesheet T1  
            LEFT JOIN (SELECT DevApptID, GeneralDescription FROM DevAppointment) DevAppt
                ON DevAppt.DevApptID = T1.DevApptID
            LEFT JOIN (SELECT UserID, StaffID,DefaultDivisionID FROM Users) U
                ON T1.DeveloperID = U.UserID
            WHERE ISNULL(T1.TimesheetID, 0) NOT IN (SELECT ISNULL(TimesheetID, 0)  FROM TimesheetBilling)
            AND T1.TimesheetDate BETWEEN @StartDate AND @EndDate 
            GROUP BY T1.DeveloperID,T1.ProjectID, U.StaffID, U.DefaultDivisionID
            
            UNION ALL
                                
            --Timesheets already authorised
            SELECT SUM(ISNULL(TB.TotalHours,0)) AS [TotalHours], TB.UserID,ProjectID, u.StaffID, U.DefaultDivisionID
            FROM TimesheetBilling TB
            LEFT JOIN (SELECT TimesheetID, DevapptID, Declined,  Approved, Billed, InvoiceNo, CapturedDate,  NeedInvoice FROM Timesheet) DevAppt
                ON TB.TimesheetID = DevAppt.TimesheetID
            LEFT JOIN (SELECT UserID, StaffID, DefaultDivisionID FROM Users) U
                ON TB.UserID  = U.UserID
            WHERE TB.TimesheetDate BETWEEN @StartDate AND @EndDate
            GROUP BY TB.UserID,TB.ProjectID, U.StaffID, U.DefaultDivisionID
            ) TS
        LEFT JOIN (SELECT StaffID, ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '') AS [Resource Name], StaffNum, JobDepartment,isActive,IgnoreoverheadCrossPollination FROM Staff) S
            ON TS.StaffID= S.StaffID
        LEFT JOIN ( SELECT SLi.StaffID, SLi.ChangedToDeptID , convert(varchar,SLi.EffectiveDate,111) as [EffectiveDate], convert(varchar,isnull(min(slii.Effectivedate),'3000/12/31'),111) as [ToDate]
                    FROM Staff_Log  SLi 
                    LEFT JOIN (SELECT StaffID, EffectiveDate  FROM  Staff_Log ) SLii
                        ON SLi.StaffID = SLii.StaffID  AND convert(varchar,SLi.EffectiveDate,111) < convert(varchar,SLii.EffectiveDate,111) 
                    GROUP BY SLi.StaffID,  convert(varchar,SLi.EffectiveDate,111),ChangedToDeptID ) SL
            ON S.StaffID = SL.StaffID AND @EndDate  BETWEEN SL.EffectiveDate and SL.todate 
LEFT JOIN (SELECT min(ID) as [ID], StaffID FROM Staff_Log Group BY StaffID) SLM
ON S.StaffID = SLM.StaffID 
LEFT JOIN (SELECT ChangedFromDeptID as [FistJobDept] ,ID FROM Staff_Log) SLMi
ON SLM.ID = SLMi.ID
        LEFT JOIN (SELECT ProjectID,JobDepartmentID FROM Projects) P
            ON TS.ProjectID = P.ProjectID
        LEFT JOIN (SELECT LookupID, Value FROM Lookup) LJobDept
            ON P.JobDepartmentID =  LJobDept.LookupID
        LEFT JOIN (SELECT LookupID, Value FROM Lookup) LSJobDept
            ON LSJobDept.LookupID = ISNULL(SL.ChangedToDeptID, isnull(SLMi.[FistJobDept] ,S.JobDepartment) )    
        LEFT JOIN (SELECT LookupID, Value FROM Lookup) LDiv
            ON TS.DefaultDivisionID= LDiv.LookupID 
        
        --only the last change    
        LEFT JOIN (SELECT StaffID, MAX(EffectiveDate) AS DateMoved FROM Staff_Log WHERE EffectiveDate < @EndDate GROUP BY StaffID) LM
ON LM.StaffID = S.StaffID
LEFT JOIN Staff_Log SLMAX
ON SLMAX.StaffID = S.StaffID	
AND SLMAX.Effectivedate = LM.DateMoved
LEFT JOIN Lookup LMO
ON LMO.LookupID = SLMAX.ChangedFromDeptID
AND LMO.CLASS = 'jobdepartment'
LEFT JOIN Lookup LMN
ON LMN.LookupID = SLMAX.ChangedToDeptID
AND LMN.CLASS = 'jobdepartment'
    WHERE (ISNULL(S.isActive,0) = 1 OR  ISNULL(S.isActive,0) = 0)
    --{and}


GROUP BY     S.[Resource Name], S.StaffNum,LSJobDept.Value, LJobDept.Value,LJobDept.LookupID,LSJobDept.Lookupid,LDiv.Value, S.IgnoreoverheadCrossPollination,LM.DateMoved,LMO.Value,LMN.Value
ORDER BY   LSJobDept.Value,S.[Resource Name]


--Set the total of all hours worked in the date range
UPDATE @TempCP 
SET TotalProjHrs = CPi.Hrs
FROM @TempCP CP
LEFT JOIN (SELECT StaffNum, Sum(TotalCrossHours) as [Hrs] FROM @TempCP Group by StaffNum) CPi
ON CP.StaffNum = CPi.StaffNum 


--Set the total of all overhead hours worked in the date range
UPDATE @TempCP 
SET TotalOverheadHours = isnull(CPi.Hrs,0)
FROM @TempCP CP
LEFT JOIN (SELECT StaffNum, Sum(TotalCrossHours) as [Hrs] FROM @TempCP WHERE ProjUnitID in (SELECT JobDepartmentID FROM OverheadJobDepartment) Group by StaffNum) CPi
ON CP.StaffNum = CPi.StaffNum 
WHERE UnitID not in ( SELECT JobDepartmentID FROM OverheadJobDepartment)
AND isnull(CP.IgnoreoverheadCrossPollination ,0) = 0 /*Case 7*/

DELETE FROM @TempCP where ProjUnitID in (SELECT JobDepartmentID FROM OverheadJobDepartment) AND isnull(IgnoreoverheadCrossPollination ,0) = 0


--Split the overhead hours between the non-overhead units
UPDATE @TempCP 
SET TotalOverheadHours = TotalOverheadHours * (TotalCrossHours / CASE WHEN isnull(TotalProjHrs,0) - isnull(TotalOverheadHours,0 ) = 0 THEN 1 ELSE isnull(TotalProjHrs,0) - isnull(TotalOverheadHours,0 ) END)
FROM @TempCP CP
LEFT JOIN (SELECT StaffNum, Sum(TotalCrossHours) as [Hrs] FROM @TempCP WHERE ProjUnitID in (SELECT JobDepartmentID FROM OverheadJobDepartment) Group by StaffNum) CPi
ON CP.StaffNum = CPi.StaffNum 


SELECT
Division,
Unit as Unit,
(isnull([TotalProjHrs],0)) AS TotalProjectHours,
StaffNum AS StaffNo,
StaffName as StaffName,
LastMoveDate AS LastMovedDate,
LastMoveFrom AS LastMovedFromUnit,
LastMoveTo AS LastMovedToUnit,
ProjUnit as PollinationUnit,
isnull([TotalCrossHours],0) + isnull([TotalOverheadHours],0) as TotalTime,
--isnull([TotalOverheadHours],0) as [Pollination Overhead Time],
round(((isnull([TotalCrossHours],0) + isnull([TotalOverheadHours],0)) / isnull([TotalProjHrs],0))  * 100,2)  AS PercUtilisation,
'' as CTC,
'' AS OtherUnitCost
FROM @TempCP
WHERE Unit <> ProjUnit
ORDER BY   Unit,StaffName

SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO