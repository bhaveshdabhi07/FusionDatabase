SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[LeaveByDay] (@StartDate datetime, @EndDate datetime, @DivisionId INT = 0, @SalesRepId INT = 0, @LeaveID INT = 0)
--@userID INT,
--@isAdmin BIT,
--@DivisionId INT = NULL,
--@SalesRepId INT = NULL,
--@LeaveID  INT = NULL,
--@StartDate DATETIME,
--@EndDate DATETIME
As

--Modified by	:	Bhavesh Dabhi
--Last modified	:	2017/08/21 05:30 PM

Begin

SET  ARITHABORT ON
Declare @mon float = 0;
Declare @tue float = 0;
Declare @wed float = 0;
Declare @thu float = 0;
Declare @fri float = 0;
Declare @LCount float
Declare @FCount float
Declare @name varchar(MAX)
Declare @LeaveTypeIds varchar(MAX)


IF @LeaveID = 0
BEGIN 
Select @LeaveTypeIds = COALESCE(@LeaveTypeIds + ', ', '') + convert(nvarchar,LeaveTypeID) from LeaveType where LeaveType != 'Overtime'
END
ELSE
BEGIN
 Select @LeaveTypeIds = COALESCE(@LeaveTypeIds + ', ', '') + convert(nvarchar,@LeaveID)
END  

WHILE @StartDate <= @EndDate
BEGIN
  
  Select @name = DATENAME(dw,@StartDate)
  
  Select @LCount = isnull(SUM(l.NoDaysTaken),0) from Leave l join LeavePeriod lp on l.PeriodTypeID = lp.LeavePeriodID
  left join (select UserID,StaffID from Users) U
  ON l.UserID = U.StaffID
  left join Staff s ON s.StaffID = l.UserID
  where l.IsRequested = 1 AND (l.IsRejected is null OR l.IsRejected != 1) AND l.PeriodTypeID in (select lp.LeavePeriodID where lp.LeavePeriod in ('Half Day','Hourly'))
  AND CAST(l.StartDate AS DATE) = CAST(@StartDate AS DATE) and  l.LeaveTypeID in (SELECT 
     Split.a.value('.', 'VARCHAR(100)') AS CVS  
     FROM  
    (    SELECT CAST ('<M>' + REPLACE(@LeaveTypeIds, ',', '</M><M>') + '</M>' AS XML) AS CVS 
    ) AS A CROSS APPLY CVS.nodes ('/M') AS Split(a))
    AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
    AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)

  Select @FCount = isnull(Count(*),0) from Leave l join LeavePeriod lp on l.PeriodTypeID = lp.LeavePeriodID
  left join (select UserID,StaffID from Users) U
  ON l.UserID = U.StaffID
  left join Staff s ON s.StaffID = l.UserID
  where l.IsRequested = 1 AND (l.IsRejected is null OR l.IsRejected != 1) AND l.PeriodTypeID in (select lp.LeavePeriodID where lp.LeavePeriod in ('Full Day')) and l.LeaveTypeID in (SELECT 
     Split.a.value('.', 'VARCHAR(100)') AS CVS  
FROM  
(    SELECT CAST ('<M>' + REPLACE(@LeaveTypeIds, ',', '</M><M>') + '</M>' AS XML) AS CVS 
) AS A CROSS APPLY CVS.nodes ('/M') AS Split(a))
  and CAST(@StartDate AS DATE) >= CAST(l.StartDate AS DATE) and CAST(@StartDate AS DATE) <=  CAST(l.EndDate AS DATE) 
    AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
    AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)

  --if @FCount > 0
  --Begin 
  --Set @FCount = 1;
  --End
  --else
  --BEGIN
  --Set @FCount = 0;
  --END

  if @name = 'Monday'
  Begin
  Select @mon = @mon + @LCount + @FCount
  End

  else if @name = 'Tuesday'
  Begin
  Select @tue = @tue + @LCount + @FCount
  End

  if @name = 'Wednesday'
  Begin
  Select @wed = @wed + @LCount + @FCount
  End

  if @name = 'Thursday'
  Begin
  Select @thu = @thu + @LCount + @FCount
  End

  if @name = 'Friday'
  Begin
  Select @fri = @fri + @LCount + @FCount
  End

  SET @StartDate = DATEADD(day,1,@StartDate)
END;

  Select @mon as Monday , @tue as Tuesday , @wed as Wednesday ,@thu as Thursday, @fri as Friday
  
End
GO