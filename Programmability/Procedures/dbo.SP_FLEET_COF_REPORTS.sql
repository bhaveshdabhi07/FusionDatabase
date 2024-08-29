SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_FLEET_COF_REPORTS]
(
	@ReportType AS nvarchar(max),
	@FromDate AS datetime,
	@ToDate AS datetime,
	@CostCentreIDs as nvarchar(max),
	@CertificateStatusID AS nvarchar(max)
)
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2022/04/06
Last modified by  :      Hemendra Vanpariya
Last modified     :      27/08/2024
Comments		  :		Changed Carrier Type as per Lookup
***************************************************************************/
BEGIN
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
	   join Lookup st on od.ODODescStatusID=st.LookupID
	   where od.ODODescTypeID=@VehicleTypeID and st.Value='Active'
	)
	SELECT FleetID,ODODescriptionID,CloseReadingNum,ReadingDate,ODODescription,PreviousReading,CloseReadingNum-isnull(PreviousReading,CloseReadingNum) LatestDistance into #LastODOKms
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
	   join Lookup st on od.ODODescStatusID=st.LookupID
	   where od.ODODescTypeID=@FridgeTypeID and st.Value='Active'
	)
	SELECT *,CloseReadingNum-isnull(PreviousReading,CloseReadingNum) LatestHrs into #LastODOHrs
	FROM cte
	WHERE rn = 1

	;WITH cte1 AS
	(
	   SELECT fs.*,
			 ROW_NUMBER() OVER (PARTITION BY fs.FleetID ORDER BY fs.ServiceDate DESC) AS rn
	   FROM FleetServiceDetails fs
	   join ODODescription od on fs.ODODescriptionID=od.ODODescriptionID
	   join Lookup st on od.ODODescStatusID=st.LookupID
	   where FleetServiceTypeID=@ServiceTypeID and st.Value='Active'
	)
	SELECT ls.FleetID,ls.FleetServiceID,ls.ServiceDate,ls.ServiceAt,ls.ODODescriptionID into #LastService 
	FROM cte1 ls
	WHERE ls.rn = 1 

	;WITH cte1 AS
	(
	   SELECT fs.*,
			 ROW_NUMBER() OVER (PARTITION BY fs.FleetID ORDER BY fs.ServiceDate DESC) AS rn
	   FROM FleetServiceDetails fs
	   join ODODescription od on fs.ODODescriptionID=od.ODODescriptionID
	   join Lookup st on od.ODODescStatusID=st.LookupID
	   where FleetServiceTypeID=@BrakeServiceTypeID and st.Value='Active'
	)
	SELECT ls.FleetID,ls.FleetServiceID,ls.ServiceDate,ls.ServiceAt,ls.ODODescriptionID into #LastBrakeService
	FROM cte1 ls
	WHERE rn = 1 

	;WITH cte1 AS
	(
	   SELECT fs.*,
			 ROW_NUMBER() OVER (PARTITION BY fs.FleetID ORDER BY fs.ServiceDate DESC) AS rn
	   FROM FleetServiceDetails fs
	   join ODODescription od on fs.ODODescriptionID=od.ODODescriptionID
	   join Lookup st on od.ODODescStatusID=st.LookupID
	   where FleetServiceTypeID=@FridgeServiceTypeID and st.Value='Active'
	)
	SELECT ls.FleetID,ls.FleetServiceID,ls.ServiceDate,ls.ServiceAt,ls.ODODescriptionID into #LastFridgeService
	FROM cte1 ls
	WHERE rn = 1 

	select fd.fleetID,
	((isnull(ls.ServiceAt,0)+isnull(fd.ServiceInterval,0))-iif(ld.LatestDistance=0,0,ld.CloseReadingNum)) KMSunitNextServiceDue,
	((isnull(lb.ServiceAt,0)+isnull(fd.BrakesServInterval,0))-iif(ld.LatestDistance=0,0,ld.CloseReadingNum)) KMSunitNextBrakeServiceDue,
	((isnull(lf.ServiceAt,0)+isnull(fd.FridgeServiceInterval,0))-iif(lh.LatestHrs=0,0,lh.CloseReadingNum)) HrsunitNextFridgeServiceDue 
	into #KmNextServices
	from FleetDetails fd
	left join Lookup st on fd.StatusID=st.LookupID
	left join #LastODOKms ld on fd.fleetID=ld.FleetID
	left join #LastODOHrs lh on fd.fleetID=lh.FleetID
	left join #LastService ls on fd.fleetID=ls.FleetID and ld.ODODescriptionID=ls.ODODescriptionID
	left join #LastBrakeService lb on fd.fleetID=lb.FleetID and ld.ODODescriptionID=lb.ODODescriptionID
	left join #LastFridgeService lf on fd.fleetID=lf.FleetID and lh.ODODescriptionID=lf.ODODescriptionID

	Declare @List Table
	(
		FleetID int,
		[RowCount] int,
		SegmentName  varchar(5000),
		GroupName  varchar(5000),
		RegistrationNo  varchar(5000),
		EngineNumber varchar(5000),
		ObjectTypeName varchar(5000),
		CostCentreName varchar(5000),
		Manufacturer varchar(5000),
		BodyType varchar(5000),
		ManufactureDate datetime null,
		ModifiedByName varchar(2000),
		ModifiedByPic varchar(max),
		ModifiedDate  datetime null,
		CategoryName varchar(5000),
		StatusID int null,
		StatusName varchar(5000),
		FullDescription varchar(max),
		TagAxle bit,
		TyreSize varchar(5000),
		Tare decimal(18,2),
		Length decimal(18,2),
		Width decimal(18,2),
		Height decimal(18,2),
		Volume decimal(18,2),
		GVM decimal(18,2),
		Payload decimal(18,2),
		Service varchar(5000),
		BrakesServIntvls varchar(5000),
		ShortRangeFuelTank varchar(5000),
		LongRangeFuelTank varchar(5000),
		ETag decimal(18,2),
		LeaseAccNo varchar(5000),
		ChassisNo varchar(5000),
		FuelSaver bit,
		CarrierType varchar(5000),
		TrackingDevice varchar(5000),
		LicenceTypeName varchar(5000),
		NrOfCameras int,
		Eurospec int,
		LicenseExp datetime,
		ObjectID varchar(5000),
		KMSunitNextServiceDue int,
		KMSunitNextBrakeServiceDue int,
		HrsunitNextFridgeServiceDue int,
		CertificateStartDate datetime,
		CertificateEndDate datetime,
		FleetCertificateStatusID int,
		CertificateStatusName varchar(5000),
		CertificateStatusColor varchar(5000),
		ReadingDate datetime,
		ODODescription varchar(5000),
		CloseReadingNum int,
		PreviousReading int,
		AtClientID int,
		AtClientName varchar(5000),
		LatestDistance int
	)

	insert into @List
		select 
		bd.fleetID,
	0 [RowCount],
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
	ct.Value as CarrierType,
	td.Value as TrackingDevice,
	lt.Value LicenceTypeName,
	bd.NrOfCameras,
	bd.Eurospec,
	bd.LicenseExp,
	bd.ObjectID,
	ns.KMSunitNextServiceDue,
	ns.KMSunitNextBrakeServiceDue,
	ns.HrsunitNextFridgeServiceDue,
	fc.StartDate as CertificateStartDate,
	fc.EndDate as CertificateEndDate,
	fc.FleetCertificateStatusID,
	cs.Value as CertificateStatusName,
	ISNULL(cs.Colour,'#000000') as CertificateStatusColor,
	odokm.ReadingDate,
	odokm.ODODescription,
	odokm.CloseReadingNum,
	odokm.PreviousReading,
	bd.AtClientID,
	ac.Value AtClientName,
	odokm.LatestDistance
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
		left join Lookup lt on bd.LicenceTypeID = lt.LookupID
		left join #LastODOKms odokm on bd.fleetID = odokm.fleetID
		left join #KmNextServices ns on bd.fleetID = ns.fleetID
		left join FleetDetailCertificates fc on bd.fleetID=fc.FleetID
		left join Lookup cs on fc.FleetCertificateStatusID = cs.LookupID
		left join Lookup ac on bd.AtClientID = ac.LookupID
		left join Lookup ct on bd.CarrierTypeID = ct.LookupID 
		where ((@ReportType='FLEET MISSING COF' AND fc.FleetDetailCertificateID IS NULL) or
		(@ReportType='COF EXPIRED' AND fc.EndDate<cast(getdate() as date)) or
		(@ReportType='ACTIVE COF' AND fc.StartDate<=cast(getdate() as date) AND fc.EndDate>=cast(getdate() as date)))
		and (isnull(@CostCentreIDs,'')='' OR CharIndex(',' + convert(varchar,bd.CostCentreID) +',' ,  ',' + @CostCentreIDs + ',') > 0) and
		(@FromDate is null or fc.StartDate>=@FromDate) and (@ToDate is null or fc.EndDate<=@ToDate) and
		(@CertificateStatusID is null or fc.FleetCertificateStatusID=@CertificateStatusID)

	SELECT * FROM @List
END
GO