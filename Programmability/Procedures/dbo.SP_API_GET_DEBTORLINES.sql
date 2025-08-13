SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_GET_DEBTORLINES]
(
	@DocID bigint
)

AS

--Created By	:	Freddy
--Created Date	:	2022-06-23

--DECLARE @DocID bigint = 41938

Select
	DD.LineID,
	ISNULL(DD.DocID,0) as DocID,
	ISNULL(DD.StockID,0) as [StockID],
	ISNULL(AST.StockCode,GL.GLCode) as [ItemCode],
	ISNULL(AST.StockDescription, L.Value) as [ItemDescription],
	ISNULL(DD.Qty,0) as [Qty],
	ISNULL(DD.PriceCategoryID,0) as [PriceCategoryID],
	ISNULL(PR.Value,'') as [PriceCategory],
	ISNULL(DD.CostPriceEx,0) as CostPriceEx,
	ISNULL(DD.PriceEx,0) as PriceEx,
	ISNULL(DD.DiscPerc,0) as [DiscPerc],
	ISNULL(DD.Tax,0) as [TaxPerc],
	ISNULL(TT.TaxTypeName,'') as [TaxType],
	ISNULL(DD.TaxTypeID,0) as [TaxTypeID],
	ISNULL(DD.Comments,'') as [Comments],
	ISNULL(DD.ContainerID,0) as ContainerID,
	ISNULL(CON.Value,'') as [Container],
	ISNULL(DD.DivisionID,0) as [DivisionID],
	ISNULL(DIV.Value,'') as [Division],
	ISNULL(DD.ReportCategoryID,0) as ReportCategoryID,
	ISNULL(RC.Value,'') as [ReportCategory],
	ISNULL(DD.GroupName,'') as [GroupName],
	ISNULL(DD.WaybillNum,'') as [WaybillNum],
	DD.ETADate,
	ISNULL(DD.SerialNumber,'') as [SerialNumber],
From DEBTOR_DETAIL DD
Left Join AccStock AST
ON DD.StockID = AST.StockID
Left Join AccTaxType TT
ON DD.TaxTypeID = TT.TaxTypeID
Left Join AccGLCode GL
ON DD.StockID = -1 * GL.GLCodeID
Left Join Lookup L
ON GL.GLCategoryID = L.LookupID
Left Join Lookup PR
ON DD.PriceCategoryID = PR.LookupID
Left Join LinkLookup CON
ON DD.ContainerID = CON.LinkLookupID
Left Join Lookup DIV
ON DD.DivisionID = DIV.LookupID
Left Join Lookup RC
ON DD.ReportCategoryID = RC.LookupID
Where DD.DocID = @DocID
GO