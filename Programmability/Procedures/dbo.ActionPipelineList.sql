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
@UserID int,
 
@AddedByList as Nvarchar(max),  
@OutComeList as Nvarchar(max),  
@TypeList as Nvarchar(max),  
@Comments as Nvarchar(max),  
@DateFrom as datetime,  
@DateTo as datetime,  
@DateAddedFrom as datetime,  
@DateAddedTo as datetime,  
@RoleID AS INT,  
@ShowCompleted as BIT = 0,  
@Departments as Nvarchar(max),  
@Subject as Nvarchar(max) = null  ,
@CompaniesContact  as Nvarchar(max)
)
AS
/***************************************************************************
Created by        :     Bhavesh	Dabhi
Created date      :		10/02/2021
Last modified by  :     Hemendra Vanpariya
Last modified     :     
Comments		  :		Added New Filters like AddedByList,OutComeList,TypeList,Comments,DateFrom,DateTo,DateAddedFrom , DateAddedTo,ShowCompleted,CompaniesContact 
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
AND (@CompaniesContact IS NULL OR A.Contact like '%' + @CompaniesContact + '%' OR A.Company like '%' + @CompaniesContact + '%') 

AND (@AddedByList IS NULL OR CHARINDEX(','+convert(varchar,A.AddedByID)+',' , ',' +@AddedByList + ',')>0)  
AND (@Departments IS NULL OR CHARINDEX(','+convert(varchar,A.DepartmentID)+',' , ',' +@Departments + ',')>0)  
AND (@ShowCompleted is null OR ((@ShowCompleted = 1 AND ((A.isComplete = 1 AND ISNULL(A.ActivityOutcome,'') LIKE '%complete%')))    
OR (@ShowCompleted = 0 AND @OutComeList IS NULL AND ISNULL(A.isComplete,0) = 0 AND ISNULL(A.ActivityOutcome,'') NOT LIKE '%complete%')   
OR (@OutComeList is not null AND CharIndex(',' + convert(varchar,A.ActivityOutcomeID) +',' ,  ',' + @OutComeList + ',') > 0)))   
AND (@TypeList IS NULL or CHARINDEX(','+ convert(varchar,A.ActivityTypeID)+',',','+@TypeList+',')>0)  
AND (@Comments IS NULL OR A.Comments like '%' + @Comments + '%' OR Cast(A.ActivityID as varchar(50)) like '%' + @Comments + '%')  
AND (@Subject IS NULL OR A.Subject like '%' + @Subject + '%')  
AND (@DateFrom IS NULL OR CAST(A.ReminderDate as DATE) >= CAST(@DateFrom as DATE))  
AND (@DateTo IS NULL OR CAST(A.ReminderDate as DATE) <= CAST(@DateTo as DATE))  
AND (@DateAddedFrom IS NULL OR CAST(A.DateAdded as DATE) >= CAST(@DateAddedFrom as DATE))  
AND (@DateAddedTo IS NULL OR CAST(A.DateAdded as DATE) <= CAST(@DateAddedTo as DATE))  
 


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