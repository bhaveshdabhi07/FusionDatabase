SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Function [dbo].[GetDebtorsRpt](@Date datetime)
Returns @Result TABLE
([Month] Varchar(50) COLLATE Latin1_General_CI_AS,
Total money)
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
	Insert Into @Result ([Month], Total) (Select dbo.GetMonthFromInt(Month(@tempDate)), Sum(DI.InvoiceValue) FROM Debtor_Invoice DI 
	Where (DatePart(month, DI.InvoiceDate) = DatePart(month, @tempDate)) AND (isnull(JournalEntry, 0) = 0))
	set @i = @i + 1
END

Return
END;
GO