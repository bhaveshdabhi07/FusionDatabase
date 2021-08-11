SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_WidgetQuoteSummaryDetails]
@UserID INT,
@DivID INT,
@FromDate DATETIME,
@ToDate DATETIME
AS

SELECT
      YEAR(CEM.DateCompleted) as [Year],
      MONTH(CEM.DateCompleted) as [Month],
      DATENAME(MONTH,CEM.DateCompleted) as [MonthName],
      dbo.fnFormatNumber(sum(PriceEx * qty) / isnull(ROE,1)) as Total
FROM COST_ESTIMATE_MASTER CEM
LEFT JOIN COST_ESTIMATE_DETAIL CED
      ON CED.DocID = CEM.DocID
Left Join (Select MAX(NewDocStatus) as DocStatus,MAX(DateChanged) as DateChanged, DocID From COST_ESTIMATE_STATUS_LOG Where NewDocStatus = 'Accepted' Group by DocID) CS
	  ON CEM.DocID = CS.DocID
WHERE (CEM.DocStatus = 'Accepted' OR CEM.DocStatus = 'Completed') AND
        (CEM.DateRevised IS NULL) AND
        (CS.DateChanged >= @FromDate AND CS.DateChanged <= @ToDate) AND
        (CEM.DivisionID = @DivID OR @DivID is null) AND
        (CEM.SalesRepID = @UserID OR @UserID is null)
GROUP BY
      YEAR(CEM.DateCompleted),
      MONTH(CEM.DateCompleted),
      DATENAME(MONTH,CEM.DateCompleted),
      isnull(ROE,1)
ORDER BY
      MONTH(CEM.DateCompleted),
      YEAR(CEM.DateCompleted)
GO