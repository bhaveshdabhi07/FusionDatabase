SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Timesheet_Status]
(
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@RoleID AS INT,
@UserID AS INT,
@AtDate datetime,
@JobDepartmentIDs nvarchar(max),
@StaffName varchar(max),
@StaffIDs nvarchar(max)
)
AS

---------------------------------------------
--Created By : Freddy Schlechter
--Created Date : 2021-06-30
--Modified By :
--Modified Date :
--Comments :
---------------------------------------------

----Test Params
--DECLARE @AtDate datetime = '2021-06-01'

SET @AtDate = DATEADD(day,1,@AtDate)

if @Start IS NULL Set @Start = 0

if @Length = 0 Set @Length = 2147483647

if @SortDir IS NULL Set @SortDir = 'desc'

if @SortColumn IS NULL Set @SortColumn = 0

Declare @Count int=0

Declare @StReportList Table
(
StaffID int,
[ROW_COUNT] int,
StaffNum varchar(5000),
ResourceName varchar(5000),
Cell varchar(5000),
Tel varchar(5000),
Email varchar(5000),
ResourcePicture varchar(5000),
Resource varchar(5000),
Division varchar(5000),
Department varchar(5000),
LastCaptured datetime,
LastRejected datetime,
AtDate datetime,
LastAuthorised datetime,
LeaveApprovalReq nvarchar(max),
CommentLogic nvarchar(max)
)

insert into @StReportList
Select
S.StaffID,
0,
S.StaffNum as StaffNum,
ISNULL(S.FirstName,'') + ' ' + ISNULL(S.Surname,'') as ResourceName,
S.Cell,
S.Tel,
S.Email,
S.StaffPicture as ResourcePicture,
CASE WHEN S.ispermanent = 1 THEN 'Full Time'
WHEN S.IsContractor = 1 THEN 'Contract'
ELSE 'Other' END as [Resource],
ISNULL(D.Value,'') as [Division],
ISNULL(B.Value,'') as Department,
OPN.TimesheetDate as LastCaptured,
REJ.TimesheetDate as LastRejected,
PST.TimesheetDate as AtDate,
AUTH.TimesheetDate as LastAuthorised,
CASE WHEN LEA.LeaveID IS NOT NULL THEN 'YES' ELSE 'NO' END as LeaveApprovalReq,
CASE WHEN LEA.LeaveID IS NOT NULL THEN 'Leave Approval Pending'
WHEN REJ.ForUserId IS NOT NULL THEN 'There is rejected time for this user' END as CommentLogic
From Staff S
Left Join Users U
ON S.StaffID = U.StaffID
Left Join Lookup D
ON S.Departmentid = D.LookupID
Left Join Lookup B
ON S.JobDepartment = B.LookupID
Left Join (Select MAX(DA.[Date]) as [TimesheetDate],DA.ForUserId From DevAppointment DA Left Join Lookup L ON DA.DevApptStatus = L.LookupID Where L.Value = 'Open' AND DA.[Date] < @AtDate Group By DA.ForUserId) OPN
ON U.UserID = OPN.ForUserId
Left Join (Select MAX(DA.[Date]) as [TimesheetDate],DA.ForUserId From DevAppointment DA Left Join Lookup L ON DA.DevApptStatus = L.LookupID Where L.Value = 'Posted' AND DA.[Date] < @AtDate Group By DA.ForUserId) PST
ON U.UserID = PST.ForUserId
Left Join (Select MAX(DA.[Date]) as [TimesheetDate],DA.ForUserId From DevAppointment DA Left Join Lookup L ON DA.DevApptStatus = L.LookupID Where L.Value = 'Authorised' AND DA.[Date] < @AtDate Group By DA.ForUserId) AUTH
ON U.UserID = AUTH.ForUserId
Left Join (Select MAX(DA.[Date]) as [TimesheetDate],DA.ForUserId From DevAppointment DA Left Join Lookup L ON DA.DevApptStatus = L.LookupID Where L.Value = 'Declined' AND DA.[Date] < @AtDate Group By DA.ForUserId) REJ
ON U.UserID = REJ.ForUserId
Left Join (Select MAX(LeaveID) as LeaveID,UserID From Leave Where ISNULL(IsGranted,0) = 0 AND ISNULL(IsRejected,0) = 0 AND StartDate < @AtDate Group By UserID) LEA
ON S.StaffID = LEA.UserID
Where ISNULL(S.IsActive,0) = 1
AND (@StaffName IS NULL OR S.Firstname LIKE '%'+@StaffName+'%' OR S.Surname LIKE '%'+@StaffName+'%' OR S.Cell LIKE '%'+@StaffName+'%' OR S.Tel LIKE '%'+@StaffName+'%' OR S.Email LIKE '%'+@StaffName+'%')
AND (@JobDepartmentIDs IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment ) +',' ,  ',' + @JobDepartmentIDs + ',') > 0)


set @Count = (select COUNT(StaffID) from @StReportList)

update @StReportList
set [ROW_COUNT] = @Count



select * from @StReportList B
ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.StaffID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.StaffID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.StaffNum END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.StaffNum END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.Cell END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.Cell END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.Tel END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.Tel END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.Resource END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.Resource END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.AtDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.AtDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.Department END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.Department END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.Email END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.Email END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.ResourceName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.ResourceName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.Division END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.Division END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.LastCaptured END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.LastCaptured END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.LastRejected END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.LastRejected END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.LastAuthorised END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.LastAuthorised END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.LeaveApprovalReq END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.LeaveApprovalReq END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.CommentLogic END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.CommentLogic END desc
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY


Declare @StatusDetails Table
(
StatusID int,
Name varchar(5000),
Count int
)

insert into @StatusDetails
values(1,'Staff',(select COUNT(*) from @StReportList)),
(2,'Business units',(select DISTINCT COUNT(Department) from @StReportList)),
(3,'Divisions',(select DISTINCT COUNT(Division) from @StReportList)),
(4,'Full Time',(select COUNT(*) from @StReportList where Resource = 'Full Time')),
(5,'Contract',(select COUNT(*) from @StReportList where Resource = 'Contract')),
(6,'Other',(select COUNT(*) from @StReportList where Resource != 'Full Time' AND  Resource != 'Contract'))


Declare @StatusViewColumn Table
(
StatusID int,
Color nvarchar(max),
Position int
)

insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where UserID=@UserID and ClassType='LastReport' and isListStatus=1 AND ISNULL(isHidden,0) = 0

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='LastReport' and isListStatus=1 AND ISNULL(isHidden,0) = 0
END

select SL.StatusID,
UPPER(SL.Status) as Status,ISNULL(SL.Count, 0) as Count,Convert(decimal(18,2),0) as Value,
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from
(select StatusID,Count, Name as Status from @StatusDetails) SL
JOIN @StatusViewColumn SVC
ON SL.StatusID = SVC.StatusID
order by SVC.Position
GO