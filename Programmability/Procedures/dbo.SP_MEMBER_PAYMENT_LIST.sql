SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_MEMBER_PAYMENT_LIST]
(
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@MemberID int,
@UserID as int,
@RoleID as int
)
AS
----------------------------------------------------------
--Created By : Mubin Saiyed
--Created Date : 2021-05-10
--Modified By : 
--Modified Date : 
--Comments : 
----------------------------------------------------------

BEGIN

if @Start IS NULL Set @Start = 0

if @Length = 0 Set @Length = 2147483647

if @SortDir IS NULL Set @SortDir = 'desc'

if @SortColumn IS NULL Set @SortColumn = 0


SELECT outtbl.* into #tmptbl
FROM (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.ClaimPaymentID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.ClaimPaymentID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.ClaimPaymentID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.ClaimPaymentID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.ClaimRef END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.ClaimRef END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.ProcessDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.ProcessDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.PractitionerCode END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.PractitionerCode END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.PaymentAmount END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.PaymentAmount END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.MemberAmount END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.MemberAmount END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.PaymentTo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.PaymentTo END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.Status END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.Status END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.PaymentDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.PaymentDate END desc
--DateCreated
) AS [Key],*
FROM
(
select 
sbp.ClaimPaymentID,
sbt.Reference ClaimRef,
sbt.ProcessDate,
p.PractitionerCode,
sbp.PaymentAmount,
cast(0 as float) MemberAmount,
sbp.PaymentTo,
sbp.PaymentDate,
sbt.Status,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = (CASE sbt.Status WHEN 'Open' THEN 1 WHEN 'Claim Processed' THEN 2 WHEN 'Declined' THEN 3 WHEN 'Process Payment' THEN 4 WHEN 'Completed' THEN 5 ELSE 0 END) AND isListStatus=1),
            ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = (CASE sbt.Status WHEN 'Open' THEN 1 WHEN 'Claim Processed' THEN 2 WHEN 'Declined' THEN 3 WHEN 'Process Payment' THEN 4 WHEN 'Completed' THEN 5 ELSE 0 END) AND isListStatus=1),'#000000')) as StatusColor
from SBF_CLAIM_PAYMENT sbp
join SBF_CLAIM_MASTER sbt on sbp.ClaimID=sbt.ClaimID
left join Practitioner p on sbp.PractitionerID=p.PractitionerID
Where sbp.MemberID = @MemberID
) B
) outtbl

SELECT C.*
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)

Drop Table #tmptbl
END
GO