SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetRiskRegisterDetails]
(
@Start AS BIGINT,
@Length AS BIGINT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@RoleID AS INT,
@UserID AS INT,
@BasicData NVARCHAR(MAX),
@RiskRegisterIDs NVARCHAR(MAX),
@Owners NVARCHAR(MAX),
@RiskCategories NVARCHAR(MAX),
@Status NVARCHAR(MAX),
@ActionTeam NVARCHAR(MAX),
@StartDueDate datetime,
@EndDueDate datetime
)
AS
----------------------------------------------------------
--Created By : Bhavesh Dabhi
--Created Date : 2021-04-15
--Modified By :  Bhavesh Dabhi
--Modified Date : 2025-09-18
--Comments : Added owner and due date in filter and list
----------------------------------------------------------

BEGIN

if @Start IS NULL Set @Start = 0

if @Length = 0 Set @Length = 2147483647

if @SortOrder IS NULL Set @SortOrder = 'desc'

if @SortBy IS NULL Set @SortBy = 0

Declare @Count int=0

Declare @RiskRegIDs Table
(
  RiskRegisterID int
)

if(@ActionTeam is not null and @ActionTeam != '')
Begin
		Insert into @RiskRegIDs
		select RiskRegisterID from RiskRegisterOwner rro where 
		CharIndex(',' + convert(varchar,rro.OwnerID ) +',' ,  ',' + @ActionTeam + ',') > 0
End

Declare @RiskRegList Table
(
RiskRegisterID int,
[RowCount] int,
GradingCategory varchar(5000),
InherentLikelihood varchar(5000),
InherentConsequence varchar(5000),
InherentAutoRating varchar(5000),
InherentAutoRatingColor varchar(5000),
RiskStrategy varchar(5000),
RiskDescription nvarchar(Max),
MitigationControl nvarchar(Max),
ResidualLikelihood varchar(5000),
ResidualConsequence varchar(5000),
ResidualAutoRating varchar(5000),
ResidualAutoRatingColor varchar(5000),
Action nvarchar(Max),
ActionTeam nvarchar(Max),
ActionTeamString nvarchar(Max),
ActionTaskCountString nvarchar(Max),
StatusID int,
Status varchar(5000),
ActionOwnerID int,
ActionOwner nvarchar(200),
ActionOwnerPicture nvarchar(200),
DueDate datetime
)

