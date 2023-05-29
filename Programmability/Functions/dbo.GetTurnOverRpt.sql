SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Function [dbo].[GetTurnOverRpt](@Date datetime)
Returns @Result TABLE
([Month] Varchar(50)COLLATE Latin1_General_CI_AS,
Turnover money)
AS
Begin
Declare @i Int
--Declare @Date datetime
Declare @tempDate datetime

set @i = 0
set @Date = dbo.SubtractMonth(@Date, 6)

while (@i < 6)
BEGIN
	set @tempDate = dbo.AddMonth(@Date, @i+1)
	Insert Into @Result ([Month], Turnover) (Select dbo.GetMonthFromInt(Month(@tempDate)), Sum(DI.InvoiceValue) FROM Debtor_Invoice DI 
	--LEFT JOIN Debtor_CashJnl CJ ON DI.InvoiceNum = CJ.InvoiceNum 
	Where (DatePart(month, DI.InvoiceDate) = DatePart(month, @tempDate)))
	set @i = @i + 1
END

Return
END
GO