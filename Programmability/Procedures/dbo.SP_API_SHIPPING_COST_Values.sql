SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_SHIPPING_COST_Values]
(
	@DocID bigint
)

as

Select 
	Distinct
	E.EntityID as [SupplierID],
	E.accountnum as [AccountNum],
	E.Company as [Supplier],
	CE.StockID as [CostID],
	AST.StockCode as [CostCode],
	AST.StockDescription as [CostDescription],
	CE.IncludeInLandedCost,
	CE.CalculatedOn,
	CE.Currency,
	CE.ROE,
	CE.UnitRate,
	CE.TotalEstimatedCost
From SHIPPING_COST_ESTIMATE_LINE CE
Left Join SHIPPING_MANIFEST SM
ON CE.ShippingManifestID = SM.ShippingManifestID
Left Join Creditor_Detail CD
ON SM.ShippingManifestID = CD.ShippingDocID
Left Join AccStock AST
ON CE.StockID = AST.StockID
Left Join Entity E
ON CE.SupplierID = E.EntityID
Where CD.Docid = @DocID
GO