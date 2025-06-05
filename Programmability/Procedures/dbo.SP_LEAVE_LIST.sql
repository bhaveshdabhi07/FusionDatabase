SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_LEAVE_LIST](  
@Start AS INT,  
@Length AS INT,  
@SortBy as int ,  
@SortOrder as Nvarchar(max),  
@RoleID AS INT,  
@UserID AS INT,  
@IsAdmin AS bit,  
@StaffName as varchar(max),  
@LeaveTypeIDs  as varchar(max),  
@Approver as varchar(max),  
@DateFrom as Datetime,  
@DateTo as Datetime,  
@LeaveStatus as varchar(max),  
@LeaveIDs  as varchar(max) = null,  
@CreatedDateFrom as Datetime,  
@CreatedDateTo as Datetime,  
@DivisionIDs as varchar(max),  
@BusinessUnit as varchar(max),
@StaffIDs as varchar(max)
)  
AS  
Begin  
--Created by : MUBIN SAIYED  
--Created date : 2019/05/18  
--Modified by : Freddy 
--Last modified : 2024/08/07  
--Comments    : Added Identity Seed to Temp Table


  
--DECLARE @Start AS INT = 0
--DECLARE @Length AS INT = 8
--DECLARE @SortBy as int = 0
--DECLARE @SortOrder as Nvarchar(max) = 'ASC'
--DECLARE @RoleID AS INT = 1
--DECLARE @UserID AS INT = 1
--DECLARE @IsAdmin AS bit = 1
--DECLARE @StaffName as varchar(max) = NULL
--DECLARE @LeaveTypeIDs  as varchar(max) = NULL
--DECLARE @Approver as varchar(max) = NULL
--DECLARE @DateFrom as Datetime = '2024-08-07 00:00:00'
--DECLARE @DateTo as Datetime = '2024-09-07 00:00:00'
--DECLARE @LeaveStatus as varchar(max) = NULL
--DECLARE @LeaveIDs  as varchar(max) = NULL
--DECLARE @CreatedDateFrom as Datetime = NULL
--DECLARE @CreatedDateTo as Datetime = NULL
--DECLARE @DivisionIDs as varchar(max) = NULL
--DECLARE @BusinessUnit as varchar(max) = NULL
--DECLARE @StaffIDs as varchar(max) = ''
  
DROP TABLE IF Exists #LeaveList  

  
CREATE TABLE #LeaveList  
(  
ID int IDENTITY(1,1),
LeaveID int,  
UserID int,  
LeaveTypeID int,  
PeriodTypeID int,  
DivID int,  
JobDepartment int,  
DateCreated datetime,  
StartDate datetime,  
EndDate datetime,  
NoDaysTaken float,  
LeaveHours decimal(18,2),  
LeaveCycle nvarchar(255),  
Comments nvarchar(max),  
IsGranted bit,  
JobPositionID int,  
Timesheet int,  
LeaveProfileID int,  
Appr1 int,  
Appr2 int,  
Appr3 int,  
IsAppr1 bit,  
IsAppr2 bit,  
IsAppr3 bit,  
StudyNoteFileName nvarchar(max),  
IsRejected bit,  
DateApproved datetime,  
ApproveComments nvarchar(max),  
ActualLeaveDays float,  
FirstName nvarchar(max),  
Surname nvarchar(max),  
Username nvarchar(max),  
LeaveTypeName nvarchar(max),  
LeaveTypeColor nvarchar(max),  
PeriodTypeName nvarchar(255),  
LeaveProfileName nvarchar(max),  
EmpNo nvarchar(max),  
DivisionName nvarchar(max),  
BusinessUnitName nvarchar(max),  
PositionName nvarchar(max),  
CountryName nvarchar(max),  
LeaveStatus nvarchar(max),  
StaffImage nvarchar(max),  
PendingApprovers nvarchar(max),  
Approvers nvarchar(max),  
StaffPictureAppr1 nvarchar(max),  
StaffPictureAppr2 nvarchar(max),  
StaffPictureAppr3 nvarchar(max),  
Appr1Name nvarchar(max),  
Appr2Name nvarchar(max),  
Appr3Name nvarchar(max)  
)  

