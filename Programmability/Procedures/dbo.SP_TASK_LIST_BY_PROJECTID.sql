SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_TASK_LIST_BY_PROJECTID](
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@RoleID AS INT,
@UserID AS INT,
@ProjectID as varchar(max)
)
AS 
Begin
--Created by : MUBIN SAIYED
--Created date : 2024/05/13
--Modified by : 
--Last modified :
--Comments    : 
Declare @Count int=0

select 
distinct
cla.ClientActivityListID,
md.ModuleName,
cla.GeneralDescription
into #TaskList
from ClientActivityList cla
left join ClientActivityListItem clitm
on clitm.ClientActivityListID=cla.ClientActivityListID
left join Modules md 
on clitm.ModuleID=md.ModuleID
where md.ProjectID=@ProjectID or cla.ProjectID=@ProjectID


select 
@Count=COUNT(ClientActivityListID) 
from #TaskList

select 
@Count AS 'RowCount',
ClientActivityListID,
ModuleName,
GeneralDescription
from #TaskList
order by
CASE WHEN @SortBy = 0 AND @SortOrder = 'ASC'
            THEN ModuleName END ASC,
      CASE WHEN @SortBy = 0 AND @SortOrder = 'DESC'
            THEN ModuleName END DESC,
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN GeneralDescription END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN GeneralDescription END DESC,
		CASE WHEN @SortBy = 0 
            THEN GeneralDescription END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
END
GO