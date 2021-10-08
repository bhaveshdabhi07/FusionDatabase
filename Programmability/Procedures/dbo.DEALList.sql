SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[DEALList]
(
@Start BIGINT = null,
@Length BIGINT = null,
@SortColumn AS INT = null,
@SortDir AS NVARCHAR(10) = null,
@LeadId INT = null,
@DealId INT = null,
@Region varchar(max) = null,
@LeadName varchar(max) = null,
@AreaCountry varchar(max) = null,
@Company INT = NULL,
@CompanyName varchar(max) = null,
@SalesRep nvarchar(max)=null,
@LeadForm nvarchar(max) = null,
@Probability nvarchar(max) = null,
@CostProbability nvarchar(max) = null,
@Status nvarchar(max),
@FilterStatus varchar(max) = null,
@EntityContactID int = null,
@DivisionID nvarchar(max) = null,
@DateFrom datetime = null,
@DateTo datetime = null,
@ExpectedCloseDateFrom datetime = null,
@ExpectedCloseDateTo datetime = null,
@IndustryID nvarchar(max) = null,
@TypeID nvarchar(max) = null,
@SubTypeID nvarchar(max) = null,
@ABCID nvarchar(max)  = null,
@isQuotelink bit = null,
@ProductTypeIntID varchar(max) = null,
@ProductIntID varchar(max) = null,
@IsAdmin bit = null,
@UserId int = null,
@RoleId int = null,
@PreSalesRepId nvarchar(max)=null,
@LeadGenerator nvarchar(max)=null,
@TeleSalesRep nvarchar(max)=null,
@ShowWeightedForecast bit = null,
@SalesboardID int = null,
@TimelineStatus nvarchar(max) = '0',
@TimelineDateFrom datetime = null,
@TimelineDateTo datetime = null,
@RejectReasonIDs nvarchar(max)=null,
@DealIDs nvarchar(max)=null
)
AS
/***************************************************************************
Created by        :    
Created date      :    
Last modified by  :     Mubin Saiyed
Last modified     :     2020/09/08
Comments   : Added Filter for Reject Reason
***************************************************************************/
SET ARITHABORT ON
--Test Params
/*
DECLARE @Start BIGINT = null
DECLARE @Length BIGINT = null
DECLARE @SortColumn AS INT = null
DECLARE @SortDir AS NVARCHAR(10) = null
DECLARE @LeadId INT = null
DECLARE @DealId INT = null
DECLARE @Region varchar(max) = N'0'
DECLARE @LeadName varchar(max) = null
DECLARE @AreaCountry varchar(max) = null
DECLARE @Company INT = NULL
DECLARE @CompanyName varchar(max) = null
DECLARE @SalesRep nvarchar(max)=N'24'
DECLARE @LeadForm nvarchar(max) = N'0'
DECLARE @Probability nvarchar(max) = N'0'
DECLARE @Status nvarchar(max) = N'0'
DECLARE @FilterStatus varchar(max) = null
DECLARE @EntityContactID int = null
DECLARE @DivisionID nvarchar(max) = N'0'
DECLARE @DateFrom datetime = null
DECLARE @DateTo datetime = null
DECLARE @ExpectedCloseDateFrom datetime = null
DECLARE @ExpectedCloseDateTo datetime = null
DECLARE @IndustryID nvarchar(max) = N'0'
DECLARE @TypeID nvarchar(max) = N'0'
DECLARE @SubTypeID nvarchar(max) = N'0'
DECLARE @ABCID nvarchar(max)  = N'0'
DECLARE @isQuotelink bit = null
DECLARE @ProductTypeIntID varchar(max) = N'0'
DECLARE @ProductIntID varchar(max) = N'0'
DECLARE @IsAdmin bit = 0
DECLARE @UserId int = 23
DECLARE @PreSalesRepId nvarchar(max)=N'0'
DECLARE @LeadGenerator nvarchar(max)=N'0'
DECLARE @TeleSalesRep nvarchar(max)=N'0'
DECLARE @ShowWeightedForecast bit = null
DECLARE @SalesboardID int = null

*/
BEGIN
if @Start IS NULL Set @Start = 0

