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
@BusinessUnit as varchar(max)
)
AS 
Begin
--Created by : MUBIN SAIYED
--Created date : 2019/05/18
--Modified by : MUBIN SAIYED
--Last modified : 2021/06/02
--Comments    : Added Division and Business Unit Filter

if @Length = -1 Set @Length = 2147483647

Declare @TotalLeaveDays decimal(18,2)=0
Declare @Count int=0

select @TotalLeaveDays=sum((CASE WHEN l.isGranted = 1 THEN l.NoDaysTaken ELSE 0 END)),@Count=COUNT(l.LeaveID) from V_LEAVE_LIST l
left join Staff Ap1
on l.Appr1 = ap1.StaffID
left join Staff Ap2
on l.Appr2 = ap2.StaffID
left join Staff Ap3
on l.Appr3 = ap3.StaffID
where (@DateFrom IS NULL OR CAST(l.StartDate as date) >= CAST(@DateFrom as date))
and (@DateTo IS NULL OR CAST(l.EndDate as date) <= CAST(@DateTo as date))
and (@CreatedDateFrom IS NULL OR CAST(l.DateCreated as date) >= CAST(@CreatedDateFrom as date))
and (@CreatedDateTo IS NULL OR CAST(l.DateCreated as date) <= CAST(@CreatedDateTo as date))
and (@StaffName IS NULL OR (ISNULL(l.Firstname+' ','')+ISNULL(l.Surname,'')) like '%'+ @StaffName + '%')
and (@Approver IS NULL OR (ISNULL(Ap1.Firstname+' ','')+ISNULL(Ap1.Surname,'')) like '%'+ @Approver + '%' OR 
(ISNULL(Ap2.Firstname+' ','')+ISNULL(Ap2.Surname,'')) like '%'+ @Approver + '%' OR
(ISNULL(Ap3.Firstname+' ','')+ISNULL(Ap3.Surname,'')) like '%'+ @Approver + '%')
and (@LeaveTypeIDs is null or @LeaveTypeIDs = '' OR CharIndex(',' + convert(varchar,LeaveTypeID ) +',' ,  ',' + @LeaveTypeIDs + ',') > 0) 
and (@DivisionIDs is null or @DivisionIDs = '' OR CharIndex(',' + convert(varchar,l.DivID ) +',' ,  ',' + @DivisionIDs + ',') > 0) 
and (@BusinessUnit is null or @BusinessUnit = '' OR CharIndex(',' + convert(varchar,l.JobDepartment ) +',' ,  ',' + @BusinessUnit + ',') > 0) 
and (@LeaveStatus is null or @LeaveStatus = '' OR CharIndex(',' + convert(varchar,LeaveStatus ) +',' ,  ',' + @LeaveStatus + ',') > 0) 
and (@LeaveIDs is null or @LeaveIDs = '' OR CharIndex(',' + convert(varchar,l.LeaveID ) +',' ,  ',' + @LeaveIDs + ',') > 0) 
and (@IsAdmin =1 or ((UserID in 
(select usr.STaffID  from Users usr 
where usr.UserID IN (select UserID from OnlineLeaveApproval where ForUserID = @UserID)
 or UserID = @UserID))))


select @Count AS 'RowCount',l.LeaveID,l.UserID,l.LeaveTypeID,l.PeriodTypeID,l.DivID,l.DateCreated,l.StartDate,l.EndDate,
l.NoDaysTaken,l.LeaveCycle,l.Comments,l.isGranted,l.JobPositionID,l.TimeSheet,l.LeaveProfileID,
l.Appr1,l.isAppr1,l.Appr2,l.isAppr2,l.Appr3,isAppr3,SickNoteFileName,isRejected,DateApproved,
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
ISNULL((select TOP 1 svc.StatusColor from StatusViewColumn svc join Lookup cs on svc.StatusID = cs.LookupID where svc.UserID = @UserId AND cs.Value = l.LeaveStatus AND svc.isListStatus = 1 AND svc.ClassType = 'LeaveStatus'),
			ISNULL((select TOP 1 svc.StatusColor from StatusViewColumn svc join Lookup cs on svc.StatusID = cs.LookupID where svc.RoleID = @RoleID AND cs.Value = l.LeaveStatus AND svc.isListStatus = 1 AND svc.ClassType = 'LeaveStatus'),'#000000')) as StatusColor
