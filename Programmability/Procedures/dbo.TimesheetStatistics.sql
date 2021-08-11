SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[TimesheetStatistics] (@userID INT, @isAdmin BIT, @selBusId INT=null, @selUserId INT=null, @selProjectId INT=null, @selManagerId INT=null)

As 
--hours : today, this week,this month, this year 
SET ARITHABORT ON
DECLARE @UserIds varchar(max),@BusinessIds nvarchar(max)
DECLARE @HoursToday decimal
DECLARE @HoursWeek decimal
DECLARE @HoursMonth decimal
DECLARE @HoursYear decimal

IF NULLIF(@selBusId, '') IS NULL
BEGIN 
IF @isAdmin = 1
BEGIN 
select @UserIds =COALESCE(@UserIds + ', ', '') + convert(nvarchar,UserID) from Users
END
ELSE
BEGIN 
select @BusinessIds =COALESCE(@BusinessIds + ', ', '') + convert(nvarchar,lk.LookupID) from Lookup lk
join Staff st on lk.LookupID = st.JobDepartment
where st.isActive = 'true'
and lk.Class = 'jobdepartment'
And st.StaffID in (select StaffID from Users usr
left join OnlineTimesheetApproval ota 
on usr.UserID = ota.ForuserID
where ota.ForuserID =  @userID
or usr.UserID = @userID)

select @UserIds =COALESCE(@UserIds + ', ', '') + convert(nvarchar,UserID) from Users usr 
join Staff stf on usr.StaffID =stf.StaffID 
where stf.StaffID in (select StaffID from Users usr
left join OnlineTimesheetApproval ota 
on usr.UserID = ota.ForuserID
where ota.ForuserID =  @userID
or usr.UserID = @userID) AND stf.JobDepartment in (SELECT 
     Split.a.value('.', 'VARCHAR(100)') AS CVS  
FROM  
(
    SELECT CAST ('<M>' + REPLACE(@BusinessIds, ',', '</M><M>') + '</M>' AS XML) AS CVS 
) AS A CROSS APPLY CVS.nodes ('/M') AS Split(a)) 

END
END

ELSE IF NULLIF(@selUserId, '') IS NULL
BEGIN 
IF @isAdmin = 1
BEGIN 
select @UserIds =COALESCE(@UserIds + ', ', '') + convert(nvarchar,UserID) from Users usr 
join Staff stf on usr.StaffID =stf.StaffID 
where  stf.JobDepartment = @selBusId
END
ELSE
BEGIN
select @UserIds =COALESCE(@UserIds + ', ', '') + convert(nvarchar,UserID) from Users usr 
join Staff stf on usr.StaffID =stf.StaffID 
where stf.StaffID in (select StaffID from Users usr
join OnlineTimesheetApproval ota 
on usr.UserID = ota.ForuserID
where ota.ForuserID =  @userID
or usr.UserID = @userID) AND stf.JobDepartment = @selBusId
END
END

ELSE 
BEGIN

select @UserIds =COALESCE(@UserIds + ', ', '') + convert(nvarchar,UserID) from Users usr where UserID = @selUserId
END

-- today's hours
SELECT
@HoursToday = SUM(t.HoursDone) FROM TimeSheet t
LEFT JOIN ProjectManagers pm 
ON t.ProjectID = pm.ProjectID
WHERE CONVERT(VARCHAR(20),TimesheetDate ,111) = CONVERT(VARCHAR(20),GETDATE(),111) 
AND charindex( ',' + (convert(varchar, DeveloperID) + ','), ',' + @UserIds + ',',0) > 0
AND (isnull(t.ProjectID,0) = isnull(@selProjectId,0) OR isnull(@selProjectId,0) = 0 )
AND (isnull(pm.StaffID,0) = isnull(@selManagerId,0) OR isnull(@selManagerId,0) = 0 )
--AND DeveloperID in (SELECT 
  --   Split.a.value('.', 'VARCHAR(100)') AS CVS  
--FROM  
--(
  --  SELECT CAST ('<M>' + REPLACE(@UserIds, ',', '</M><M>') + '</M>' AS XML) AS CVS 
--) AS A CROSS APPLY CVS.nodes ('/M') AS Split(a)) 