DROP TABLE IF EXISTS #StatusCounts
CREATE TABLE #StatusCounts (
    Status NVARCHAR(MAX),
    Count INT,
    Value DECIMAL(18,2)
)

INSERT INTO #StatusCounts
SELECT 
    LeaveStatus,
    COUNT(*) as Count,
    SUM(CASE WHEN isGranted = 1 THEN ISNULL(NoDaysTaken,0) ELSE 0 END) as Value
FROM (
    SELECT 
        lv.LeaveID,
        ISNULL(lv.NoDaysTaken,0) as NoDaysTaken,
        lv.isGranted,
        lv.IsRejected,
        CASE  
            WHEN ((lv.isGranted is null or lv.isGranted = 0) and (lv.IsRejected is null or lv.IsRejected = 0))  
            THEN 'Pending'  
            WHEN (lv.isGranted = 1 and (lv.IsRejected is null or lv.IsRejected = 0))  
            THEN 'Approved'  
            WHEN ((lv.isGranted is null OR lv.isGranted = 0) and lv.IsRejected = 1)  
            THEN 'Rejected'  
            ELSE '' 
        END as LeaveStatus
    FROM Leave lv  
    JOIN Staff sf ON lv.UserID = sf.StaffID  
    LEFT JOIN Lookup div ON sf.Departmentid = div.LookupID  
    LEFT JOIN Lookup bu ON sf.JobDepartment = bu.LookupID  
    LEFT JOIN Staff Ap1 ON lv.Appr1 = ap1.StaffID  
    LEFT JOIN Staff Ap2 ON lv.Appr2 = ap2.StaffID  
    LEFT JOIN Staff Ap3 ON lv.Appr3 = ap3.StaffID  
    WHERE sf.isActive='true'  
        AND (@DateFrom IS NULL OR CAST(lv.StartDate as date) >= CAST(@DateFrom as date))  
        AND (@DateTo IS NULL OR CAST(lv.EndDate as date) <= CAST(@DateTo as date))  
        AND (@CreatedDateFrom IS NULL OR CAST(lv.DateCreated as date) >= CAST(@CreatedDateFrom as date))  
        AND (@CreatedDateTo IS NULL OR CAST(lv.DateCreated as date) <= CAST(@CreatedDateTo as date))  
        AND (@StaffName IS NULL OR (ISNULL(sf.Firstname+' ','')+ISNULL(sf.Surname,'')) like '%'+ @StaffName + '%')  
        AND (@Approver IS NULL OR (ISNULL(Ap1.Firstname+' ','')+ISNULL(Ap1.Surname,'')) like '%'+ @Approver + '%' OR  
            (ISNULL(Ap2.Firstname+' ','')+ISNULL(Ap2.Surname,'')) like '%'+ @Approver + '%' OR  
            (ISNULL(Ap3.Firstname+' ','')+ISNULL(Ap3.Surname,'')) like '%'+ @Approver + '%')  
        AND (@LeaveTypeIDs is null or @LeaveTypeIDs = '' OR CharIndex(',' + convert(varchar,lv.LeaveTypeID ) +',' ,  ',' + @LeaveTypeIDs + ',') > 0)  
        AND (@DivisionIDs is null or @DivisionIDs = '' OR CharIndex(',' + convert(varchar,lv.DivID ) +',' ,  ',' + @DivisionIDs + ',') > 0)  
        AND (@BusinessUnit is null or @BusinessUnit = '' OR CharIndex(',' + convert(varchar,bu.LookupID ) +',' ,  ',' + @BusinessUnit + ',') > 0)  
        AND (@LeaveIDs is null or @LeaveIDs = '' OR CharIndex(',' + convert(varchar,lv.LeaveID ) +',' ,  ',' + @LeaveIDs + ',') > 0)  
        AND (@StaffIDs is null or @StaffIDs = '' OR CharIndex(',' + convert(varchar,lv.UserID ) +',' ,  ',' + @StaffIDs + ',') > 0)  
        AND (@IsAdmin =1 or ((lv.UserID in  
            (select usr.STaffID from Users usr  
            where usr.UserID IN (select UserID from OnlineLeaveApproval where ForUserID = @UserID)  
            or UserID = @UserID))))
) FilteredLeaves
GROUP BY LeaveStatus

