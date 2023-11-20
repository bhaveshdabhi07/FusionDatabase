SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_STATBATCH_LIST]  
(  
 @Start AS INT,  
 @Length AS INT,  
 @SortBy as int ,  
 @RoleID AS INT,  
 @UserID AS INT, 
 @SortOrder as Nvarchar(max),  
 @ReportCategoryIDs nvarchar(max),  
 @BatchTypeIDs nvarchar(max),  
 @FromDate datetime,  
 @ToDate datetime,  
 @Month datetime,  
 @StatBatchStatusIDs nvarchar(max),  
 @AccStatBatchIDs nvarchar(max)  
)  
as  

   
/***************************************************************************      
Initially Created by        :     Unknown      
Initially Created date      :     -------      
      
Last modified by   :     Hashir       
Last modified    :     08/11/2023
Comments     : Show the stat report as per assigned assigned report category
***************************************************************************/   

BEGIN  
Declare @Count int=0  
  
Declare @StatBatchList Table  
(  
 AccStatBatchID int,  
 ReportCategoryID int,  
 ReportCategoryName nvarchar(max),  
 Month datetime,  
 StatBatchType nvarchar(max),  
 StatBatchStatusID int,  
 StatBatchStatusName nvarchar(max),  
 TotalValue decimal(18,2),  
 CreateDate datetime,  
 DivisionID int,  
 DivisionName nvarchar(max)  
)  
  
  Declare @ReportCategoryTable Table      
(      
  ReportCategoryID int      
)      
   
Insert into @ReportCategoryTable
select ReportCategoryID from UserReportCategories where UserID=@UserID  


Insert into @StatBatchList(AccStatBatchID,ReportCategoryID,ReportCategoryName,Month,StatBatchType,StatBatchStatusID,  
StatBatchStatusName,TotalValue,CreateDate,DivisionID,DivisionName)  
select ab.AccStatBatchID,ab.ReportCategoryID,rcat.Value,ab.Month,ab.StatBatchType,ab.StatBatchStatusID,  
abst.Value,SUM(ISNULL(astat.Value,0)),ab.CreatedDate,ab.DivisionID,dv.Value DivisionName from AccStatBatch ab  
left join Lookup rcat on ab.ReportCategoryID=rcat.LookupID  
left join Lookup abst on ab.StatBatchStatusID=abst.LookupID  
left join Lookup dv on ab.DivisionID=dv.LookupID  
left join AccStats astat on ab.AccStatBatchID=astat.AccStatBatchID  
where 
  ( (select COUNT(*) from @ReportCategoryTable) = 0 OR ab.ReportCategoryID IN (select ReportCategoryID from @ReportCategoryTable))      
and
(@ReportCategoryIDs is null or   
@ReportCategoryIDs = '' OR CharIndex(',' + convert(varchar,ab.ReportCategoryID ) +',' ,  ',' + @ReportCategoryIDs + ',') > 0) and  
(@StatBatchStatusIDs is null or   
@StatBatchStatusIDs = '' OR CharIndex(',' + convert(varchar,ab.StatBatchStatusID ) +',' ,  ',' + @StatBatchStatusIDs + ',') > 0) and  
(@AccStatBatchIDs is null or @AccStatBatchIDs = '' OR CharIndex(',' + convert(varchar,ab.AccStatBatchID ) +',' ,  ',' + @AccStatBatchIDs + ',') > 0) and  
(@BatchTypeIDs is null or @BatchTypeIDs = '' OR CharIndex(',' + ab.StatBatchType +',' ,  ',' + @BatchTypeIDs + ',') > 0) AND  
(@Month IS NULL OR CAST(ab.Month as date) = CAST(@Month as date))  
Group By ab.AccStatBatchID,ab.ReportCategoryID,rcat.Value,ab.Month,ab.StatBatchType,ab.StatBatchStatusID,  
abst.Value,ab.CreatedDate,ab.DivisionID,dv.Value  
  
select @Count=COUNT(ab.AccStatBatchID) from @StatBatchList ab  
  
select @Count AS 'RowCount',ab.AccStatBatchID,ab.ReportCategoryID,ab.ReportCategoryName,ab.Month,ab.StatBatchType  
,ab.StatBatchStatusID,ab.StatBatchStatusName,ab.TotalValue,ab.DivisionID,ab.DivisionName from @StatBatchList ab  
order by   
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'  
            THEN ab.ReportCategoryName END ASC,  
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'  
            THEN ab.ReportCategoryName END DESC,  
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'  
            THEN ab.Month END ASC,  
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'  
            THEN ab.Month END DESC,  
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'  
            THEN ab.StatBatchType END ASC,  
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'  
            THEN ab.StatBatchType END DESC,  
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'  
            THEN ab.StatBatchStatusName END ASC,  
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'  
            THEN ab.StatBatchStatusName END DESC,  
   CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'  
            THEN ab.TotalValue END ASC,  
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'  
            THEN ab.TotalValue END DESC,  
 CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'  
            THEN ab.DivisionName END ASC,  
      CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'  
            THEN ab.DivisionName END DESC,  
   CASE WHEN @SortBy = 0    
            THEN ab.CreateDate  END Desc  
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
where UserID=@UserID and ClassType='StatBatchStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0  
  
Declare @UserCount int=0  
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)  
if @UserCount = 0  
BEGIN  
insert into @StatusViewColumn  
select StatusID,StatusColor,Position from StatusViewColumn  
where RoleID=@RoleID and ClassType='StatBatchStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0  
END  
  
select SL.StatusID,  
(Case WHEN SL.StatusID=0 THEN CONVERT(decimal(18,2),SL.Value) ELSE CONVERT(decimal(18,2),ISNULL(SLCOUNT.Value,0)) END) as Value,  
SL.Status as Status,ISNULL(SLCOUNT.Count, 0) as Count,  
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from  
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='StatBatchStatus'  
) SL  
JOIN @StatusViewColumn SVC  
ON SL.StatusID = SVC.StatusID  
lEFT JOIN (  
Select Count(ab.StatBatchStatusID) as Count,  
0 as Value  
,ab.StatBatchStatusName as Status   
from @StatBatchList ab  
Group by ab.StatBatchStatusName   
) SLCOUNT  
ON SL.Status=SLCOUNT.Status  
order by SVC.Position  
  
END
GO