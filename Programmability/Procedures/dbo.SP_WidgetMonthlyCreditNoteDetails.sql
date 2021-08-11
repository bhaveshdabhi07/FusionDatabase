SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_WidgetMonthlyCreditNoteDetails]
@UserID nvarchar(max),
@DivID nvarchar(max),
@FromDate DATETIME,
@ToDate DATETIME,
@ReportCategoryID nvarchar(max)
AS

SELECT
     DATENAME(MONTH,DM.DateCompleted) + ' - '+ CONVERT(varchar,YEAR(DM.DateCompleted)) as [name],
      CONVERT(decimal(18,2),sum(PriceEx * qty) / isnull(ROE,1)) as y
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL CED
      ON CED.DocID = DM.DocID
Left Join UserReportCategories UR
	ON DM.SalesRepID = UR.UserID
WHERE (DM.DocStatus = 'Completed') AND (DM.DocType = 'Credit Note') AND
        (CAST(DM.DateCompleted as date) >= CAST(@FromDate as date) AND CAST(DM.DateCompleted as date) <= CAST(@ToDate as date)) AND
(@DivID IS NULL OR CharIndex(',' + convert(varchar, DM.DivisionID) +',' ,  ',' + @DivID + ',') > 0) AND
(@UserID IS NULL OR CharIndex(',' + convert(varchar, DM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0) AND
(@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar, UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
GROUP BY
      YEAR(DM.DateCompleted),
      MONTH(DM.DateCompleted),
      DATENAME(MONTH,DM.DateCompleted),
      isnull(ROE,1)
ORDER BY
      MONTH(DM.DateCompleted),
      YEAR(DM.DateCompleted)
GO