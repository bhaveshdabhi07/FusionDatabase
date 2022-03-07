SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[DealsCommissionReport]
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
@Status nvarchar(max) = NULL ,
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
@PreSalesRepId nvarchar(max)=null,
@LeadGenerator nvarchar(max)=null,
@TeleSalesRep nvarchar(max)=null,
@ShowWeightedForecast bit = null,
@SalesboardID int = null,
@TimelineStatus nvarchar(max) = '0',
@TimelineDateFrom datetime = null,
@TimelineDateTo datetime = null,
@RejectReasonIDs nvarchar(max)=null
)
AS
BEGIN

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

SELECT 
LD.LeadID AS LeadID,
EN.Company As Client,
EC.FirstName AS ContactFirstname,
EC.Surname AS ContactSurname,
LD.SalesConsID AS SalesConsultantID,
SALREP.FirstName AS SalesConsultantFirstname,
SALREP.Surname AS SalesConsultantSurname,
CostDetails.StockCode As StockCode,
CostDetails.StockDescription As StockDescription,
CostDetails.Qty As StockQty,
CostDetails.PriceEx As PriceEx,
CostDetails.Qty * CostDetails.PriceEx As TotalEx,
StatusLookup.LookupID as StatusID,
StatusLookup.Value as [Status],
(select max([Date]) from LeadStatusLog ls
where ls.LeadID = LD.LeadID) as StatusDate,
CostProb.Value as CostProbability,
ind.Value as InboundAgent,
PSALES.FirstName + ' ' + PSALES.Surname AS ConversionConsultant,
EN.accountnum as AccountNumber
from
dbo.LeadDetails AS LD
LEFT OUTER JOIN dbo.Entity AS EN ON LD.EntityID = EN.EntityID
LEFT OUTER JOIN dbo.Staff AS SALREP ON LD.SalesConsID = SALREP.StaffID
LEFT OUTER JOIN dbo.Users AS SALREP1 ON SALREP.StaffID = SALREP1.StaffID
LEFT OUTER JOIN dbo.Staff AS PSALES ON LD.SalesPresalesID = PSALES.StaffID
LEFT OUTER JOIN dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID
LEFT OUTER JOIN dbo.Lookup AS StatusLookup ON LD.StatusID = StatusLookup.LookupID
LEFT OUTER JOIN dbo.Deal_CostDetails As CostDetails On LD.LeadID = CostDetails.DealID 
LEFT OUTER JOIN dbo.Lookup As CostProb On CostDetails.CostProbabilityID = CostProb.LookupID 
LEFT OUTER JOIN dbo.Lookup As ind On EC.IndustryID = ind.LookupID 

WHERE 1=1

AND LD.isDeal = 1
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
AND (@SalesRep = '0' OR (CharIndex(',' + convert(nvarchar,LD.SalesConsID ) +',' ,  ',' + @SalesRep + ',') > 0))
AND (@LeadForm ='0' OR CHARINDEX(','+convert(varchar,LD.LeadFromID)+',' , ',' +@LeadForm + ',')>0)
AND (@Probability = '0' OR CHARINDEX(','+convert(varchar,LD.ProbabilityID)+',',','+@Probability+',')>0)
AND (@Status ='0' or CHARINDEX(','+ convert(varchar,LD.StatusID)+',',','+@Status+',')>0)
AND (@FilterStatus IS NULL OR StatusLookup.Value = @FilterStatus)
AND (@SalesboardID IS NULL OR LD.SalesboardID = @SalesboardID)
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

AND (@PreSalesRepId = '0' OR CharIndex(',' + convert(varchar,LD.SalesPresalesID ) +',' ,  ',' + @PreSalesRepId + ',') > 0)
AND (@TeleSalesRep = '0' OR CharIndex(',' + convert(varchar,LD.SalesTeleID ) +',' ,  ',' + @TeleSalesRep + ',') > 0)
AND (@RejectReasonIDs = '0' OR CharIndex(',' + convert(varchar,LD.RejectReasonID ) +',' ,  ',' + @RejectReasonIDs + ',') > 0)
AND (@LeadGenerator = '0' OR CharIndex(',' + convert(varchar,LD.SaleLeadID ) +',' ,  ',' + @LeadGenerator + ',') > 0)

AND (@TimelineStatus ='0' AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL) OR
(@TimelineStatus !='0' AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatus+',')>0)) OR
(@TimelineStatus ='0' AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE))) OR
(@TimelineStatus !='0' AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where  CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE) AND  CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatus+',')>0))


AND  (@IsAdmin = 1 OR ((@IsSalesManager = 0 AND SALREP1.UserId = @UserId) OR (@IsSalesManager = 1 AND LD.DivisionID IN (select DivisionID from @DivisionIDs))))

END

GO