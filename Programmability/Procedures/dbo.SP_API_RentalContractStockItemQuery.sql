SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_API_RentalContractStockItemQuery]
(
@UserID Bigint, @FilterRentalContractStockItemID bigint, @FilterRentalContractID bigint, @FilterRentalContractNumber varchar(4000) , @FilterStockCode varchar(4000), @FilterStockDescription varchar(4000)
)
AS

--Created by : Hal Fynn
--Created date : 2018/06/07 14:06
--Last modified by : Hal Fynn
--Last modified : 2018/07/09 11:02

SELECT
CD.LineID as [RentalContractStockItemID],
CD.DocID as [RentalContractID],
CD.StockID as [StockItemID],
CD.StockCode as [StockItemCode],
CD.StockDescription as [StockItemDescription],
CD.Qty as [QtyHiredOut],
CR.QtyReturned,
CD.PriceCategoryID,
CD.CostPriceEx,
CD.MarkupPerc as [MarkupPercentage],
CD.PriceEx as [SellingPriceEx],
CD.DiscPerc as [DiscountPercentage],
CD.TaxTypeID,
CD.Tax as [TaxPercentage],
CD.ContainerID,
LLC.Value as [Container],
CD.DivisionID,
CD.RentalLineID,
R.StartDate,
R.EndDate,
R.RentalPeriodType,
'' as [RentalPeriod],
R.Duration
FROM CONTRACT_DETAIL  CD
LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum FROM Projects) P
ON CD.ProjectID = P.ProjectID
LEFT JOIN LinkLookup LLC
ON CD.ContainerID = LLC.LinkLookupID
LEFT JOIN (SELECT * FROM Rental WHERE DocType = 'Contract') R
ON CD.DocID = R.DocID AND CD.LineID = R.LineID
LEFT JOIN (SELECT LineIDS, Sum(Qtys) as [QtyReturned] FROM Contract_Return group by LineIDS) CR
ON R.LineID = CR.LineIDS
WHERE R.RentalID is not null
AND ( CD.LineID = @FilterRentalContractStockItemID OR isnull(@FilterRentalContractStockItemID,0) = 0  )
AND ( CD.Docid =@FilterRentalContractID   OR isnull(@FilterRentalContractID,0) = 0  )
AND ( P.ProjectNum like '%' + @FilterRentalContractNumber + '%' OR isnull(@FilterRentalContractNumber,'') = '' )
AND ( CD.StockCode like '%' + isnull(@FilterStockCode,'') + '%' )
AND ( CD.StockDescription like '%' + isnull(@FilterStockDescription,'') + '%' )
GO