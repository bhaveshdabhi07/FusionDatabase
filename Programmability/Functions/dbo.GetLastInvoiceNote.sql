SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[GetLastInvoiceNote] (@InvNum Varchar(50))  
RETURNS Varchar(60) AS  
BEGIN 
	Declare @Notation varchar(60)
	IF (@InvNum in (Select InvoiceNum From Debtor_Narration))
	Begin
		set @Notation = (Select Notation From Debtor_Narration Where Line = 
		(Select Max(Line) From Debtor_Narration Where InvoiceNum = @InvNum) And InvoiceNum = @InvNum)
	End

	Return @Notation
END
GO