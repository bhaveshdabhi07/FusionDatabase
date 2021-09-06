SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Job_APP_GetStockDetails]
(
	@JobID bigint,
	@SearchText varchar(max)
)

AS

----------------------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2021-09-02

----------------------------------------------------

--DECLARE @JobID int = 63490
--DECLARE @SearchText varchar(max) = null

Select 
	CONVERT(bigint,JS.LineID) as [LineID],
	JS.StockID as [stock_id],
	CONVERT(bigint,JS.ProjectID) as [job_id],
	L.Value as [stock_type],
	JS.StockCode as [code],
	JS.StockDescription as [description],
	AST.Barcode as [barcode],
	JS.SerialNumber as [serialno],
	CONVERT(varchar,AST.Additional1) as [additional],
	JS.Qty as [quantity],
	JS.ActQty as [quantity_used],
	JS.PriceEx as [price_ex],
	JS.Comments as comments,
	ISNULL(JS.TaxTypeID,ATT.TaxTypeID) as [tax_type_id],
	ISNULL(JS.Tax,ATT.TaxPercentage) as [Tax_perc],
	JS.ContainerID as [container_id],
	P.DivID as [division_id],
	ISNULL(JS.PriceCategoryID,E.PriceListID) as [PriceCategoryID],
	JS.AssetID as [asset_id],
	JS.CustomFieldID as [CustomFieldID],
	CFV.Value as [CustomPlusFieldValue],
	CFV.Value as [CustomFieldValue]
From Job_Stock JS
Left Join Projects P
ON JS.DocID = P.ProjectID
Left Join Entity E
ON P.EntityID = E.EntityID
Left Join AccTaxType ATT
ON (E.TaxTypeID = ATT.TaxTypeID OR Att.IsDefault = 1)
Left Join (Select MAX(Value) as [Value], EntityID  from CustomFieldValues Group By EntityID) CFV
ON JS.LineID = CFV.EntityID
Left Join AccStock AST
ON JS.STockID = AST.StockID
Left Join Lookup L
ON AST.StockType = L.LookupID

Where JS.DocID = @JobID
GO