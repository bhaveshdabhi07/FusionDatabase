SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_FLEET_INSPECTION_HISTORY_LIST]
(
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max),
	@FleetID AS INT
)
as
Begin
	select fh.FleetInspectionHistoryID,fh.FleetID,fh.InspectedByID,fh.InspectionDate,
	usr.FirstName +' '+usr.Surname as InspectedByName,stf.StaffPicture InspectedByPic,
	fh.InspectionStatusID,cs.Value InspectionStatusName,isnull(cs.Colour,'#000000') InspectionStatusColor 
	into #FleetInpections 
	from FleetInspectionHistory fh
	left join Users usr on fh.InspectedByID=usr.UserID
	left join Staff stf on usr.StaffID=stf.StaffID
	left join Lookup cs on fh.InspectionStatusID=cs.LookupID
	where fh.FleetID=@FleetID

	Declare @Count int=0;
	select @Count=COUNT(FleetInspectionHistoryID) from #FleetInpections

	select @Count [RowCount],* from #FleetInpections
	order by InspectionDate desc
		OFFSET     @Start ROWS       -- skip 10 rows
	FETCH NEXT @Length ROWS ONLY
End
GO