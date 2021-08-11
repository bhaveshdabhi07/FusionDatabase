SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_GL_Report]
AS
SELECT     GC.GLCode AS [GL Code], ISNULL(CONVERT(varchar, GC.GLCode), '') + ' - ' + ISNULL(GL.GL, '') AS [GL Code & Description], GL.DateCompleted AS Date, 
                      LD.Value AS Division, GL.Doc AS [Transaction Document], GL.GL AS [GL Description], GL.Type AS [GL Type], CONVERT(varchar, GL.DateCompleted, 111) 
                      + ' ' + ISNULL(GL.Description, '') AS [Transaction Description], GL.DR AS Debit, GL.CR AS Credit, STK.StockCode AS [Stock Code], 
                      STK.StockDescription AS [Stock Description], GL.Notes, GL.Ref AS Reference, YEAR(GL.DateCompleted) AS Year, MONTH(GL.DateCompleted) AS Month, 
                      CONVERT(varchar, YEAR(GL.DateCompleted)) + '/' + CONVERT(varchar, MONTH(GL.DateCompleted)) AS [Year/Month]
FROM         dbo.fn_GL_Report() AS GL LEFT OUTER JOIN
                          (SELECT     LookupID, Value
                            FROM          dbo.Lookup) AS LD ON GL.DivisionID = LD.LookupID LEFT OUTER JOIN
                          (SELECT     StockID, StockCode, StockDescription
                            FROM          dbo.AccStock) AS STK ON GL.StockID = STK.StockID LEFT OUTER JOIN
                          (SELECT     LookupID, Value
                            FROM          dbo.Lookup AS Lookup_1) AS LRC ON GL.ReportCategoryID = LRC.LookupID LEFT OUTER JOIN
                          (SELECT     GLCodeID, GLCategoryID, GLType, DivisionID, GLCode, GLNotes
                            FROM          dbo.AccGLCode) AS GC ON (GL.DivisionID = GC.DivisionID OR
                      GC.DivisionID = 0) AND UPPER(GL.Type) = UPPER(GC.GLType) AND GL.JournalID = GC.GLCategoryID

GO