INSERT INTO #StatusCounts
SELECT 
    'Debit/Credit' as LeaveStatus,
    COUNT(*) as Count,
    SUM(ISNULL(NoOfDaysPaidOut,0)) as Value
FROM LeavePayout lv  
JOIN Staff sf ON lv.StaffID = sf.StaffID  
LEFT JOIN Lookup div ON sf.Departmentid = div.LookupID  
LEFT JOIN Lookup bu ON sf.JobDepartment = bu.LookupID  
WHERE sf.isActive='true'  
    AND (@DateFrom IS NULL OR CAST(lv.PayoutDate as date) >= CAST(@DateFrom as date))  
    AND (@DateTo IS NULL OR CAST(lv.PayoutDate as date) <= CAST(@DateTo as date))  
    AND (@CreatedDateFrom IS NULL OR CAST(lv.DateCreated as date) >= CAST(@CreatedDateFrom as date))  
    AND (@CreatedDateTo IS NULL OR CAST(lv.DateCreated as date) <= CAST(@CreatedDateTo as date))  
    AND (@StaffName IS NULL OR (ISNULL(sf.Firstname+' ','')+ISNULL(sf.Surname,'')) like '%'+ @StaffName + '%')  
    AND (@LeaveTypeIDs is null or @LeaveTypeIDs = '' OR CharIndex(',' + convert(varchar,lv.LeaveTypeID ) +',' ,  ',' + @LeaveTypeIDs + ',') > 0)  
    AND (@DivisionIDs is null or @DivisionIDs = '' OR CharIndex(',' + convert(varchar,sf.Departmentid ) +',' ,  ',' + @DivisionIDs + ',') > 0)  
    AND (@BusinessUnit is null or @BusinessUnit = '' OR CharIndex(',' + convert(varchar,sf.JobDepartment ) +',' ,  ',' + @BusinessUnit + ',') > 0)  
    AND (@LeaveIDs is null or @LeaveIDs = '' OR CharIndex(',' + convert(varchar,lv.LeavePayoutID ) +',' ,  ',' + @LeaveIDs + ',') > 0)  
    AND (@StaffIDs is null or @StaffIDs = '' OR CharIndex(',' + convert(varchar,lv.StaffID ) +',' ,  ',' + @StaffIDs + ',') > 0)  
    AND (@IsAdmin =1 or ((lv.StaffID in  
        (select usr.STaffID from Users usr  
        where usr.UserID IN (select UserID from OnlineLeaveApproval where ForUserID = @UserID)  
        or UserID = @UserID))))