from V_LEAVE_LIST l
left join Staff Ap1
on l.Appr1 = ap1.StaffID
left join Staff Ap2
on l.Appr2 = ap2.StaffID
left join Staff Ap3
on l.Appr3 = ap3.StaffID
where (@DateFrom IS NULL OR CAST(l.StartDate as date) >= CAST(@DateFrom as date))
and (@DateTo IS NULL OR CAST(l.EndDate as date) <= CAST(@DateTo as date))
and (@CreatedDateFrom IS NULL OR CAST(l.DateCreated as date) >= CAST(@CreatedDateFrom as date))
and (@CreatedDateTo IS NULL OR CAST(l.DateCreated as date) <= CAST(@CreatedDateTo as date))
and (@StaffName IS NULL OR (ISNULL(l.Firstname+' ','')+ISNULL(l.Surname,'')) like '%'+ @StaffName + '%')
and (@Approver IS NULL OR (ISNULL(Ap1.Firstname+' ','')+ISNULL(Ap1.Surname,'')) like '%'+ @Approver + '%' OR 
(ISNULL(Ap2.Firstname+' ','')+ISNULL(Ap2.Surname,'')) like '%'+ @Approver + '%' OR
(ISNULL(Ap3.Firstname+' ','')+ISNULL(Ap3.Surname,'')) like '%'+ @Approver + '%')
and (@LeaveTypeIDs is null or @LeaveTypeIDs = '' OR CharIndex(',' + convert(varchar,LeaveTypeID ) +',' ,  ',' + @LeaveTypeIDs + ',') > 0) 
and (@DivisionIDs is null or @DivisionIDs = '' OR CharIndex(',' + convert(varchar,l.DivID ) +',' ,  ',' + @DivisionIDs + ',') > 0) 
and (@BusinessUnit is null or @BusinessUnit = '' OR CharIndex(',' + convert(varchar,l.JobDepartment ) +',' ,  ',' + @BusinessUnit + ',') > 0) 
and (@LeaveStatus is null or @LeaveStatus = '' OR CharIndex(',' + convert(varchar,LeaveStatus ) +',' ,  ',' + @LeaveStatus + ',') > 0) 
and (@LeaveIDs is null or @LeaveIDs = '' OR CharIndex(',' + convert(varchar,l.LeaveID ) +',' ,  ',' + @LeaveIDs + ',') > 0) 
and (@IsAdmin =1 or ((UserID in 
(select usr.STaffID  from Users usr 
where usr.UserID IN (select UserID from OnlineLeaveApproval where ForUserID = @UserID)
 or UserID = @UserID))))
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
CASE WHEN @SortBy = 11 AND @SortOrder = 'ASC'
            THEN Comments END ASC,
      CASE WHEN @SortBy = 11 AND @SortOrder = 'DESC'
            THEN Comments END DESC,
CASE WHEN @SortBy = 12 AND @SortOrder = 'ASC'
            THEN ApproveComments END ASC,
      CASE WHEN @SortBy = 12 AND @SortOrder = 'DESC'
            THEN ApproveComments END DESC,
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

select SL.StatusID,
(Case WHEN SL.StatusID=0 THEN CONVERT(decimal(18,2),SL.Value) ELSE CONVERT(decimal(18,2),ISNULL(SLCOUNT.Value,0)) END) as Value,
SL.Status as Status,ISNULL(SLCOUNT.Count, 0) as Count,
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='LeaveStatus'
union select 0 as StatusID,0 as Count, 'TOTAL LEAVE DAYS' as Status,@TotalLeaveDays as Value) SL
JOIN @StatusViewColumn SVC
ON SL.StatusID = SVC.StatusID
lEFT JOIN (
Select Count(l.LeaveID) as Count,
Sum(l.NoDaysTaken) as Value
,l.LeaveStatus as Status 
from V_LEAVE_LIST l
left join Staff Ap1
on l.Appr1 = ap1.StaffID
left join Staff Ap2
on l.Appr2 = ap2.StaffID
left join Staff Ap3
on l.Appr3 = ap3.StaffID
where (@DateFrom IS NULL OR CAST(l.StartDate as date) >= CAST(@DateFrom as date))
and (@DateTo IS NULL OR CAST(l.EndDate as date) <= CAST(@DateTo as date))
and (@CreatedDateFrom IS NULL OR CAST(l.DateCreated as date) >= CAST(@CreatedDateFrom as date))
and (@CreatedDateTo IS NULL OR CAST(l.DateCreated as date) <= CAST(@CreatedDateTo as date))
and (@StaffName IS NULL OR (ISNULL(l.Firstname+' ','')+ISNULL(l.Surname,'')) like '%'+ @StaffName + '%')
and (@Approver IS NULL OR (ISNULL(Ap1.Firstname+' ','')+ISNULL(Ap1.Surname,'')) like '%'+ @Approver + '%' OR 
(ISNULL(Ap2.Firstname+' ','')+ISNULL(Ap2.Surname,'')) like '%'+ @Approver + '%' OR
(ISNULL(Ap3.Firstname+' ','')+ISNULL(Ap3.Surname,'')) like '%'+ @Approver + '%')
and (@LeaveTypeIDs is null or @LeaveTypeIDs = '' OR CharIndex(',' + convert(varchar,LeaveTypeID ) +',' ,  ',' + @LeaveTypeIDs + ',') > 0) 
and (@DivisionIDs is null or @DivisionIDs = '' OR CharIndex(',' + convert(varchar,l.DivID ) +',' ,  ',' + @DivisionIDs + ',') > 0) 
and (@BusinessUnit is null or @BusinessUnit = '' OR CharIndex(',' + convert(varchar,l.JobDepartment ) +',' ,  ',' + @BusinessUnit + ',') > 0) 
and (@LeaveStatus is null or @LeaveStatus = '' OR CharIndex(',' + convert(varchar,LeaveStatus ) +',' ,  ',' + @LeaveStatus + ',') > 0) 
and (@LeaveIDs is null or @LeaveIDs = '' OR CharIndex(',' + convert(varchar,l.LeaveID ) +',' ,  ',' + @LeaveIDs + ',') > 0) 
and (@IsAdmin =1 or ((UserID in 
(select usr.STaffID  from Users usr 
where usr.UserID IN (select UserID from OnlineLeaveApproval where ForUserID = @UserID)
 or UserID = @UserID))))
Group by LeaveStatus
) SLCOUNT
ON SL.Status=SLCOUNT.Status
order by SVC.Position
END
GO