SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spTurnOverRpt]
AS
Declare @i Int
Declare @Date datetime
Declare @tempDate datetime
Declare @Result Table
([Month] Varchar(50),
Turnover money)

set @i = 0
set @Date = GetDate()

while (@i < 6)
BEGIN
	set @tempDate = dbo.SubtractMonth(@Date, @i+1)
	Insert Into @Result ([Month], Turnover) (Select dbo.GetMonthFromInt(Month(@tempDate)), Sum(CJ.GrossPayment) FROM Debtor_Invoice DI 
	LEFT JOIN Debtor_CashJnl CJ ON DI.InvoiceNum = CJ.InvoiceNum 
	Where (DatePart(month, DI.InvoiceDate) = DatePart(month, @tempDate)))
	set @i = @i + 1
END

select * from @Result
GO