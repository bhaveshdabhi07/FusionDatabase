SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_PROJECT_DATE_LIST](
@Start BIGINT = null,
@Length BIGINT = null,
@SortColumn AS INT = null,
@SortDir AS NVARCHAR(10) = null,
@ProjectID int = null,
@ProjectDateIDs nvarchar(max) = null,
@HideCompleted bit = 0
)
AS 
--Created by : BHAVESH DABHI
--Created date : 2023/08/17
--Modified by : Hemendra
--Last modified : 2026/02/06
--Comments    : Added DateType Column
BEGIN
if @Length = -1 Set @Length = 2147483647

if @Start IS NULL Set @Start = 0

if @Length IS NULL Set @Length = 2147483647 - @Start

if @SortDir IS NULL Set @SortDir = 'desc'

if @SortColumn IS NULL Set @SortColumn = 0

Declare @ActionGroupIDs Table
(
  ActionGroupID int
)

select outtbl.* into #tmptbl
from (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.ProjectDateID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.ProjectDateID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.Description END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.Description END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.DateFrom END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.DateFrom END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.DateTo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.DateTo END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.Notes END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.Notes END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.AddedBy END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.AddedBy END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.Duration END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.Duration END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.AssignedToImages END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.AssignedToImages END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.Effort END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.Effort END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.Priority END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.Priority END desc
--DateCreated
) AS [Key], *
FROM
(SELECT
p.ProjectDateID,
u.FirstName + ' ' + u.Surname as AddedBy,
s.StaffPicture as AddedByPicture,
p.DateFrom,
p.DateTo,
p.Description,
p.Notes,
l.Value as [Priority],
p.Effort,
p.IsCompleted,
AssignedToImages = STUFF((
    SELECT ', ' + CONVERT(varchar(50),act.AssigneeID) + '|' + s.Firstname +' '+ s.Surname + '~'+ ISNULL(s.StaffPicture,'') FROM Project_DateAssignee act 
left join Staff s on act.AssigneeID = s.StaffID
    WHERE act.ProjectDateID = p.ProjectDateID
    FOR XML PATH(''), TYPE).value('.[1]', 'nvarchar(max)'), 1, 2, ''),
AssignedToName = STUFF((
    SELECT ', ' + s.Firstname +' '+ s.Surname FROM Project_DateAssignee act 
left join Staff s on act.AssigneeID = s.StaffID
    WHERE act.ProjectDateID = p.ProjectDateID
    FOR XML PATH(''), TYPE).value('.[1]', 'nvarchar(max)'), 1, 2, ''),
(CASE WHEN p.DateFrom IS NOT NULL AND p.DateTo IS NOT NULL THEN Convert(varchar(50),DATEDIFF(day, p.DateFrom, p.DateTo) + 1) ELSE '' END) as Duration,
ldt.Value as DateType
FROM Project_Dates AS p
join Users u on p.AddedBy = u.UserID
join Staff s on u.StaffID = s.StaffID
left join Lookup l on p.PriorityID = l.LookupID
left join Lookup ldt on p.DateTypeID = ldt.LookupID
where p.ProjectID = @ProjectID
AND (@ProjectDateIDs IS NULL OR CharIndex(',' + convert(varchar,p.ProjectDateID ) +',' ,  ',' + @ProjectDateIDs + ',') > 0)
AND (@HideCompleted = 0 OR (@HideCompleted = 1 AND ISNULL(p.IsCompleted,0) = 0))
) B
) outtbl

SELECT C.*
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)

END
GO