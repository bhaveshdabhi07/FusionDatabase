SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_GetMessages_Details_MiDetail]
(
	@StaffID Int,
	@IsDetailApprover bit
)
as
Begin
select StaffID,StaffName,StaffPicture,Status from V_STAFF_UPDATELOG
where Status !='Complete'and Status != 'WIP-Pending' and
(@IsDetailApprover=1 or (@IsDetailApprover=0 and StaffID=@StaffID))
End
GO