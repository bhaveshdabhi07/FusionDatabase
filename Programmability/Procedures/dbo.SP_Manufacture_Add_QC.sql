SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Manufacture_Add_QC]
(@LineID bigint)

AS

--Created by : Hal Fynn
--Created date : 2017/10/06 14:09
--Last modified : 2017/10/07 13:44

INSERT INTO AccMANUFACTURE_QC( DocID,ComponentOfLineID,TestName,MinVal,TypVal,MaxVal,UOM)
SELECT
MM.DocID,
@LineID,
MQC.TestName,
MQC.MinVal,
MQC.TypVal,
MQC.MaxVal,
MQC.UOM
FROM AccMANUFACTURE_MATERIALS MM
LEFT JOIN (SELECT * FROM AccSTOCK_ManufQC ) MQC
ON MM.StockID =MQC.StockID
LEFT JOIN (SELECT *  FROM AccMANUFACTURE_QC WHERE ComponentOfLineID = @LineID) M
ON MQC.TestName like M.TestName
WHERE MM.LineID = @LineID
AND M.ManufQCID is null
AND MQC.QCID is not null
ORDER BY MQC.QCID
GO