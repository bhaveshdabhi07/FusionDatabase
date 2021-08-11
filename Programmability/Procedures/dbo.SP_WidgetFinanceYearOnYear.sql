SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO





CREATE PROCEDURE [dbo].[SP_WidgetFinanceYearOnYear] (
@UserID NVARCHAR(MAX),
@WidgetName varchar(5000),
@StartDate datetime,
@EndDate datetime,
@DivisionID NVARCHAR(MAX),
@BusinessUnit NVARCHAR(MAX),
@ReportCateGoryID NVARCHAR(MAX)
)

-------------------------------------------------------
--Created By:  Freddy Schlechter
--Created Date: 2020/04/20
--Modified By: Freddy Schlechter
--Modified Date: 2020/04/20
--Comment:  
-------------------------------------------------------

AS

BEGIN
IF (@WidgetName = 'Invoice')
BEGIN
SELECT
      YEAR(DM.DateCompleted) as [Year],
      MONTH(DM.DateCompleted) as [Month],
      DATENAME(MONTH,DM.DateCompleted) as [MonthName],
      CONVERT(decimal(18,2),ISNULL(Sum((PriceEx/ROE) * Qty * ((100 - isnull(Discperc,0))/100)),0)) as Total
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL CED
      ON CED.DocID = DM.DocID
