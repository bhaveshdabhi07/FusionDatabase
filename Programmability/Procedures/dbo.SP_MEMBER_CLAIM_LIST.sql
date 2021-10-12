SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_MEMBER_CLAIM_LIST]
(
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@MemberID int,
@UserID int,
@RoleID int,
@StartDate datetime = null,
@EndDate datetime = null,
@IsUnpaid bit = 0
)
AS
----------------------------------------------------------
--Created By : Bhavesh Dabhi
--Created Date : 2021-05-06
--Modified By : Bhavesh Dabhi
--Modified Date : 2021-06-15
--Comments : Added filter for start date and enddate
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
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.ClaimID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.ClaimID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.ClaimID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.ClaimID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.ClaimDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.ClaimDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.ProcessDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.ProcessDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.MemNo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.MemNo END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.PracticeCode END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.PracticeCode END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.ClaimRef END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.ClaimRef END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.ClaimAmount END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.ClaimAmount END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.PayAmount END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.PayAmount END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.Status END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.Status END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.PayDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.PayDate END desc
--DateCreated
) AS [Key],*
FROM
(
Select
cm.ClaimID,
cm.ClaimDate,
cm.ProcessDate,
ISNULL(m.MemberNo,'') as MemNo,
p.PractitionerCode as PracticeCode,
p.PracticeName as PracticeName,
cm.Reference as ClaimRef,
ISNULL(cm.ClaimAmount,0) as ClaimAmount,
ISNULL(sbp.PaymentAmount,0) as PayAmount,
(CASE WHEN ISNULL(cm.ClaimAmount,0) - ISNULL(sbp.PaymentAmount,0) > 0 THEN ISNULL(cm.ClaimAmount,0) - ISNULL(sbp.PaymentAmount,0) ELSE 0 END) MemberAmount,
sbp.PaymentTo,
cm.Status,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = (CASE cm.Status WHEN 'Open' THEN 1 WHEN 'Claim Processed' THEN 2 WHEN 'Declined' THEN 3 WHEN 'Process Payment' THEN 4 WHEN 'Completed' THEN 5 ELSE 0 END) AND isListStatus=1),
            ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = (CASE cm.Status WHEN 'Open' THEN 1 WHEN 'Claim Processed' THEN 2 WHEN 'Declined' THEN 3 WHEN 'Process Payment' THEN 4 WHEN 'Completed' THEN 5 ELSE 0 END) AND isListStatus=1),'#000000')) as StatusColor,
sbp.PaymentDate as PayDate
From SBF_CLAIM_MASTER cm
Left join SBF_CLAIM_PAYMENT sbp on cm.ClaimID=sbp.ClaimID
Left Join Member m on cm.MemberID = m.MemberID
Left Join EntityContact ec on m.EntityContactID = ec.EntityContactID
Left Join Practitioner p on cm.PractitionerID = p.PractitionerID
Where cm.MemberID = @MemberID
AND (@StartDate IS NULL OR CAST(cm.ClaimDate as date) >= @StartDate)
AND (@EndDate IS NULL OR CAST(cm.ClaimDate as date) <= @EndDate)
AND (@IsUnpaid = 0 OR (@IsUnpaid = 1 AND cm.Status = 'Claim Processed'))
) B
) outtbl

SELECT C.*
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)

Drop Table #tmptbl
END
GO