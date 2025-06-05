SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_LIABLITY_LIST](
@Start AS BIGINT,    
@Length AS BIGINT,    
@SortBy as int ,    
@SortOrder as Nvarchar(max),    
@RoleID AS INT,    
@UserID AS INT,
@CompanyName as Nvarchar(max), 
@Statuses as Nvarchar(max), 
@FromDate as Datetime,
@ToDate as Datetime,
@DocIDs as Nvarchar(max)
)    
AS     
--Created by : MUBIN SAIYED   
--Created date : 2022/07/29    
--Modified by :   
--Last modified :     
--Comments    :    
BEGIN    
     
if @Length = -1 Set @Length = 9223372036854775807      
Declare @Count int=0   

select lm.DocID,lm.DocNo,dv.Value DivisionName,ent.Company EntityName,
isnull(etct.FirstName,'')+' '+isnull(etct.Surname,'') EntityContactName,lm.Memo,
lm.OriginalStartDate,lm.OriginalEndDate,lm.OriginalCapitalBalance,ls.LookupID DocStatusID,lm.DocStatus
into #LiabilityMaster from LIABILITY_MASTER lm
left join Entity ent on lm.EntityID=ent.EntityID
left join EntityContact etct on lm.EntityContactID=etct.EntityContactID
left join Lookup dv on lm.DivisionID=dv.LookupID
left join Lookup ls on lm.DocStatus=ls.Value and ls.Class='LiabilityStatus'
where (isnull(@CompanyName,'')='' OR ent.Company like '%'+@CompanyName+'%') 
and (isnull(@Statuses,'')='' OR CharIndex(',' + convert(varchar,lm.DocStatus ) +',' ,  ',' + @Statuses + ',') > 0) 
and (@FromDate IS NULL OR CAST(lm.OriginalStartDate as date) >= CAST(@FromDate as date))
and (@ToDate IS NULL OR CAST(lm.OriginalEndDate as date) <= CAST(@ToDate as date))
and (isnull(@DocIDs,'')='' OR CharIndex(',' + convert(varchar,lm.DocID) +',' ,  ',' + @DocIDs + ',') > 0)
    
set @Count = (select COUNT(DocID) from #LiabilityMaster) 
    
select @Count [RowCount],* from #LiabilityMaster q    
order by    
CASE WHEN @SortBy = 0 AND @SortOrder is null    
THEN DocID END DESC,    
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'    
THEN DocNo END ASC,    
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'    
THEN DocNo END DESC,   
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'    
THEN DivisionName END ASC,    
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'    
THEN DivisionName END DESC,   
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'    
THEN EntityName END ASC,    
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'    
THEN EntityName END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'asc'    
THEN EntityContactName END ASC,    
  CASE WHEN @SortBy = 4 AND @SortOrder = 'desc'    
THEN EntityContactName END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'asc'    
THEN Memo END ASC,    
  CASE WHEN @SortBy = 5 AND @SortOrder = 'desc'    
THEN Memo END DESC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'asc'    
THEN OriginalStartDate END ASC,    
  CASE WHEN @SortBy = 6 AND @SortOrder = 'desc'    
THEN OriginalStartDate END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'asc'    
THEN OriginalEndDate END ASC,    
  CASE WHEN @SortBy = 7 AND @SortOrder = 'desc'    
THEN OriginalEndDate END DESC,
CASE WHEN @SortBy = 8 AND @SortOrder = 'asc'    
THEN OriginalCapitalBalance END ASC,    
  CASE WHEN @SortBy = 8 AND @SortOrder = 'desc'    
THEN OriginalCapitalBalance END DESC,
CASE WHEN @SortBy = 9 AND @SortOrder = 'asc'    
THEN DocStatus END ASC,    
  CASE WHEN @SortBy = 9 AND @SortOrder = 'desc'    
THEN DocStatus END DESC
OFFSET     @Start ROWS       -- skip 10 rows    
FETCH NEXT @Length ROWS ONLY    
    
select lm.DocID,lm.DocStatus,lm.OriginalCapitalBalance
into #LiabilityMaster_Unfiltered
from LIABILITY_MASTER lm
left join Entity ent on lm.EntityID=ent.EntityID
where (isnull(@CompanyName,'')='' OR ent.Company like '%'+@CompanyName+'%') 
and (@FromDate IS NULL OR CAST(lm.OriginalStartDate as date) >= CAST(@FromDate as date))
and (@ToDate IS NULL OR CAST(lm.OriginalEndDate as date) <= CAST(@ToDate as date))
and (isnull(@DocIDs,'')='' OR CharIndex(',' + convert(varchar,lm.DocID) +',' ,  ',' + @DocIDs + ',') > 0)
    
select l.Value Status,lCount.Count,0 TotalIncl,lCount.TotalExcl
into #StatusSummary
from lookup l    
lEFT JOIN (    
Select Count(lm.DocID) as Count,    
0 as TotalIncl,    
Sum(isnull(lm.OriginalCapitalBalance,0)) as TotalExcl,
lm.DocStatus as Status     
from #LiabilityMaster_Unfiltered lm    
Group by lm.DocStatus    
) lCount    
ON l.Value=lCount.Status    
where l.Class='LiabilityStatus'    
     
Declare @StatusViewColumn Table    
(    
StatusID int,    
Color nvarchar(max),    
Position int    
)    
    
insert into @StatusViewColumn    
select StatusID,StatusColor,Position from StatusViewColumn    
where UserID=@UserID and ClassType='LiabilityStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0    
    
Declare @UserCount int=0    
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)    
if @UserCount = 0    
BEGIN    
insert into @StatusViewColumn    
select StatusID,StatusColor,Position from StatusViewColumn    
where RoleID=@RoleID and ClassType='LiabilityStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0    
END    
    
select SL.StatusID,    
(Case WHEN SL.StatusID=0 THEN CONVERT(decimal(18,2),SL.Value) ELSE CONVERT(decimal(18,2),ISNULL(SLCOUNT.TotalExcl,0)) END) as Value,    
UPPER(SL.Status) as Status,ISNULL(SLCOUNT.Count, SL.Count) as Count,    
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from     
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='LiabilityStatus') SL    
JOIN @StatusViewColumn SVC    
ON SL.StatusID = SVC.StatusID    
lEFT JOIN #StatusSummary SLCOUNT    
ON SL.Status=SLCOUNT.Status    
order by SVC.Position    
END
GO