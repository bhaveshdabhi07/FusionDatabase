SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_DISCIPLINARY_HISTORY_LIST]
(
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@StaffID int,
@UserID int,
@RoleID int
)
AS
----------------------------------------------------------
--Created By : Bhavesh Dabhi
--Created Date : 2021-05-06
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
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.StaffDisciplinaryID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.StaffDisciplinaryID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.CaseName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.CaseName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.DisciplinaryBoard END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.DisciplinaryBoard END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.DisciplinaryStatus END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.DisciplinaryStatus END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.DisciplinaryOutcome END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.DisciplinaryOutcome END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.ModifiedDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.ModifiedDate END desc
--DateCreated
) AS [Key],*
FROM
(
Select
sd.StaffDisciplinaryID,
sd.CaseName,
b.Value as DisciplinaryBoard,
s.Value as DisciplinaryStatus,
o.Value as DisciplinaryOutcome,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND ClassType = 'DisciplinaryBoard' AND StatusID = sd.DisciplinaryBoardID AND isListStatus=1),
            ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND ClassType = 'DisciplinaryBoard' AND StatusID = sd.DisciplinaryBoardID AND isListStatus=1),'#000000')) as DisciplinaryBoardColor,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND ClassType = 'DisciplinaryStatus' AND StatusID = sd.DisciplinaryStatusID AND isListStatus!=1),
            ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND ClassType = 'DisciplinaryStatus' AND StatusID = sd.DisciplinaryStatusID AND isListStatus!=1),'#000000')) as DisciplinaryStatusColor,
sd.ModifiedDate as ModifiedDate
From StaffDisciplinary sd
Left join Lookup b on sd.DisciplinaryBoardID = b.LookupID
Left Join Lookup s on sd.DisciplinaryStatusID = s.LookupID
Left Join Lookup o on sd.DisciplinaryOutcomeID = o.LookupID
Where sd.StaffID = @StaffID
) B
) outtbl

SELECT C.*
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)

Drop Table #tmptbl
END
GO