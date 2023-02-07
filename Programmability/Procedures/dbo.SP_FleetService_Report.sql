SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_FleetService_Report]
as
Begin
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2022/12/20
Last modified by  :     
Last modified     :     
Comments		  :		
***************************************************************************/
	Declare @ServiceTypeID int=(select Top 1 LookupID from Lookup where Class='FleetServiceType' and Value='Service')
	Declare @BrakeServiceTypeID int=(select Top 1 LookupID from Lookup where Class='FleetServiceType' and Value='Brake Service')
	Declare @FridgeServiceTypeID int=(select Top 1 LookupID from Lookup where Class='FleetServiceType' and Value='Fridge Service')
	Declare @VehicleTypeID int=(select Top 1 LookupID from Lookup where Class='ODODescType' and Value='Vehicle')
	Declare @FridgeTypeID int=(select Top 1 LookupID from Lookup where Class='ODODescType' and Value='Fridge')

	;WITH cte AS
	(
	   SELECT fh.*,
			 ROW_NUMBER() OVER (PARTITION BY fh.FleetID ORDER BY fh.ReadingDate DESC) AS rn
	   FROM FleetODOAndHours fh
	   join ODODescription od on fh.ODODescriptionID=od.ODODescriptionID
	   where od.ODODescTypeID=@VehicleTypeID
	)
	SELECT FleetID,ODODescriptionID,CloseReadingNum into #LastODOKms
	FROM cte
	WHERE rn =1

	;WITH cte AS
	(
	   SELECT fh.*,
			 ROW_NUMBER() OVER (PARTITION BY fh.FleetID ORDER BY fh.ReadingDate DESC) AS rn
	   FROM FleetODOAndHours fh
	   join ODODescription od on fh.ODODescriptionID=od.ODODescriptionID
	   where od.ODODescTypeID=@FridgeTypeID
	)
	SELECT * into #LastODOHrs
	FROM cte
	WHERE rn = 1

	;WITH cte AS
	(
	   SELECT fh.*,
			 ROW_NUMBER() OVER (PARTITION BY fh.FleetID,fh.ODODescriptionID ORDER BY fh.ReadingDate DESC) AS rn
	   FROM FleetODOAndHours fh
	   join ODODescription od on fh.ODODescriptionID=od.ODODescriptionID
	   where od.ODODescTypeID=@VehicleTypeID
	)
	SELECT FleetID,ODODescriptionID,CloseReadingNum into #LastODODescKms
	FROM cte
	WHERE rn =1

		;WITH cte AS
	(
	   SELECT fh.*,
			 ROW_NUMBER() OVER (PARTITION BY fh.FleetID,fh.ODODescriptionID ORDER BY fh.ReadingDate DESC) AS rn
	   FROM FleetODOAndHours fh
	   join ODODescription od on fh.ODODescriptionID=od.ODODescriptionID
	   where od.ODODescTypeID=@FridgeTypeID
	)
	SELECT FleetID,ODODescriptionID,CloseReadingNum into #LastODODescHrs
	FROM cte
	WHERE rn = 1

	;WITH cte1 AS
	(
	   SELECT *,
			 ROW_NUMBER() OVER (PARTITION BY FleetID ORDER BY ServiceDate DESC) AS rn
	   FROM FleetServiceDetails
	   where FleetServiceTypeID=@ServiceTypeID
	)
	SELECT ls.FleetID,ls.FleetServiceID,ls.ServiceDate,(od.CloseReadingNum-ls.ServiceAt) ServiceAt,ls.ODODescriptionID into #LastService 
	FROM cte1 ls
	left join #LastODODescKms od on ls.FleetID=od.FleetID and ls.ODODescriptionID=od.ODODescriptionID
	WHERE ls.rn = 1 

	;WITH cte1 AS
	(
	   SELECT *,
			 ROW_NUMBER() OVER (PARTITION BY FleetID ORDER BY ServiceDate DESC) AS rn
	   FROM FleetServiceDetails
	   where FleetServiceTypeID=@BrakeServiceTypeID
	)
	SELECT ls.FleetID,ls.FleetServiceID,ls.ServiceDate,(od.CloseReadingNum-ls.ServiceAt) ServiceAt,ls.ODODescriptionID into #LastBrakeService
	FROM cte1 ls
	left join #LastODODescHrs od on ls.FleetID=od.FleetID and ls.ODODescriptionID=od.ODODescriptionID
	WHERE rn = 1 

	;WITH cte1 AS
	(
	   SELECT *,
			 ROW_NUMBER() OVER (PARTITION BY FleetID ORDER BY ServiceDate DESC) AS rn
	   FROM FleetServiceDetails
	   where FleetServiceTypeID=@FridgeServiceTypeID
	)
	SELECT ls.FleetID,ls.FleetServiceID,ls.ServiceDate,(od.CloseReadingNum-ls.ServiceAt) ServiceAt,ls.ODODescriptionID into #LastFridgeService
	FROM cte1 ls
	left join #LastODODescKms od on ls.FleetID=od.FleetID and ls.ODODescriptionID=od.ODODescriptionID
	WHERE rn = 1 

	select fd.ObjectID,st.Value StatusName,fd.RegNum,ls.ServiceDate,ls.ServiceAt,lb.ServiceDate BrakeServiceDate,lb.ServiceAt BrakeServiceAt,
	lf.ServiceAt FridgeServiceAt,lf.ServiceDate FridgeServiceDate,ld.CloseReadingNum CloseReadingNum,lh.CloseReadingNum FridgeCloseReadingNum,fd.ServiceInterval,
	fd.BrakesServInterval BrakeServiceInterval,fd.FridgeServiceInterval,
	iif(ld.ODODescriptionID != ls.ODODescriptionID,
	fd.ServiceInterval-isnull(ls.ServiceAt,0),
	fd.ServiceInterval+isnull(ls.ServiceAt,0)) NextServiceReading,
	iif(ld.ODODescriptionID != lb.ODODescriptionID,
	fd.BrakesServInterval-isnull(ls.ServiceAt,0),
	fd.BrakesServInterval+isnull(ls.ServiceAt,0)) NextBrakeServiceReading,
	iif(lh.ODODescriptionID != lf.ODODescriptionID,
	fd.FridgeServiceInterval-isnull(lf.ServiceAt,0),
	fd.FridgeServiceInterval+isnull(lf.ServiceAt,0)) NextFridgeServiceReading,
	iif(ld.ODODescriptionID != ls.ODODescriptionID,
	fd.ServiceInterval-isnull(ls.ServiceAt,0)-isnull(ld.CloseReadingNum,0),
	fd.ServiceInterval+isnull(ld.CloseReadingNum,0)) KMSunitNextServiceDue,
	iif(ld.ODODescriptionID != lb.ODODescriptionID,
	fd.BrakesServInterval-isnull(lb.ServiceAt,0)-isnull(ld.CloseReadingNum,0),
	fd.BrakesServInterval+isnull(ld.CloseReadingNum,0)) KMSunitNextBrakeServiceDue,
	iif(lh.ODODescriptionID != lf.ODODescriptionID,
	fd.FridgeServiceInterval-isnull(lf.ServiceAt,0)-isnull(ld.CloseReadingNum,0),
	fd.FridgeServiceInterval+isnull(lh.CloseReadingNum,0)) HrsunitNextFridgeServiceDue
	from FleetDetails fd
	left join Lookup st on fd.StatusID=st.LookupID
	left join #LastODOKms ld on fd.fleetID=ld.FleetID
	left join #LastODOHrs lh on fd.fleetID=lh.FleetID
	left join #LastService ls on fd.fleetID=ls.FleetID
	left join #LastBrakeService lb on fd.fleetID=lb.FleetID
	left join #LastFridgeService lf on fd.fleetID=lf.FleetID
End
GO