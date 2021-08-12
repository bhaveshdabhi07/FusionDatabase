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
	[StaffID] [int] NULL,
	[LeaveProfileID] [int] NULL,
	[DateEmployed] [datetime] NULL,
	[SickLeaveCycleMonths] [float] NULL,
	[StatLeaveCycleMonths] [int] NULL,
	[NonStatLeaveCycleMonths] [int] NULL,
	[MAxAnnualLeavePerYear] [int] NULL,
	[MaxAccumMonths] [int] NULL,
	[AtDate] [datetime] NULL,
	[AnnualCycleNo] [int] NULL,
	[AnnualCycleStart] [datetime] NULL,
	[AnnualCycleEnd] [datetime] NULL,
	[SickCycleNo] [int] NULL,
	[SickCycleStart] [datetime] NULL,
	[SickCycleEnd] [datetime] NULL,
	[MaxNegativeLeavePerYear] [int] NULL,
	[AnnualLeavePerYear] [float] NULL,
	[SickLeavePerYear] [float] NULL,
	[SickLeavePerCycle] [int] NULL,
	[CasualLeavePerYear] [float] NULL,
	[FamilyLeavePerYear] [int] NULL,
	[StudyLeavePerYear] [int] NULL,
	[OvertimeLeavePerYear] [int] NULL,
	[StatLeavePerYear] [numeric](35, 19) NULL,
	[NonStatLeavePerYear] [numeric](35, 19) NULL,
	[CommissioningLeaveAccrued] [float] NULL,
	[AdoptionLeaveAccrued] [float] NULL,
	[AnnualLeaveAccrued] [float] NULL,
	[CasualLeaveAccrued] [float] NULL,
	[DiscretionaryLeaveAccrued] [float] NULL,
	[FamilyLeaveAccrued] [float] NULL,
	[InjuryLeaveAccrued] [float] NULL,
	[MaternityLeaveAccrued] [float] NULL,
	[ParentalLeaveAccrued] [float] NULL,
	[SickLeaveAccrued] [float] NULL,
	[StudyLeaveAccrued] [float] NULL,
	[OvertimeLeaveAccrued] [float] NULL,
	[UnpaidLeaveAccrued] [float] NULL,
	[BonusLeaveAccrued] [float] NULL,
	[StatLeaveAccrued] [float] NULL,
	[NonStatLeaveAccrued] [float] NULL,
	[CommissioningLeaveDayTaken] [float] NULL,
	[AdoptionLeaveDayTaken] [float] NULL,
	[AnnualLeaveDayTaken] [float] NULL,
	[CasualLeaveDayTaken] [float] NULL,
	[DiscretionaryLeaveDayTaken] [float] NULL,
	[FamilyLeaveDayTaken] [float] NULL,
	[InjuryLeaveDayTaken] [float] NULL,
	[MaternityLeaveDayTaken] [float] NULL,
	[ParentalLeaveDayTaken] [float] NULL,
	[SickLeaveDayTaken] [float] NULL,
	[StudyLeaveDayTaken] [float] NULL,
	[OvertimeLeaveDayTaken] [float] NULL,
	[UnpaidLeaveDayTaken] [float] NULL,
	[BonusLeaveDayTaken] [float] NULL,
	[StatLeaveDayTaken] [float] NULL,
	[NonStatLeaveDayTaken] [float] NULL,
	[CommissioningLeaveRemaining] [float] NULL,
	[AdoptionLeaveRemaining] [float] NULL,
	[AnnualLeaveRemaining] [float] NULL,
	[CasualLeaveRemaining] [float] NULL,
	[DiscretionaryLeaveRemaining] [float] NULL,
	[FamilyLeaveRemaining] [float] NULL,
	[InjuryLeaveRemaining] [float] NULL,
	[MaternityLeaveRemaining] [float] NULL,
	[ParentalLeaveRemaining] [float] NULL,
	[SickLeaveRemaining] [float] NULL,
	[StudyLeaveRemaining] [float] NULL,
	[OvertimeLeaveRemaining] [float] NULL,
	[UnpaidLeaveRemaining] [float] NULL,
	[BonusLeaveRemaining] [float] NULL,
	[StatLeaveRemaining] [float] NULL,
	[NonStatLeaveRemaining] [float] NULL,
	[CommissioningLeaveDayPending] [float] NULL,
	[AdoptionLeaveDayPending] [float] NULL,
	[AnnualLeaveDayPending] [float] NULL,
	[CasualLeaveDayPending] [float] NULL,
	[DiscretionaryLeaveDayPending] [float] NULL,
	[FamilyLeaveDayPending] [float] NULL,
	[InjuryLeaveDayPending] [float] NULL,
	[MaternityLeaveDayPending] [float] NULL,
	[ParentalLeaveDayPending] [float] NULL,
	[SickLeaveDayPending] [float] NULL,
	[StudyLeaveDayPending] [float] NULL,
	[OvertimeLeaveDayPending] [float] NULL,
	[UnpaidLeaveDayPending] [float] NULL,
	[BonusLeaveDayPending] [float] NULL,
	[StatLeaveDayPending] [float] NULL,
	[NonStatLeaveDayPending] [float] NULL,
	[LeaveProfileStartDate] [datetime] NULL,
	[LeaveProfileEndDate] [datetime] NULL,
	[AnnualLeaveToExpire] [float] NULL,
	[AnnualLeaveExpiryDate] [datetime] NULL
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
Sum(isnull(S.UnpaidLeaveDayTaken,0)) as [UnpaidLeaveDaysTaken],
Round((isnull(StatLeaveCycleMonths,0) /12.0) * isnull(StatLeavePerYear,0),2) as [StatLeavePCycle],
Round(Sum(isnull(StatLeaveAccrued,0)),2) as [StatLeaveAccrued],
round(Sum(isnull(S.StatLeaveDayTaken,0)),2) as [StatLeaveDaysTaken],
Round(Sum(isnull(StatLeaveAccrued,0)) - Sum(isnull(StatLeaveDayTaken,0)),2) as [StatLeaveRemaining],
Round((isnull(NonStatLeaveCycleMonths,0) /12.0) * isnull(NonStatLeavePerYear,0),2) as [NonStatLeavePCycle],
Round(Sum(isnull(NonStatLeaveAccrued,0)),2) as [NonStatLeaveAccrued],
round(Sum(isnull(S.NonStatLeaveDayTaken,0)),2) as [NonStatLeaveDaysTaken],
Round(Sum(isnull(NonStatLeaveAccrued,0)) - Sum(isnull(NonStatLeaveDayTaken,0)),2) as [NonStatLeaveRemaining]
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
SickLeavePerYear,SickLeaveCycleMonths,FamilyLeavePerYear,StudyLeavePerYear, OvertimeLeavePerYear, SLP.AnnualLeaveDayTaken,LJD.Value, LSP.Value, LC.Value,
StatLeavePerYear,StatLeaveCycleMonths,NonStatLeavePerYear,NonStatLeaveCycleMonths
GO