;WITH OwnerAgg AS (
    SELECT
        rro.RiskRegisterID,

        -- ActionTeam (with picture)
        ActionTeam = STUFF((
            SELECT ', ' +
                   ISNULL(s2.Firstname, '') + ' ' +
                   ISNULL(s2.Surname, '') + '~' +
                   ISNULL(s2.StaffPicture, '')
            FROM RiskRegisterOwner rro2
            LEFT JOIN Staff s2 ON rro2.OwnerID = s2.StaffID
            WHERE rro2.RiskRegisterID = rro.RiskRegisterID
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'), 1, 2, ''),

        -- ActionTeamString (name only)
        ActionTeamString = STUFF((
            SELECT ', ' +
                   ISNULL(s2.Firstname, '') + ' ' +
                   ISNULL(s2.Surname, '')
            FROM RiskRegisterOwner rro2
            LEFT JOIN Staff s2 ON rro2.OwnerID = s2.StaffID
            WHERE rro2.RiskRegisterID = rro.RiskRegisterID
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'), 1, 2, ''),

        -- Counts
        SUM(CASE WHEN rro.IsComplete = 1 THEN 1 ELSE 0 END) AS CompletedCount,
        COUNT(rro.RiskOwnerID) AS TotalCount

    FROM RiskRegisterOwner rro
    GROUP BY rro.RiskRegisterID
)

INSERT INTO @RiskRegList
SELECT
    rr.RiskRegisterID,
    0,
    gc.Value AS GradingCategory,
    il.Value AS InherentLikelihood,
    ic.Value AS InherentConsequence,
    ia.Value AS InherentAutoRating,
    ia.Colour AS InherentAutoRatingColor,
    rs.Value AS RiskStrategy,
    rr.RiskDescription,
    rr.MitigationControl,
    rl.Value AS ResidualLikelihood,
    rc.Value AS ResidualConsequence,
    ra.Value AS ResidualAutoRating,
    ra.Colour AS ResidualAutoRatingColor,
    rr.Action,
    oa.ActionTeam,
    oa.ActionTeamString,
    ISNULL(CAST(oa.CompletedCount AS VARCHAR(10)), '0') + '/' + ISNULL(CAST(oa.TotalCount AS VARCHAR(10)), '0') AS ActionTaskCountString,
    rr.StatusID,
    st.Value AS Status,
    rr.ActionOwnerID,
    ISNULL(stf.Firstname,'') + ' ' + ISNULL(stf.Surname,'') AS ActionOwner,
    stf.StaffPicture AS ActionOwnerPicture,
    rr.DueDate
FROM RiskRegister rr
LEFT JOIN Lookup gc ON rr.GradingCategoryID = gc.LookupID
LEFT JOIN Lookup il ON rr.InherentLikelihoodID = il.LookupID
LEFT JOIN Lookup ic ON rr.InherentConsequenceID = ic.LookupID
LEFT JOIN Lookup ia ON rr.InherentAutoRatingID = ia.LookupID
LEFT JOIN Lookup rs ON rr.RiskStrategyID = rs.LookupID
LEFT JOIN Lookup rl ON rr.ResidualLikelihoodID = rl.LookupID
LEFT JOIN Lookup rc ON rr.ResidualConsequenceID = rc.LookupID
LEFT JOIN Lookup ra ON rr.ResidualAutoRatingID = ra.LookupID
LEFT JOIN Lookup st ON rr.StatusID = st.LookupID
LEFT JOIN Staff stf ON rr.ActionOwnerID = stf.StaffID
LEFT JOIN OwnerAgg oa ON rr.RiskRegisterID = oa.RiskRegisterID
Where (@BasicData IS NULL OR rr.RiskDescription LIKE '%'+@BasicData+'%' OR rr.MitigationControl LIKE '%'+@BasicData+'%' OR rr.Action LIKE '%'+@BasicData+'%')
AND (@RiskRegisterIDs is null OR CharIndex(',' + convert(varchar,rr.RiskRegisterID) +',' ,  ',' + @RiskRegisterIDs + ',') > 0)
AND (@RiskCategories is null OR CharIndex(',' + convert(varchar,rr.GradingCategoryID) +',' ,  ',' + @RiskCategories + ',') > 0)
AND (@Status is null OR rr.StatusID = @Status)
AND (@ActionTeam is null or @ActionTeam = '' OR rr.RiskRegisterID IN (select DISTINCT RiskRegisterID from @RiskRegIDs))
AND (@Owners is null OR CharIndex(',' + convert(varchar,rr.ActionOwnerID) +',' ,  ',' + @Owners + ',') > 0)
AND (@StartDueDate IS NULL OR rr.DueDate >= @StartDueDate)
AND (@EndDueDate IS NULL OR rr.DueDate <= @EndDueDate);

set @Count = (select COUNT(RiskRegisterID) from @RiskRegList)

update @RiskRegList
set [RowCount] = @Count

select * from @RiskRegList B
ORDER BY
CASE WHEN @SortOrder = 'asc' AND @SortBy = 0 THEN B.RiskRegisterID END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 0 THEN B.RiskRegisterID END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 1 THEN B.RiskDescription END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 1 THEN B.RiskDescription END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 2 THEN B.GradingCategory END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 2 THEN B.GradingCategory END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 3 THEN B.InherentLikelihood END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 3 THEN B.InherentLikelihood END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 4 THEN B.InherentConsequence END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 4 THEN B.InherentConsequence END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 5 THEN B.InherentAutoRating END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 5 THEN B.InherentAutoRating END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 6 THEN B.RiskStrategy END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 6 THEN B.RiskStrategy END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 7 THEN B.MitigationControl END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 7 THEN B.MitigationControl END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 8 THEN B.ResidualLikelihood END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 8 THEN B.ResidualLikelihood END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 9 THEN B.ResidualConsequence END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 9 THEN B.ResidualConsequence END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 10 THEN B.ResidualAutoRating END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 10 THEN B.ResidualAutoRating END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 11 THEN B.Action END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 11 THEN B.Action END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 12 THEN B.ActionTeamString END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 12 THEN B.ActionTeamString END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 13 THEN B.Status END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 13 THEN B.Status END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 15 THEN B.ActionOwner END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 15 THEN B.ActionOwner END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 16 THEN B.DueDate END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 16 THEN B.DueDate END desc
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
where UserID=@UserID and ClassType='RiskStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='RiskStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0
END

select SL.StatusID,
UPPER(SL.Status) as Status,ISNULL(p.Count, 0) as Count,
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from 
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='RiskStatus') SL
JOIN @StatusViewColumn SVC
ON SL.StatusID = SVC.StatusID
lEFT JOIN (Select Count(pp.RiskRegisterID) as Count
,pp.StatusID as Status 
from @RiskRegList pp
Group by pp.StatusID) p
ON SL.StatusID=p.Status
order by SVC.Position

END
GO