SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_MANAGE_LOOKUPS]    
(    
@Start AS INT,    
@Length AS INT,    
@SortColumn as int ,    
@SortDir as Nvarchar(max),    
@ModuleName varchar(500),    
@Class varchar(500),    
@Value varchar(500)    
)    
AS    
----------------------------------------------------------    
--Created By : Bhavesh Dabhi    
--Created Date : 2021-05-06    
--Modified By : Hemendra Vanpariya  
--Modified Date : 2025-06-10    
--Comments : Add join with SubLinkLookup   
----------------------------------------------------------    
    
BEGIN    
    
if @Start IS NULL Set @Start = 0    
    
if @Length = 0 Set @Length = 2147483647    
    
if @SortDir IS NULL Set @SortDir = 'desc'    
    
if @SortColumn IS NULL Set @SortColumn = 0    
    
Declare @ModuleID int    
IF(ISNULL(@ModuleName,'') != '')    
BEGIN  

IF(@ModuleName = 'Onboard')    
BEGIN    
set @ModuleName = 'Staff On Boarding'    
END  
IF(@ModuleName = 'Creditor')    
BEGIN    
set @ModuleName = 'MiCreditors'    
END  
IF(@ModuleName = 'Manufacturing')    
BEGIN    
set @ModuleName = 'MiManufacturing'    
END  
    
set @ModuleID = (select UserModuleId from UserModule where ModuleName = @ModuleName)    
END    
    
    
SELECT outtbl.* into #tmptbl    
FROM (    
SELECT    
COUNT (*) OVER () AS ROW_COUNT,    
ROW_NUMBER() OVER (ORDER BY    
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.Class END,    
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.Class END desc,    
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.Name END,    
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.Name END desc,    
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.Info END,    
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.Info END desc    
--DateCreated    
) AS [Key],*    
FROM    
(    
select distinct(l.LookupID) ,  
--ISNULL(ll.DisplayName,ISNULL(l.Class, ISNULL(lll.class,''))) as Class,    

  'Class' = 
  CASE 
     WHEN ll.DisplayName != '' and ll.DisplayName is not null THEN ll.DisplayName
     WHEN l.Class != '' and l.Class is not null THEN l.Class
     WHEN lll.class != '' and lll.class is not null THEN lll.class
	 WHEN sl.class != '' and sl.class is not null THEN sl.class
  END,

(case when sl.Class ='StockSubSubType' then 
	ISNULL(sl.Value,'')
else 
	ISNULL(l.Value, ISNULL(lll.Value, ISNULL(sl.Value,''))) 
end) as  Name, 
 

(case when sl.Class ='StockSubSubType' then 
	ISNULL(sl.SubLinkLookupID,0) 
else 
	ISNULL(ISNULL(l.LookupID, lll.LinkLookupID),sl.SubLinkLookupID)
end) as ID,  

ll.ModuleID,    
ISNULL(l.info,'') as Info,    
ISNULL(l.info2,0) as Info2,    
ISNULL(ll.IsLinkedLookup,0) as IsLinkedLookup,
ISNULL(ll.IsSubLinkLookup,0) as IsSubLinkLookup
from LinkedLookupModules ll    
left join Lookup l on ll.LookupClass = l.Class    
left join LinkLookup lll on ll.LookupClass = lll.class  
left join SubLinkLookup sl on ll.LookupClass = sl.Class
where ISNULL(l.Class,'') != 'ProjectStatus' and (l.LookupID IS NOT NULL OR lll.LinkLookupID IS NOT NULL OR sl.SubLinkLookupID IS NOT NULL)    
AND (@ModuleID IS NULL OR ll.ModuleID = @ModuleID)    
AND (@Class IS NULL OR ll.DisplayName LIKE '%'+@Class+'%' OR l.Class LIKE '%'+@Class+'%' OR lll.class LIKE '%'+@Class+'%' 
		OR sl.class LIKE '%'+@Class+'%')    
AND (@Value IS NULL OR l.Value LIKE '%'+@Value+'%' OR lll.Value LIKE '%'+@Value+'%' OR sl.Value LIKE '%'+@Value+'%')   
Union
select ll.ProjectStateID LookupID ,  
  'Class' ='ProjectStatus',
LL.ProjectState as Name,    
ll.ProjectStateID as ID,    
null ModuleID,    
'' as Info,    
0 as Info2,    
'false' as IsLinkedLookup,
'false' as IsSubLinkLookup
from ProjectState ll   
where 'ProjectStatus' LIKE '%'+@Class+'%'
) B    
) outtbl    
    
SELECT C.*    
FROM #tmptbl C    
WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)    
    
Drop Table #tmptbl    
END
GO