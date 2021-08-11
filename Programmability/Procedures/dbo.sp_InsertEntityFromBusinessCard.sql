SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[sp_InsertEntityFromBusinessCard]
(@Company NVARCHAR(100), @TelNumbers NVARCHAR(255), @FaxNumber Nvarchar(255), 
@Website Nvarchar(100))
AS

Declare @Count Int

set @Count = (Select count(*) From Entity Where Company like @Company)

if (@Count = 0)
Begin

	Insert Into Entity (Company, DateAdded, DateModified, SwitchBoard, Fax, URL,
	website)
	Values
	(@Company, getdate(), getdate(), @TelNumbers, @FaxNumber, @Website, @Website)
	
	select @@Identity
End

ELSE
Begin
	Select Top 1 EntityID From Entity Where Company like @Company

End
GO