if @Length IS NULL Set @Length = 2147483647 - @Start

if @SortDir IS NULL Set @SortDir = 'desc'

if @SortColumn IS NULL Set @SortColumn = 0

IF (@IsAdmin IS NULL)
BEGIN
DECLARE @UserLevel Varchar(500) = (Select UL.Userlevel From USers U Left Join UserLevel UL ON U.UserLevelID = UL.UserLevelID Where U.USerID = @UserId)
SET @IsAdmin = CASE WHEN @UserLevel LIKE '%Administrator%' THEN 1 ELSE 0 END
END

Declare @DivisionIDs Table
(
  DivisionID int
)

DECLARE @IsSalesManager as bit

set @IsSalesManager = (Select ISNULL(IsSalesManager,0) From Users U Left Join Staff S ON U.StaffID = S.StaffID Where U.UserID = @UserId)


IF @IsSalesManager = 1 AND ISNULL(@IsAdmin,0) = 0
BEGIN
	INSERT INTO @DivisionIDs
	select DivisionID from UserDivisions where UserID = @UserId
END

IF @IsAdmin = 1
BEGIN
select outtbl.* into #tmptbl
from (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.LeadID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.LeadID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.Company END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.Company END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.Firstname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.Firstname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.Surname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.Surname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.Status END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.Status END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.Probability END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.Probability END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.Value END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.Value END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.Email END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.Email END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.Cell END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.Cell END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.Tel END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.Tel END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.JobTitle END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.JobTitle END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.SalesRepname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.SalesRepname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.LeadFromName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.LeadFromName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.IndustryName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.IndustryName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.ProductList END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.ProductList END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.DateCreated END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.DateCreated END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 17 THEN B.DocID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 17 THEN B.DocID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 18 THEN B.RegionName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 18 THEN B.RegionName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 19 THEN B.EntityType END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 19 THEN B.EntityType END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 20 THEN B.EntitySubType END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 20 THEN B.EntitySubType END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 21 THEN B.LeadName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 21 THEN B.LeadName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 23 THEN B.ExpectedCloseDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 23 THEN B.ExpectedCloseDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 24 THEN B.Notes END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 24 THEN B.Notes END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 25 THEN B.ProductTypeList END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 25 THEN B.ProductTypeList END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 26 THEN B.Salesboard END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 26 THEN B.Salesboard END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 OR @SortColumn = 22 THEN B.DateCreated END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 OR @SortColumn = 22 THEN B.DateCreated END desc,
CASE WHEN @SortDir is null AND @SortColumn = 0 THEN B.DateCreated END desc
--DateCreated
) AS [Key], *
FROM
(SELECT
LD.LeadID AS LeadID,
EN.Company,
EC.FirstName AS Firstname,
EC.Surname,
LD.DateCreated,
L.Value AS Status,
Probability.Value AS Probability,
ISNULL(LD.Qty,0) as Qty,
LD.InitialAmount AS Value,
EN.EntityID AS EntityID,
EC.EntityContactID AS EntityContactID,
L.LookupID AS StatusID,
Probability.LookupID AS ProbabilityID,
ISNULL(Probability.Colour,'#000000') as ProbabilityColor,
LD.LeadFromID AS LeadFromID,
LF.Value AS LeadFromName,
LD.SalesConsID AS SalesRepID,
SALREP1.FirstName + ' ' + SALREP1.Surname AS SalesRepname,
SALREP.StaffPicture as SalesRepImage,
EC.JobTitle AS JobTitle,
JD.Value AS JobTileName,
EC.Email AS Email,
LD.DivisionID AS DivisionID,
EC.IndustryID AS IndustryID,
IND.Value AS IndustryName,
EC.Cell AS Cell,
EC.Phone1 AS Tel,
CONVERT(bit, 'false') AS isExpired,
LD.Sales_Region AS Region,
LD.ProductTypes AS ProductType,
LD.Products AS Products,
REG.Value AS RegionName,
CONVERT(bit,'false') as isNoteCaptured ,
LD.EntityTypeID,
typ.Value as EntityType,
LD.EntitySubTypeID,
styp.Value as EntitySubType,
LD.ABCCatID,
CEM.DocID,
CEM.QuoteType,
LD.LeadName,
LD.Notes,
(select top 1 [Date] from LeadStatusLog ls
where ls.LeadID = LD.LeadID
order by [Date] desc) as StatusDate,
(SELECT STUFF
((SELECT DISTINCT ', ' + StockDescription
FROM AccStock
WHERE StockID IN (SELECT Split.a.value('.', 'VARCHAR(100)') AS CVS
FROM (SELECT CAST('<M>' + REPLACE(LD.Products, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.',
'NVARCHAR(MAX)'), 1, 2, '')) ProductList,
LD.ExpectedCloseDate,
EN.Email as CompanyEmail,
(',' + ISNULL(LD.ProductTypes,'') + ',') AS ProductTypesAll,
(SELECT STUFF
((SELECT DISTINCT ', ' + pt.Value
FROM Lookup pt
WHERE LookupID IN (SELECT Split.a.value('.', 'VARCHAR(100)') AS CVS
FROM (SELECT CAST('<M>' + REPLACE(LD.ProductTypes, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.',
'NVARCHAR(MAX)'), 1, 2, '')) ProductTypeList,
ISNULL(sb.Value,'') as Salesboard,
LD.SalesboardID,
ISNULL(sb.Colour,'#373b3c') as SalesboardColor,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserId AND StatusID = LD.StatusID AND isListStatus = 1),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleId AND StatusID = LD.StatusID AND isListStatus = 1),'#000000')) as StatusColor
FROM dbo.LeadDetails AS LD
LEFT OUTER JOIN dbo.Entity AS EN ON LD.EntityID = EN.EntityID

-- Kyle 2018.10.12 10:37
-- PLEASE DO NOT CHANGE THIS TO A USERID AS THIS NEEDS TO USE THE STAFFID
LEFT OUTER JOIN dbo.Staff AS SALREP ON LD.SalesConsID = SALREP.StaffID
LEFT OUTER JOIN dbo.Users AS SALREP1 ON SALREP.StaffID = SALREP1.StaffID

LEFT OUTER JOIN dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID
LEFT OUTER JOIN dbo.Lookup AS L ON LD.StatusID = L.LookupID
LEFT OUTER JOIN dbo.Lookup AS Probability ON LD.ProbabilityID = Probability.LookupID
LEFT OUTER JOIN dbo.Lookup AS LF ON LD.LeadFromID = LF.LookupID
LEFT OUTER JOIN dbo.Lookup AS IND ON EC.IndustryID = IND.LookupID
LEFT OUTER JOIN dbo.Lookup AS REG ON LD.Sales_Region = REG.LookupID
LEFT OUTER JOIN dbo.Lookup AS JD ON EC.JobTitle = JD.LookupID
LEFT OUTER JOIN dbo.COST_ESTIMATE_MASTER AS CEM ON LD.LeadID = CEM.PipelineLeadFromId
LEFT OUTER JOIN dbo.Lookup AS typ ON LD.EntityTypeID = typ.LookupID
LEFT OUTER JOIN dbo.Lookup AS styp ON LD.EntitySubTypeID = styp.LookupID
LEFT OUTER JOIN dbo.Lookup AS sb ON LD.SalesboardID = sb.LookupID
WHERE ISNULL(LD.isDeal,0) = 1
AND (ISNULL(@isQuotelink, 0) = 0 OR
(@isQuotelink = 1
AND
(
LD.LeadID = ISNULL(@DealId, 0)
OR
(LD.LeadID NOT IN (SELECT PipelineLeadFromId FROM COST_ESTIMATE_MASTER WHERE PipelineLeadFromId IS NOT NULL))
)
))

AND (@Region ='0' OR CharIndex(','+convert(varchar,LD.Sales_Region)+',',','+@Region+',')>0)
AND (@LeadName IS NULL OR LD.LeadName like '%'+ @LeadName + '%')
AND (@Company IS NULL OR EN.EntityID = @Company)
AND (@CompanyName IS NULL OR EN.Company like '%' + @CompanyName + '%' OR @CompanyName IS NULL OR EN.Company like '%' + @CompanyName + '%' OR EC.Cell like '%' + @CompanyName + '%' OR EC.Phone1 like '%' + @CompanyName + '%' OR (EC.FirstName +' '+EC.Surname) like '%' + @CompanyName + '%' OR EC.Email like '%' + @CompanyName + '%')
AND (@AreaCountry IS NULL OR EN.EntityID IN (select EntityID from EntityAddress where Region LIKE '%'+@AreaCountry+'%' OR Country LIKE '%'+@AreaCountry+'%'))
AND (@SalesRep = '0' OR CharIndex(',' + convert(varchar,LD.SalesConsID ) +',' ,  ',' + @SalesRep + ',') > 0)
AND (@LeadForm ='0' OR CHARINDEX(','+convert(varchar,LD.LeadFromID)+',' , ',' +@LeadForm + ',')>0)
AND (@Probability = '0' OR CHARINDEX(','+convert(varchar,LD.ProbabilityID)+',',','+@Probability+',')>0)
AND (@CostProbability = '0' OR LD.LeadID IN (select DealID from Deal_CostDetails where CHARINDEX(','+convert(varchar,CostProbabilityID)+',',','+@CostProbability+',')>0))
AND (@Status ='0' or CHARINDEX(','+ convert(varchar,LD.StatusID)+',',','+@Status+',')>0)
AND (@FilterStatus IS NULL OR L.Value = @FilterStatus)
AND (@SalesboardID IS NULL OR LD.SalesboardID = @SalesboardID)
AND (@EntityContactID IS NULL OR EC.EntityContactID = @EntityContactID)
AND (@DivisionID='0' or CHARINDEX(','+convert(varchar,LD.DivisionID)+',',','+@DivisionID+',')>0)
AND (@EntityContactID IS NULL OR EC.EntityContactID = @EntityContactID)
AND (@DateFrom IS NULL OR CAST(LD.DateCreated as DATE) >= CAST(@DateFrom as DATE))
AND (@DateTo IS NULL OR CAST(LD.DateCreated as DATE) <= CAST(@DateTo as DATE))
AND (@ExpectedCloseDateFrom IS NULL OR CAST(LD.ExpectedCloseDate as DATE) >= CAST(@ExpectedCloseDateFrom as DATE))
AND (@ExpectedCloseDateTo IS NULL OR CAST(LD.ExpectedCloseDate as DATE) <= CAST(@ExpectedCloseDateTo as DATE))
AND (@IndustryID ='0' OR CharIndex(','+convert(varchar,EC.IndustryID)+',',','+@IndustryID+',')>0)
AND (@TypeID='0'OR charIndex(','+convert(varchar,EC.EntityTypeID)+',',','+ @TypeID+',')>0)
AND (@SubTypeID='0' OR charIndex(','+convert(varchar,EC.EntitySubTypeID)+',',','+@SubTypeID+',')>0)
AND (@ABCID ='0' OR CharIndex(','+ convert(varchar,LD.ABCcatid)+',',','+@ABCID+',')>0)
AND (@ProductTypeIntID ='0' OR CharIndex(','+convert(varchar,LD.ProductTypes)+',',','+@ProductTypeIntID+',')>0)
AND (@ProductIntID ='0' OR CharIndex(','+ convert(varchar,LD.Products) + ',',','+@ProductIntID+',')>0)
AND (@DealIDs IS NULL OR CharIndex(',' + convert(varchar,LD.LeadID ) +',' ,  ',' + @DealIDs + ',') > 0)
AND (@PreSalesRepId = '0' OR CharIndex(',' + convert(varchar,LD.SalesPresalesID ) +',' ,  ',' + @PreSalesRepId + ',') > 0)
AND (@TeleSalesRep = '0' OR CharIndex(',' + convert(varchar,LD.SalesTeleID ) +',' ,  ',' + @TeleSalesRep + ',') > 0)
AND (@RejectReasonIDs = '0' OR CharIndex(',' + convert(varchar,LD.RejectReasonID ) +',' ,  ',' + @RejectReasonIDs + ',') > 0)
AND (@LeadGenerator = '0' OR CharIndex(',' + convert(varchar,LD.SaleLeadID ) +',' ,  ',' + @LeadGenerator + ',') > 0)

AND ((@TimelineStatus ='0' AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL) OR
(@TimelineStatus !='0' AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatus+',')>0)) OR
(@TimelineStatus ='0' AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE))) OR
(@TimelineStatus !='0' AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where  CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE) AND  CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatus+',')>0))
)

) B
) outtbl



