SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[GetTotalRecievedVsTotalInvoicedRpt](@startDate datetime, @endDate datetime) Returns 
@Result Table
([Total Invoiced] decimal,
[Total Received] decimal)
AS
Begin
Declare @count int

set @count = (SELECT COUNT(*)FROM Debtor_Invoice  WHERE 
(InvoiceDate >= @startDate) AND (InvoiceDate <=@endDate))

if @count <> 0
Begin
	INSERT INTO @Result ([Total Invoiced], [Total Received])
	(
	SELECT 
	(SELECT
	  cast(Sum(InvoiceValue) as money)
	FROM Debtor_Invoice
	WHERE (InvoiceDate >= @startDate) AND (InvoiceDate <= @endDate)) as [Total Invoiced],

	(SELECT
	  cast(Sum(GrossPayment) as money)
	FROM Debtor_CashJnl FJ
	LEFT JOIN Debtor_Invoice FD ON FD.InvoiceNum = FJ.InvoiceNum
	WHERE (FD.InvoiceDate >= @startDate) AND (FD.InvoiceDate <= @endDate)) as [Total Recieved]
	)
End 

Return
End
GO