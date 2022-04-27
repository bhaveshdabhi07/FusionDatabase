SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetSBFClaimDetails]
(
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@RoleID AS INT,
@UserID AS INT,
@BasicData NVARCHAR(MAX),
@MemberData NVARCHAR(MAX),
@PractitionerCode NVARCHAR(MAX),
@EmployerCode NVARCHAR(MAX),
@StartDate datetime,
@EndDate datetime,
@PaymentStartDate datetime,
@PaymentEndDate datetime,
@ShowPaid bit,
@ShowApproved bit,
@ClaimIDs NVARCHAR(MAX),
@Status NVARCHAR(MAX)
)
AS
----------------------------------------------------------
--Created By : Bhavesh Dabhi
--Created Date : 2021-04-16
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

Declare @ClaimList Table
(
ClaimID bigint,
[ROW_COUNT] int,
ClaimDate datetime,
MemNo varchar(5000),
PracticeCode varchar(5000),
ClaimRef varchar(5000),
ClaimAmount float,
PayAmount float,
PaymentDate datetime,
Status varchar(5000),
StatusColor varchar(5000),
PaymentTo varchar(100)
)

insert into @ClaimList
Select
cm.ClaimID,
0,
cm.ClaimDate,
ISNULL(m.MemberNo,'') + ' - ' + ec.FirstName + ' ' + ec.Surname as MemNo,
p.PractitionerCode +  ' - ' + p.PracticeName as PracticeCode,
cm.Reference as ClaimRef,
ISNULL(cm.ClaimAmount,0) as ClaimAmount,
ISNULL(cp.PaymentAmount,0) as PayAmount,
cp.PaymentDate,
cm.Status,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = (CASE cm.Status WHEN 'Open' THEN 1 WHEN 'Claim Processed' THEN 2 WHEN 'Declined' THEN 3 WHEN 'Process Payment' THEN 4 WHEN 'Completed' THEN 5 ELSE 0 END) AND isListStatus=1),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = (CASE cm.Status WHEN 'Open' THEN 1 WHEN 'Claim Processed' THEN 2 WHEN 'Declined' THEN 3 WHEN 'Process Payment' THEN 4 WHEN 'Completed' THEN 5 ELSE 0 END) AND isListStatus=1),'#000000')) as StatusColor,
			cp.PaymentTo
From SBF_CLAIM_MASTER cm
Left Join Member m on cm.MemberID = m.MemberID
Left Join EntityContact ec on m.EntityContactID = ec.EntityContactID
Left Join Entity e on ec.EntityID = e.EntityID
Left Join Practitioner p on cm.PractitionerID = p.PractitionerID
LEFT JOIN SBF_CLAIM_PAYMENT cp on cm.ClaimID = cp.ClaimID
Where (@BasicData IS NULL OR cm.Reference LIKE '%'+@BasicData+'%' OR CAST(cm.ClaimID as varchar) LIKE '%'+@BasicData+'%')
AND (@MemberData IS NULL OR m.MemberNo LIKE '%'+@MemberData+'%' OR ec.FirstName LIKE '%'+@MemberData+'%' OR ec.Surname LIKE '%'+@MemberData+'%')
AND (@PractitionerCode IS NULL OR p.PractitionerCode LIKE '%'+@PractitionerCode+'%' OR p.PracticeName LIKE '%'+@PractitionerCode+'%')
AND (@EmployerCode IS NULL OR e.Company LIKE '%'+@EmployerCode+'%')
AND (@StartDate IS NULL OR CAST(cm.ClaimDate as date) >= CAST(@StartDate as date))
AND (@EndDate IS NULL OR CAST(cm.ClaimDate as date) <= CAST(@EndDate as date))
AND (@PaymentStartDate IS NULL OR CAST(cp.PaymentDate as date) >= CAST(@PaymentStartDate as date))
AND (@PaymentEndDate IS NULL OR CAST(cp.PaymentDate as date) <= CAST(@PaymentEndDate as date))
AND (@ShowPaid = 0 OR (@ShowPaid = 1 AND cm.Status = 'Paid'))
AND (@ShowApproved = 0 OR (@ShowApproved = 1 AND cm.Status = 'Approved'))
AND (@ClaimIDs is null OR CharIndex(',' + convert(varchar,cm.ClaimID) +',' ,  ',' + @ClaimIDs + ',') > 0)
AND (@Status is null OR CharIndex(',' + cm.Status +',' ,  ',' + @Status + ',') > 0)

set @Count = (select COUNT(ClaimID) from @ClaimList)

update @ClaimList
set [ROW_COUNT] = @Count


select * from @ClaimList B
ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.ClaimID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.ClaimID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.ClaimID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.ClaimID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.ClaimDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.ClaimDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.MemNo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.MemNo END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.PracticeCode END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.PracticeCode END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.ClaimRef END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.ClaimRef END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.ClaimAmount END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.ClaimAmount END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.PayAmount END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.PayAmount END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.Status END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.Status END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.PaymentDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.PaymentDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.PaymentTo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.PaymentTo END desc
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY


Declare @StatusDetails Table
(
StatusID int,
Name varchar(5000),
Count int,
Value decimal(18,2)
)

insert into @StatusDetails
values(1,'Open',(select COUNT(*) from @ClaimList where Status = 'Open'),(select SUM(ISNULL(ClaimAmount,0)) from @ClaimList where Status = 'Open')),
(2,'Claim Processed',(select COUNT(*) from @ClaimList where Status = 'Claim Processed'),(select SUM(ISNULL(ClaimAmount,0)) from @ClaimList where Status = 'Claim Processed')),
(3,'Declined',(select COUNT(*) from @ClaimList where Status = 'Declined'),(select SUM(ISNULL(ClaimAmount,0)) from @ClaimList where Status = 'Declined')),
(4,'Process Payment',(select COUNT(*) from @ClaimList where Status = 'Process Payment'),(select SUM(ISNULL(ClaimAmount,0)) from @ClaimList where Status = 'Process Payment')),
(5,'Completed',(select COUNT(*) from @ClaimList where Status = 'Completed'),(select SUM(ISNULL(ClaimAmount,0)) from @ClaimList where Status = 'Completed'))


Declare @StatusViewColumn Table
(
StatusID int,
Color nvarchar(max),
Position int
)

insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where UserID=@UserID and ClassType='SBFClaimStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='SBFClaimStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0
END

select SL.StatusID,
UPPER(SL.Status) as Status,ISNULL(SL.Count, 0) as Count,SL.Value,
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from 
(select StatusID,Count, Name as Status,Value from @StatusDetails) SL
JOIN @StatusViewColumn SVC
ON SL.StatusID = SVC.StatusID
order by SVC.Position

END
GO