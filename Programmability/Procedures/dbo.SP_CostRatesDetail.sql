SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_CostRatesDetail]
(
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@IsAdmin bit,
@UserID int,
@StartDate datetime,
@EndDate datetime,
@StaffName NVARCHAR(MAX),
@StaffType NVARCHAR(MAX),
@DivisionID NVARCHAR(MAX),
@BusinessUnit NVARCHAR(MAX),
@ReportCategoryID NVARCHAR(MAX),
@StaffIDs NVARCHAR(MAX)
)
AS
----------------------------------------------------------
--Created By : Freddy Schlechter
--Created Date : 2020-11-06
--Modified By : Freddy Schlechter
--Modified Date : 01/12/2020
--Comments : Modified Bonus month, Monthly Gross and ValidStatus fields
----------------------------------------------------------
----Test Params
--DECLARE @UserID int = 1
--DECLARE @StartDate datetime = '2019-01-01 00:00:00.000'
--DECLARE @EndDate datetime = '2020-12-31 23:59:59.999'
--DECLARE @DivisionID NVARCHAR(MAX) = NULL
--DECLARE @BusinessUnit NVARCHAR(MAX) = NULL
--DECLARE @ReportCategoryID NVARCHAR(MAX) = NULL
--DECLARE @Start int = 1
--DECLARE @Length int = 50
--DECLARE @SortColumn int = NULL
--DECLARE @SortDir nvarchar(max) = NULL
--DECLARE @IsAdmin bit = 1
--DECLARE @StaffName nvarchar(max) = NULL
--DECLARE @StaffType nvarchar(max) = NULL
--DECLARE @StaffIDs nvarchar(max) = NULL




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
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.StaffID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.StaffID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.StaffPicture END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.StaffPicture END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.StaffName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.StaffName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.ESTHourlyCost END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.ESTHourlyCost END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.ESTMonthlyCost END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.ESTMonthlyCost END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.ESTAnnualCost END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.ESTAnnualCost END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.BonusProvisions END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.BonusProvisions END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.BonusMonth END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.BonusMonth END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.MonthlyGross END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.MonthlyGross END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.Practice END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.Practice END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.Role END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.Role END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.StaffType END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.StaffType END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.DateEmployed END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.DateEmployed END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.ValidFrom END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.ValidFrom END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.ValidTo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.ValidTo END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.ValidtoStatus END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.ValidtoStatus END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.StaffNum END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.StaffNum END desc
--DateCreated
) AS [Key],*
FROM
(
Select
S.StaffID,
S.FirstName + ' ' + S.Surname as StaffName,
S.StaffPicture,
S.StaffNum,
MAX(SC.EstHourlyCost) as [ESTHourlyCost],
MAX(SC.EstMonthlyCost) as [ESTMonthlyCost],
MAX(SC.EstAnnualCost) as [ESTAnnualCost],
MAX(SC.AnnualBonusProvisions) as [BonusProvisions],
MAX(BM.Value) as [BonusMonth],
CAST(MAX(ISNULL(S.IRRPerc,0)) as float) as [MonthlyGross],
JD.Value as [Practice],
Pos.Value as [Role],
Loc.Value as [StaffType],
S.DateEmployed as [DateEmployed],
MAX(SC.ValidFrom) as [ValidFrom],
MAX(SC.ValidTo) as [ValidTo],
CASE WHEN MAX(SC.ValidTo) < GetDate() THEN 'Historic' ELSE 'Up To Date' END as [ValidtoStatus]
From Staff S
Left Join Lookup JD
ON S.JobDepartment = JD.LookupID
Left Join Lookup Pos
ON S.position = Pos.LookupID
Left Join Lookup Loc
ON S.HRLocation = Loc.LookupID
Left Join Users U
ON S.StaffID = U.StaffID
Left Join UserReportCategories UR
ON U.USerID = UR.UserID
Left Join StaffCost SC
ON S.StaffID = SC.StaffID
Left Join Lookup BM
ON S.BonusMonth = BM.LookupID
Where S.IsActive = 1 AND (@IsAdmin = 1 OR S.Departmentid IN (select DivisionID from UserDivisions where UserID = @UserID))
AND (@StaffName IS NULL OR S.Firstname LIKE '%'+@StaffName+'%' OR S.Surname LIKE '%'+@StaffName+'%' OR S.StaffNum LIKE '%'+@StaffName+'%')
AND (@StaffType is null OR CharIndex(',' + convert(varchar,S.HRLocation) +',' ,  ',' + @StaffType + ',') > 0)
AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.Departmentid) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND (@StaffIDs is null OR CharIndex(',' + convert(varchar,S.StaffID) +',' ,  ',' + @StaffIDs + ',') > 0)
AND ((@StartDate IS NULL AND @EndDate IS NULL) OR CAST(SC.ValidTo as date) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as date))
AND ISNULL(S.doNotShowOnBillingReport,0) = 0
Group by S.StaffID,S.StaffPicture, S.StaffNum,S.Firstname,S.Surname,JD.Value,Pos.Value,Loc.Value,S.DateEmployed
) B
) outtbl

SELECT C.*
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)

Drop Table #tmptbl
END
GO