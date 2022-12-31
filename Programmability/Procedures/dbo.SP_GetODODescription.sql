SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_GetODODescription]
(
	@FleetID int
	,@IsActive bit
)
AS
BEGIN
;WITH cte AS
	(
	   SELECT od.ODODescTypeID,fh.CloseReadingNum,
			 ROW_NUMBER() OVER (PARTITION BY fh.FleetID,od.ODODescTypeID ORDER BY fh.ReadingDate DESC) AS rn
	   FROM FleetODOAndHours fh
	   join ODODescription od on fh.ODODescriptionID=od.ODODescriptionID
	   where fh.FleetID=@FleetID
	)
	SELECT * into #LastODOKms
	FROM cte
	WHERE rn = 1

	select od.ODODescriptionID ID,od.Description Name,odst.Value Status,isnull(odst.Colour,'#000000') Color,
	lo.CloseReadingNum LinkedTo from ODODescription od
	left join lookup odst on od.ODODescStatusID=odst.LookupID 
	left join #LastODOKms lo on od.ODODescTypeID=lo.ODODescTypeID
	where FleetID=@FleetID and (@IsActive=0 or (@IsActive=1 and odst.Value='Active'))

End
GO