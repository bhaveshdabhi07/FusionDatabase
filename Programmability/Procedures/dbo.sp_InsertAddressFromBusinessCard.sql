SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[sp_InsertAddressFromBusinessCard]
(@EntityID INT, @AddressType Nvarchar(50), @Address1 NVARCHAR(255), @Address2 NVARCHAR(255),
@Address3 NVARCHAR(255))
AS

Declare @Count Int

set @Count = (Select count(*) From EntityAddress Where Address1 + ' ' + Address2 + ' ' + Address3 
like @Address1 + ' ' + @Address2 + ' ' + @Address3)

if (@Count = 0)
Begin

	Insert Into EntityAddress (EntityID, AddressType, Address1, Address2, Address3)
	Values
	(@EntityID, @AddressType, @Address1, @Address2, @Address3)
	
	Select @@Identity
End

ELSE
Begin
	Select EntityAddressID From EntityAddress Where Address1 + ' ' + Address2 + ' ' + Address3 
like @Address1 + ' ' + @Address2 + ' ' + @Address3

End
GO