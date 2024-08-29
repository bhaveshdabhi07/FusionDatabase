SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_FLEET_BY_ID]
@FleetID int
AS
Declare @ServiceTypeID int=(select Top 1 LookupID from Lookup where Class='FleetServiceType' and Value='Service')
	Declare @BrakeServiceTypeID int=(select Top 1 LookupID from Lookup where Class='FleetServiceType' and Value='Brake Service')
	Declare @FridgeServiceTypeID int=(select Top 1 LookupID from Lookup where Class='FleetServiceType' and Value='Fridge Service')
	Declare @VehicleTypeID int=(select Top 1 LookupID from Lookup where Class='ODODescType' and Value='Vehicle')
	Declare @FridgeTypeID int=(select Top 1 LookupID from Lookup where Class='ODODescType' and Value='Fridge')


	;WITH cte AS
	(
	   SELECT fcert.*,
			 ROW_NUMBER() OVER (PARTITION BY fcert.FleetID ORDER BY fcert.EndDate DESC) AS rn
	   FROM FleetDetailCertificates fcert
	)
	SELECT FleetID,StartDate,EndDate,FleetCertificateStatusID into #LatestFleetCertificate
	FROM cte
	WHERE rn =1

	;WITH cte AS
	(
	   SELECT fh.*,
	   LAG(fh.CloseReadingNum) OVER (ORDER BY fh.ODOHourID) as PreviousReading,
	   od.Description as ODODescription,
			 ROW_NUMBER() OVER (PARTITION BY fh.FleetID ORDER BY fh.ReadingDate DESC) AS rn
	   FROM FleetODOAndHours fh
	   join ODODescription od on fh.ODODescriptionID=od.ODODescriptionID
	   where od.ODODescTypeID=@VehicleTypeID
	)
	SELECT FleetID,ODODescriptionID,CloseReadingNum,ReadingDate,ODODescription,PreviousReading into #LastODOKms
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

	select fd.fleetID,
	iif(ld.ODODescriptionID != ls.ODODescriptionID,
	fd.ServiceInterval-isnull(ls.ServiceAt,0)-isnull(ld.CloseReadingNum,0),
	fd.ServiceInterval+isnull(ld.CloseReadingNum,0)) KMSunitNextServiceDue,
	iif(ld.ODODescriptionID != lb.ODODescriptionID,
	fd.BrakesServInterval-isnull(lb.ServiceAt,0)-isnull(ld.CloseReadingNum,0),
	fd.BrakesServInterval+isnull(ld.CloseReadingNum,0)) KMSunitNextBrakeServiceDue,
	iif(lh.ODODescriptionID != lf.ODODescriptionID,
	fd.FridgeServiceInterval-isnull(lf.ServiceAt,0)-isnull(ld.CloseReadingNum,0),
	fd.FridgeServiceInterval+isnull(lh.CloseReadingNum,0)) HrsunitNextFridgeServiceDue into #KmNextServices
	from FleetDetails fd
	left join Lookup st on fd.StatusID=st.LookupID
	left join #LastODOKms ld on fd.fleetID=ld.FleetID
	left join #LastODOHrs lh on fd.fleetID=lh.FleetID
	left join #LastService ls on fd.fleetID=ls.FleetID
	left join #LastBrakeService lb on fd.fleetID=lb.FleetID
	left join #LastFridgeService lf on fd.fleetID=lf.FleetID

select 
bd.fleetID as FleetID,
s.Value as SegmentName,
g.Value as GroupName,
bd.RegNum,
bd.EngineNumber,
ot.Value as ObjectTypeName,
rc.Value as CostCentreName,
m.Value as Manufacturer,
bt.Value as BodyType,
bd.ManufactureDate,
u.FirstName +' '+u.Surname as ModifiedByName,
stf.StaffPicture,
bd.ModiifiedDate,
c.Value as CategoryName,
bd.StatusID,
st.Value as StatusName,
bd.FullDescription,
bd.TagAxle,
bd.TyreSize,
bd.Tare,
bd.Length,
bd.Width,
bd.Height,
bd.Volume,
bd.GVM,
bd.Payload,
bd.ServiceInterval,
bd.BrakesServInterval,
sr.Value ShortRangeFuelTank,
lr.Value LongRangeFuelTank,
bd.ETag,
bd.LeaseAccNo,
bd.ChassisNo,
bd.FuelSaver,
ct.Value as  CarrierType,
td.Value as TrackingDevice,
bd.LicenceType,
bd.NrOfCameras,
bd.Eurospec,
bd.LicenseExp,
bd.ObjectID,
ns.KMSunitNextServiceDue,
ns.KMSunitNextBrakeServiceDue,
ns.HrsunitNextFridgeServiceDue,
fcert.StartDate as CertificateStartDate,
fcert.EndDate as CertificateEndDate,
fcert.FleetCertificateStatusID,
fcertst.Value as CertificateStatusName,
ISNULL(fcertst.Colour,'#000000') as CertificateStatusColor,
odokm.ReadingDate,
odokm.ODODescription,
odokm.CloseReadingNum,
ISNULL(odokm.CloseReadingNum,0) - ISNULL(odokm.PreviousReading,0) as Distance
from FleetDetails bd
left join Users u on bd.ModifiedBy = u.UserID
LEFT join Staff stf on u.StaffID = stf.StaffID
left join Lookup c on bd.CategoryID = c.LookupID
left join Lookup ot on bd.ObjectTypeID = ot.LookupID
left join Lookup rc on bd.CostCentreID = rc.LookupID
left join Lookup g on bd.GroupID = g.LookupID
left join Lookup s on bd.SegmentID = s.LookupID
left join Lookup st on bd.StatusID = st.LookupID
left join Lookup m on bd.ManufacturerID = m.LookupID
left join Lookup bt on bd.BodyTypeID = bt.LookupID
left join Lookup td on bd.TrackingDeviceID = td.LookupID
left join Lookup sr on bd.ShortRangeFuelTankID = sr.LookupID
left join Lookup lr on bd.LongRangeFuelTankID = lr.LookupID
left join #LastODOKms odokm on bd.fleetID = odokm.fleetID
left join #KmNextServices ns on bd.fleetID = ns.fleetID
left join #LatestFleetCertificate fcert on bd.fleetID = fcert.FleetID
left join Lookup fcertst on fcert.FleetCertificateStatusID = fcertst.LookupID
left join Lookup ct on bd.CarrierTypeID = ct.LookupID  
where bd.fleetID = @FleetID
GO