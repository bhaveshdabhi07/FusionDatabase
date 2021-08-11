SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vw_Turnover_VS_Expenses_rpt]
AS
SELECT     (SELECT     SUM(InvoiceValue)
                       FROM          Debtor_Invoice
                       WHERE      InvoiceDate > dbo.SubtractMonth('2011/12/20', 6)) AS TurnOver,
                          (SELECT     SUM(PaymGrossValue)
                            FROM          PO_Invoice
                            WHERE      (InvoiceDate > dbo.SubtractMonth('2007/06/20', 6))) AS Expenses

GO