SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_SITE_LIST](
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@RoleID AS INT,
@UserID AS INT,
@Company as varchar(max),
@Site as varchar(max),
@Lines as varchar(max),
@Statuses as varchar(max)
)
AS 
Begin
--Created by : MUBIN SAIYED
--Created date : 2020/08/27
--Modified by : 
--Last modified :
--Comments    : 
Declare @Count int=0
 
select @Count=COUNT(sd.SiteID) from SiteDetails sd
left join Entity e on sd.EntityID=e.EntityID
left join EntityContact ec on sd.EntityContactID=ec.EntityContactID
left join (select LookupID,Value from Lookup where Class='SiteStatus') ss on sd.StatusID=ss.LookupID
where (@Company IS NULL OR (ISNULL(e.Company+' ','')) like '%'+ @Company + '%') 
and (isnull(@Site,'') = '' OR (ISNULL(sd.SiteName+' ','')) like '%'+ @Site + '%')
and ( isnull(@Lines,'') = '' or @Lines = '' OR sd.SiteID in (select SiteID from SiteLine where CharIndex(',' + convert(varchar,LineID ) +',' ,  ',' + @Lines + ',') > 0))
and (isnull(@Statuses,'') = '' or  CharIndex(',' + convert(varchar,sd.StatusID ) +',' ,  ',' + @Statuses + ',') > 0)
 
select @Count AS 'RowCount',sd.SiteID,e.Company,ec.FirstName+' '+ec.Surname Contact,sd.SiteName,sd.LastDateRecorded,ss.Value Status,sd.StatusID,
ec.Email,ec.Cell as CellNo,e.ClientLogoPath,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = sd.StatusID AND isListStatus = 1 AND ClassType = 'SiteStatus'),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = sd.StatusID AND isListStatus = 1 AND ClassType = 'SiteStatus'),'#000000')) as StatusColor
from SiteDetails sd
left join Entity e on sd.EntityID=e.EntityID
left join EntityContact ec on sd.EntityContactID=ec.EntityContactID
left join (select LookupID,Value from Lookup where Class='SiteStatus') ss on sd.StatusID=ss.LookupID
where (@Company IS NULL OR (ISNULL(e.Company+' ','')) like '%'+ @Company + '%') 
and (isnull(@Site,'') = '' OR (ISNULL(sd.SiteName+' ','')) like '%'+ @Site + '%')
and ( isnull(@Lines,'') = '' or @Lines = '' OR sd.SiteID in (select SiteID from SiteLine where CharIndex(',' + convert(varchar,LineID ) +',' ,  ',' + @Lines + ',') > 0))
and (isnull(@Statuses,'') = '' or  CharIndex(',' + convert(varchar,sd.StatusID ) +',' ,  ',' + @Statuses + ',') > 0)
order by
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN e.Company END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN e.Company END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN ec.FirstName+' '+ec.Surname END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN ec.FirstName+' '+ec.Surname END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN sd.SiteName END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN sd.SiteName END DESC,
	   CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
            THEN sd.LastDateRecorded END ASC,
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
            THEN sd.LastDateRecorded END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
            THEN ss.Value END ASC,
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
            THEN ss.Value END DESC,
		CASE WHEN @SortBy = 0 
            THEN sd.LastDateRecorded END DESC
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
where UserID=@UserID and ClassType='SiteStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0
 
Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='SiteStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0
END
 
select SL.StatusID,
CONVERT(decimal(18,2),ISNULL(StatusCounts.Count,0)) as Value,
SL.Status as Status,ISNULL(StatusCounts.Count, 0) as Count,
ISNULL(SVC.Color,'#333333') AS Color,ISNULL(SVC.Position, 0) as Position from
(select LookupID as  StatusID,Value as Status from lookup where Class='SiteStatus') SL
JOIN @StatusViewColumn SVC
ON SL.StatusID = SVC.StatusID
lEFT JOIN (
-- Get counts for each status applying all filters except @Statuses
Select sd.StatusID, 
Count(sd.SiteID) as Count
from SiteDetails sd
left join Entity e on sd.EntityID=e.EntityID
left join EntityContact ec on sd.EntityContactID=ec.EntityContactID
where (@Company IS NULL OR (ISNULL(e.Company+' ','')) like '%'+ @Company + '%') 
and (isnull(@Site,'') = '' OR (ISNULL(sd.SiteName+' ','')) like '%'+ @Site + '%')
and ( isnull(@Lines,'') = '' or @Lines = '' OR sd.SiteID in (select SiteID from SiteLine where CharIndex(',' + convert(varchar,LineID ) +',' ,  ',' + @Lines + ',') > 0))
-- Intentionally NOT filtering by @Statuses to show all status counts
Group by sd.StatusID
) StatusCounts
ON SL.StatusID=StatusCounts.StatusID
order by SVC.Position
END
GO