SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_STAFF_STATUS_LOG]
(
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@StaffID int
)
AS
----------------------------------------------------------
--Created By : Bhavesh Dabhi
--Created Date : 2022-05-10
--Modified By : 
--Modified Date : 
--Comments : 
----------------------------------------------------------

BEGIN

if @Start IS NULL Set @Start = 0

if @Length = 0 Set @Length = 2147483647

if @SortDir IS NULL Set @SortDir = 'desc'

if @SortColumn IS NULL Set @SortColumn = 0

SELECT outtbl.* into #tmptbl
FROM (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.EffectiveDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.EffectiveDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.StaffMember END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.StaffMember END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.ChangeType END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.ChangeType END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.ChangedFrom END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.ChangedFrom END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.ChangedTo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.ChangedTo END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.DateChanged END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.DateChanged END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.EffectiveDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.EffectiveDate END desc
--DateCreated
) AS [Key],*
FROM
(
select 
sls.StaffPicture as ChangedByPicture,
slu.FirstName + ' ' + slu.Surname as ChangedBy,
slstf.StaffPicture as StaffPicture,
slstf.Firstname + ' ' + slstf.Surname as StaffMember,
slcf.Value as ChangedFrom,
slct.Value as ChangedTo,
sl.DateChanged,
sl.EffectiveDate,
'BusinessUnit' as ChangeType,
sl.ChangeReason
from Staff_Log sl
left join Users slu on sl.UserID = slu.UserID
left join Staff sls on slu.StaffID = sls.StaffID
left join Staff slstf on sl.StaffID = slstf.StaffID
left join Lookup slcf on sl.ChangedFromDeptID = slcf.LookupID
left join Lookup slct on sl.ChangedToDeptID = slct.LookupID
where sl.StaffID = @StaffID

UNION ALL

select 
sls.StaffPicture as ChangedByPicture,
slu.FirstName + ' ' + slu.Surname as ChangedBy,
slstf.StaffPicture as StaffPicture,
slstf.Firstname + ' ' + slstf.Surname as StaffMember,
slcf.Value as ChangedFrom,
slct.Value as ChangedTo,
sl.DateChanged,
sl.EffectiveDate,
'PositionType' as ChangeType,
sl.ChangeReason
from StaffPositionType_Log sl
left join Users slu on sl.UserID = slu.UserID
left join Staff sls on slu.StaffID = sls.StaffID
left join Staff slstf on sl.StaffID = slstf.StaffID
left join Lookup slcf on sl.ChangedFromPositionTypeID = slcf.LookupID
left join Lookup slct on sl.ChangedToPositionTypeID = slct.LookupID
where sl.StaffID = @StaffID

UNION ALL

select 
sls.StaffPicture as ChangedByPicture,
slu.FirstName + ' ' + slu.Surname as ChangedBy,
slstf.StaffPicture as StaffPicture,
slstf.Firstname + ' ' + slstf.Surname as StaffMember,
slcf.Value as ChangedFrom,
slct.Value as ChangedTo,
sl.DateChanged,
sl.EffectiveDate,
'PayPoint' as ChangeType,
sl.ChangeReason
from StaffPaypoint_Log sl
left join Users slu on sl.UserID = slu.UserID
left join Staff sls on slu.StaffID = sls.StaffID
left join Staff slstf on sl.StaffID = slstf.StaffID
left join Lookup slcf on sl.ChangedFromPaypointID = slcf.LookupID
left join Lookup slct on sl.ChangedToPaypointID = slct.LookupID
where sl.StaffID = @StaffID

UNION ALL

select 
sls.StaffPicture as ChangedByPicture,
slu.FirstName + ' ' + slu.Surname as ChangedBy,
slstf.StaffPicture as StaffPicture,
slstf.Firstname + ' ' + slstf.Surname as StaffMember,
slcf.Value as ChangedFrom,
slct.Value as ChangedTo,
sl.DateChanged,
sl.EffectiveDate,
'Division' as ChangeType,
sl.ChangeReason
from StaffDivision_Log sl
left join Users slu on sl.UserID = slu.UserID
left join Staff sls on slu.StaffID = sls.StaffID
left join Staff slstf on sl.StaffID = slstf.StaffID
left join Lookup slcf on sl.ChangedFromDivisionID = slcf.LookupID
left join Lookup slct on sl.ChangedToDivisionID = slct.LookupID
where sl.StaffID = @StaffID

UNION ALL

select 
sls.StaffPicture as ChangedByPicture,
slu.FirstName + ' ' + slu.Surname as ChangedBy,
slstf.StaffPicture as StaffPicture,
slstf.Firstname + ' ' + slstf.Surname as StaffMember,
slcf.Value as ChangedFrom,
slct.Value as ChangedTo,
sl.DateChanged,
sl.EffectiveDate,
'JobTitle' as ChangeType,
sl.ChangeReason
from StaffPosition_Log sl
left join Users slu on sl.UserID = slu.UserID
left join Staff sls on slu.StaffID = sls.StaffID
left join Staff slstf on sl.StaffID = slstf.StaffID
left join Lookup slcf on sl.ChangedFromPositionID = slcf.LookupID
left join Lookup slct on sl.ChangedToPositionID = slct.LookupID
where sl.StaffID = @StaffID

UNION ALL

select 
sls.StaffPicture as ChangedByPicture,
slu.FirstName + ' ' + slu.Surname as ChangedBy,
slstf.StaffPicture as StaffPicture,
slstf.Firstname + ' ' + slstf.Surname as StaffMember,
slcf.Value as ChangedFrom,
slct.Value as ChangedTo,
sl.DateChanged,
sl.EffectiveDate,
'StaffSilo' as ChangeType,
sl.ChangeReason
from StaffSilo_Log sl
left join Users slu on sl.UserID = slu.UserID
left join Staff sls on slu.StaffID = sls.StaffID
left join Staff slstf on sl.StaffID = slstf.StaffID
left join Lookup slcf on sl.ChangedFromStaffSiloID = slcf.LookupID
left join Lookup slct on sl.ChangedToStaffSiloID = slct.LookupID
where sl.StaffID = @StaffID

UNION ALL

select 
sls.StaffPicture as ChangedByPicture,
slu.FirstName + ' ' + slu.Surname as ChangedBy,
slstf.StaffPicture as StaffPicture,
slstf.Firstname + ' ' + slstf.Surname as StaffMember,
slcf.Value as ChangedFrom,
slct.Value as ChangedTo,
sl.DateChanged,
sl.EffectiveDate,
'ReportCategory' as ChangeType,
sl.ChangeReason
from StaffReportCategory_Log sl
left join Users slu on sl.UserID = slu.UserID
left join Staff sls on slu.StaffID = sls.StaffID
left join Staff slstf on sl.StaffID = slstf.StaffID
left join Lookup slcf on sl.ChangedFromReportCategoryID = slcf.LookupID
left join Lookup slct on sl.ChangedToReportCategoryID = slct.LookupID
where sl.StaffID = @StaffID

UNION ALL

select 
sls.StaffPicture as ChangedByPicture,
slu.FirstName + ' ' + slu.Surname as ChangedBy,
slstf.StaffPicture as StaffPicture,
slstf.Firstname + ' ' + slstf.Surname as StaffMember,
slcf.Value as ChangedFrom,
slct.Value as ChangedTo,
sl.DateChanged,
sl.EffectiveDate,
'OccupationalCategory' as ChangeType,
sl.ChangeReason
from StaffOccCat_Log sl
left join Users slu on sl.UserID = slu.UserID
left join Staff sls on slu.StaffID = sls.StaffID
left join Staff slstf on sl.StaffID = slstf.StaffID
left join Lookup slcf on sl.ChangedFromOccCatID = slcf.LookupID
left join Lookup slct on sl.ChangedToOccCatID = slct.LookupID
where sl.StaffID = @StaffID

UNION ALL

select 
sls.StaffPicture as ChangedByPicture,
slu.FirstName + ' ' + slu.Surname as ChangedBy,
slstf.StaffPicture as StaffPicture,
slstf.Firstname + ' ' + slstf.Surname as StaffMember,
slcf.Value as ChangedFrom,
slct.Value as ChangedTo,
sl.DateChanged,
sl.EffectiveDate,
'OccupationalLevel' as ChangeType,
sl.ChangeReason
from StaffOccLevel_Log sl
left join Users slu on sl.UserID = slu.UserID
left join Staff sls on slu.StaffID = sls.StaffID
left join Staff slstf on sl.StaffID = slstf.StaffID
left join Lookup slcf on sl.ChangedFromOccLevelID = slcf.LookupID
left join Lookup slct on sl.ChangedToOccLevelID = slct.LookupID
where sl.StaffID = @StaffID
) B
) outtbl

SELECT C.*
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)

Drop Table #tmptbl
END
GO