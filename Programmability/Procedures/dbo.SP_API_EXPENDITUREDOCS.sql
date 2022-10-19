SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_EXPENDITUREDOCS]
(
	@DateFrom datetime = NULL,
	@DateTo datetime = NULL,
	@DocID bigint = NULL,
	@DocNo bigint = NULL,
	@DocType varchar(100) = NULL,
	@Exported bit = NULL,
	@ExportedDocNo varchar(100) = NULL
)

AS

--Created By	:	Freddy
--Created Date	:	2022-06-23

/*
DECLARE @DateFrom datetime = '2022-01-01'
DECLARE @DateTo datetime = '2022-06-24'
DECLARE @DocID bigint = NULL
DECLARE @DocNo bigint = NULL
DECLARE @DocType varchar(100) = NULL
DECLARE @Exported bit = NULL
DECLARE @ExportedDocNo varchar(100) = NULL
*/

Select
	ISNULL(U.FirstName,'') + ' ' + ISNULL(U.Surname,'') as [CreatedBy],
	EM.DocID,
	EM.DocNo,
	EM.DocType,
	EM.DateCreated,
	EM.DateCompleted,
	EM.DocStatus,
	EM.Currency,
	EM.ROE as [RateOfExchange],
	EM.DivisionID,
	L.Value as [Division],
	EM.FromContainerID,
	FC.Value as [FromContainer],
	EM.ToContainerID,
	TC.Value as [ToContainer],
	EM.StockID,
	EM.StockCode,
	EM.StockDescription,
	EM.Qty,
	ISNULL(SC.SerialNumber,EM.SerialNumber) as [SerialNumber],
	ISNULL(SC.StockBatchID, EM.StockBatchID) as [StockBatchID],
	SB.BatchNumber,
	GL.GLCode as [OverrideGLCode],
	ISNULL(SCV.LastUnitPrice, ISNULL(SCV.CalculatedUnitCost, ISNULL(SC.UnitPurchasePriceEx, EM.CostPriceEx))) as [UnitCost]
From EXPENDITURE_MASTER EM
Left Join Lookup L
ON EM.DivisionID = L.LookupID
Left Join LinkLookup FC
ON EM.FromContainerID = FC.LinkLookupID
Left Join LinkLookup TC
ON EM.ToContainerID = TC.LinkLookupID
Left Join AccStockControl SC
ON EM.DocID = SC.DocID ANd SC.DocType = EM.DocType
Left Join AccStockControlValuation SCV
ON SC.StockControlID = SCV.StockControlID
Left Join AccStockBatch SB
ON EM.StockBatchID = SB.StockBatchID
Left Join AccGLCode GL
ON EM.OverrideGLCodeID = GL.GLCodeID
Left Join Users U
ON EM.CreatedBy = U.UserID
Where EM.DocStatus = 'Completed'
AND EM.DocType IN ('Stock Disbursement','Stock Transfer')
AND (ISNULL(@DocType,'') = '' OR EM.DocType = @DocType)
AND ((@DateFrom IS NULL OR @DateTo IS NULL) OR EM.DateCompleted BETWEEN @DateFrom AND @DateTo)
AND (ISNULL(@Exported,0) = ISNULL(EM.Exported,0))
AND (ISNULL(@ExportedDocNo,'') = '' OR EM.ExportedDoc = @ExportedDocNo)
AND (ISNULL(@DocID,0) = 0 OR EM.DocID = @DocID)
AND (ISNULL(@DocNo,0) = 0 OR EM.DocNo = @DocNo)
GO