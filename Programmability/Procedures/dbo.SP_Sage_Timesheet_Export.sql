SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Sage_Timesheet_Export] 
(@PeriodStart DateTime, 
@PeriodEnd DateTime, 
@EntityName varchar(8000),
@ProjectName varchar(8000),
@WorkcodeName varchar(8000),
@PositionList varchar(8000), 
@UserIDArray varchar(8000),
@JobDepartmentIDArray varchar(8000), 
@ApproverID int,
@Statuses AS Nvarchar(max),
@UserID int,
@Keys AS Nvarchar(max) = '0'
)
AS
Begin
Declare @TimesheetIDs Table
(
 TimesheetID int
)


DECLARE @TimesheetStaff TABLE (
StaffID int,
StaffNumber varchar(max),
StaffName varchar(max),
ProjectID int,
ProjectName nvarchar(max),
ProjectCode nvarchar(max),
PaypointName nvarchar(max),
StartDate datetime,
EndDate datetime,
ModuleID int,
Hours decimal(18,2),
IDNum varchar(max),
PassportNum varchar(max)
)

Insert into @TimesheetIDs
select distinct tm.TimesheetID from Timesheet tm
join Users usr on tm.DeveloperID=usr.UserID
join Staff stf on usr.StaffID=stf.StaffID
join Projects prj on prj.ProjectID=tm.ProjectID
join Modules md on prj.ProjectID=tm.ProjectID
LEFT JOIN (SELECT distinct UserID , ForUserID as [ApproverID]   FROM OnlineTimesheetApproval) OTA
ON tm.DeveloperID = OTA.UserID
LEFT JOIN (SELECT EntityID, Company, Accountnum FROM Entity) E
ON tm.EntityID = E.EntityID
LEFT JOIN (SELECT DevApptID, DevApptStatus FROM DevAppointment) DA
ON tm.DevApptID = DA.DevApptID
LEFT JOIN (SELECT * FROM lookup where class like 'DevApptStatus') DAS
 ON DA.DevApptStatus = DAS.LookupID
WHERE 
(tm.TimesheetDate between convert(varchar,@PeriodStart,111) + ' 00:00:00' and convert(varchar,@PeriodEnd ,111) + ' 23:59:59')
AND
(@PositionList = '0' OR  charindex( ',' + (convert(varchar, stf.position) + ','), ',' + @PositionList + ',',0) > 0)
AND
(@EntityName = '' OR E.Company LIKE '%'+@EntityName+'%')
AND
(@ProjectName = '' OR prj.ProjectNum LIKE '%'+@ProjectName+'%' OR prj.ProjectName LIKE '%'+@ProjectName+'%')
AND
(@WorkcodeName = '' OR md.ModuleName LIKE '%'+@WorkcodeName+'%')
AND
(OTA.ApproverID = @ApproverID OR @ApproverID = 0)
AND
(@JobDepartmentIDArray = '0' OR  charindex( ',' + (convert(varchar,stf.JobDepartment) + ','), ',' + @JobDepartmentIDArray + ',',0) > 0)
AND
(@UserIDArray = '0' OR charindex( ',' + (convert(varchar,tm.DeveloperID) + ','), ',' + @UserIDArray + ',',0) > 0)
AND
(@Statuses = '0' OR  charindex( ',' + (convert(varchar,DA.DevApptStatus) + ','), ',' + @Statuses + ',',0) > 0)

Insert into @TimesheetStaff
select distinct stf.StaffID,stf.StaffNum,stf.Firstname+' '+stf.Surname,
tm.ProjectID,prj.ProjectName,prj.ProjectNum,pp.Value,@PeriodStart,@PeriodEnd,
tm.ModuleID,sum(isnull(tm.HoursDone,0)) TotalHours,
stf.IDNum,stf.PassportNum from Timesheet tm
join @TimesheetIDs tm1 on tm.TimesheetID=tm1.TimesheetID
join Users usr on tm.DeveloperID=usr.UserID
join Staff stf on usr.StaffID=stf.StaffID
join Projects prj on prj.ProjectID=tm.ProjectID
left join Lookup pp on stf.PaypointID=pp.LookupID
group by stf.StaffID,stf.StaffNum,stf.Firstname,stf.Surname,stf.IDNum,stf.PassportNum,tm.ProjectID,prj.ProjectName,prj.ProjectNum,pp.Value,tm.ModuleID

select ts.StaffID,ts.StaffName,ts.StaffNumber,ts.ProjectID,ts.ProjectName,ts.ProjectCode,ts.PaypointName,ts.StartDate,ts.EndDate,
SUM(isnull(ts.Hours,0)) TotalHours,isnull(rca.RateAmount,0) TotalRate,
IDNum,PassportNum from @TimesheetStaff ts
left join (select * from RateCardAmount where IsCostToCompany !=1)  rca on ts.ModuleID=rca.ModuleID and ts.StaffID=rca.ConsultantID
AND ts.ProjectID = rca.ProjectID AND
((CAST(@PeriodStart as date) >= CAST(ValidFrom as date) AND CAST(@PeriodStart as date) <= CAST(ValidTo as date)) OR 
(CAST(@PeriodEnd as date) >= CAST(ValidFrom as date) AND CAST(@PeriodEnd as date) <= CAST(ValidTo as date)))
group By ts.StaffID,ts.StaffNumber,ts.StaffName,ts.IDNum,ts.PassportNum,ts.ProjectID,ts.ProjectName,ts.ProjectCode,ts.PaypointName,ts.StartDate,ts.EndDate,rca.RateAmount
End
GO