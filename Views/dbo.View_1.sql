SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[View_1]
AS
SELECT     GL.DateCompleted AS Date, LD.Value AS Division, GL.Doc AS [Transaction Document], GL.GL AS [GL Description], GL.Type AS [GL Type], 
                      GL.Description AS [Transaction Description], GL.DR AS Debit, GL.CR AS Credit, STK.StockCode AS [Stock Code], STK.StockDescription AS [Stock Description], GL.Notes, 
                      GL.Ref AS Reference
FROM         dbo.fn_GL_Report() AS GL LEFT OUTER JOIN
                          (SELECT     LookupID, Value
                            FROM          dbo.Lookup) AS LD ON GL.DivisionID = LD.LookupID LEFT OUTER JOIN
                          (SELECT     StockID, StockCode, StockDescription
                            FROM          dbo.AccStock) AS STK ON GL.StockID = STK.StockID LEFT OUTER JOIN
                          (SELECT     LookupID, Value
                            FROM          dbo.Lookup AS Lookup_1) AS LRC ON GL.ReportCategoryID = LRC.LookupID

GO