SELECT @HoursWeek =  SUM(t.HoursDone) FROM TimeSheet t
LEFT JOIN ProjectManagers pm 
ON t.ProjectID = pm.ProjectID
WHERE DATEPART(yy,TimesheetDate) = DATEPART(yy,GETDATE()) AND DATEPART(mm,TimesheetDate) = DATEPART(mm,GETDATE()) AND DATEPART(ww,TimesheetDate) = DATEPART(ww,GETDATE())
AND charindex( ',' + (convert(varchar, DeveloperID) + ','), ',' + @UserIds + ',',0) > 0
--  AND DeveloperID in (SELECT 
--     Split.a.value('.', 'VARCHAR(100)') AS CVS  
--FROM  
--(
--    SELECT CAST ('<M>' + REPLACE(@UserIds, ',', '</M><M>') + '</M>' AS XML) AS CVS 
--) AS A CROSS APPLY CVS.nodes ('/M') AS Split(a))
AND (isnull(t.ProjectID,0) = isnull(@selProjectId,0) OR isnull(@selProjectId,0) = 0 )
AND (isnull(pm.StaffID,0) = isnull(@selManagerId,0) OR isnull(@selManagerId,0) = 0 )

SELECT @HoursMonth = SUM(t.HoursDone) FROM TimeSheet t
LEFT JOIN ProjectManagers pm 
ON t.ProjectID = pm.ProjectID
WHERE DATEPART(yy,TimesheetDate) = DATEPART(yy,GETDATE()) AND DATEPART(mm,TimesheetDate) = DATEPART(mm,GETDATE())
AND charindex( ',' + (convert(varchar, DeveloperID) + ','), ',' + @UserIds + ',',0) > 0
-- AND DeveloperID in (SELECT 
--     Split.a.value('.', 'VARCHAR(100)') AS CVS  
--FROM  
--(
--    SELECT CAST ('<M>' + REPLACE(@UserIds, ',', '</M><M>') + '</M>' AS XML) AS CVS 
--) AS A CROSS APPLY CVS.nodes ('/M') AS Split(a))
AND (isnull(t.ProjectID,0) = isnull(@selProjectId,0) OR isnull(@selProjectId,0) = 0 )
AND (isnull(pm.StaffID,0) = isnull(@selManagerId,0) OR isnull(@selManagerId,0) = 0 )

SELECT  @HoursYear = SUM(t.HoursDone) FROM TimeSheet t
LEFT JOIN ProjectManagers pm 
ON t.ProjectID = pm.ProjectID
WHERE DATEPART(yy,TimesheetDate) = DATEPART(yy,GETDATE()) 
AND charindex( ',' + (convert(varchar, DeveloperID) + ','), ',' + @UserIds + ',',0) > 0
--  AND DeveloperID in (SELECT 
--     Split.a.value('.', 'VARCHAR(100)') AS CVS  
--FROM  
--(
--    SELECT CAST ('<M>' + REPLACE(@UserIds, ',', '</M><M>') + '</M>' AS XML) AS CVS 
--) AS A CROSS APPLY CVS.nodes ('/M') AS Split(a))
AND (isnull(t.ProjectID,0) = isnull(@selProjectId,0) OR isnull(@selProjectId,0) = 0 )
AND (isnull(pm.StaffID,0) = isnull(@selManagerId,0) OR isnull(@selManagerId,0) = 0 )

select isnull(@HoursMonth,0) as HoursMonth ,isnull(@HoursToday,0) as HoursToday,isnull(@HoursWeek,0) as HoursWeek , isnull(@HoursYear,0) as HoursYear
GO