Insert Into #LeaveList  
Select * From (  
select  
lv.LeaveID,  
lv.UserID,  
lv.LeaveTypeID,  
lv.PeriodTypeID,  
lv.DivID,  
sf.JobDepartment,  
lv.DateCreated,  
lv.StartDate,  
lv.EndDate,  
ISNULL(lv.NoDaysTaken,0) as NoDaysTaken,  
Cast(IIF(ISNULL(lv.NoDaysTaken,0)=0,0,lv.NoDaysTaken*8) as Decimal(18,2)) LeaveHours,  
lv.LeaveCycle,  
lv.Comments,  
lv.isGranted,  
lv.JobPositionID,  
lv.TimeSheet,  
lv.LeaveProfileID,  
lv.Appr1,  
lv.Appr2,  
lv.Appr3,  
lv.isAppr1,  
lv.isAppr2,  
lv.isAppr3,  
lv.StudyNoteFileName,  
lv.IsRejected,  
lv.DateApproved,  
lv.ApproveComments,  
ISNULL(lv.NoDaysTaken,0) as ActualLeaveDays,  
sf.Firstname,  
sf.Surname,  
(sf.Firstname +' ' + sf.Surname) as UserName,  
lvt.LeaveType as LeaveTypeName,  
isnull(lvt.Color,'#000000') as LeaveTypeColor,  
lvper.LeavePeriod as PeriodTypeName,  
lpd.LeaveName as LeaveProfileName,  
sf.StaffNum as EmpNo,  
div.Value as DivisionName,  
bu.Value as BusinessUnitName,  
po.Value as PositionName,  
ctry.Value as CountryName,  
case  
when ((lv.isGranted is null or lv.isGranted = 0) and (lv.IsRejected is null or lv.IsRejected = 0))  
then 'Pending'  
when (lv.isGranted = 1 and (lv.IsRejected is null or lv.IsRejected = 0))  
then 'Approved'  
when ((lv.isGranted is null OR lv.isGranted = 0) and lv.IsRejected = 1)  
then 'Rejected'  
else  '' end as LeaveStatus,  
sf.StaffPicture as StaffImage,  
Isnull(STUFF((case when ((lv.Appr1 = 0 or lv.Appr1 is null) and (Isnull(Ap2.Firstname+' ','') + Isnull(Ap2.Surname, '') = '')) then '' else ','+Isnull(Ap2.Firstname+' ','')+Isnull(Ap2.Surname,'') end )+  
(case when ((lv.Appr2 = 0 or lv.Appr2 is null) and (Isnull(Ap1.Firstname+' ','') + Isnull(Ap1.Surname, '') = '')) then '' else ','+Isnull(Ap1.Firstname+' ','')+Isnull(Ap1.Surname,'') end)+  
(case when ((lv.Appr2 = 0 or lv.Appr2 is null) and (Isnull(Ap3.Firstname+' ','') + Isnull(Ap3.Surname, '') = '')) then '' else  ','+Isnull(Ap3.Firstname+' ','')+Isnull(Ap3.Surname,'') end),1,1,''),'') as PendingApprovers,  
Isnull(STUFF((case when Isnull(Ap2.Firstname+' ','') + Isnull(Ap2.Surname, '') = '' then '' else ','+Isnull(Ap2.Firstname+' ','')+Isnull(Ap2.Surname,'') end )+  
(case when Isnull(Ap1.Firstname+' ','') + Isnull(Ap1.Surname, '') = '' then '' else ','+Isnull(Ap1.Firstname+' ','')+Isnull(Ap1.Surname,'') end)+  
(case when Isnull(Ap3.Firstname+' ','') + Isnull(Ap3.Surname, '') = '' then '' else  ','+Isnull(Ap3.Firstname+' ','')+Isnull(Ap3.Surname,'') end),1,1,''),'') as Approvers,  
Ap1.StaffPicture StaffPictureAppr1,Ap2.StaffPicture StaffPictureAppr2,Ap3.StaffPicture StaffPictureAppr3,Isnull(Ap1.Firstname+' ','')+Isnull(Ap1.Surname,'') as Appr1Name,  
Isnull(Ap2.Firstname+' ','')+Isnull(Ap2.Surname,'') as Appr2Name,Isnull(Ap3.Firstname+' ','')+Isnull(Ap3.Surname,'') as Appr3Name  
from Leave lv  
join Staff sf  
on lv.UserID = sf.StaffID  
left join Lookup div  
on sf.Departmentid = div.LookupID  
left join Lookup bu  
on sf.JobDepartment = bu.LookupID  
left join Lookup po  
on sf.position = po.LookupID  
left join LeaveProfileDetails lpd  
on sf.LeaveProfileID = lpd.LeavedefaultID  
left join Lookup ctry  
on lpd.CountryID = ctry.LookupID  
left join LeaveType lvt  
on lv.LeaveTypeID = lvt.LeaveTypeID  
left join LeavePeriod lvper  
on lv.PeriodTypeID = lvper.LeavePeriodID  
left join Staff Ap1  
on lv.Appr1 = ap1.StaffID  
left join Staff Ap2  
on lv.Appr2 = ap2.StaffID  
left join Staff Ap3  
on lv.Appr3 = ap3.StaffID  
where sf.isActive='true'  
AND (@DateFrom IS NULL OR CAST(lv.StartDate as date) >= CAST(@DateFrom as date))  
and (@DateTo IS NULL OR CAST(lv.EndDate as date) <= CAST(@DateTo as date))  
and (@CreatedDateFrom IS NULL OR CAST(lv.DateCreated as date) >= CAST(@CreatedDateFrom as date))  
and (@CreatedDateTo IS NULL OR CAST(lv.DateCreated as date) <= CAST(@CreatedDateTo as date))  
and (@StaffName IS NULL OR (ISNULL(sf.Firstname+' ','')+ISNULL(sf.Surname,'')) like '%'+ @StaffName + '%')  
and (@Approver IS NULL OR (ISNULL(Ap1.Firstname+' ','')+ISNULL(Ap1.Surname,'')) like '%'+ @Approver + '%' OR  
(ISNULL(Ap2.Firstname+' ','')+ISNULL(Ap2.Surname,'')) like '%'+ @Approver + '%' OR  
(ISNULL(Ap3.Firstname+' ','')+ISNULL(Ap3.Surname,'')) like '%'+ @Approver + '%')  
and (@LeaveTypeIDs is null or @LeaveTypeIDs = '' OR CharIndex(',' + convert(varchar,lv.LeaveTypeID ) +',' ,  ',' + @LeaveTypeIDs + ',') > 0)  
and (@DivisionIDs is null or @DivisionIDs = '' OR CharIndex(',' + convert(varchar,lv.DivID ) +',' ,  ',' + @DivisionIDs + ',') > 0)  
and (@BusinessUnit is null or @BusinessUnit = '' OR CharIndex(',' + convert(varchar,bu.LookupID ) +',' ,  ',' + @BusinessUnit + ',') > 0)  
and (@LeaveIDs is null or @LeaveIDs = '' OR CharIndex(',' + convert(varchar,lv.LeaveID ) +',' ,  ',' + @LeaveIDs + ',') > 0)  
and (@StaffIDs is null or @StaffIDs = '' OR CharIndex(',' + convert(varchar,lv.UserID ) +',' ,  ',' + @StaffIDs + ',') > 0) 
and (@IsAdmin =1 or ((UserID in  
(select usr.STaffID  from Users usr  
where usr.UserID IN (select UserID from OnlineLeaveApproval where ForUserID = @UserID)  
or UserID = @UserID)))))A  
Where (@LeaveStatus is null or @LeaveStatus = '' OR CharIndex(',' + convert(varchar,A.LeaveStatus ) +',' ,  ',' + @LeaveStatus + ',') > 0) 


