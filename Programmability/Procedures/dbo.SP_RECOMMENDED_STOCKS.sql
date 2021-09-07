SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_RECOMMENDED_STOCKS]
@Start AS BIGINT,
@Length AS BIGINT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@UserID int,
@EntityID int,
@TextSearch as Nvarchar(max)
AS
--Created by : BHAVESH DABHI
--Created date : 2020/11/06	
--Modified by : 	
--Last modified : 
--Comments    : 

DECLARE @UserStockTypes VARCHAR(1000) = (SELECT TOP 1 ISNULL(Producttypes,'') FROM USers WHERE UserID = @UserID)
DECLARE @UserStockSubTypes VARCHAR(1000) = (SELECT TOP 1 ISNULL(Productsubtypes,'') FROM USers WHERE UserID = @UserID)

if @Length = -1 Set @Length = 9223372036854775807 
Declare @Count int=0


Declare @StockList Table
(
EntityStockRecommendID int,
ID bigint,
[RowCount] int,
StockCode varchar(5000),
StockDescription varchar(5000),
TypeName varchar(5000),
SubTypeName varchar(5000),
Qty float,
SellingPriceEx float,
SellingPriceInclVat float,
StockImage varchar(5000),
ContainerID bigint,
Tax decimal(18,2)
)

INSERT INTO @StockList
SELECT
ESR.EntityStockRecommendID,
	STK.StockID, 
	0,
	STK.StockCode, 
	STK.StockDescription, 
	t.Value as TypeName,
	st.Value as SubTypeName,
	ISNULL(ESR.Qty,0) as Qty,
	ISNULL(SP.SellingPriceEx,0) as SellingPriceEx,
	((ISNULL(SP.SellingPriceEx,0)) * (isnull(TT.TaxPercentage ,TTT.TaxPercentage) / 100 + 1)) as [SellingPriceInclVat],  
	STK.StockImage,
	CAST(LLC.LinkLookupID as bigint) as [ContainerID],
	ISNULL(TT.TaxPercentage,TTT.TaxPercentage) as Tax
FROM EntityStockRecommended ESR
JOIN AccStock STK on ESR.StockID = STK.StockID
--Get all containers that this user is allowed to see (based on division):
JOIN (SELECT Distinct LinklookupID, LinkedTo, Value, LinkedTo2 FROM LinkLookup where class = 'StockContainer' and LinkedTo in (SELECT divisionid from UserDivisions where userID  = @UserID)) LLC
on LLC.LinkLookupID = ESR.ContainerID
LEFT JOIN ( SELECT  StockId, CostPriceEx as [CostPriceEx], (SellingPriceEx) as [SellingPriceEx], (MinSellingPriceEx ) as [MinSellingPriceEx], DivisionID, PriceCategoryID FROM AccStockPrice WHERE (ISNULL(NeverExpire,0) = 1 OR GETDATE() BETWEEN ValidFrom AND ValidTo)) SP
	ON STK.StockID = SP.StockID AND LLC.LinkedTo = SP.DivisionId 
left join Lookup t on ESR.TypeID = t.LookupID
left join Lookup st on ESR.SubTypeID = st.LookupID
LEFT JOIN (SELECT Top 1 EntityID, TaxTypeID,Currency, CreditLimit, PriceListID  FROM Entity WHERE EntityID = @EntityID ) E  
 ON E.EntityID = @EntityID 
LEFT JOIN AccTaxType TT   
 ON E.TaxTypeID = TT.TaxTypeID   
LEFT JOIN AccTaxType TTT   
 ON  TTT.IsDefault = 1   
WHERE 
(isnull(STK.IsHidden,0) = 0)
AND ((CharIndex(',' + convert(varchar, STK.StockType) + ',' ,  ',' + @UserStockTypes + ',') > 0) OR @UserStockTypes = '')
AND ((CharIndex(',' + convert(varchar, STK.StockID) + ',' ,  ',' + @UserStockSubTypes + ',') > 0) OR @UserStockSubTypes = '')
AND ESR.EntityID = @EntityID
AND (@TextSearch IS NULL OR STK.StockCode LIKE '%'+@TextSearch+'%' OR STK.StockDescription LIKE '%'+@TextSearch+'%' OR t.Value LIKE '%'+@TextSearch+'%' OR st.Value LIKE '%'+@TextSearch+'%')


set @Count = (select COUNT(ID) from @StockList)

update @StockList
set [RowCount] = @Count



select * from @StockList q
order by
CASE WHEN @SortBy = 0 AND @SortOrder is null
THEN ID END DESC,
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'
THEN StockCode END ASC,
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'
THEN StockCode END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'
THEN StockDescription END ASC,
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'
THEN StockDescription END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'
THEN TypeName END ASC,
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'
THEN TypeName END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'asc'
THEN SubTypeName END ASC,
  CASE WHEN @SortBy = 4 AND @SortOrder = 'desc'
THEN SubTypeName END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'asc'
THEN Qty END ASC,
  CASE WHEN @SortBy = 5 AND @SortOrder = 'desc'
THEN Qty END DESC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'asc'
THEN SellingPriceEx END ASC,
  CASE WHEN @SortBy = 6 AND @SortOrder = 'desc'
THEN SellingPriceEx END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'asc'
THEN SellingPriceInclVat END ASC,
  CASE WHEN @SortBy = 7 AND @SortOrder = 'desc'
THEN SellingPriceInclVat END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY


select
SUM(stk.SellingPriceEx * ISNULL(stk.Qty,0)) as TotalExcl,    
SUM(stk.SellingPriceInclVat * ISNULL(stk.Qty,0)) as TotalIncl,    
SUM(stk.Qty) as TotalQty
from @StockList stk
GO