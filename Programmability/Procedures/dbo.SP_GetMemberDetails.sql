SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetMemberDetails]
(
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@RoleID AS INT,
@UserID AS INT,
@BasicData NVARCHAR(MAX),
@EmployerNumber NVARCHAR(MAX),
@MemberIDs NVARCHAR(MAX),
@IsActive bit = 0,
@MemberOfSickFund bit = 0,
@MemberOfMedihelp bit = 0,
@StandardMember bit = 0,
@MembershipCardIssued bit = 0,
@MembershipCardReIssued bit = 0,
@JoinedStartDate datetime = null,
@JoinedEndDate datetime = null,
@TerminatedStartDate datetime = null,
@TerminatedEndDate datetime = null,
@SalesConsultant NVARCHAR(MAX),
@CardIssuedStartDate datetime = null,
@CardIssuedEndDate datetime = null,
@CardReIssuedStartDate datetime = null,
@CardReIssuedEndDate datetime = null
)
AS
----------------------------------------------------------
--Created By : Bhavesh Dabhi
--Created Date : 2021-04-02
--Modified By : 
--Modified Date : 
--Comments : 
----------------------------------------------------------

BEGIN

if @Start IS NULL Set @Start = 0

if @Length = -1 Set @Length = 2147483647

if @SortDir IS NULL Set @SortDir = 'desc'

if @SortColumn IS NULL Set @SortColumn = 0

Declare @Count int=0

Declare @MemberList Table
(
MemberID int,
[RowCount] int,
MemberNo varchar(5000),
EntityContactID int,
FirstName varchar(5000),
Surname varchar(5000),
Initials varchar(5000),
IDNumber varchar(5000),
BirthDate datetime,
Email varchar(5000),
MemberOfSickFund bit,
MemberOfMedihelp bit,
StandardMember bit,
DateJoined datetime,
DateTerminated datetime,
IsActive bit,
NoOfDependents int,
MCardFirstTimeIssued bit,
DateOfMCardFirstTimeIssued datetime,
MCardReIssued bit,
DateOfMCardReIssued datetime,
EmployerNumber varchar(5000),
EmployerName varchar(5000),
ClaimDate datetime,
BankName varchar(5000),
BranchNo varchar(5000),
AccountName varchar(5000),
AccountNumber varchar(5000),
AccountType varchar(5000),
SalesConsultant varchar(5000),
SalesConsultantPicture varchar(5000)
)

INSERT INTO @MemberList
Select
m.MemberID,
0,
m.MemberNo,
m.EntityContactID,
ec.FirstName,
ec.Surname,
ec.Initials,
ec.IDNumber,
ec.BirthDate,
ec.Email,
m.MemberOfSickFund,
m.MemberOfMedihelp,
m.StandardMember,
m.DateJoined,
m.DateTerminated,
CASE WHEN CAST(ISNULL(ec.InActive,0) as bit) = 1 THEN CAST(0 as bit) ELSE CAST(1 as bit) END as IsActive,
m.NoOfDependents,
m.MCardFirstTimeIssued,
m.DateOfMCardFirstTimeIssued,
m.MCardReIssued,
m.DateOfMCardReIssued,
m.EmployerNumber,
m.EmployerName,
m.ClaimDate,
bn.Value as BankName,
m.BranchNo,
m.AccountName,
m.AccountNumber,
att.Value as AccountType,
SALREP.Firstname + ' ' + SALREP.Surname AS SalesConsultant,
SALREP1.StaffPicture as SalesConsultantPicture
From Member m
Left Join EntityContact ec
ON m.EntityContactID = ec.EntityContactID
left join dbo.Users AS SALREP ON EC.SalesConsID = SALREP.StaffID
left join dbo.Staff AS SALREP1 ON SALREP.StaffID = SALREP1.StaffID
Left Join Lookup bn
ON m.BankID = bn.LookupID
Left Join Lookup att
ON m.AccountType = att.LookupID
Where (@BasicData IS NULL OR m.MemberNo LIKE '%'+@BasicData+'%' OR ec.FirstName LIKE '%'+@BasicData+'%' OR ec.Surname LIKE '%'+@BasicData+'%' OR ec.IDNumber LIKE '%'+@BasicData+'%')
AND (@EmployerNumber IS NULL OR m.EmployerNumber LIKE '%'+@EmployerNumber+'%')
AND (@MemberIDs is null OR CharIndex(',' + convert(varchar,m.MemberID) +',' ,  ',' + @MemberIDs + ',') > 0)
AND (@IsActive IS NULL OR ISNULL(ec.InActive,0) <> @IsActive)
AND (ISNULL(m.MemberOfSickFund,0) = ISNULL(@MemberOfSickFund,0))
AND (@MemberOfMedihelp = 0 OR m.MemberOfMedihelp = @MemberOfMedihelp)
AND (@StandardMember = 0 OR m.StandardMember = @StandardMember)
AND (@MembershipCardIssued = 0 OR ISNULL(m.MCardFirstTimeIssued,0) = ISNULL(@MembershipCardIssued,0))
AND (@MembershipCardReIssued = 0 OR ISNULL(m.MCardReIssued,0) = ISNULL(@MembershipCardReIssued,0))
AND (@JoinedStartDate IS NULL OR CAST(m.DateJoined as date) >= CAST(@JoinedStartDate as date))
AND (@JoinedEndDate IS NULL OR CAST(m.DateJoined as date) <= CAST(@JoinedEndDate as date))
AND (@TerminatedStartDate IS NULL OR CAST(m.DateTerminated as date) >= CAST(@TerminatedStartDate as date))
AND (@TerminatedEndDate IS NULL OR CAST(m.DateTerminated as date) <= CAST(@TerminatedEndDate as date))
AND (@CardIssuedStartDate IS NULL OR CAST(m.DateOfMCardFirstTimeIssued as date) >= CAST(@CardIssuedStartDate as date))
AND (@CardIssuedEndDate IS NULL OR CAST(m.DateOfMCardFirstTimeIssued as date) <= CAST(@CardIssuedEndDate as date))
AND (@CardReIssuedStartDate IS NULL OR CAST(m.DateOfMCardReIssued as date) >= CAST(@CardReIssuedStartDate as date))
AND (@CardReIssuedEndDate IS NULL OR CAST(m.DateOfMCardReIssued as date) <= CAST(@CardReIssuedEndDate as date))
AND (@SalesConsultant is null OR CharIndex(',' + convert(varchar,ec.SalesConsID) +',' ,  ',' + @SalesConsultant + ',') > 0)

