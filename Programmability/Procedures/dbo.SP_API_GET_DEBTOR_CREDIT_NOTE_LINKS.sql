SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_GET_DEBTOR_CREDIT_NOTE_LINKS]
(
	@DocID bigint
)

AS

--Created By	:	Freddy Schlechter
--Created Date	:	2022/08/04

--DECLARE @DocID bigint = 42247

Select 
	INV.DocID as [InvoiceDocID], 
	INV.DocNo as [InvoiceNumber],
	INV.ExportedDoc as [ExportedDocNo],
	DD.CreditValue
From DEBTOR_MASTER CR
Left Join (select * From Debtor_Master Where DocType = 'Invoice' ANd DocStatus = 'Completed') INV
ON CR.PreviousDocID = INV.DocID
Left Join (Select DocID, SUM((PriceEx * Qty * ((100 - isnull(Discperc,0)) /100 )  * (1 + isnull(HandlingFeePerc,0)/100)  * (TAX /100.00 + 1))) as CreditValue From Debtor_Detail Group By DocID) DD
ON CR.DocID = DD.DocID
Where CR.DocType = 'Credit Note' AND CR.DocStatus = 'Completed'
AND CR.DocID = @DocID
AND INV.DocID IS NOT NULL

UNION ALL

Select
	DM.DocID as [InvoiceDocID],
	DM.DocNo as [InvoiceNumber],
	DM.ExportedDoc as [ExportedDocNo],
	DP.PaymentPortion as [CreditValue]
From Debtor_Master CR
Left Join DEBTOR_PAYMENT DP
ON CR.DocID = DP.PaymentDocID
Left Join Debtor_Master DM
ON DP.InvoiceDocID = DM.DocID
Where CR.DocType = 'Credit Note' AND CR.DocStatus = 'Completed'
AND CR.DocID = @DocID
AND DP.DEBTOR_PAYMENTID IS NOT NULL
GO