SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_MANAGE_ASSET]
as 
select a.AssetID,a.DateAquired,a.StaffID,typ.Value as DeviceName,a.AssetTypeID,a.Make,acs.StockDescription as MakeName,a.Model,a.Notes,
a.Peripherals,a.SerialNo,a.StatusID,typ1.Value as StatusName,a.DateReturned,a.DivisionID,div.Value as DivisionName,
stf.Firstname+' '+stf.Surname as StaffName
 from AccASSET a
join Lookup typ on a.AssetTypeID = typ.LookupID
left join Lookup typ1 on a.StatusID = typ1.LookupID 
left join Lookup div on a.DivisionID = div.LookupID
left join AccStock acs on a.Make = acs.StockID
join Staff stf
on a.StaffID =  stf.StaffID 

GO