Insert Into #LeaveList(LeaveID,UserID,DivID,JobDepartment,DateCreated,StartDate,NoDaysTaken,LeaveHours,Comments,
FirstName,Surname,Username,LeaveTypeName,LeaveTypeColor,EmpNo,DivisionName,BusinessUnitName,PositionName,CountryName,StaffImage)
select  
lv.LeavePayoutID,  
lv.StaffID,  
sf.Departmentid,  
sf.JobDepartment,  
lv.DateCreated,  
lv.PayoutDate, 
ISNULL(lv.NoOfDaysPaidOut,0) as NoDaysTaken,  
Cast(IIF(ISNULL(lv.NoOfDaysPaidOut,0)=0,0,lv.NoOfDaysPaidOut*8) as Decimal(18,2)) LeaveHours, 
lv.PayoutReason,   
sf.Firstname,  
sf.Surname,  
(sf.Firstname +' ' + sf.Surname) as UserName,  
'Debit/Credit' as LeaveTypeName,  
'#000000' as LeaveTypeColor, 
sf.StaffNum as EmpNo,  
div.Value as DivisionName,  
bu.Value as BusinessUnitName,  
po.Value as PositionName,  
ctry.Value as CountryName,  
sf.StaffPicture as StaffImage
from LeavePayout lv  
join Staff sf  
on lv.StaffID = sf.StaffID  
left join Lookup div  
on sf.Departmentid = div.LookupID  
left join Lookup bu  
on sf.JobDepartment = bu.LookupID  
left join Lookup po  
on sf.position = po.LookupID  
left join LeaveProfileDetails lpd  
on sf.LeaveProfileID = lpd.LeavedefaultID  
left join Lookup ctry  
on lpd.CountryID = ctry.LookupID  
left join LeaveType lvt  
on lv.LeaveTypeID = lvt.LeaveTypeID 
where sf.isActive='true'  
AND (@DateFrom IS NULL OR CAST(lv.PayoutDate as date) >= CAST(@DateFrom as date))  
and (@DateTo IS NULL OR CAST(lv.PayoutDate as date) <= CAST(@DateTo as date))  
and (@CreatedDateFrom IS NULL OR CAST(lv.DateCreated as date) >= CAST(@CreatedDateFrom as date))  
and (@CreatedDateTo IS NULL OR CAST(lv.DateCreated as date) <= CAST(@CreatedDateTo as date))  
and (@StaffName IS NULL OR (ISNULL(sf.Firstname+' ','')+ISNULL(sf.Surname,'')) like '%'+ @StaffName + '%')  
and (@LeaveTypeIDs is null or @LeaveTypeIDs = '' OR CharIndex(',' + convert(varchar,lv.LeaveTypeID ) +',' ,  ',' + @LeaveTypeIDs + ',') > 0)  
and (@DivisionIDs is null or @DivisionIDs = '' OR CharIndex(',' + convert(varchar,sf.Departmentid ) +',' ,  ',' + @DivisionIDs + ',') > 0)  
and (@BusinessUnit is null or @BusinessUnit = '' OR CharIndex(',' + convert(varchar,sf.JobDepartment ) +',' ,  ',' + @BusinessUnit + ',') > 0)  
and (@LeaveIDs is null or @LeaveIDs = '' OR CharIndex(',' + convert(varchar,lv.LeavePayoutID ) +',' ,  ',' + @LeaveIDs + ',') > 0)  
and (@StaffIDs is null or @StaffIDs = '' OR CharIndex(',' + convert(varchar,lv.StaffID ) +',' ,  ',' + @StaffIDs + ',') > 0) 
and (@IsAdmin =1 or ((lv.StaffID in  
(select usr.STaffID  from Users usr  
where usr.UserID IN (select UserID from OnlineLeaveApproval where ForUserID = @UserID)  
or UserID = @UserID))))
and (@LeaveStatus is null or @LeaveStatus = '' OR @LeaveStatus = 'Debit/Credit')

  
if @Length = -1 Set @Length = 2147483647  

