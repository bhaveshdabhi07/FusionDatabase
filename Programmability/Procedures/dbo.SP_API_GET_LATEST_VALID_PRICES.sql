SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_GET_LATEST_VALID_PRICES]
(
	@Date datetime
)

AS

If (ISNULL(@Date,'') = '')
BEGIN
	Set @Date = GetDate()
END

--Created By	:	Freddy Schlechter
--Created Date	:	15/08/2022

Select 
	ASP.StockPriceId,
	ASP.StockId,
	AST.StockCode,
	ASP.DivisionId,
	L.Value as [DivisionValue],
	ASP.CostPriceEx,
	ASP.Markup,
	ASP.MinSellingPriceEx,
	ASP.NeverExpire,
	ASP.PriceCategoryID,
	P.Value as [PriceCategoryValue],
	ASP.SellingPriceEx as [PriceEx],
	ASP.ValidFrom,
	ASP.ValidTo
From AccStockPrice ASP
Left Join AccStock AST
ON ASP.StockID = AST.StockID
Left Join Lookup L
ON ASP.DivisionId = L.LookupID
Left Join Lookup P
ON ASP.PriceCategoryID = P.LookupID
Where ASP.ValidFrom < DateAdd(day,1,@Date) AND ASP.ValidTo > DateAdd(day,1,@Date)
GO