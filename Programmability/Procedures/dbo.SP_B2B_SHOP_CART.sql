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
	bsc.Tax,
	bsc.SellingPriceX,
	ISNULL(STK.StockImage,'/Uploads/Stock/NoimageStock.jpg') as StockImage,
	CAST(bsc.ContainerID as bigint) as [ContainerID],
	ISNULL(bsc.PriceCategoryID,0) AS [PriceCategoryID],
	bsc.Currency
FROM B2BShopCart bsc
join AccStock STK on bsc.StockID = STK.StockID

WHERE 
(isnull(STK.IsHidden,0) = 0) 
AND ((CharIndex(',' + convert(varchar, bsc.PriceCategoryID) + ',' ,  ',' + @PriceCategoryID + ',') > 0) OR bsc.PriceCategoryID is null) 
AND bsc.UserID = @UserID
SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO