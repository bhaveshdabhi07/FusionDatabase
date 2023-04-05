SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_FLEET_INSURNACE_CLAIM_LIST]
(
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max),
	@FleetID AS INT
)
as
Begin
	select clm.FleetInsuranceClaimID,clm.FleetID,clm.FleetClaimTypeID,ct.Value FleetClaimTypeName,
	clm.ClaimDate,clm.FleetClaimStatusID,cs.Value FleetClaimStatusName,clm.RepairCost,clm.ExcessAmount,
	clm.ClaimDescription,isnull(cs.Colour,'#000000') StatusColor into #FleetClaims 
	from FleetInsuranceClaim clm
	left join Lookup ct on clm.FleetClaimTypeID=ct.LookupID
	left join Lookup cs on clm.FleetClaimStatusID=cs.LookupID
	where clm.FleetID=@FleetID

	Declare @Count int=0;
	select @Count=COUNT(FleetInsuranceClaimID) from #FleetClaims

	select @Count [RowCount],* from #FleetClaims
	order by ClaimDate desc
		OFFSET     @Start ROWS       -- skip 10 rows
	FETCH NEXT @Length ROWS ONLY
End
GO