Declare @TotalLeaveDays decimal(18,2) = (SELECT ISNULL(SUM(Value), 0) FROM #StatusCounts WHERE Status = 'Approved')
Declare @Count int=0  

select @Count=COUNT(l.LeaveID) from #LeaveList l  
left join Staff Ap1  
on l.Appr1 = ap1.StaffID  
left join Staff Ap2  
on l.Appr2 = ap2.StaffID  
left join Staff Ap3  
on l.Appr3 = ap3.StaffID  

  
select @Count AS 'RowCount',l.LeaveID,l.UserID,l.LeaveTypeID,l.PeriodTypeID,l.DivID,l.DateCreated,l.StartDate,l.EndDate,  
l.NoDaysTaken,l.LeaveCycle,l.Comments,l.isGranted,l.JobPositionID,l.TimeSheet,l.LeaveProfileID,  
l.Appr1,l.isAppr1,l.Appr2,l.isAppr2,l.Appr3,isAppr3,isRejected,DateApproved,  
l.ApproveComments,l.ActualLeaveDays,(ISNULL(l.Firstname+' ','')+ISNULL(l.Surname,'')) as UserName,  
l.LeaveTypeName,l.LeaveTypeColor,l.PeriodTypeName,LeaveProfileName,l.EmpNo,l.DivisionName,l.BusinessUnitName,l.CountryName,  
l.LeaveStatus,l.PositionName,l.StaffImage,  
Isnull(STUFF((case when (l.isAppr1 = 1 or l.Appr1 is null) then '' else ','+Isnull(Ap1.Firstname+' ','')+Isnull(Ap1.Surname,'') end )+  
(case when (l.isAppr2 = 1 or l.Appr2 is null) then '' else ','+Isnull(Ap2.Firstname+' ','')+Isnull(Ap2.Surname,'') end)+  
(case when (l.isAppr3 = 1 or l.Appr3 is null) then '' else  ','+Isnull(Ap3.Firstname+' ','')+Isnull(Ap3.Surname,'') end),1,1,''),'') as PendingApprovers,  
Isnull(STUFF((case when Isnull(Ap1.Firstname+' ','') + Isnull(Ap1.Surname, '') = '' then '' else ','+Isnull(Ap1.Firstname+' ','')+Isnull(Ap1.Surname,'') end )+  
(case when Isnull(Ap2.Firstname+' ','') + Isnull(Ap2.Surname, '') = '' then '' else ','+Isnull(Ap2.Firstname+' ','')+Isnull(Ap2.Surname,'') end)+  
(case when Isnull(Ap3.Firstname+' ','') + Isnull(Ap3.Surname, '') = '' then '' else  ','+Isnull(Ap3.Firstname+' ','')+Isnull(Ap3.Surname,'') end),1,1,''),'') as Approvers,  
l.StaffPictureAppr1,l.StaffPictureAppr2,l.StaffPictureAppr3,l.Appr1Name,l.Appr2Name,l.Appr3Name,l.BusinessUnitName,l.LeaveHours,  
ISNULL(RSV.StatusColor,ISNULL(USV.StatusColor,'#000000')) as [StatusColor]  
from #LeaveList l  
left join Staff Ap1  
on l.Appr1 = ap1.StaffID  
left join Staff Ap2  
on l.Appr2 = ap2.StaffID  
left join Staff Ap3  
on l.Appr3 = ap3.StaffID  
Left Join (Select MAX(SV.StatusColor) as [StatusColor], L.Value as [Status], UserID From StatusViewColumn SV Left Join Lookup L ON SV.StatusID = L.LookupID  Where SV.ClassType = 'LeaveStatus' AND ISNULL(SV.USerID,0) <> 0 AND SV.StatusID IS NOT NULL AND ISNULL(L.Value,'') <> '' Group By SV.UserID, L.value) USV  
ON USV.Status = l.LeaveStatus COLLATE SQL_Latin1_General_CP1_CI_AS  
AND USV.USerID = @UserID  
Left Join (Select MAX(SV.StatusColor) as [StatusColor], L.Value as [Status], SV.RoleID From StatusViewColumn SV Left Join Lookup L ON SV.StatusID = L.LookupID Where SV.ClassType = 'LeaveStatus' AND ISNULL(SV.RoleID,0) <> 0 AND SV.StatusID IS NOT NULL AND 
ISNULL(L.Value,'') <> '' Group By SV.RoleID, L.Value) RSV  
ON RSV.Status = l.LeaveStatus COLLATE SQL_Latin1_General_CP1_CI_AS  
AND RSV.RoleID = @RoleID 
 
order by  
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'  
            THEN CountryName END ASC,  
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'  
            THEN CountryName END DESC,  
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'  
            THEN DivisionName END ASC,  
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'  
            THEN DivisionName END DESC,  
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'  
            THEN EmpNo END ASC,  
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'  
            THEN EmpNo END DESC,  
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'  
            THEN ISNULL(l.Firstname+' ','')+ISNULL(l.Surname,'') END ASC,  
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'  
            THEN ISNULL(l.Firstname+' ','')+ISNULL(l.Surname,'') END DESC,  
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'  
            THEN BusinessUnitName END ASC,  
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'  
            THEN BusinessUnitName END DESC,  
CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'  
            THEN l.Appr1 END ASC,  
      CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'  
            THEN l.Appr1 END DESC,  
CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'  
            THEN LeaveTypeName END ASC,  
      CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'  
            THEN LeaveTypeName END DESC,  
CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'  
            THEN l.DateCreated END ASC,  
      CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'  
            THEN l.DateCreated END DESC,  
CASE WHEN @SortBy = 9 AND @SortOrder = 'ASC'  
            THEN StartDate END ASC,  
      CASE WHEN @SortBy = 9 AND @SortOrder = 'DESC'  
            THEN StartDate END DESC,  
CASE WHEN @SortBy = 10 AND @SortOrder = 'ASC'  
            THEN ActualLeaveDays END ASC,  
      CASE WHEN @SortBy = 10 AND @SortOrder = 'DESC'  
            THEN ActualLeaveDays END DESC,
CASE WHEN @SortBy = 13 AND @SortOrder = 'ASC'  
            THEN DateApproved END ASC,  
      CASE WHEN @SortBy = 13 AND @SortOrder = 'DESC'  
            THEN DateApproved END DESC,  
CASE WHEN @SortBy = 14 AND @SortOrder = 'ASC'  
            THEN LeaveStatus END ASC,  
      CASE WHEN @SortBy = 14 AND @SortOrder = 'DESC'  
            THEN LeaveStatus END DESC,  
CASE WHEN @SortBy = 16 AND @SortOrder = 'ASC'  
            THEN PositionName END ASC,  
      CASE WHEN @SortBy = 16 AND @SortOrder = 'DESC'  
            THEN PositionName END DESC,  
CASE WHEN @SortBy = 18 AND @SortOrder = 'ASC'  
            THEN LeaveHours END ASC,  
CASE WHEN @SortBy = 18 AND @SortOrder = 'DESC'  
            THEN LeaveHours END DESC,  
CASE WHEN @SortBy = 0    
            THEN StartDate END DESC  
OFFSET     @Start ROWS       -- skip 10 rows  
FETCH NEXT @Length ROWS ONLY  
  
  
Declare @StatusViewColumn Table  
(  
StatusID int,  
Color nvarchar(max),  
Position int  
)  
  
insert into @StatusViewColumn  
select StatusID,StatusColor,Position from StatusViewColumn  
where UserID=@UserID and ClassType='LeaveStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0  
  
Declare @UserCount int=0  
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)  
if @UserCount = 0  
BEGIN  
insert into @StatusViewColumn  
select StatusID,StatusColor,Position from StatusViewColumn  
where RoleID=@RoleID and ClassType='LeaveStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0  
END  
  
SELECT SL.StatusID,  
    CASE WHEN SL.StatusID=0 THEN CONVERT(decimal(18,2),SL.Value) 
         ELSE CONVERT(decimal(18,2),ISNULL(SC.Value,0)) END as Value,  
    SL.Status as Status,
    ISNULL(SC.Count, 0) as Count,  
    REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,
    ISNULL(SVC.Position, 0) as Position 
FROM (
    SELECT LookupID as StatusID, 0 as Count, Value as Status, 0 as Value 
    FROM lookup WHERE Class='LeaveStatus'  
    UNION 
    SELECT 0 as StatusID, 0 as Count, 'TOTAL LEAVE DAYS' as Status, @TotalLeaveDays as Value
) SL  
JOIN @StatusViewColumn SVC ON SL.StatusID = SVC.StatusID  
LEFT JOIN #StatusCounts SC ON SL.Status = SC.Status COLLATE SQL_Latin1_General_CP1_CI_AS  
ORDER BY SVC.Position
END
GO