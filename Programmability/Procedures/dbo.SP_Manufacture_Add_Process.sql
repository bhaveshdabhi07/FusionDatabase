SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Manufacture_Add_Process]
(@LineID bigint)

AS

--Created by : Hal Fynn
--Created date : 2017/10/06 14:04
--Last modified : 2017/10/07 13:43

INSERT INTO AccMANUFACTURE_PROCESS( DocID, ManufType, MaterialLineID, IsExternalContractor, SupplierID, ManufDesc, DurationInMins, DurationInMinsPerUnit, ProcessStep)
SELECT
MM.DocID,
MT.ManufType,
@LineID,
MT.IsExternalContractor,
MT.SupplierID,
MT.ManufDesc,
MT.DurationInMins,
MT.DurationInMinsPerUnit,
MT.ProcessStep
FROM AccMANUFACTURE_MATERIALS MM
LEFT JOIN (SELECT * FROM AccSTOCK_ManufType ) MT
ON MM.StockID =MT.StockID
LEFT JOIN (SELECT StockManufTypeID, ManufType  FROM AccMANUFACTURE_PROCESS WHERE MaterialLineID = @LineID) MP
ON MT.ManufType like MP.ManufType
WHERE MM.LineID = @LineID
AND MP.StockManufTypeID is null
AND MT.StockManufTypeID is not  null
ORDER BY MT.ProcessStep
GO