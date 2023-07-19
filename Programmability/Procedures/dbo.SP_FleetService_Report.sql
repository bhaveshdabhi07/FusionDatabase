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
	   LAG(fh.CloseReadingNum) OVER (PARTITION BY fh.ODODescriptionID ORDER BY fh.ReadingDate asc,fh.CloseReadingNum asc) as PreviousReading,
	   od.Description as ODODescription,
			 ROW_NUMBER() OVER (PARTITION BY fh.FleetID ORDER BY fh.ReadingDate desc,fh.CloseReadingNum desc) AS rn
	   FROM FleetODOAndHours fh
	   join ODODescription od on fh.ODODescriptionID=od.ODODescriptionID
	   where od.ODODescTypeID=@VehicleTypeID
	)
	SELECT FleetID,ODODescriptionID,CloseReadingNum,ReadingDate,ODODescription,PreviousReading,CloseReadingNum-isnull(PreviousReading,0) LatestDistance into #LastODOKms
	FROM cte
	WHERE rn =1

	;WITH cte AS
	(
	   SELECT fh.*,
	   LAG(fh.CloseReadingNum) OVER (PARTITION BY fh.ODODescriptionID ORDER BY fh.ReadingDate asc,fh.CloseReadingNum asc) as PreviousReading,
	   od.Description as ODODescription,
			 ROW_NUMBER() OVER (PARTITION BY fh.FleetID ORDER BY fh.ReadingDate desc,fh.CloseReadingNum DESC) AS rn
	   FROM FleetODOAndHours fh
	   join ODODescription od on fh.ODODescriptionID=od.ODODescriptionID
	   where od.ODODescTypeID=@FridgeTypeID
	)
	SELECT * into #LastODOHrs
	FROM cte
	WHERE rn = 1

	;WITH cte1 AS
	(
	   SELECT *,
			 ROW_NUMBER() OVER (PARTITION BY FleetID ORDER BY ServiceDate desc,ServiceAt desc) AS rn
	   FROM FleetServiceDetails
	   where FleetServiceTypeID=@ServiceTypeID
	)
	SELECT ls.FleetID,ls.FleetServiceID,ls.ServiceDate,ls.ServiceAt,ls.ODODescriptionID into #LastService 
	FROM cte1 ls
	WHERE ls.rn = 1 

	;WITH cte1 AS
	(
	   SELECT *,
			 ROW_NUMBER() OVER (PARTITION BY FleetID ORDER BY ServiceDate desc,ServiceAt desc) AS rn
	   FROM FleetServiceDetails
	   where FleetServiceTypeID=@BrakeServiceTypeID
	)
	SELECT ls.FleetID,ls.FleetServiceID,ls.ServiceDate,ls.ServiceAt,ls.ODODescriptionID into #LastBrakeService
	FROM cte1 ls
	WHERE rn = 1 

	;WITH cte1 AS
	(
	   SELECT *,
			 ROW_NUMBER() OVER (PARTITION BY FleetID ORDER BY ServiceDate desc,ServiceAt desc) AS rn
	   FROM FleetServiceDetails
	   where FleetServiceTypeID=@FridgeServiceTypeID
	)
	SELECT ls.FleetID,ls.FleetServiceID,ls.ServiceDate,ls.ServiceAt,ls.ODODescriptionID into #LastFridgeService
	FROM cte1 ls
	WHERE rn = 1 

	select fd.ObjectID,st.Value StatusName,fd.RegNum,ls.ServiceDate,ls.ServiceAt,lb.ServiceDate BrakeServiceDate,lb.ServiceAt BrakeServiceAt,
	lf.ServiceAt FridgeServiceAt,lf.ServiceDate FridgeServiceDate,ld.CloseReadingNum CloseReadingNum,lh.CloseReadingNum FridgeCloseReadingNum,fd.ServiceInterval,
	fd.BrakesServInterval BrakeServiceInterval,fd.FridgeServiceInterval,
	(isnull(ls.ServiceAt,0)+isnull(fd.ServiceInterval,0)) NextServiceReading,
	(isnull(lb.ServiceAt,0)+isnull(fd.BrakesServInterval,0)) NextBrakeServiceReading,
	(isnull(lf.ServiceAt,0)+isnull(fd.FridgeServiceInterval,0)) NextFridgeServiceReading,
	((isnull(ls.ServiceAt,0)+isnull(fd.ServiceInterval,0))-ld.CloseReadingNum) KMSunitNextServiceDue,
	((isnull(lb.ServiceAt,0)+isnull(fd.BrakesServInterval,0))-ld.CloseReadingNum) KMSunitNextBrakeServiceDue,
	((isnull(lf.ServiceAt,0)+isnull(fd.FridgeServiceInterval,0))-lh.CloseReadingNum) HrsunitNextFridgeServiceDue 
	from FleetDetails fd
	left join Lookup st on fd.StatusID=st.LookupID
	left join #LastODOKms ld on fd.fleetID=ld.FleetID
	left join #LastODOHrs lh on fd.fleetID=lh.FleetID
	left join #LastService ls on fd.fleetID=ls.FleetID and ld.ODODescriptionID=ls.ODODescriptionID
	left join #LastBrakeService lb on fd.fleetID=lb.FleetID and ld.ODODescriptionID=lb.ODODescriptionID
	left join #LastFridgeService lf on fd.fleetID=lf.FleetID and lh.ODODescriptionID=lf.ODODescriptionID
End
GO