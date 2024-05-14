SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_FLEET_FINE_LIST]
(
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max),
	@FleetID AS INT
)
as
Begin
		select ff.FleetFineID,ff.FleetID,ff.FineDate,ff.FineTypeID,ft.Value FineTypeName,ff.FineStatusID,
		fs.Value FineStatusName,isnull(fs.Colour,'#000000') FineStatusColor,
		CONCAT(stf.Firstname,' ',stf.Surname) DriverName
	into #FleetFines
	from FleetFine ff
	left join Staff stf on ff.DriverStaffID=stf.StaffID
	left join Lookup ft on ff.FineTypeID=ft.LookupID
	left join Lookup fs on ff.FineStatusID=fs.LookupID
	left join Lookup lp on ff.LiablePersonID=lp.LookupID
	where ff.FleetID=@FleetID

	Declare @Count int=0;
	select @Count=COUNT(FleetFineID) from #FleetFines

	select @Count [RowCount],* from #FleetFines
	order by FineDate desc
		OFFSET     @Start ROWS       -- skip 10 rows
	FETCH NEXT @Length ROWS ONLY
End
GO