SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[ActionPipelineList]
(
@start BIGINT = null,
@end BIGINT = null,
@Order Int = null,
@Column varchar(max) = null,
@ClientName varchar(max) = null,
@SalesConsID varchar(max) = null,
@Section varchar(max) = null,
@Status int  = null,
@Division int  = null,
@IsAdmin bit,
@UserID int
)
AS
/***************************************************************************
Created by        :     Bhavesh	Dabhi
Created date      :		10/02/2021
Last modified by  :     
Last modified     :     
Comments		  :		
***************************************************************************/
SET ARITHABORT ON

BEGIN

DECLARE @UserModuleID int
SET @UserModuleID = (select TOP 1 UserModuleId from UserModule where ModuleName = 'Action')

SELECT outtbl.* into #tmptbl
FROM (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @Order = 0 THEN ISNULL(X.StatusDate,X.ActionId) END desc,
CASE WHEN @Order = 1 AND @Column = 'Company' THEN RTRIM(LTRIM(X.Company)) END,
CASE WHEN @Order = 2 AND @Column = 'Company' THEN RTRIM(LTRIM(X.Company)) END desc,
CASE WHEN @Order = 1 AND @Column = 'Contact' THEN X.Contact END,
CASE WHEN @Order = 2 AND @Column = 'Contact' THEN X.Contact END desc,
CASE WHEN @Order = 1 AND @Column = 'Type' THEN X.Type END,
CASE WHEN @Order = 2 AND @Column = 'Type' THEN X.Type END desc,
CASE WHEN @Order = 1 AND @Column = 'ActionType' THEN X.ActionType END,
CASE WHEN @Order = 2 AND @Column = 'ActionType' THEN X.ActionType END desc,
CASE WHEN @Order = 1 AND @Column = 'AssignedTo' THEN X.AssignedTo END,
CASE WHEN @Order = 2 AND @Column = 'AssignedTo' THEN X.AssignedTo END desc,
CASE WHEN @Order = 1 AND @Column = 'AddedBy' THEN X.AddedBy END,
CASE WHEN @Order = 2 AND @Column = 'AddedBy' THEN X.AddedBy END desc,
CASE WHEN @Order = 1 AND @Column = 'ReminderDate' THEN X.ReminderDate END,
CASE WHEN @Order = 2 AND @Column = 'ReminderDate' THEN X.ReminderDate END desc,
CASE WHEN @Order = 1 AND @Column = 'Comments' THEN X.Comments END,
CASE WHEN @Order = 2 AND @Column = 'Comments' THEN X.Comments END desc,
CASE WHEN @Order = 1 AND @Column = 'DateCreated' THEN X.DateAdded END,
CASE WHEN @Order = 2 AND @Column = 'DateCreated' THEN X.DateAdded END desc,
CASE WHEN @Order = 1 AND @Column = 'ActionID' THEN X.ActionId END,
CASE WHEN @Order = 2 AND @Column = 'ActionID' THEN X.ActionId END desc,
CASE WHEN @Order = 1 AND @Column = 'Priority' THEN X.PriorityName END,
CASE WHEN @Order = 2 AND @Column = 'Priority' THEN X.PriorityName END desc
) AS [Key],*
FROM
(
SELECT
A.ActivityID as ActionId,
A.Company,
A.EntityID,
A.EntityContactID as EntityContactId,
A.Contact,
A.Type,
A.AssignedTo,
A.AssignedToImages,
A.AddedBy,
A.ReminderDate,
A.Comments,
A.DateAdded,
A.CompanyEmail,
A.LastModifiedDate,
A.ActivityType as ActionType,
A.ActivityTypeID,
A.PriorityName,
A.DivisionID as DivID,
(select TOP 1 DateChanged from ActivityOutcomeLog where ActivityID = A.ActivityID order by DateChanged desc) as StatusDate,
dbo.ActionHasActivity(A.ActivityID,@UserId,@IsAdmin) as ActionHasActivity
FROM V_ACTION_LIST AS A
WHERE
(ISNULL(@IsAdmin, 0) = 1 OR (A.DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)))
AND (@ClientName IS NULL OR A.Company like '%' + @ClientName + '%' OR A.AddedBy like '%' + @ClientName + '%' OR A.AssignedTo like '%' + @ClientName + '%' OR A.ActivityType like '%' + @ClientName + '%' OR CAST(A.ActivityID as varchar(10)) like '%' + @ClientName + '%')
AND (@Section IS NULL OR CharIndex(',' + convert(varchar,A.ActionSectionID) +',' ,  ',' + @Section + ',') > 0)
AND (@Division IS NULL OR A.DivisionID = @Division) 
AND (@Status IS NULL OR A.ActivityOutcomeID = @Status) 
AND (@SalesConsID IS NULL OR A.ActivityID IN (select ActivityID from ActivityAssignee where CharIndex(',' + convert(varchar, AssigneeID) +',' ,  ',' + @SalesConsID + ',') > 0))
)X
) outtbl


SELECT *,
(CASE WHEN (select COUNT(*) from ToDoList where ISNULL(isComplete,0) != 1 AND UserModuleID = @UserModuleID AND UserID = @UserID AND RecordID = C.ActionId) > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsToDoAdded
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@end + @Start) OR @end = -1)

If (OBJECT_ID('tempdb..#tmptbl') Is Not Null)
Begin
Drop Table #tmptbl
End


END

SET ARITHABORT OFF
GO