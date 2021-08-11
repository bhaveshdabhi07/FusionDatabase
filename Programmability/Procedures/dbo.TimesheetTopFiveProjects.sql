SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[TimesheetTopFiveProjects]

@userID INT,
@isAdmin BIT,
@selBusId INT=null,
@selUserId INT=null,
@selProjectId INT=null,
@selManagerId INT=null,
@StartDate DATETIME,
@EndDate DATETIME

As 
SET ARITHABORT ON
DECLARE @UserIds varchar(max),@BusinessIds nvarchar(max)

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
left join OnlineTimesheetApproval ota 
on usr.UserID = ota.ForuserID
where ota.ForuserID =  @userID
or usr.UserID = @userID) AND stf.JobDepartment = @selBusId
END
END
ELSE
BEGIN
select @UserIds =COALESCE(@UserIds + ', ', '') + convert(nvarchar,UserID) from Users usr where UserID = @selUserId
END

DECLARE @SumHours decimal

Select  @SumHours = SUM(HoursDone) FROM TimeSheet 
Where TimesheetDate BETWEEN @StartDate AND @EndDate 
AND charindex( ',' + (convert(varchar,DeveloperID) + ','), ',' + @UserIds + ',',0) > 0
--AND DeveloperID 
-- in (SELECT 
--     Split.a.value('.', 'VARCHAR(100)') AS CVS  
--FROM  
--(
--    SELECT CAST ('<M>' + REPLACE(@UserIds, ',', '</M><M>') + '</M>' AS XML) AS CVS 
--) AS A CROSS APPLY CVS.nodes ('/M') AS Split(a))


SELECT TOP 5
	P.ProjectName,
	SUM(TS.HoursDone) As Value,
	SUM(TS.HoursDone)/@SumHours * 100 As Per
FROM Timesheet TS
LEFT JOIN Projects P
	ON P.ProjectID = TS.ProjectID
	LEFT JOIN ProjectManagers pm
	ON TS.ProjectID = pm.ProjectId
WHERE TS.TimesheetDate BETWEEN @StartDate AND @EndDate
AND charindex( ',' + (convert(varchar,TS.DeveloperID) + ','), ',' + @UserIds + ',',0) > 0
-- AND
-- TS.DeveloperID  in (SELECT 
--     Split.a.value('.', 'VARCHAR(100)') AS CVS  
--FROM  
--(
--    SELECT CAST ('<M>' + REPLACE(@UserIds, ',', '</M><M>') + '</M>' AS XML) AS CVS 
--) AS A CROSS APPLY CVS.nodes ('/M') AS Split(a))
AND (isnull(TS.ProjectID,0) = isnull(@selProjectId,0) OR isnull(@selProjectId,0) = 0 )
AND (isnull(pm.StaffID,0) = isnull(@selManagerId,0) OR isnull(@selManagerId,0) = 0 )
GROUP BY P.ProjectName
ORDER BY SUM(HoursDone) desc
GO