Left Join UserReportCategories UR
ON DM.SalesRepID = UR.UserID
WHERE (DM.DocStatus = 'Completed') AND (DM.DocType = 'Invoice') AND
(CAST(DM.DateCompleted as date) >= CAST(@StartDate as date) AND CAST(DM.DateCompleted as date) <= CAST(@EndDate as date)) AND
(@DivisionID IS NULL OR CharIndex(',' + convert(varchar, DM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0) AND
(@UserID IS NULL OR CharIndex(',' + convert(varchar, DM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0) AND
(@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar, UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
GROUP BY
      YEAR(DM.DateCompleted),
      MONTH(DM.DateCompleted),
      DATENAME(MONTH,DM.DateCompleted)
      --isnull(ROE,1)
--ORDER BY
--      MONTH(DM.DateCompleted),
--      YEAR(DM.DateCompleted)

UNION ALL

SELECT
      YEAR(DM.DateCompleted) as [Year],
      MONTH(DM.DateCompleted) as [Month],
      DATENAME(MONTH,DM.DateCompleted) as [MonthName],
      CONVERT(decimal(18,2),ISNULL(Sum((PriceEx/ROE) * Qty * ((100 - isnull(Discperc,0))/100)),0)) as Total
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL CED
      ON CED.DocID = DM.DocID
Left Join UserReportCategories UR
	ON DM.SalesRepID = UR.UserID
WHERE (DM.DocStatus = 'Completed') AND (DM.DocType = 'Invoice') AND
        (CAST(DM.DateCompleted as date) >= CAST(DATEADD(YEAR,-1,@StartDate) as date) AND CAST(DM.DateCompleted as date) <= CAST(DATEADD(YEAR,-1,@EndDate) as date)) AND
(@DivisionID IS NULL OR CharIndex(',' + convert(varchar, DM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0) AND
(@UserID IS NULL OR CharIndex(',' + convert(varchar, DM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0) AND
(@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar, UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
GROUP BY
      YEAR(DM.DateCompleted),
      MONTH(DM.DateCompleted),
      DATENAME(MONTH,DM.DateCompleted)
      --isnull(ROE,1)
--ORDER BY
--      MONTH(DM.DateCompleted),
--      YEAR(DM.DateCompleted)

UNION ALL

SELECT
      YEAR(DM.DateCompleted) as [Year],
      MONTH(DM.DateCompleted) as [Month],
      DATENAME(MONTH,DM.DateCompleted) as [MonthName],
      CONVERT(decimal(18,2),ISNULL(Sum((PriceEx/ROE) * Qty * ((100 - isnull(Discperc,0))/100)),0)) as Total
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL CED
      ON CED.DocID = DM.DocID
Left Join UserReportCategories UR
	ON DM.SalesRepID = UR.UserID
WHERE (DM.DocStatus = 'Completed') AND (DM.DocType = 'Invoice') AND
(CAST(DM.DateCompleted as date) >= CAST(DATEADD(YEAR,-2,@StartDate) as date) AND CAST(DM.DateCompleted as date) <= CAST(DATEADD(YEAR,-2,@EndDate) as date)) AND
(@DivisionID IS NULL OR CharIndex(',' + convert(varchar, DM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0) AND
(@UserID IS NULL OR CharIndex(',' + convert(varchar, DM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0) AND
(@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar, UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
GROUP BY
      YEAR(DM.DateCompleted),
      MONTH(DM.DateCompleted),
      DATENAME(MONTH,DM.DateCompleted)
     -- isnull(ROE,1)
ORDER BY
      MONTH(DM.DateCompleted),
      YEAR(DM.DateCompleted)

END

IF (@WidgetName = 'PaymentReceipt')
BEGIN
SELECT
      YEAR(DM.DateCompleted) as [Year],
      MONTH(DM.DateCompleted) as [Month],
      DATENAME(MONTH,DM.DateCompleted) as [MonthName],
      CONVERT(decimal(18,2),ISNULL(Sum((PriceEx/ROE) * Qty * ((100 - isnull(Discperc,0))/100)),0)) as Total
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL CED
      ON CED.DocID = DM.DocID
Left Join UserReportCategories UR
	ON DM.SalesRepID = UR.UserID
WHERE (DM.DocStatus = 'Completed') AND (DM.DocType = 'Payment Receipt') AND
       (CAST(DM.DateCompleted as date) >= CAST(@StartDate as date) AND CAST(DM.DateCompleted as date) <= CAST(@EndDate as date)) AND
(@DivisionID IS NULL OR CharIndex(',' + convert(varchar, DM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0) AND
(@UserID IS NULL OR CharIndex(',' + convert(varchar, DM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0) AND
(@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar, UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
GROUP BY
      YEAR(DM.DateCompleted),
      MONTH(DM.DateCompleted),
      DATENAME(MONTH,DM.DateCompleted)
      --isnull(ROE,1)
--ORDER BY
--      MONTH(DM.DateCompleted),
--      YEAR(DM.DateCompleted)

UNION ALL

SELECT
      YEAR(DM.DateCompleted) as [Year],
      MONTH(DM.DateCompleted) as [Month],
      DATENAME(MONTH,DM.DateCompleted) as [MonthName],
      CONVERT(decimal(18,2),ISNULL(Sum((PriceEx/ROE) * Qty * ((100 - isnull(Discperc,0))/100)),0)) as Total
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL CED
      ON CED.DocID = DM.DocID
Left Join UserReportCategories UR
	ON DM.SalesRepID = UR.UserID
WHERE (DM.DocStatus = 'Completed') AND (DM.DocType = 'Payment Receipt') AND
        (CAST(DM.DateCompleted as date) >= CAST(DATEADD(YEAR,-1,@StartDate) as date) AND CAST(DM.DateCompleted as date) <= CAST(DATEADD(YEAR,-1,@EndDate) as date)) AND
(@DivisionID IS NULL OR CharIndex(',' + convert(varchar, DM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0) AND
(@UserID IS NULL OR CharIndex(',' + convert(varchar, DM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0) AND
(@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar, UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
GROUP BY
      YEAR(DM.DateCompleted),
      MONTH(DM.DateCompleted),
      DATENAME(MONTH,DM.DateCompleted)
      --isnull(ROE,1)
--ORDER BY
--      MONTH(DM.DateCompleted),
--      YEAR(DM.DateCompleted)

UNION ALL

SELECT
      YEAR(DM.DateCompleted) as [Year],
      MONTH(DM.DateCompleted) as [Month],
      DATENAME(MONTH,DM.DateCompleted) as [MonthName],
      CONVERT(decimal(18,2),ISNULL(Sum((PriceEx/ROE) * Qty * ((100 - isnull(Discperc,0))/100)),0)) as Total
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL CED
      ON CED.DocID = DM.DocID
Left Join UserReportCategories UR
	ON DM.SalesRepID = UR.UserID
WHERE (DM.DocStatus = 'Completed') AND (DM.DocType = 'Payment Receipt') AND
        (CAST(DM.DateCompleted as date) >= CAST(DATEADD(YEAR,-2,@StartDate) as date) AND CAST(DM.DateCompleted as date) <= CAST(DATEADD(YEAR,-2,@EndDate) as date)) AND
(@DivisionID IS NULL OR CharIndex(',' + convert(varchar, DM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0) AND
(@UserID IS NULL OR CharIndex(',' + convert(varchar, DM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0) AND
(@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar, UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
GROUP BY
      YEAR(DM.DateCompleted),
      MONTH(DM.DateCompleted),
      DATENAME(MONTH,DM.DateCompleted)
     -- isnull(ROE,1)
ORDER BY
      MONTH(DM.DateCompleted),
      YEAR(DM.DateCompleted)

END


IF (@WidgetName = 'CreditNote')
BEGIN
SELECT
      YEAR(DM.DateCompleted) as [Year],
      MONTH(DM.DateCompleted) as [Month],
      DATENAME(MONTH,DM.DateCompleted) as [MonthName],
      CONVERT(decimal(18,2),ISNULL(Sum((PriceEx/ROE) * Qty * ((100 - isnull(Discperc,0))/100)),0)) as Total
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL CED
      ON CED.DocID = DM.DocID
Left Join UserReportCategories UR
	ON DM.SalesRepID = UR.UserID
WHERE (DM.DocStatus = 'Completed') AND (DM.DocType = 'Credit Note') AND
       (CAST(DM.DateCompleted as date) >= CAST(@StartDate as date) AND CAST(DM.DateCompleted as date) <= CAST(@EndDate as date)) AND
(@DivisionID IS NULL OR CharIndex(',' + convert(varchar, DM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0) AND
(@UserID IS NULL OR CharIndex(',' + convert(varchar, DM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0) AND
(@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar, UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
GROUP BY
      YEAR(DM.DateCompleted),
      MONTH(DM.DateCompleted),
      DATENAME(MONTH,DM.DateCompleted)
      --isnull(ROE,1)
--ORDER BY
--      MONTH(DM.DateCompleted),
--      YEAR(DM.DateCompleted)

UNION ALL

SELECT
      YEAR(DM.DateCompleted) as [Year],
      MONTH(DM.DateCompleted) as [Month],
      DATENAME(MONTH,DM.DateCompleted) as [MonthName],
      CONVERT(decimal(18,2),ISNULL(Sum((PriceEx/ROE) * Qty * ((100 - isnull(Discperc,0))/100)),0)) as Total
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL CED
      ON CED.DocID = DM.DocID
Left Join UserReportCategories UR
	ON DM.SalesRepID = UR.UserID
WHERE (DM.DocStatus = 'Completed') AND (DM.DocType = 'Credit Note') AND
(CAST(DM.DateCompleted as date) >= CAST(DATEADD(YEAR,-1,@StartDate) as date) AND CAST(DM.DateCompleted as date) <= CAST(DATEADD(YEAR,-1,@EndDate) as date)) AND
(@DivisionID IS NULL OR CharIndex(',' + convert(varchar, DM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0) AND
(@UserID IS NULL OR CharIndex(',' + convert(varchar, DM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0) AND
(@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar, UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
GROUP BY
      YEAR(DM.DateCompleted),
      MONTH(DM.DateCompleted),
      DATENAME(MONTH,DM.DateCompleted)
      --isnull(ROE,1)
--ORDER BY
--      MONTH(DM.DateCompleted),
--      YEAR(DM.DateCompleted)

UNION ALL

SELECT
      YEAR(DM.DateCompleted) as [Year],
      MONTH(DM.DateCompleted) as [Month],
      DATENAME(MONTH,DM.DateCompleted) as [MonthName],
      CONVERT(decimal(18,2),ISNULL(Sum((PriceEx/ROE) * Qty * ((100 - isnull(Discperc,0))/100)),0)) as Total
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL CED
      ON CED.DocID = DM.DocID
Left Join UserReportCategories UR
	ON DM.SalesRepID = UR.UserID
WHERE (DM.DocStatus = 'Completed') AND (DM.DocType = 'Credit Note') AND
        (CAST(DM.DateCompleted as date) >= CAST(DATEADD(YEAR,-2,@StartDate) as date) AND CAST(DM.DateCompleted as date) <= CAST(DATEADD(YEAR,-2,@EndDate) as date)) AND
(@DivisionID IS NULL OR CharIndex(',' + convert(varchar, DM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0) AND
(@UserID IS NULL OR CharIndex(',' + convert(varchar, DM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0) AND
(@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar, UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
GROUP BY
      YEAR(DM.DateCompleted),
      MONTH(DM.DateCompleted),
      DATENAME(MONTH,DM.DateCompleted)
     -- isnull(ROE,1)
ORDER BY
      MONTH(DM.DateCompleted),
      YEAR(DM.DateCompleted)

END

END
GO