set @Count = (select COUNT(MemberID) from @MemberList)

update @MemberList
set [RowCount] = @Count


select * from @MemberList B
ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.MemberID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.MemberID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.MemberNo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.MemberNo END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.FirstName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.FirstName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.Surname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.Surname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.Initials END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.Initials END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.IDNumber END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.IDNumber END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.BirthDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.BirthDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.Email END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.Email END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.MemberOfSickFund END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.MemberOfSickFund END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.MemberOfMedihelp END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.MemberOfMedihelp END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.StandardMember END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.StandardMember END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.DateJoined END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.DateJoined END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.DateTerminated END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.DateTerminated END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.IsActive END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.IsActive END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.MCardFirstTimeIssued END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.MCardFirstTimeIssued END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.DateOfMCardFirstTimeIssued END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.DateOfMCardFirstTimeIssued END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.MCardReIssued END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.MCardReIssued END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 17 THEN B.DateOfMCardReIssued END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 17 THEN B.DateOfMCardReIssued END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 18 THEN B.EmployerNumber END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 18 THEN B.EmployerNumber END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 19 THEN B.EmployerName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 19 THEN B.EmployerName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 20 THEN B.ClaimDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 20 THEN B.ClaimDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 21 THEN B.BankName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 21 THEN B.BankName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 22 THEN B.BranchNo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 22 THEN B.BranchNo END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 23 THEN B.AccountName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 23 THEN B.AccountName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 24 THEN B.AccountNumber END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 24 THEN B.AccountNumber END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 25 THEN B.AccountType END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 25 THEN B.AccountType END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 26 THEN B.SalesConsultant END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 26 THEN B.SalesConsultant END desc
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY


Declare @StatusDetails Table
(
StatusID int,
Name varchar(5000),
Count int
)

insert into @StatusDetails
values(1,'MEMBER OF SICK FUND',(select COUNT(*) from @MemberList where ISNULL(MemberOfSickFund,0) = 1)),
(2,'MEMBER OF MEDIHELP',(select COUNT(*) from @MemberList where ISNULL(MemberOfMedihelp,0) = 1)),
(3,'STANDARD MEMBER',(select COUNT(*) from @MemberList where ISNULL(StandardMember,0) = 1)),
(4,'TOTAL ACTIVE MEMBER',(select COUNT(*) from @MemberList where ISNULL(IsActive,0) = 1)),
(5,'TOTAL DEPENDENTS',(select SUM(ISNULL(NoOfDependents,0)) from @MemberList))


Declare @StatusViewColumn Table
(
StatusID int,
Color nvarchar(max),
Position int
)

insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where UserID=@UserID and ClassType='MemberStats' and isListStatus=1 AND ISNULL(isHidden,0) = 0

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='MemberStats' and isListStatus=1 AND ISNULL(isHidden,0) = 0
END

select SL.StatusID,
UPPER(SL.Status) as Status,ISNULL(SL.Count, 0) as Count,
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from 
(select StatusID,Count, Name as Status,0 as Value from @StatusDetails) SL
JOIN @StatusViewColumn SVC
ON SL.StatusID = SVC.StatusID
order by SVC.Position

END
GO