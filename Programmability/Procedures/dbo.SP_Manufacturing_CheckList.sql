SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE Procedure [dbo].[SP_Manufacturing_CheckList] (@StockManufTypeID int)
AS

--Created by	:	Hal Fynn
--Created date	:	2017/11/02 11:06
--Last modified	:	2017/11/02 11:06

SELECT 
MM.StockID,
isnull(QCMR.StockChecklistID,0) as [StockChecklistID],
isnull( SC.StockControlID,0) as [StockControlID],
QC.ManufQCID,
MM.StockDescription as [Material], SB.BatchNumber as [Batch No.],SC.Serialnumber as [Serial No.] ,QC.TestName as [Test], MinVal, TypVal, MaxVal, UOM,
isnull(QCMR.CapturedResult,'') as [Reading],
CASE WHEN isnull(QCMR.QCPass,0) = 0 AND isnull(QCMR.QCFail,0) = 0  THEN '' ELSE CASE WHEN QCMR.QCFail = 1 THEN 'Failed' ELSE 'Passed' END END as [Result]
FROM AccMANUFACTURE_QC QC
LEFT JOIN (SELECT * FROM AccMANUFACTURE_MATERIALS ) MM
	ON QC.ComponentOfLineID = MM.LineID 
LEFT JOIN (SELECT Distinct  StockManufTypeID, MaterialLineID  FROM AccMANUFACTURE_PROCESS ) MP
	ON MM.LineID = MP.MaterialLineID 
LEFT JOIN (SELECT StockControlID, DocID,LineID, StockID, StockBatchID, SerialNumber   FROM AccStockControl WHERE DocType = 'Manufacturing' AND Qty > 0 ) SC
	ON QC.DocID =SC.DocID AND QC.ComponentOfLineID = SC.LineID 
LEFT JOIN (SELECT * FROM AccStockBatch ) SB
	ON SC.StockBatchID = SB.StockBatchID 
LEFT JOIN (SELECT * FROM AccStockChecklist ) QCMR
	ON QC.ManufQCID = QCMR.ManufQCID AND SC.StockControlID = QCMR.StockControlID
WHERE  MP.StockManufTypeID = @StockManufTypeID 
ORDER BY   SC.StockControlID Desc,QC.ManufQCID, SB.BatchNumber, SC.SerialNumber
GO