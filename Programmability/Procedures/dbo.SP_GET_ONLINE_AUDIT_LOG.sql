SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_ONLINE_AUDIT_LOG]
@Start int,
@Length int,
@ModuleName varchar(50),
@UserLevelID int,
@RecordID int,
@SearchText varchar(50) = null,
@FilterID int = null,
@FromDate datetime = null,
@ToDate datetime = null,
@TypeID int=null
AS
/***************************************************************************
Created by        :  Bhavesh Dabhi  
Created date      :  23/07/2024
Last modified by  :  Bhavesh Dabhi 
Last modified     :  16/04/2026
Comments		  :  Added comments in audit log
***************************************************************************/

if @Length = -1 Set @Length = 2147483647   

IF(@FromDate IS NOT NULL)
BEGIN
	set @FromDate = CONVERT(varchar,@FromDate,101) + ' 00:00:00'
END

IF(@ToDate IS NOT NULL)
BEGIN
	set @ToDate = CONVERT(varchar,@ToDate,101) + ' 23:59:59'
END

select 
oal.ID,
oal.UserID,
oal.UserModuleID,
oal.RecordID,
oal.OldValue,
oal.NewValue,
oal.DateModified,
oal.LabelID,
ISNULL(olsp.LableDescription,ols.LabelName) as LabelName,
ISNULL(u.FirstName,'') + ISNULL(' ' + u.Surname,'') as ModifiedBy,
s.StaffPicture as ModifiedByPicture,
oal.Comments
from OnlineAuditLog oal
join (select UserModuleId,ModuleName from UserModule where ISNULL(IsCRMApp,0) = 0) um on oal.UserModuleID = um.UserModuleId
join OnlineLabelSetup ols on oal.LabelID = ols.LabelID
left join OnlineLabelSetupPermission olsp on ols.LabelID = olsp.LabelID
left join Users u on oal.UserID = u.UserID
left join Staff s on u.StaffID = s.StaffID
where um.ModuleName = @ModuleName
AND olsp.UserLevelID = @UserLevelID AND ((@TypeID is not null and olsp.TypeID=@TypeID) or (@TypeID IS NULL AND olsp.TypeID is null))
AND oal.RecordID = @RecordID
AND (@SearchText IS NULL OR oal.OldValue LIKE '%'+@SearchText+'%' OR oal.NewValue LIKE '%'+@SearchText+'%'
 OR ols.LabelName LIKE '%'+@SearchText+'%' OR olsp.LableDescription LIKE '%'+@SearchText+'%')
AND ((@FromDate IS NULL AND @ToDate IS NULL) OR (oal.DateModified BETWEEN @FromDate AND @ToDate))
AND   (@FilterID IS NULL OR @FilterID = 0 OR oal.DateModified >= DATEADD(day, -@FilterID, GetDate()))  
ORDER BY oal.DateModified DESC  
OFFSET @Start ROWS FETCH NEXT @Length ROWS ONLY
GO