SELECT C.*, dbo.LeadHasActivity(c.LeadID, 1,@UserId,@IsAdmin) as LeadHasActivity
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)

SELECT a.StatusID, a.Status, count(a.StatusID) As STATUS_COUNT,
ISNULL(a.Value,0) as Value,
ISNULL(a.Qty,0) as Qty,
(CASE WHEN @ShowWeightedForecast = 1
THEN (CASE WHEN a.Probability IS NOT NULL AND a.Value IS NOT NULL
THEN

(CASE WHEN ISNUMERIC((SELECT top 1 item  
FROM dbo.SplitString(a.Probability, '%')  
WHERE RTRIM(item) <> '')) = 1

THEN
(ISNULL(a.Value,0) *
(SELECT top 1 item  
FROM dbo.SplitString(a.Probability, '%')  
WHERE RTRIM(item) <> '')) / 100
ELSE 0 END)
ELSE 0 END)
ELSE
0
END)
as WeightedForecast,

(CASE WHEN @ShowWeightedForecast = 1
THEN (CASE WHEN a.Probability IS NOT NULL AND a.Qty IS NOT NULL
THEN

(CASE WHEN ISNUMERIC((SELECT top 1 item  
FROM dbo.SplitString(a.Probability, '%')  
WHERE RTRIM(item) <> '')) = 1

THEN
(ISNULL(a.Qty,0) *
(SELECT top 1 item  
FROM dbo.SplitString(a.Probability, '%')  
WHERE RTRIM(item) <> '')) / 100
ELSE 0 END)
ELSE 0 END)
ELSE
0
END)
as WeightedQty

