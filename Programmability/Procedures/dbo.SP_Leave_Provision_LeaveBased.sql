SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Leave_Provision_LeaveBased] 
(@Date DateTime,
@StaffID varchar(8000),
@BusinessUnit varchar(8000),
@DivisionID int)
AS
------------------------------------------
--Created By		:	Freddy Schlechter
--Created Date		:	2020-10-02
--Modified By		:	
--Modified Date		:	
--Comments			:
------------------------------------------

--DECLARE @Date DateTime = GETDATE()
--DECLARE @StaffID varchar(8000) = '0'
--DECLARE @BusinessUnit varchar(8000) = '0'
--DECLARE @DivisionID int = NULL

IF OBJECT_ID('tempdb..#TempProvision') IS NOT NULL DROP TABLE #TempProvision

CREATE TABLE #TempProvision (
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

Insert Into #TempProvision
exec SP_LeaveCalc @Date,@StaffID,@BusinessUnit,@DivisionID

Select 
	S.StaffID,
	LD.Value as [Division],
	JD.Value as [BusinessUnit],
	S.FirstName + ' ' + S.Surname as [StaffName],
	S.StaffPicture,
	T.AnnualLeaveREmaining as [AnnualLeaveDue],
	ISNULL(S.CosttoCompany,0) * ISNULL(LPD.HoursPerDay,0) as [DailyRate],
	T.AnnualLeaveREmaining * (ISNULL(S.CosttoCompany,0) * ISNULL(LPD.HoursPerDay,0)) as [ProvisionValue]
From #TempProvision T
Left Join Staff S
ON T.StaffID = S.StaffID
Left Join LeaveProfileDetails LPD
ON T.LeaveProfileID = LPD.LeavedefaultID
Left Join (Select * From Lookup where Class = 'Divisions') LD
ON S.DepartmentID = LD.LookupID
Left Join (Select * From Lookup where Class = 'jobdepartment') JD
ON S.JobDepartment = JD.LookupID
GO