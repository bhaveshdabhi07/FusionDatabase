SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_LeaveReport]  (
@Date Datetime,
@CSVStaffIDs varchar(8000), 
@BusinessUnitID varchar(8000), 
@DivisionID integer) AS


/***************************************************************************
Created by		:	???
Created date	:	???
Last modified	:	2018/10/15
Modified by		:   Mubin Saiyed
***************************************************************************/

/*
DECLARE @Date as Datetime
DECLARE @CSVStaffIDs as varchar(8000)
DECLARE @BusinessUnitID as varchar(8000)
DECLARE @DivisionID as integer
SET @Date = getdate()
SET @CSVStaffIDs = '0'
SET @BusinessUnitID = '0'
SET @DivisionID = 0
*/

SET ANSI_WARNINGS OFF
SET NOCOUNT ON


IF OBJECT_ID(N'tempdb..#TEMPRPT', N'U') IS NOT NULL 
BEGIN
	DROP TABLE #TEMPRPT
END

CREATE TABLE #TEMPRPT
(
[StaffID] int,
[LeaveProfileID] int,
[DateEmployed] datetime,
[SickLeaveCycleMonths] int,
[MAxAnnualLeavePerYear] int,
[MaxAccumMonths] int,
[AtDate] datetime,
[AnnualCycleNo] int,
[AnnualCycleStart] datetime,
[AnnualCycleEnd] datetime,
[SickCycleNo] int,
[SickCycleStart] datetime,
[SickCycleEnd] datetime,
[MaxNegativeLeavePerYear] int,
[AnnualLeavePerYear] float,
[SickLeavePerYear] float,
[SickLeavePerCycle] float,
[CasualLeavePerYear] float,
[FamilyLeavePerYear] float,
[StudyLeavePerYear] float,
[OvertimeLeavePerYear] float,
[CommissioningLeaveAccrued] float,
[AdoptionLeaveAccrued] float,
[AnnualLeaveAccrued] float,
[CasualLeaveAccrued] float,
[DiscretionaryLeaveAccrued] float,
[FamilyLeaveAccrued] float,
[InjuryLeaveAccrued] float,
[MaternityLeaveAccrued] float,
[ParentalLeaveAccrued] float, 
[SickLeaveAccrued] float,
[StudyLeaveAccrued] float,
[OvertimeLeaveAccrued] float,
[UnpaidLeaveAccrued] float,
[BonusLeaveAccrued] float,
[CommissioningLeaveDayTaken] float,
[AdoptionLeaveDayTaken] float,
[AnnualLeaveDayTaken] float,
[CasualLeaveDayTaken] float,
[DiscretionaryLeaveDayTaken] float, 
[FamilyLeaveDayTaken] float,
[InjuryLeaveDayTaken] float,
[MaternityLeaveDayTaken] float,
[ParentalLeaveDayTaken] float,
[SickLeaveDayTaken] float,
[StudyLeaveDayTaken] float,
[OvertimeLeaveDayTaken] float,
[UnpaidLeaveDayTaken] float,
[BonusLeaveDayTaken] float,
[CommissioningLeaveRemaining] float,
[AdoptionLeaveRemaining] float,
[AnnualLeaveRemaining] float,
[CasualLeaveRemaining] float,
[DiscretionaryLeaveRemaining] float, 
[FamilyLeaveRemaining] float,
[InjuryLeaveRemaining] float,
[MaternityLeaveRemaining] float,
[ParentalLeaveRemaining] float,
[SickLeaveRemaining] float,
[StudyLeaveRemaining] float,
[OvertimeLeaveRemaining] float,
[UnpaidLeaveRemaining] float,
[BonusLeaveRemaining] float,
[CommissioningLeaveDayPending] float,
[AdoptionLeaveDayPending] float,
[AnnualLeaveDayPending] float,
[CasualLeaveDayPending] float,
[DiscretionaryLeaveDayPending] float,
[FamilyLeaveDayPending] float,
[InjuryLeaveDayPending] float,
[MaternityLeaveDayPending] float,
[ParentalLeaveDayPending] float,
[SickLeaveDayPending] float,
[StudyLeaveDayPending] float,
[OvertimeLeaveDayPending] float,
[UnpaidLeaveDayPending] float,
[BonusLeaveDayPending] float,
[LeaveProfileStartDate] datetime,
[LeaveProfileEndDate] datetime
)

 
INSERT INTO #TEMPRPT EXEC sp_LeaveCalc @Date=@Date, @StaffID =@CSVStaffIDs, @BusinessUnitID =@BusinessUnitID, @DivisionID=@DivisionID