FROM #tmptbl a
GROUP BY a.StatusID,a.Value, a.Status,a.Probability,a.Qty
Drop Table #tmptbl
END

IF @IsAdmin = 0
BEGIN
select outtbl.* into #tmptbl2
from (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.LeadID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.LeadID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.Company END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.Company END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.Firstname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.Firstname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.Surname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.Surname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.Status END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.Status END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.Probability END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.Probability END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.Value END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.Value END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.Email END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.Email END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.Cell END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.Cell END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.Tel END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.Tel END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.JobTitle END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.JobTitle END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.SalesRepname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.SalesRepname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.LeadFromName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.LeadFromName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.IndustryName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.IndustryName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.ProductList END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.ProductList END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.DateCreated END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.DateCreated END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 17 THEN B.DocID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 17 THEN B.DocID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 18 THEN B.RegionName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 18 THEN B.RegionName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 19 THEN B.EntityType END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 19 THEN B.EntityType END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 20 THEN B.EntitySubType END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 20 THEN B.EntitySubType END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 21 THEN B.LeadName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 21 THEN B.LeadName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 23 THEN B.ExpectedCloseDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 23 THEN B.ExpectedCloseDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 24 THEN B.Notes END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 24 THEN B.Notes END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 25 THEN B.ProductTypeList END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 25 THEN B.ProductTypeList END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 26 THEN B.Salesboard END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 26 THEN B.Salesboard END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 OR @SortColumn = 22 THEN B.DateCreated END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 OR @SortColumn = 22 THEN B.DateCreated END desc,
CASE WHEN @SortDir is null AND @SortColumn = 0 THEN B.DateCreated END desc
--DateCreated
) AS [Key], *
FROM
(SELECT
LD.LeadID AS LeadID,
EN.Company,
EC.FirstName AS Firstname,
EC.Surname,
LD.DateCreated,
L.Value AS Status,
Probability.Value AS Probability,
ISNULL(LD.Qty,0) as Qty,
LD.InitialAmount AS Value,
EN.EntityID AS EntityID,
EC.EntityContactID AS EntityContactID,
L.LookupID AS StatusID,
Probability.LookupID AS ProbabilityID,
ISNULL(Probability.Colour,'#000000') as ProbabilityColor,
LD.LeadFromID AS LeadFromID,
LF.Value AS LeadFromName,
LD.SalesConsID AS SalesRepID,
SALREP1.FirstName + ' ' + SALREP1.Surname AS SalesRepname,
SALREP.StaffPicture as SalesRepImage,
EC.JobTitle AS JobTitle,
JD.Value AS JobTileName,
EC.Email AS Email,
LD.DivisionID AS DivisionID,
EC.IndustryID AS IndustryID,
IND.Value AS IndustryName,
EC.Cell AS Cell,
EC.Phone1 AS Tel,
CONVERT(bit, 'false') AS isExpired,
LD.Sales_Region AS Region,
LD.ProductTypes AS ProductType,
LD.Products AS Products,
REG.Value AS RegionName,
CONVERT(bit,'false') as isNoteCaptured ,
LD.EntityTypeID,
typ.Value as EntityType,
LD.EntitySubTypeID,
styp.Value as EntitySubType,
LD.ABCCatID,
CEM.DocID,
CEM.QuoteType,
LD.LeadName,
LD.Notes,
(select top 1 [Date] from LeadStatusLog ls
where ls.LeadID = LD.LeadID
order by [Date] desc) as StatusDate,
(SELECT STUFF
((SELECT DISTINCT ', ' + StockDescription
FROM AccStock
WHERE StockID IN (SELECT Split.a.value('.', 'VARCHAR(100)') AS CVS
FROM (SELECT CAST('<M>' + REPLACE(LD.Products, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.',
'NVARCHAR(MAX)'), 1, 2, '')) ProductList,
LD.ExpectedCloseDate,
EN.Email as CompanyEmail,
(',' + ISNULL(LD.ProductTypes,'') + ',') AS ProductTypesAll,
(SELECT STUFF
((SELECT DISTINCT ', ' + pt.Value
FROM Lookup pt
WHERE LookupID IN (SELECT Split.a.value('.', 'VARCHAR(100)') AS CVS
FROM (SELECT CAST('<M>' + REPLACE(LD.ProductTypes, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.',
'NVARCHAR(MAX)'), 1, 2, '')) ProductTypeList,
ISNULL(sb.Value,'') as Salesboard,
LD.SalesboardID,
ISNULL(sb.Colour,'#373b3c') as SalesboardColor,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserId AND StatusID = LD.StatusID AND isListStatus = 1),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleId AND StatusID = LD.StatusID AND isListStatus = 1),'#000000')) as StatusColor
FROM dbo.LeadDetails AS LD
LEFT OUTER JOIN dbo.Entity AS EN ON LD.EntityID = EN.EntityID

-- Kyle 2018.10.12 10:37
-- PLEASE DO NOT CHANGE THIS TO A USERID AS THIS NEEDS TO USE THE STAFFID
LEFT OUTER JOIN dbo.Staff AS SALREP ON LD.SalesConsID = SALREP.StaffID
LEFT OUTER JOIN dbo.Users AS SALREP1 ON SALREP.StaffID = SALREP1.StaffID

LEFT OUTER JOIN dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID
LEFT OUTER JOIN dbo.Lookup AS L ON LD.StatusID = L.LookupID
LEFT OUTER JOIN dbo.Lookup AS Probability ON LD.ProbabilityID = Probability.LookupID
LEFT OUTER JOIN dbo.Lookup AS LF ON LD.LeadFromID = LF.LookupID
LEFT OUTER JOIN dbo.Lookup AS IND ON EC.IndustryID = IND.LookupID
LEFT OUTER JOIN dbo.Lookup AS REG ON LD.Sales_Region = REG.LookupID
LEFT OUTER JOIN dbo.Lookup AS JD ON EC.JobTitle = JD.LookupID
LEFT OUTER JOIN dbo.COST_ESTIMATE_MASTER AS CEM ON LD.LeadID = CEM.PipelineLeadFromId
LEFT OUTER JOIN dbo.Lookup AS typ ON LD.EntityTypeID = typ.LookupID
LEFT OUTER JOIN dbo.Lookup AS styp ON LD.EntitySubTypeID = styp.LookupID
LEFT OUTER JOIN dbo.Lookup AS sb ON LD.SalesboardID = sb.LookupID
WHERE ISNULL(LD.isDeal,0) = 1
-- AND (LD.LeadID NOT IN (SELECT PipelineLeadFromId FROM COST_ESTIMATE_MASTER WHERE PipelineLeadFromId IS NOT NULL))
AND ((ISNULL(@IsAdmin, 0) = 1) OR (LD.DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserId)))
AND (ISNULL(@isQuotelink, 0) = 0 OR
(@isQuotelink = 1
AND
(
LD.LeadID = ISNULL(@DealId, 0)
OR
(LD.LeadID NOT IN (SELECT PipelineLeadFromId FROM COST_ESTIMATE_MASTER WHERE PipelineLeadFromId IS NOT NULL))
)
))

AND (@Region ='0' OR CharIndex(','+convert(varchar,LD.Sales_Region)+',',','+@Region+',')>0)
AND (@LeadName IS NULL OR LD.LeadName like '%'+ @LeadName + '%')
AND (@Company IS NULL OR EN.EntityID = @Company)
AND (@CompanyName IS NULL OR EN.Company like '%' + @CompanyName + '%' OR @CompanyName IS NULL OR EN.Company like '%' + @CompanyName + '%' OR EC.Cell like '%' + @CompanyName + '%' OR EC.Phone1 like '%' + @CompanyName + '%' OR (EC.FirstName +' '+EC.Surname) like '%' + @CompanyName + '%' OR EC.Email like '%' + @CompanyName + '%')
AND (@AreaCountry IS NULL OR EN.EntityID IN (select EntityID from EntityAddress where Region LIKE '%'+@AreaCountry+'%' OR Country LIKE '%'+@AreaCountry+'%'))
AND (@SalesRep = '0' OR CharIndex(',' + convert(varchar,LD.SalesConsID ) +',' ,  ',' + @SalesRep + ',') > 0)
AND (@LeadForm ='0' OR CHARINDEX(','+convert(varchar,LD.LeadFromID)+',' , ',' +@LeadForm + ',')>0)
AND (@Probability = '0' OR CHARINDEX(','+convert(varchar,LD.ProbabilityID)+',',','+@Probability+',')>0)
AND (@CostProbability = '0' OR LD.LeadID IN (select DealID from Deal_CostDetails where CHARINDEX(','+convert(varchar,CostProbabilityID)+',',','+@CostProbability+',')>0))
AND (@Status ='0' or CHARINDEX(','+ convert(varchar,LD.StatusID)+',',','+@Status+',')>0)
AND (@FilterStatus IS NULL OR L.Value = @FilterStatus)
AND (@SalesboardID IS NULL OR LD.SalesboardID = @SalesboardID)
AND (@EntityContactID IS NULL OR EC.EntityContactID = @EntityContactID)
AND (@DivisionID='0' or CHARINDEX(','+convert(varchar,LD.DivisionID)+',',','+@DivisionID+',')>0)
AND (@EntityContactID IS NULL OR EC.EntityContactID = @EntityContactID)
AND (@DateFrom IS NULL OR CAST(LD.DateCreated as DATE) >= CAST(@DateFrom as DATE))
AND (@DateTo IS NULL OR CAST(LD.DateCreated as DATE) <= CAST(@DateTo as DATE))
AND (@ExpectedCloseDateFrom IS NULL OR CAST(LD.ExpectedCloseDate as DATE) >= CAST(@ExpectedCloseDateFrom as DATE))
AND (@ExpectedCloseDateTo IS NULL OR CAST(LD.ExpectedCloseDate as DATE) <= CAST(@ExpectedCloseDateTo as DATE))
AND (@IndustryID ='0' OR CharIndex(','+convert(varchar,EC.IndustryID)+',',','+@IndustryID+',')>0)
AND (@TypeID='0'OR charIndex(','+convert(varchar,EC.EntityTypeID)+',',','+ @TypeID+',')>0)
AND (@SubTypeID='0' OR charIndex(','+convert(varchar,EC.EntitySubTypeID)+',',','+@SubTypeID+',')>0)
AND (@ABCID ='0' OR CharIndex(','+ convert(varchar,LD.ABCcatid)+',',','+@ABCID+',')>0)
AND (@ProductTypeIntID ='0' OR CharIndex(','+convert(varchar,LD.ProductTypes)+',',','+@ProductTypeIntID+',')>0)
AND (@ProductIntID ='0' OR CharIndex(','+ convert(varchar,LD.Products) + ',',','+@ProductIntID+',')>0)
AND (@DealIDs IS NULL OR CharIndex(',' + convert(varchar,LD.LeadID ) +',' ,  ',' + @DealIDs + ',') > 0)
AND (@PreSalesRepId = '0' OR CharIndex(',' + convert(varchar,LD.SalesPresalesID ) +',' ,  ',' + @PreSalesRepId + ',') > 0)
AND (@TeleSalesRep = '0' OR CharIndex(',' + convert(varchar,LD.SalesTeleID ) +',' ,  ',' + @TeleSalesRep + ',') > 0)
AND (@RejectReasonIDs = '0' OR CharIndex(',' + convert(varchar,LD.RejectReasonID ) +',' ,  ',' + @RejectReasonIDs + ',') > 0)
AND (@LeadGenerator = '0' OR CharIndex(',' + convert(varchar,LD.SaleLeadID ) +',' ,  ',' + @LeadGenerator + ',') > 0)

AND ((@TimelineStatus ='0' AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL) OR
(@TimelineStatus !='0' AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatus+',')>0)) OR
(@TimelineStatus ='0' AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE))) OR
(@TimelineStatus !='0' AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where  CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE) AND  CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatus+',')>0))
)
AND ((@IsSalesManager = 0 AND SALREP1.UserId = @UserId) OR (@IsSalesManager = 1 AND LD.DivisionID IN (select DivisionID from @DivisionIDs)))
) B
) outtbl



