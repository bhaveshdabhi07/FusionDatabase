SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_LOAN_PAYMENTS_LIST]
AS
Select 
	DM.DocNo,
	DM.DateCompleted as [DocumentDate],
	DM.Descr as [Description],
	DM.DocStatus,
	Convert(decimal(18,2),DD.TotalExVAT) as [TotalExVAT]
From Debtor_Master DM
Left Join (Select
				SUM(PriceEx * QTY) as [TotalExVAT],
				DocID
			From DEBTOR_DETAIL
			Group By DocID) DD
ON DM.DocID = DD.DocID
Where DM.DocType = 'Payment Receipt'
Order By DM.DocNo, DM.DateCompleted
GO