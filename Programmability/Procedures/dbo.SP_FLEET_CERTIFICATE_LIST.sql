SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_FLEET_CERTIFICATE_LIST]
(
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max),
	@FleetID AS INT
)
as
Begin
	select crt.FleetDetailCertificateID,crt.FleetID,crt.StartDate,crt.EndDate,
	cs.Value FleetCertificateStatusName,isnull(cs.Colour,'#000000') StatusColor into #FleetCertificates
	from FleetDetailCertificates crt
	left join Lookup cs on crt.FleetCertificateStatusID=cs.LookupID
	where crt.FleetID=@FleetID

	Declare @Count int=0;
	select @Count=COUNT(FleetDetailCertificateID) from #FleetCertificates

	select @Count [RowCount],* from #FleetCertificates
	order by FleetDetailCertificateID desc
		OFFSET     @Start ROWS       -- skip 10 rows
	FETCH NEXT @Length ROWS ONLY
End
GO