SELECT C.*, dbo.LeadHasActivity(c.LeadID, 1,@UserId,@IsAdmin) as LeadHasActivity
FROM #tmptbl2 C
WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)

SELECT a.StatusID, a.Status, count(a.StatusID) As STATUS_COUNT,
ISNULL(a.Value,0) as Value,
ISNULL(a.Qty,0) as Qty,
(CASE WHEN @ShowWeightedForecast = 1
THEN (CASE WHEN a.Probability IS NOT NULL AND a.Value IS NOT NULL
THEN

(CASE WHEN ISNUMERIC((SELECT top 1 item  
FROM dbo.SplitString(a.Probability, '%')  
WHERE RTRIM(item) <> '')) = 1

THEN
(ISNULL(a.Value,0) *
(SELECT top 1 item  
FROM dbo.SplitString(a.Probability, '%')  
WHERE RTRIM(item) <> '')) / 100
ELSE 0 END)
ELSE 0 END)
ELSE
0
END)
as WeightedForecast,

(CASE WHEN @ShowWeightedForecast = 1
THEN (CASE WHEN a.Probability IS NOT NULL AND a.Qty IS NOT NULL
THEN

(CASE WHEN ISNUMERIC((SELECT top 1 item  
FROM dbo.SplitString(a.Probability, '%')  
WHERE RTRIM(item) <> '')) = 1

THEN
(ISNULL(a.Qty,0) *
(SELECT top 1 item  
FROM dbo.SplitString(a.Probability, '%')  
WHERE RTRIM(item) <> '')) / 100
ELSE 0 END)
ELSE 0 END)
ELSE
0
END)
as WeightedQty

FROM #tmptbl2 a
GROUP BY a.StatusID,a.Value, a.Status,a.Probability,a.Qty
Drop Table #tmptbl2
END

--If (OBJECT_ID('tempdb..#tmptbl') Is Not Null)
--Begin
--Drop Table #tmptbl
--End

END

SET ARITHABORT OFF
GO