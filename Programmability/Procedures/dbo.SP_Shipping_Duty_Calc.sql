SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Shipping_Duty_Calc] (@DocID bigint,@DocType varchar(500))
AS

--Created by : Hal Fynn
--Created date : 2018/03/21 18:04
--Last modified : 2018/04/26 11:40


SET ANSI_WARNINGS OFF
SET NOCOUNT ON



--Populate the register
INSERT INTO AccDutyTaxRegister (DutyTaxID, DocID, DocType, LineID, StockID,ShippingContainerID, Qty, LandedWeight, CostPriceExFromCustoms, ProcedureID,ClearingAgentID)
SELECT DT.DutyTaxID , CD.DocID, CD.DocType , CD.LineID, CD.StockID , cd.ShippingContainerID ,cd.Qty, isnull(cd.LandedWeight,STK.[UnitWeight]), cd.CostPriceExFromCustoms , CD.ProcedureID, CD.ClearingAgentID
FROM (
SELECT CD.DocID, CM.DocType, CD.LineID, CD.StockID, CD.ContainerID,ShippingDocid as [ShippingContainerID],Qty, LandedWeight, CostPriceExFromCustoms, SHPC.ProcedureID, SM.ClearingAgentID
FROM CREDITOR_DETAIL CD
LEFT JOIN CREDITOR_MASTER CM
ON CD.DocID = CM.DocID
LEFT JOIN (SELECT ShippingContainerID, ProcedureID, ShippingManifestID FROM SHIPPING_CONTAINER) SHPC
ON CD.ShippingDocID = SHPC.ShippingContainerID
LEFT JOIN (SELECT ShippingManifestID,ClearingAgentID FROM SHIPPING_MANIFEST ) SM
ON SHPC.ShippingManifestID = SM.ShippingManifestID

UNION ALL

SELECT EM.DocID, EM.DocType, EM.DocID, EM.StockID, EM.fromContainerID  ,ShippingDocid as [ShippingContainerID],Qty, LandedWeight, CostPriceExFromCustoms, ProcedureID, ClearingAgentID
FROM EXPENDITURE_MASTER EM
) CD
LEFT JOIN ( SELECT DT.*, STKDT.StockID FROM AccDutyTax DT
LEFT JOIN AccStockDutyTax STKDT
ON DT.DutyTaxID = STKDT.DutyTaxID
) DT
ON CD.StockID = DT.StockID
LEFT JOIN (SELECT StockID, (isnull(Weight,0) / 1000) * SoldByToPurchasedByRatio as [UnitWeight]  FROM AccStock) STK
ON CD.StockID = STK.StockID
LEFT JOIN (SELECT distinct Containerid  FROM AccBondedWarehouse) BW
ON CD.ContainerID = BW.ContainerID
LEFT JOIN AccDutyTaxRegister DTR
ON CD.LineID = DTR.LineID AND CD.DocType = DTR.DocType AND CD.DocID = DTR.DocID AND DT.DutyTaxID = DTR.DutyTaxID
WHERE CD.DocType = @DocType AND CD.DocID = @DocID
AND DTR.DutyTaxRegisterID is null
AND  DT.DutyTaxID  is not null


--Update the register's values
UPDATE AccDutyTaxRegister
SET CostPriceExFromCustoms =isnull(CDD.CostPriceExFromCustoms, 0) ,
ShippingContainerID = CDD.ShippingContainerID,
DutyRate = DT.TaxDutyPerc,
DutyValue =
CASE
WHEN DT.CalculatedOnUOM =1 THEN
--Cost
(isnull(DT.[TaxDutyPerc],0) /100 ) * ( isnull(cdd.CostPriceExFromCustoms,0 ) * cdd.Qty )
Else
0
END   * (CASE WHEN isnull(BW.ContainerID,0) = 0 THEN 1 ELSE 0 END ) ,
TaxValue =
CASE
WHEN DT.CalculatedOnUOM =2 THEN
--Weight
(isnull(DT.[TaxDutyPerc],0) ) * (CdD.Qty * isnull(cdd.LandedWeight,0))
ELSE
0
END   * (CASE WHEN isnull(BW.ContainerID,0) = 0 THEN 1 ELSE 0 END )

FROM AccDutyTaxRegister CD
LEFT JOIN  (
SELECT CD.DocID, CM.DocType, CD.LineID, CD.StockID, CD.ContainerID,ShippingDocid as [ShippingContainerID],Qty, LandedWeight, CostPriceExFromCustoms
FROM CREDITOR_DETAIL CD
LEFT JOIN CREDITOR_MASTER CM
ON CD.DocID = CM.DocID
UNION ALL
SELECT EM.DocID, EM.DocType, EM.DocID, EM.StockID, EM.ToContainerID  ,ShippingDocid as [ShippingContainerID],Qty, LandedWeight, CostPriceExFromCustoms
FROM EXPENDITURE_MASTER EM
) CDD
ON CDD.DocID = CD.DocID AND CDD.DocType = CD.DocType AND CDD.LineID = CD.LineID
LEFT JOIN ( SELECT * FROM AccDutyTax DT) DT
ON CD.DutyTaxID = DT.DutyTaxID
LEFT JOIN (SELECT StockID, (isnull(Weight,0) / 1000) * SoldByToPurchasedByRatio as [UnitWeight]  FROM AccStock) STK
ON CD.StockID = STK.StockID
LEFT JOIN (SELECT * FROM SHIPPING_CONTAINER ) SHPC
ON CD.ShippingContainerID = SHPC.ShippingContainerID
LEFT JOIN (SELECT distinct Containerid  FROM AccBondedWarehouse) BW
ON CdD.ContainerID = BW.ContainerID
WHERE CD.DocType = @DocType AND CD.DocID = @Docid

SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO