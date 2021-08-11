SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[GetUserLeaveStat]
as
DECLARE @StaffLeaveDetails TABLE
(StaffID int,
LeaveProfileID int,
DateEmployed datetime,
SickLeaveCycleMonths int,
MAxAnnualLeavePerYear float,
MaxAccumMonths float,
AtDate datetime,
AnnualCycleNo int,
AnnualCycleStart datetime,
AnnualCycleEnd datetime,
SickCycleNo int,
SickCycleStart datetime,
SickCycleEnd datetime,
MaxNegativeLeavePerYear float,
AnnualLeavePerYear float,
SickLeavePerYear float,
SickLeavePerCycle float,
FamilyLeavePerYear float,
StudyLeavePerYear float,
OvertimeLeavePerYear float,
AnnualLeaveAccrued float,
SickLeaveAccrued float,
FamilyLeaveAccrued float,
StudyLeaveAccrued float,
OvertimeLeaveAccrued float,
AnnualLeaveDayTaken float,
SickLeaveDayTaken float,
FamilyLeaveDayTaken float,
StudyLeaveDayTaken float,
OvertimeLeaveDayTaken float,
DiscretionaryLeaveDayTaken float,
UnpaidLeaveDayTaken float,
MaternityLeaveDayTaken float,
AnnualLeaveRemaining float,
SickLeaveRemaining float,
FamilyLeaveRemaining float,
StudyLeaveRemaining float,
OvertimeLeaveRemaining float,
DiscretionaryLeaveRemaining float,
UnpaidLeaveRemaining float,
MaternityLeaveRemaining float,
AnnualLeaveDayPending float,
SickLeaveDayPending float,
FamilyLeaveDayPending float,
StudyLeaveDayPending float,
OvertimeLeaveDayPending float,
DiscretionaryLeaveDayPending float,
MaternityLeaveDayPending float,
UnpaidLeaveDayPending float,
LeaveProfileStartDate datetime,
LeaveProfileEndDate datetime)
DECLARE @result as int
DECLARE @CurrentDate as date,@id as int
SET @CurrentDate = getdate()

DECLARE @MyCursor CURSOR;
BEGIN
    SET @MyCursor = CURSOR FOR
    SELECT StaffID FROM Staff    

    OPEN @MyCursor 
    FETCH NEXT FROM @MyCursor 
    INTO @id

    WHILE @@FETCH_STATUS = 0
    BEGIN
    INSERT top(1) into @StaffLeaveDetails EXEC SP_LeaveCalc @CurrentDate,@id

      FETCH NEXT FROM @MyCursor 
      INTO @id 
    END; 

    CLOSE @MyCursor ;
    DEALLOCATE @MyCursor;
END;

select  * from @StaffLeaveDetails
GO