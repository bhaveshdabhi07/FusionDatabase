SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_DispatchItems]
AS
SELECT
	DD.DocID,
    DD.LineID,
    CASE
          WHEN ISNULL(DD.ComponentOfLineID, 0) <> 0 THEN '-    '
          ELSE ''
    END + ISNULL(ESC.EntityStockCode, DD.StockCode) AS [Code],
    CASE
          WHEN ISNULL(DD.ComponentOfLineID, 0) <> 0 THEN '-    '
          ELSE ''
    END + ISNULL(ESC.EntityStockDescription, DD.StockDescription) AS [Description]
,CONVERT(VARCHAR, ROUND((DD.Qty), 4)) AS [Qty Dispatched]
,DM.PODSignature1
,DM.PODSignature2
FROM DEBTOR_DETAIL DD
LEFT JOIN (SELECT
          DocID
       ,ROE
       ,EntityID
       ,DivisionID
       ,PreviousDocID
	   ,PODSignature1
	   ,PODSignature2
    FROM DEBTOR_MASTER) DM
    ON DD.DocID = DM.DocID
LEFT JOIN (SELECT
          *
    FROM EntityStockCode) ESC
    ON DD.StockID = ESC.StockID
    AND DM.EntityID = ESC.EntityID
LEFT JOIN (SELECT
          StartDate
       ,EndDate
       ,RentalID
    FROM RENTAL) R
    ON R.RentalID = DD.RentalLineID
GO