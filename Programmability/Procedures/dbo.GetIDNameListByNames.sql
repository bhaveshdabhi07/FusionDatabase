SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[GetIDNameListByNames]
(
	@Names nvarchar(max)
)
AS
BEGIN
   select stf.StaffID ID,ltrim(ISNULL(usr.FirstName,'')+' '+ISNULL(usr.Surname,'')) Name,'salesrep' Type from Users	usr
   join (select StaffID,isActive from Staff where isSalesConsultant=1) stf
   on usr.StaffID=stf.StaffID 
   where stf.isActive=1 and CHARINDEX(',salesrep,',','+@Names+ ',')>0
   Union
   select LookupID ID,Value Name,'abc' Type from Lookup 
   where Class='abc' and CHARINDEX(',abc,',','+@Names+ ',')>0

END
GO