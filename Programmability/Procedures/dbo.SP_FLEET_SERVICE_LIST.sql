SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_FLEET_SERVICE_LIST]
(
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max),
	@FleetID AS INT
)
as
Begin
	select srv.FleetServiceID,srv.FleetID,srv.FleetServiceTypeID,st.Value FleetServiceTypeName,
	srv.ServiceDate,srv.ServiceAt,srv.ODODescriptionID,od.Description ODODescriptionName,
	ods.Value StatusName,isnull(ods.Colour,'#000000') StatusColor into #FleetServices 
	from FleetServiceDetails srv
	left join Lookup st on srv.FleetServiceTypeID=st.LookupID
	left join ODODescription od on srv.ODODescriptionID=od.ODODescriptionID
	left join Lookup ods on od.ODODescStatusID=ods.LookupID
	where srv.FleetID=@FleetID

	Declare @Count int=0;
	select @Count=COUNT(FleetServiceID) from #FleetServices

	select @Count [RowCount],* from #FleetServices
	order by ServiceDate desc
		OFFSET     @Start ROWS       -- skip 10 rows
	FETCH NEXT @Length ROWS ONLY
End
GO