SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_RPT_GL_Management2]
AS
SELECT     
[GL Type], 
[Report Category], 
[Division], 
SUM(ISNULL(Actual, 0)) AS [Actual YTD], 
SUM(ISNULL(Budgeted, 0)) AS [Budgeted YTD], 
SUM(CASE WHEN [Month] = MONTH(Getdate()) THEN  ISNULL(Actual, 0) ELSE 0 END) AS [Actual MTD], 
SUM(CASE WHEN [Month] = MONTH(Getdate()) THEN  ISNULL(Budgeted, 0) ELSE 0 END) AS [Budgeted MTD], 
[Year], [Month], [Year/Month]
FROM         
(SELECT     
CASE WHEN GL.Type IN ('INCOME', 'OTHER INCOME', 'COST OF SALES') THEN GL.Type 
ELSE
CASE WHEN LRC.Value like '%Production%' THEN 'PRODUCTION'
WHEN LRC.Value like '%House%' THEN 'HOUSE'
WHEN LRC.Value like '%Finance%' THEN 'FINANCE'
WHEN LRC.Value like '%Sales%' THEN 'SALES'
ELSE 'OTHER'
END
END AS [GL Type], 
CASE WHEN LRC.Value like '%Production%' THEN 'PRODUCTION'
WHEN LRC.Value like '%House%' THEN 'HOUSE'
WHEN LRC.Value like '%Finance%' THEN 'FINANCE'
WHEN LRC.Value like '%Sales%' THEN 'SALES'
ELSE 'OTHER'
END AS [Report Category], 
LD.Value AS Division, 
SUM(CASE WHEN GL.[Type] IN ('Income', 'Other Income', 'Liability', 'Capital') THEN isnull(GL.Cr, 0) - isnull(GL.Dr, 0) ELSE isnull(GL.Dr, 0) - isnull(GL.Cr, 0) END) AS [Actual], 
0 AS [Budgeted], 
YEAR(GL.DateCompleted) AS [Year], 
MONTH(GL.DateCompleted) AS [Month], 
CONVERT(varchar, YEAR(GL.DateCompleted)) + '/' + CONVERT(varchar, MONTH(GL.DateCompleted)) AS [Year/Month]
   FROM          dbo.fn_GL_Report() AS GL LEFT OUTER JOIN
                              (SELECT     LookupID, Value
                                FROM          dbo.Lookup) AS LD ON GL.DivisionID = LD.LookupID LEFT OUTER JOIN
                              (SELECT     StockID, StockCode, StockDescription
                                FROM          dbo.AccStock) AS STK ON GL.StockID = STK.StockID LEFT OUTER JOIN
                              (SELECT     LookupID, Value
                                FROM          dbo.Lookup AS Lookup_1) AS LRC ON GL.ReportCategoryID = LRC.LookupID LEFT OUTER JOIN
                              (SELECT     GLCodeID, GLCategoryID, GLType, DivisionID, GLCode, GLNotes
                                FROM          dbo.AccGLCode) AS GC ON (GL.DivisionID = GC.DivisionID OR
                          GC.DivisionID = 0) AND UPPER(GL.Type) = UPPER(GC.GLType) AND GL.JournalID = GC.GLCategoryID
   WHERE GL.DateCompleted BETWEEN (SELECT convert(varchar,YEAR(getdate())) + right(custValue,15)  FROM CRMSetup where [Variable] ='FinStartDate' AND [Description] = 'GenAccSettings') AND getdate()
   GROUP BY GC.GLCode, GL.GL, LRC.Value, LD.Value, GL.Type, YEAR(GL.DateCompleted), MONTH(GL.DateCompleted), CONVERT(varchar, YEAR(GL.DateCompleted)) 
                          + '/' + CONVERT(varchar, MONTH(GL.DateCompleted))
UNION ALL

SELECT     
CASE WHEN GLC.GLType IN ('INCOME', 'OTHER INCOME', 'COST OF SALES') THEN GLC.GLType 
ELSE
CASE WHEN LRC_1.Value like '%Production%' THEN 'PRODUCTION'
WHEN LRC_1.Value like '%House%' THEN 'HOUSE'
WHEN LRC_1.Value like '%Finance%' THEN 'FINANCE'
WHEN LRC_1.Value like '%Sales%' THEN 'SALES'
ELSE 'OTHER'
END
END AS [GL Type], 
CASE WHEN LRC_1.Value like '%Production%' THEN 'PRODUCTION'
WHEN LRC_1.Value like '%House%' THEN 'HOUSE'
WHEN LRC_1.Value like '%Finance%' THEN 'FINANCE'
WHEN LRC_1.Value like '%Sales%' THEN 'SALES'
ELSE 'OTHER'
END AS [Report Category],
LD_1.Value AS Division, 0 AS [Actual], 
ISNULL(B.TotalSellingPriceEx, 0) AS [Budgeted], 
YEAR(B.BudDate) AS [Year], 
MONTH(B.BudDate) AS [Month], 
CONVERT(varchar, YEAR(B.BudDate)) + '/' + CONVERT(varchar, MONTH(B.BudDate)) AS [Year/Month]
FROM         dbo.AccBUDGET AS B LEFT OUTER JOIN
                         (SELECT     GLCodeID, GLCategoryID, GLType, DivisionID, GLCode, GLNotes
                           FROM          dbo.AccGLCode AS AccGLCode_1) AS GLC ON B.GLCode = GLC.GLCode LEFT OUTER JOIN
                         (SELECT     LookupID, Value
                           FROM          dbo.Lookup AS Lookup_4
                           WHERE      (Class LIKE 'JournalType')
                           UNION ALL
                           SELECT     - 1 AS Expr1, 'ACCOUNTS RECEIVABLE' AS Expr2
                           UNION ALL
                           SELECT     - 2 AS Expr1, 'OUTPUT VAT CONTROL' AS Expr2
                           UNION ALL
                           SELECT     - 3 AS Expr1, 'COST OF SALES' AS Expr2
                           UNION ALL
                           SELECT     - 4 AS Expr1, 'INVENTORY' AS Expr2
                           UNION ALL
                           SELECT     - 5 AS Expr1, 'INPUT VAT CONTROL' AS Expr2
                           UNION ALL
                           SELECT     - 6 AS Expr1, 'BANK' AS Expr2
                           UNION ALL
                           SELECT     - 8 AS Expr1, 'FOREIGN EXCHANGE' AS Expr2
                           UNION ALL
                           SELECT     - 9 AS Expr1, 'ACCOUNTS PAYABLE' AS Expr2
                           UNION ALL
                           SELECT     - 10 AS Expr1, 'UN-RECEIVED INVENTORY' AS Expr2
                           UNION ALL
                           SELECT     - 11 AS Expr1, 'PREPAID EXPENSE' AS Expr2
                           UNION ALL
                           SELECT     - 12 AS Expr1, 'CAPITAL' AS Expr2
                           UNION ALL
                           SELECT     - 13 AS Expr1, 'INVENTORY EXPENSE' AS Expr2
                           UNION ALL
                           SELECT     - 14 AS Expr1, 'CAPITAL INPUT VAT CONTROL' AS Expr2
                           UNION ALL
                           SELECT     - 15 AS Expr1, 'CAPITAL OUTPUT VAT CONTROL' AS Expr2
                           UNION ALL
                           SELECT     - 16 AS Expr1, 'DISCOUNT ALLOWED' AS Expr2
                           UNION ALL
                           SELECT     - 17 AS Expr1, 'DISCOUNT RECEIVED' AS Expr2
                           UNION ALL
                           SELECT     - 18 AS Expr1, 'OPENING BALANCE' AS Expr2) AS LGL ON GLC.GLCategoryID = LGL.LookupID LEFT OUTER JOIN
                         (SELECT     LookupID, Value
                           FROM          dbo.Lookup AS Lookup_3) AS LRC_1 ON B.GLReportCategoryID = LRC_1.LookupID LEFT OUTER JOIN
                         (SELECT     LookupID, Value
                           FROM          dbo.Lookup AS Lookup_2
                           WHERE      (Class LIKE 'Divisions')) AS LD_1 ON B.DivisionID = LD_1.LookupID OR B.DivisionID = 0
WHERE     (B.IsGLBudget = 1)
AND  B.BudDate BETWEEN (SELECT convert(varchar,YEAR(getdate())) + right(custValue,15)  FROM CRMSetup where [Variable] ='FinStartDate' AND [Description] = 'GenAccSettings') AND getdate()

) AS A
GROUP BY  [GL Type], [Report Category], Division, Year, Month, [Year/Month]

GO