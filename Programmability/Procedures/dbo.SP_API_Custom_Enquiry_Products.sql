SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_Custom_Enquiry_Products]
(
	@StockTypeID int
)
AS

Select 
	STK.StockId as ID,
	'R ' + ISNULL(Convert(varchar,ASP.SellingPriceEx),'P.O.R') + ' ' + ISNULL(UOM.Value + ' | ','') + ISNULL(L.Value + ' | ','') + ISNULL(STK.StockDescription,'') as NAME
From AccStock STK
Left Join (Select MAX(SellingPriceEx) as [SellingPriceEx], StockId From AccStockPrice Where (GetDate() BETWEEN ValidFrom AND ValidFrom OR NeverExpire = 1) Group By StockId) ASP
ON STK.StockID = ASP.StockID 
Left Join Lookup L
ON STK.ResourceSource = L.LookupID
Left Join Lookup UOM
ON STK.SoldBy = UOM.LookupID
Where STK.StockType = @StockTypeID
GO