SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_WidgetMonthlyInvoiceDetails]
@UserID INT,
@DivID INT,
@FromDate DATETIME,
@ToDate DATETIME
AS

SELECT
      YEAR(DM.DateCompleted) as [Year],
      MONTH(DM.DateCompleted) as [Month],
      DATENAME(MONTH,DM.DateCompleted) as [MonthName],
      dbo.fnFormatNumber(sum(PriceEx * qty) / isnull(ROE,1)) as Total
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL CED
      ON CED.DocID = DM.DocID
WHERE (DM.DocStatus = 'Completed') AND (DM.DocType = 'Invoice') AND
        (DM.DateCompleted >= @FromDate AND DM.DateCompleted <= @ToDate) AND
        (DM.DivisionID = @DivID OR @DivID is null) AND
        (DM.SalesRepID = @UserID OR @UserID is null)
GROUP BY
      YEAR(DM.DateCompleted),
      MONTH(DM.DateCompleted),
      DATENAME(MONTH,DM.DateCompleted),
      isnull(ROE,1)
ORDER BY
      MONTH(DM.DateCompleted),
      YEAR(DM.DateCompleted)
GO