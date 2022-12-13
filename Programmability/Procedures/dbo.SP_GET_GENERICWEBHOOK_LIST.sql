SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_GENERICWEBHOOK_LIST]
(@Start AS BIGINT,
@Length AS BIGINT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@ModuleName varchar(500),
@Text as Nvarchar(max)
)
AS
BEGIN
--Created by : BHAVESH DABHI
--Created date : 2020/04/09	
--Modified by : 	
--Last modified : 
--Comments    : 

if @Length = -1 Set @Length = 9223372036854775807 

declare @ModuleID int
set @ModuleID = (select UserModuleId from UserModule where ModuleName = @ModuleName)

Declare @Count int=0

Declare @WebHookList Table
(
WebHookID int,
[RowCount] int,
IntegrationDescription varchar(5000),
IsEnabled bit,
StatusID int,
StatusName varchar(5000),
APIEndPoint varchar(5000)
)

INSERT INTO @WebHookList
SElect DISTINCT
g.WebHookID,
0,
g.IntegrationDescription,
g.IsEnabled,
g.StatusID,
l.Value as StatusName,
g.APIEndPoint
From GenericWebHook g
left join (
select LookupID,Value from Lookup where Class = 'LeadStatus' AND @ModuleName = 'MiLeads'
UNION ALL
select LookupID,Value from Lookup where Class = 'DealStatus' AND @ModuleName = 'MiDeals'
)l on g.StatusID = l.LookupID
where g.UserModuleID = @ModuleID
AND (@Text IS NULL OR g.IntegrationDescription LIKE '%'+@Text+'%' OR g.APIEndPoint LIKE '%'+@Text+'%' OR l.Value LIKE '%'+@Text+'%')

set @Count = (select COUNT(WebHookID) from @WebHookList)

update @WebHookList
set [RowCount] = @Count

select * from @WebHookList q
order by
CASE WHEN @SortBy = 0 AND @SortOrder is null
THEN WebHookID END DESC,
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'
THEN IntegrationDescription END ASC,
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'
THEN IntegrationDescription END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'
THEN IsEnabled END ASC,
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'
THEN IsEnabled END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'
THEN StatusName END ASC,
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'
THEN StatusName END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'asc'
THEN APIEndPoint END ASC,
  CASE WHEN @SortBy = 4 AND @SortOrder = 'desc'
THEN APIEndPoint END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

END
GO