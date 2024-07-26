SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_FLEET_INSURNACE_CLAIM_LIST]
(
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max),
	@UserID int,
	@RoleID int,
	@FleetID AS INT
)
as
Begin
	select clm.FleetInsuranceClaimID,clm.FleetID,clm.FleetClaimTypeID,ct.Value FleetClaimTypeName,
	clm.ClaimDate,clm.FleetClaimStatusID,cs.Value FleetClaimStatusName,clm.RepairCost,clm.ExcessAmount,
	clm.ClaimDescription,isnull(cs.Colour,'#000000') StatusColor,tk.ticketID TicketNumber,
	ts.Value TicketStatus,
	ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = tk.tStatus AND isListStatus = 1 AND ClassType = 'TicketStatus'),  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = tk.tStatus AND isListStatus = 1 AND ClassType = 'TicketStatus'),'#000000')) as TicketStatusColor
	into #FleetClaims 
	from FleetInsuranceClaim clm
	left join Lookup ct on clm.FleetClaimTypeID=ct.LookupID
	left join Lookup cs on clm.FleetClaimStatusID=cs.LookupID
	left join Tickets tk on clm.FleetInsuranceClaimID=tk.FleetInsuranceClaimID
	left join Lookup ts on tk.tStatus=ts.LookupID
	where clm.FleetID=@FleetID

	Declare @Count int=0;
	select @Count=COUNT(FleetInsuranceClaimID) from #FleetClaims

	select @Count [RowCount],* from #FleetClaims
	order by ClaimDate desc
		OFFSET     @Start ROWS       -- skip 10 rows
	FETCH NEXT @Length ROWS ONLY
End
GO