SELECT S.StaffID,
LC.Value as [Country],
SS.FirstName as [Name],
SS.Surname as [LastName],
LD.Value as [Division],
SS.staffnum as [EmployeeCode],
LJD.Value as [Department],
LSP.Value as [Position],
LP.LeaveName as [LeaveProfile],
MAX(S.AnnualCycleNo) as [AnnuallCycleNo], 
convert(varchar,MAX(AnnualCycleStart),111) as [AnnualCycleStart],
convert(varchar,MAX(AnnualCycleEnd),111) as [AnnualCycleEnd], 
MAX(SickCycleNo) as [SickCycleNo],
convert(varchar,Max(SickCycleStart),111) as [SickCycleStart],
convert(varchar,Max(SickCycleEnd),111) as [SickCycleEnd],
round(MAX(AnnualLeavePerYear),0) as [AnnualLeavePA],
round((MAX(AnnualLeavePerYear) / 365) * DateDiff(d,MAX(AnnualCycleStart),@date ),2) as [AnnualLeaveAccrued],
Round(isnull(SLP.AnnualLeaveDayTaken,0),2) as [AnnualLeaveDaysTaken],
Round(Sum(isnull([AnnualLeaveRemaining],0)),2)  as [AnnualLeaveRemaining],
Round((SickLeaveCycleMonths /12.0) * SickLeavePerYear,2) as [SickLeavePCycle],
Round(Sum(isnull(SickLeaveAccrued,0)),2) as [SickLeaveAccrued],
round(Sum(isnull(S.SickLeaveDayTaken,0)),2) as [SickLeaveDaysTaken],
Round(Sum(isnull(SickLeaveAccrued,0)) - Sum(isnull(SickLeaveDayTaken,0)),2) as [SickLeaveRemaining],
round(FamilyLeavePerYear,2) as [FamilyLeavePA],
Round(Sum(isnull(FamilyLeaveAccrued,0)),2) as [FamilyLeaveAccrued],
round(Sum(isnull(S.FamilyLeaveDayTaken,0)),2) as [FamilyLeaveDaysTaken],
Round(Sum(isnull(FamilyLeaveAccrued,0)) - Sum(isnull(FamilyLeaveDayTaken,0)),2) as [FamilyLeaveRemaining],
round(StudyLeavePerYear,2) as [StudyLeavePA],
Round(Sum(isnull(StudyLeaveAccrued,0)),2) as [StudyLeaveAccrued],
Round(Sum(isnull(S.StudyLeaveDayTaken,0)),2) as [StudyLeaveDaysTaken],
Round(Sum(isnull(StudyLeaveAccrued,0)) - Sum(isnull(StudyLeaveDayTaken,0)),2) as [StudyLeaveRemaining],
round(OvertimeLeavePerYear, 2) as [OvertimeLeavePA],
Round(Sum(isnull(OvertimeLeaveAccrued,0)),2) as [OvertimeLeaveAccrued],
Round(Sum(isnull(S.OvertimeLeaveDayTaken,0)),2) as [OvertimeLeaveDaysTaken],
Round(Sum(isnull(OvertimeLeaveAccrued,0)) - Sum(isnull(OvertimeLeaveDayTaken,0)),2) as [OvertimeLeaveRemaining],
Sum(isnull(S.DiscretionaryLeaveDayTaken,0)) as [DiscretionaryLeaveDaysTaken],
Sum(isnull(S.MaternityLeaveDayTaken,0)) as [MatPatLeaveDaysTaken],
Sum(isnull(S.UnpaidLeaveDayTaken,0)) as [UnpaidLeaveDaysTaken]
FROM #TEMPRPT S
LEFT JOIN (SELECT StaffID, max(LeaveprofileID) as [LeaveprofileID], sum(isnull(AnnualLeaveDayTaken,0)) as [AnnualLeaveDayTaken] FROM #TEMPRPT WHERE @Date Between AnnualCycleStart and AnnualCycleEnd  GROUP BY  StaffID ) SLP
	ON S.StaffID = SLP.StaffID
LEFT JOIN (SELECT StaffID, Firstname, SurName, DepartmentID,staffnum,JobDepartment, Position,Citizenship FROM Staff) SS
	ON S.StaffID = SS.StaffID
LEFT JOIN Lookup LC
	ON SS.Citizenship = LC.Lookupid
LEFT JOIN Lookup LJD
	ON SS.JobDepartment = LJD.LookupID
LEFT JOIN Lookup LSP
	ON SS.Position = LSP.LookupID
LEFT JOIN Lookup LD
	ON SS.DepartmentID = LD.LookupID
LEFT JOIN (SELECT LeaveDefaultID, LeaveName FROM LeaveProfileDetails) LP
	ON SLP.LeaveProfileID = LP.LeaveDefaultID
GROUP BY S.StaffID, SS.Firstname, SS.Surname, LD.Value,SS.StaffNum, LP.LeaveName,  DateEmployed, SickLeaveCycleMonths,MAxAnnualLeavePerYear, MaxAccumMonths, 
SickLeavePerYear,SickLeaveCycleMonths,FamilyLeavePerYear,StudyLeavePerYear, OvertimeLeavePerYear, SLP.AnnualLeaveDayTaken,LJD.Value, LSP.Value, LC.Value
GO