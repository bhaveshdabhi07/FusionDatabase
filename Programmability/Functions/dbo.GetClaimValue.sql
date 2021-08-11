SET QUOTED_IDENTIFIER ON

SET ANSI_NULLS OFF
GO

CREATE FUNCTION [dbo].[GetClaimValue] (@SalesOrder INT)  
RETURNS decimal(20,2) AS  
BEGIN 
Declare @total decimal(20, 2)
Declare @orderQty decimal(20, 3)
Declare @price decimal(20,2)

Declare @values Table
(StockCode varchar(20),
OrderQty decimal(20, 3),
Price decimal(20, 2))

Insert Into @values (StockCode, OrderQty, Price) (Select StockCode, OrderQty, Price From AccountClaims
Where SalesOrder = @SalesOrder AND ltrim(rtrim(StockCode)) <> '')

Declare orderqty Cursor For
select OrderQty From @values

Declare price Cursor For
select Price From @values

open orderqty
open price

set @total = 0

Fetch Next From orderqty
Into @orderQty
Fetch Next From price
Into @price

While @@fetch_Status = 0
Begin
	set @total = @total + (ABS(@orderQty) * @price)
	Fetch Next From orderqty
	Into @orderQty
	Fetch Next From price
	Into @price	
End


Close price
Deallocate price
Close orderqty
Deallocate orderqty

Return @total
END
GO