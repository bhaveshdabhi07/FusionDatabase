SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_OnlineProjects]
AS

WITH SetVal
AS
(SELECT SettingValue FROM SystemSetting where SettingName = 'EXCLUDE_BILLING_STATUS_FROM_TIME_CALC')


SELECT ROW_NUMBER() OVER (ORDER BY P.ProjectID) AS [Key],
P.ProjectID AS ProjectNo,
Convert(varchar(100),p.ProjectID) as ProjectNumber,
EN.Company AS Company, 
EN.IsHighPriority AS IsHighPriorityClient,
EC.FirstName + ' '+ EC.Surname as Contact,
P.ProjectNum AS ProjectCode,
ProjectName AS ProjectName,
Stat.ProjectState AS Status,
CONVERT(varchar(10),p.DateStart,111) AS DateStart,
CONVERT(varchar(10),p.DateEnd,111) AS EndDate,
p.DateAdded,
p.CustomerDueDate,
p.IsComplete,
P.EntityID AS EntityID,
P.EntityContactID,
l.Value AS BusinessUnit,
P.JobDepartmentID AS BusinessUnitID,
ld.Value AS Division,
p.DivID AS DivisionID,
p.ProjectStateID As StatusID,
P.isJob,
P.DateStart AS DateValue,
P.DateEnd AS EndValue,
P.PONum, ISNULL(P.HoursSpent, 0) As HoursSpent,
P.ProjectTypeID
,lpty.value as ProjectType,
ISNULL(lpty.Colour,'#000000') as ProjectTypeColor,
dbo.FN_Color_Time_Per_Project(1, P.ProjectID) AS TimeStatus,
dbo.FN_Color_Time_Per_Project(0, P.ProjectID) AS TimeLapsed,
dbo.[FN_Lap_Per_Project](0, P.ProjectID) AS TimeLapseDays,
(SELECT SUM(ISNULL(HoursDone, 0)) FROM Timesheet T WHERE T.ProjectID = P.ProjectID) as HoursCaptured,
(SELECT SUM(ISNULL(HoursDone, 0)) FROM Timesheet tm inner join DevAppointment da on tm.DevApptID = da.DevApptID
inner join Lookup lp on da.DevApptStatus = lp.LookupID where lp.Class='DevApptStatus' and lp.Value!='Authorised'
and tm.ProjectID = P.ProjectID) as ExceptAuthCaptured,
(SELECT SUM(ISNULL(HoursDone, 0)) FROM Timesheet tm inner join DevAppointment da on tm.DevApptID = da.DevApptID
inner join Lookup lp on da.DevApptStatus = lp.LookupID
where lp.Class='DevApptStatus' and lp.Value!='Authorised' AND (CharIndex(','+convert(varchar,tm.NeedInvoice)+',',','+(select SettingValue from SetVal)+',')=0)
and tm.ProjectID = P.ProjectID) as ExceptBillingAuthCaptured,
(SELECT SUM(ISNULL(HoursDone, 0)) FROM Timesheet tm where CharIndex(','+convert(varchar,tm.NeedInvoice)+',',','+(select SettingValue from SetVal)+',')=0
and tm.ProjectID = P.ProjectID) as ExceptBillCaptured,
NB.NonBill as NonBillableHours,
STUFF((SELECT Distinct ', ' + CAST(s.Firstname +' '+ s.Surname +'~'+ ISNULL(s.StaffPicture,'') AS VARCHAR(max)) [text()]
         FROM ProjectManagers jt
join Staff s
ON jt.StaffID = s.StaffID
         WHERE ProjectID = P.ProjectID and jt.isProjectManager=1
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as ManagerWithImages,
P.ProjectReportCategoryID,
prc.Value as ProjectReportCategory,
P.AdditionalDate1,
P.AdditionalDate2,
P.AdditionalDate3,
P.ProjectNotes,
[ManagerIDS] = JSON_VALUE(  
       REPLACE(  
        (Select _ = CONVERT(varchar,JT.StaffID) From ProjectManagers JT Where JT.ProjectID = P.ProjectID and isProjectManager=1 FOR JSON PATH)  
        ,'"},{"_":"',','),'$[0]._'),
P.PositionID,
pp.Value as PositionName,
ISNULL(pp.Colour,'#000000') as ProjectPositionColor,
p.SalesRegionID,
en.LastContactedDate,
p.ProjectSubTypeID,
psp.Value as ProjectSubType,
[StakeHolder2IDS] = JSON_VALUE(  
       REPLACE(  
        (Select _ = CONVERT(varchar,JT.StaffID) From ProjectManagers JT Where JT.ProjectID = P.ProjectID and isStakeHolder2=1 FOR JSON PATH)  
        ,'"},{"_":"',','),'$[0]._'),

STUFF((SELECT Distinct ', ' + CAST(s.Firstname +' '+ s.Surname +'~'+ ISNULL(s.StaffPicture,'') AS VARCHAR(max)) [text()]
         FROM ProjectManagers jt
join Staff s
ON jt.StaffID = s.StaffID
         WHERE ProjectID = P.ProjectID and jt.isStakeHolder2=1
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as StakeHolder2WithImages,
[StakeHolder1IDS] = JSON_VALUE(  
REPLACE(  
(Select _ = CONVERT(varchar,JT.StaffID) From ProjectManagers JT Where JT.ProjectID = P.ProjectID and isStakeHolder1=1 FOR JSON PATH)  
,'"},{"_":"',','),'$[0]._'),
STUFF((SELECT Distinct ', ' + CAST(s.Firstname +' '+ s.Surname +'~'+ ISNULL(s.StaffPicture,'') AS VARCHAR(max)) [text()]
         FROM ProjectManagers jt
join Staff s
ON jt.StaffID = s.StaffID
         WHERE ProjectID = P.ProjectID and jt.isStakeHolder1=1
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as StakeHolder1WithImages,
[StakeHolder3IDS] = JSON_VALUE(  
REPLACE(  
(Select _ = CONVERT(varchar,JT.StaffID) From ProjectManagers JT Where JT.ProjectID = P.ProjectID and isStakeHolder3=1 FOR JSON PATH)  
,'"},{"_":"',','),'$[0]._'),
STUFF((SELECT Distinct ', ' + CAST(s.Firstname +' '+ s.Surname +'~'+ ISNULL(s.StaffPicture,'') AS VARCHAR(max)) [text()]
         FROM ProjectManagers jt
join Staff s
ON jt.StaffID = s.StaffID
         WHERE ProjectID = P.ProjectID and jt.isStakeHolder3=1
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as StakeHolder3WithImages,
[StakeHolder4IDS] = JSON_VALUE(  
REPLACE(  
(Select _ = CONVERT(varchar,JT.StaffID) From ProjectManagers JT Where JT.ProjectID = P.ProjectID and isStakeHolder4=1 FOR JSON PATH)  
,'"},{"_":"',','),'$[0]._'),
STUFF((SELECT Distinct ', ' + CAST(s.Firstname +' '+ s.Surname +'~'+ ISNULL(s.StaffPicture,'') AS VARCHAR(max)) [text()]
         FROM ProjectManagers jt
join Staff s
ON jt.StaffID = s.StaffID
         WHERE ProjectID = P.ProjectID and jt.isStakeHolder4=1
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as StakeHolder4WithImages,
[StakeHolder5IDS] = JSON_VALUE(  
REPLACE(  
(Select _ = CONVERT(varchar,JT.StaffID) From ProjectManagers JT Where JT.ProjectID = P.ProjectID and isStakeHolder5=1 FOR JSON PATH)  
,'"},{"_":"',','),'$[0]._'),
STUFF((SELECT Distinct ', ' + CAST(s.Firstname +' '+ s.Surname +'~'+ ISNULL(s.StaffPicture,'') AS VARCHAR(max)) [text()]
         FROM ProjectManagers jt
join Staff s
ON jt.StaffID = s.StaffID
         WHERE ProjectID = P.ProjectID and jt.isStakeHolder5=1
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as StakeHolder5WithImages,
P.Additional1,P.Additional2,P.Additional3,A9.Value as Additional9,A10.Value as Additional10
FROM Projects P
LEFT JOIN Entity EN ON P.EntityID = EN.EntityID
LEFT JOIN EntityContact EC ON P.EntityContactID = EC.EntityContactID
--LEFT JOIN Lookup Stat ON P.ProjectStateID = Stat.LookupID
LEFT JOIN ProjectState Stat on P.ProjectStateID = Stat.ProjectStateId
LEFT JOIN Lookup l ON P.JobDepartmentID = l.LookupID
LEFT JOIN Lookup ld ON P.DivID = ld.LookupID
LEFT JOIN Lookup lpty on P.ProjectTypeID = lpty.LookupID
LEFT JOIN Lookup prc on P.ProjectReportCategoryID = prc.LookupID
LEFT JOIN Lookup pp on P.PositionID = pp.LookupID
Left Join (Select SUM(HoursDone) as NonBill, ProjectID From Timesheet Where NeedInvoice IN (1,4) Group By ProjectID) NB
ON P.ProjectID = NB.ProjectID
LEFT JOIN Lookup psp on P.ProjectSubTypeID = psp.LookupID
LEFT JOIN Lookup A9 on P.Additional9 = A9.LookupID
LEFT JOIN Lookup A10 on P.Additional10 = A10.LookupID
where ISNULL(P.isJob,0) = 0
GO