SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_B2B_SHOP_CART]
(
@EntityID as int,
@PriceCategoryID nvarchar(max) = null,
@UserID as int
)

AS

--Created by		: Bhavesh Dabhi
--Created date		: 2020/10/05 12:00
--Last modified by	: Bhavesh Dabhi
--Last modified date: 2021/03/08 12:00
--Comments			: Resolved the issue of the PriceCategoryID

SET NOCOUNT ON
SET ANSI_WARNINGS OFF


SELECT
	STK.StockID as ID, 
	bsc.ItemID,
	bsc.Qty,
	bsc.PriceType,
	STK.StockCode as [Name], 
	STK.StockDescription as [Description], 
	isnull(TT.TaxPercentage ,TTT.TaxPercentage ) as [Tax],
	(ISNULL(SP.SellingPriceEx,0) / ISNULL(ER.Rate,ERR.Rate)) as [SellingPriceX],
	ISNULL(STK.StockImage,'/Uploads/Stock/NoimageStock.jpg') as StockImage,
	CAST(LLC.LinkLookupID as bigint) as [ContainerID],
	ISNULL(SP.PriceCategoryID,0) AS [PriceCategoryID],
	 isnull(ER.Currency,ERR.Currency) as [Currency]
FROM B2BShopCart bsc
join AccStock STK on bsc.StockID = STK.StockID
LEFT JOIN (SELECT Top 1 EntityID, TaxTypeID,Currency, CreditLimit, PriceListID  FROM Entity WHERE EntityID = @EntityID ) E
	ON E.EntityID = @EntityID 
LEFT JOIN AccTaxType TT 
	ON E.TaxTypeID = TT.TaxTypeID 
LEFT JOIN AccTaxType TTT 
	ON  TTT.IsDefault = 1 
LEFT JOIN (SELECT Distinct LinklookupID, LinkedTo, Value, LinkedTo2 FROM LinkLookup where class = 'StockContainer' and LinkedTo in (SELECT divisionid from UserDivisions where userID  = @UserID)) LLC
	ON LLC.LinkLookupID = bsc.ContainerID
--Get all price lists
LEFT JOIN ( SELECT  StockId, CostPriceEx as [CostPriceEx], (SellingPriceEx) as [SellingPriceEx], (MinSellingPriceEx ) as [MinSellingPriceEx], DivisionID, PriceCategoryID FROM AccStockPrice WHERE (ISNULL(NeverExpire,0) = 1 OR GETDATE() BETWEEN ValidFrom AND ValidTo)) SP
	ON STK.StockID = SP.StockID AND LLC.LinkedTo = SP.DivisionId 
LEFT JOIN ExchangeRates ER  
 ON E.Currency = ER.ExchangeRateID  
 LEFT JOIN ExchangeRates ERR  
 ON ERR.IsDefault = 1 AND 1 = 1
WHERE 
(isnull(STK.IsHidden,0) = 0) 
AND ((CharIndex(',' + convert(varchar, SP.PriceCategoryID) + ',' ,  ',' + @PriceCategoryID + ',') > 0) OR SP.PriceCategoryID is null) 
AND bsc.UserID = @UserID
SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO