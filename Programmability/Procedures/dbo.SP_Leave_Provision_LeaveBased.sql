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
StaffID float,
LeaveProfileID float,
DateEmployed datetime,
SickLeaveCycleMonths float,
MaxAnnualLeavePerYear float,
MaxAccumMonths float,
AtDate datetime,
AnnualCycleNo float,
AnnualCycleStart datetime,
AnnualCycleEnd datetime,
SickCycleNo float,
SickCycleStart datetime,
SickCycleEnd datetime,
MaxNegativeLeavePerYear float,
AnnualLeavePerYear float,
SickLeavePerYear float,
SickLeavePErCycle float,
CasualLeavePerYear float,
FamilyLeavePerYEar float,
StudyLeavePerYear float,
OvertimeLeavePErYear float,
CommissioningLeaveAccrued float,
AdoptionLeaveAccrued float,
AnnualLeaveAccrued float,
CasualLeaveAccrued float,
DiscretionaryLeaveAccrued float,
FamilyLeaveAccrued float,
InjuryLeaveAccrued float,
MaternityLeaveAccrued float,
ParentalLeaveAccrued float,
SickLeaveAccrued float,
StudyLeaveAccrued float,
OvertimeLeaveAccrued float,
OvertimeLeaveAccrued1 float,
BonusLeaveAccrued float,
CommissioningLeaveDayTaken float,
AdoptionLeaveDayTaken float,
AnnualLeaveDayTaken float,
CasualLeaveDayTaken float,
DiscretionaryLeaveDayTaken float,
FamilyLeaveDayTaken float,
InjuryLeaveDayTaken float,
MaternityLeaveDayTaken float,
ParentalLeaveDayTaken float,
SickLeaveDayTaken float,
StudyLeaveDayTaken float,
OvertimeLeaveDayTaken float,
UnpaidLeaveDayTaken float,
BonusLeaveDayTaken float,
CommissioningLeaveRemaining float,
AdoptionLeaveRemaining float,
AnnualLeaveREmaining float,
CasualLeaveRemaining float,
DiscretionaryLeaveRemaining float,
FamilyLeaveRemaining float,
InjuryLeaveRemaining float,
MaternityLeaveRemaining float,
ParentalLeaveRemaining float,
SickLeaveRemaining float,
StudyLeaveRemaining float,
OvertimeLeaveRemaining float,
UnpaidLeaveRemaining float,
BonusLeaveRemaining float,
CommissioningLeaveDayPending float,
AdoptionLeaveDayPending float,
AnnualLeaveDayPending float,
CasualLeaveDayPending float,
DiscretionaryLeaveDayPending float,
FamilyLeaveDayPending float,
InjuryLeaveDayPending float,
MaternityLeaveDayPending float,
ParentalLeaveDayPending float,
SickLeaveDayPending float,
StudyLeaveDayPending float,
OvertimeLeaveDayPending float,
UnpaidLeaveDayPending float,
BonusLeaveDayPending float,
LeaveProfileStartDate DateTime,
LeaveProfileEndDate DateTime)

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