SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_GetLeaveTypeIDsByName](@StaffID int)
as
Declare @CountryID int=null
set @CountryID=(select Top 1 CountryID from LeaveProfileDetails where LeavedefaultID=
(select Top 1 LeaveProfileID from Staff where StaffID=@StaffID))
if(@CountryID is null)
Begin
set @CountryID=(select Top 1 LookupID from Lookup where Class = 'country' and Value = 'south africa')
End

select LeaveTypeID from LeaveType where LeaveTypeID not in 
(select LeaveTypeID from CountryLeavePermission where CountryID=@CountryID and isEnabled=1)
GO