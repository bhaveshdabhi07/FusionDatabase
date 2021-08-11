SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vw_Recieved_Vs_Invoiced_Rpt]
AS
SELECT     *
FROM         dbo.GetTotalRecievedVsTotalInvoicedRpt('2007/06/02', '2007/06/20') GetTotalRecievedVsTotalInvoiceRpt

GO