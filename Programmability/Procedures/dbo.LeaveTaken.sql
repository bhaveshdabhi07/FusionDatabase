SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE procedure [dbo].[LeaveTaken] (@StartDate datetime, @EndDate datetime, @DivisionId INT = 0, @SalesRepId INT = 0)
--@userID INT,
--@isAdmin BIT,
--@DivisionId INT = NULL,
--@SalesRepId INT = NULL,
--@StartDate DATETIME,
--@EndDate DATETIME
As


--Modified by	:	Bhavesh Dabhi
--Last modified	:	2017/08/21 06:30 PM
--Comments      :   Solve UserIds Issue.


declare @Annual float
declare @Sick float
declare @Family float
declare @Study float
declare @Unpaid float
declare @Other float
declare @Total float
declare @AnnualPer float
declare @SickPer float
declare @FamilyPer float
declare @StudyPer float
declare @UnpaidPer float
declare @OtherPer float

BEGIN

select @Annual = ISNULL(SUM(NoDaysTaken),0) from Leave l join LeaveType lt on l.LeaveTypeID = lt.LeaveTypeID
left join (select UserID,StaffID from Users) U
ON l.UserID = U.StaffID
left join Staff s ON s.StaffID = l.UserID
where l.IsRequested = 1 AND (l.IsRejected is null OR l.IsRejected != 1) AND l.LeaveTypeID = ( select LeaveTypeID from LeaveType where  LeaveType = 'Annual')
 AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
 AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)
AND CAST(l.StartDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) AND CAST(l.EndDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)

select @Sick = ISNULL(SUM(NoDaysTaken),0) from Leave l join LeaveType lt on l.LeaveTypeID = lt.LeaveTypeID
left join (select UserID,StaffID from Users) U
ON l.UserID = U.StaffID
left join Staff s ON s.StaffID = l.UserID
where l.IsRequested = 1 AND (l.IsRejected is null OR l.IsRejected != 1) AND l.LeaveTypeID = ( select LeaveTypeID from LeaveType where  LeaveType = 'Sick')
 AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
 AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)
AND CAST(l.StartDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) AND CAST(l.EndDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)

select @Family = ISNULL(SUM(NoDaysTaken),0) from Leave l join LeaveType lt on l.LeaveTypeID = lt.LeaveTypeID
left join (select UserID,StaffID from Users) U
ON l.UserID = U.StaffID
left join Staff s ON s.StaffID = l.UserID
where l.IsRequested = 1 AND (l.IsRejected is null OR l.IsRejected != 1) AND l.LeaveTypeID = ( select LeaveTypeID from LeaveType where  LeaveType = 'Family Responsibility')
 AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
 AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)
AND CAST(l.StartDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) AND CAST(l.EndDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)

select @Study = ISNULL(SUM(NoDaysTaken),0) from Leave l join LeaveType lt on l.LeaveTypeID = lt.LeaveTypeID
left join (select UserID,StaffID from Users) U
ON l.UserID = U.StaffID
left join Staff s ON s.StaffID = l.UserID
where l.IsRequested = 1 AND (l.IsRejected is null OR l.IsRejected != 1) AND l.LeaveTypeID  = ( select LeaveTypeID from LeaveType where  LeaveType = 'Study')
 AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
 AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)
AND CAST(l.StartDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) AND CAST(l.EndDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)


select @Unpaid = ISNULL(SUM(NoDaysTaken),0) from Leave l join LeaveType lt on l.LeaveTypeID = lt.LeaveTypeID
left join (select UserID,StaffID from Users) U
ON l.UserID = U.StaffID
left join Staff s ON s.StaffID = l.UserID
where l.IsRequested = 1 AND (l.IsRejected is null OR l.IsRejected != 1) AND l.LeaveTypeID  = ( select LeaveTypeID from LeaveType where  LeaveType = 'Unpaid')
 AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
 AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)
AND CAST(l.StartDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) AND CAST(l.EndDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)


select @Other = ISNULL(SUM(NoDaysTaken),0) from Leave l join LeaveType lt on l.LeaveTypeID = lt.LeaveTypeID
left join (select UserID,StaffID from Users) U
ON l.UserID = U.StaffID
left join Staff s ON s.StaffID = l.UserID
where l.IsRequested = 1 AND (l.IsRejected is null OR l.IsRejected != 1) AND l.LeaveTypeID in ( select LeaveTypeID from LeaveType where  LeaveType not in ('Annual','Sick','Study','Family Responsibility','Unpaid'))
 AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
 AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)
AND CAST(l.StartDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) AND CAST(l.EndDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)

Select @Total = @Annual + @Sick + @Family + @Study + @Unpaid + @Other

if @Total = 0
begin
Set @Total = 1;
end

Select @AnnualPer = (@Annual/@Total)*100
Select @SickPer = (@Sick/@Total)*100
Select @FamilyPer = (@Family/@Total)*100
Select @StudyPer = (@Study/@Total)*100
Select @UnpaidPer = (@Unpaid/@Total)*100
Select @OtherPer = (@Other/@Total)*100


Select Round(@Annual,2) as Annual, Round(@Sick,2) as Sick , Round(@Family,2) as Family , Round(@Study,2) as Study, Round(@Unpaid,2) as Unpaid , Round(@Other,2) as Other, Round(@AnnualPer,2) as AnnualPer,Round(@SickPer,2) as SickPer,Round(@FamilyPer,2) as FamilyPer,Round(@StudyPer,2) as StudyPer, Round(@UnpaidPer,2) as UnpaidPer,Round(@OtherPer,2) as OtherPer

End
GO