SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[TimesheetLastThreeMonths]

@userID INT,
@isAdmin BIT,
@selBusId INT=null,
@selUserId INT=null,
@selProjectId INT=null,
@selManagerId INT=null

As 
SET ARITHABORT ON
DECLARE @UserIds varchar(max),@BusinessIds nvarchar(max)
DECLARE @Month1 decimal
DECLARE @Month2 decimal
DECLARE @Month3 decimal
DECLARE @Count decimal

IF NULLIF(@selBusId, '') IS NULL
BEGIN 
IF @isAdmin = 1
BEGIN 
select @UserIds =COALESCE(@UserIds + ', ', '') + convert(nvarchar,UserID) from Users usr
join (select Distinct DeveloperID from Timesheet) t on usr.UserID = t.DeveloperID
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
join (select Distinct DeveloperID from Timesheet) t on usr.UserID = t.DeveloperID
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
join (select Distinct DeveloperID from Timesheet) t on usr.UserID = t.DeveloperID
join Staff stf on usr.StaffID =stf.StaffID 
where  stf.JobDepartment = @selBusId
END
ELSE
BEGIN
select @UserIds =COALESCE(@UserIds + ', ', '') + convert(nvarchar,UserID) from Users usr 
join (select Distinct DeveloperID from Timesheet) t on usr.UserID = t.DeveloperID
join Staff stf on usr.StaffID =stf.StaffID 
where stf.StaffID in (select StaffID from Users usr
left join OnlineTimesheetApproval ota 
on usr.UserID = ota.ForuserID
where ota.ForuserID =  @userID
or usr.UserID = @userID) AND stf.JobDepartment = @selBusId
END
END

ELSE 
BEGIN

select @UserIds =COALESCE(@UserIds + ', ', '') + convert(nvarchar,UserID) from Users usr
join (select Distinct DeveloperID from Timesheet) t on usr.UserID = t.DeveloperID where usr.UserID = @selUserId

END

set @Count = (LEN(@UserIds) - LEN(replace(@UserIds,',','')) + 1)
print @UserIds

SELECT @Month1 =  SUM(t.HoursDone)/@Count FROM TimeSheet t
LEFT JOIN ProjectManagers pm 
ON t.ProjectID = pm.ProjectID
WHERE DATEPART(yy,TimesheetDate) = DATEPART(yy,DATEADD(mm, -2, getdate())) AND DATEPART(mm,TimesheetDate) = DATEPART(mm, DATEADD(mm, -2, getdate())) 
AND charindex( ',' + (convert(varchar,DeveloperID) + ','), ',' + @UserIds + ',',0) > 0
--AND DeveloperID in (SELECT 
--     Split.a.value('.', 'VARCHAR(100)') AS CVS  
--FROM  
--(
--    SELECT CAST ('<M>' + REPLACE(@UserIds, ',', '</M><M>') + '</M>' AS XML) AS CVS 
--) AS A CROSS APPLY CVS.nodes ('/M') AS Split(a))
AND (isnull(t.ProjectID,0) = isnull(@selProjectId,0) OR isnull(@selProjectId,0) = 0 )
AND (isnull(pm.StaffID,0) = isnull(@selManagerId,0) OR isnull(@selManagerId,0) = 0 )

SELECT @Month2 = SUM(t.HoursDone)/@Count FROM TimeSheet t
LEFT JOIN ProjectManagers pm 
ON t.ProjectID = pm.ProjectID
WHERE DATEPART(yy,TimesheetDate) = DATEPART(yy, DATEADD(mm, -1, getdate())) AND DATEPART(mm,TimesheetDate) = DATEPART(mm, DATEADD(mm, -1, getdate()))
AND charindex( ',' + (convert(varchar,DeveloperID) + ','), ',' + @UserIds + ',',0) > 0
--  AND DeveloperID in (SELECT 
--     Split.a.value('.', 'VARCHAR(100)') AS CVS  
--FROM  
--(
--    SELECT CAST ('<M>' + REPLACE(@UserIds, ',', '</M><M>') + '</M>' AS XML) AS CVS 
--) AS A CROSS APPLY CVS.nodes ('/M') AS Split(a))
AND (isnull(t.ProjectID,0) = isnull(@selProjectId,0) OR isnull(@selProjectId,0) = 0 )
AND (isnull(pm.StaffID,0) = isnull(@selManagerId,0) OR isnull(@selManagerId,0) = 0 )

SELECT @Month3 =SUM(t.HoursDone)/@Count  FROM TimeSheet t
LEFT JOIN ProjectManagers pm 
ON t.ProjectID = pm.ProjectID
WHERE DATEPART(yy,TimesheetDate) = DATEPART(yy,GETDATE()) AND DATEPART(mm,TimesheetDate) = (DATEPART(mm,GETDATE()))
AND charindex( ',' + (convert(varchar,DeveloperID) + ','), ',' + @UserIds + ',',0) > 0
-- AND DeveloperID in (SELECT 
--     Split.a.value('.', 'VARCHAR(100)') AS CVS  
--FROM  
--(
--    SELECT CAST ('<M>' + REPLACE(@UserIds, ',', '</M><M>') + '</M>' AS XML) AS CVS 
--) AS A CROSS APPLY CVS.nodes ('/M') AS Split(a))
AND (isnull(t.ProjectID,0) = isnull(@selProjectId,0) OR isnull(@selProjectId,0) = 0 )
AND (isnull(pm.StaffID,0) = isnull(@selManagerId,0) OR isnull(@selManagerId,0) = 0 )

Select isnull(@Month1,0) as Month1,isnull(@Month2,0) as Month2,isnull(@Month3,0) as Month3
GO