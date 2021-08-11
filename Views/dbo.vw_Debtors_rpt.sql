SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vw_Debtors_rpt]
AS
SELECT     *
FROM         dbo.GetDebtorsRpt('2011/12/20') GetDebtorsRpt

GO