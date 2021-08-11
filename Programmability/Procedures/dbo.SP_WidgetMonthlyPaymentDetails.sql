SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_WidgetMonthlyPaymentDetails]
@UserID nvarchar(max),
@DivID INT,
@FromDate DATETIME,
@ToDate DATETIME,
@BusinessUnit NVARCHAR(MAX)
AS

SELECT
      YEAR(DM.DateCompleted) as [Year],
      MONTH(DM.DateCompleted) as [Month],
      DATENAME(MONTH,DM.DateCompleted) as [MonthName],
      dbo.fnFormatNumber(sum(PriceEx * qty) / isnull(ROE,1)) as Total
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL CED
      ON CED.DocID = DM.DocID
Left Join Users U
	ON DM.CreatedBy = U.UserID
	Left Join Staff s
	ON U.StaffID = S.StaffID
WHERE (DM.DocStatus = 'Completed') AND (DM.DocType = 'Payment Receipt') AND
        (DM.DateCompleted >= @FromDate AND DM.DateCompleted <= @ToDate) AND
        (DM.DivisionID = @DivID OR @DivID is null) AND
		(@UserID is null OR CharIndex(',' + convert(varchar, DM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0)
		AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
GROUP BY
      YEAR(DM.DateCompleted),
      MONTH(DM.DateCompleted),
      DATENAME(MONTH,DM.DateCompleted),
      isnull(ROE,1)
ORDER BY
      MONTH(DM.DateCompleted),
      YEAR(DM.DateCompleted)
GO