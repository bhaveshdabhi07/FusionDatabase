SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[sp_InsertContactFromBusinessCard]
(@EntityID INT, @Name NVARCHAR(100), @Surname NVARCHAR(100), @Company NVARCHAR(100), @FaxNumber Nvarchar(255),
@AnotherNumber Nvarchar(50), @Phone1 Nvarchar(50), @Phone2 Nvarchar(50), @Phone3 Nvarchar(50), @Email Nvarchar(50),
@PhysAddrID INT, @PostAddrID INT)
AS

Declare @Count Int

set @Count = (Select count(*) From EntityContact Where FirstName + ' ' + Surname like @Name + ' ' + @Surname)

if (@Count = 0)
Begin

	Insert Into EntityContact (EntityID, FirstName, Surname, Company, DateAdded, DateModified, Fax,
	Email, Phone1, Phone2, Phone3, Cell, PhysicalAddrID, PostalAddrID)
	Values
	(@EntityID, @Name, @Surname, @Company, getdate(), getdate(), @FaxNumber, @Email, @Phone1, @Phone2,
	@Phone3, @AnotherNumber, @PhysAddrID, @PostAddrID)
	
	Select @@Identity
End

ELSE
Begin
	Select EntityContactID From EntityContact Where FirstName + ' ' + Surname like @Name + ' ' + @Surname

End
GO