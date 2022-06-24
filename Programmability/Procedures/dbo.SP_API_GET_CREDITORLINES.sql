SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_GET_CREDITORLINES]
(
	@DocID bigint
)

AS

--Created By	:	Freddy
--Created Date	:	2022-06-23

--DECLARE @DocID bigint = 41938

Select
	DD.LineID,
	DD.DocID,
	DD.StockID,
	ISNULL(AST.StockCode,GL.GLCode) as [ItemCode],
	ISNULL(AST.StockDescription, L.Value) as [ItemDescription],
	DD.Qty,
	DD.PriceCategoryID,
	PR.Value as [PriceCategory],
	DD.CostPriceEx,
	DD.PriceEx,
	DD.DiscPerc,
	DD.Tax as [TaxPerc],
	TT.TaxTypeName as [TaxType],
	DD.Comments,
	DD.ContainerID,
	CON.Value as [Container],
	DD.DivisionID,
	DIV.Value as [Division],
	DD.ReportCategoryID,
	RC.Value as [ReportCategory]
From CREDITOR_DETAIL DD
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