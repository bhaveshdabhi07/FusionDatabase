SET QUOTED_IDENTIFIER ON

SET ANSI_NULLS OFF
GO

CREATE FUNCTION [dbo].[GetClaimReason] (@SalesOrder Int)  
RETURNS varchar(200) AS  
BEGIN 

Declare @Reason Varchar(200)
Declare @line Varchar(45)

Declare @Lines Table
(Line Varchar(45))

Insert Into @Lines (Line) (Select Comment From AccountClaims Where (SalesOrder = @SalesOrder) AND 
(LineType = '6'))

Declare comments Cursor For
Select Line From @Lines

Open comments

Fetch Next From comments
Into @line

set @Reason = ''

While @@Fetch_Status = 0
Begin
	set @Reason = @Reason + rtrim(ltrim(@line)) + char(13)
	Fetch Next From comments
	Into @line	
End 

Close comments
Deallocate comments

RETURN @Reason

END
GO