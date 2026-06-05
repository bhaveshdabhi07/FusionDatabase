SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_FLEET_GET_VEHICLE_LIST]
(  
@Start BIGINT = null,  
@Length BIGINT = null,  
@SortBy as int ,      
@SortOrder as Nvarchar(10),   
@RoleID AS INT,  
@UserID AS INT,  
@RegNum AS VARCHAR(8000) = null,  
@EngineNumber AS VARCHAR(8000) = null,  
@FullDescription AS VARCHAR(8000) = null,  
@TagAxle AS VARCHAR(8000) = null,  
@TyreSize AS VARCHAR(8000) = null,  
@Tare AS VARCHAR(8000) = null,  
@FleetLength AS VARCHAR(8000) = null,  
@Width AS VARCHAR(8000) = null,  
@Height AS VARCHAR(8000) = null,  
@Volume AS VARCHAR(8000) = null,  
@GVM AS VARCHAR(8000) = null,  
@Payload AS VARCHAR(8000) = null,  
@ObjectID AS VARCHAR(8000) = null,  
@ServiceInterval AS VARCHAR(8000) = null,  
@BrakesServIntval AS VARCHAR(8000) = null,  
@ShortRangeFuelTankIDs AS VARCHAR(8000) = null,  
@LongRangeFuelTankIDs AS VARCHAR(8000) = null,  
@ETag AS VARCHAR(8000) = null,  
@LeaseAccNo AS VARCHAR(8000) = null,  
@ChassisNo AS VARCHAR(8000) = null,  
@FuelSaver AS VARCHAR(8000) = null,  
@ODOHoursDescription AS VARCHAR(8000) = null,  
@ODOHoursInactiveClosingReadings AS VARCHAR(8000) = null,  
@PermitCountry AS VARCHAR(8000) = null,  
@BodyTypeID AS VARCHAR(8000) = null,  
@CarrierTypeID AS VARCHAR(8000) = null,  
@CostCentreID AS VARCHAR(8000) = null,  
@ManufacturerID AS VARCHAR(8000) = null,  
@TrackingDeviceID AS VARCHAR(8000) = null,  
@LicenceTypeIDs VARCHAR(8000) = null,  
@NrOfCameras AS VARCHAR(8000) = null,  
@Eurospec AS VARCHAR(8000) = null,  
@ODOHoursStatus AS VARCHAR(8000) = null,  
@Groups AS VARCHAR(8000) = null,  
@Segmets AS VARCHAR(8000) = null,  
@Category AS VARCHAR(8000) = null,  
@ObjectTypes AS VARCHAR(8000) = null,  
@StatusList AS VARCHAR(8000) = null,  
@FleetIDList AS VARCHAR(8000) = null,  
@ManufactureStartDate AS datetime,  
@ManufactureEndDate AS datetime,  
@LicenseExpStartDate AS datetime,  
@LicenseExpEndDate AS datetime,  
@ODOHoursStartDate AS datetime,  
@ODOHoursEndDate AS datetime,  
@PermitExpiryStartDate AS datetime,  
@PermitExpiryEndDate AS datetime,  
@CertificateStatusList AS VARCHAR(8000) = null,  
@CertificateStartDate AS datetime = null,  
@CertificateEndDate AS datetime = null,  
@AtClientList AS VARCHAR(8000) = null,
@Tag AS VARCHAR(8000) = null,
@TrailerRegsV AS VARCHAR(8000) = null,
@TowbarTailLiftEtc AS VARCHAR(8000) = null,
@AvgValExVat AS VARCHAR(8000) = null,
@SoldInfo AS VARCHAR(8000) = null,
@Total1 AS VARCHAR(8000) = null,
@Total2 AS VARCHAR(8000) = null,
@TotalFridgeHours AS VARCHAR(8000) = null,
@Division AS VARCHAR(8000) = null,
@SalesRegion AS VARCHAR(8000) = null,
@Driver AS VARCHAR(8000) = null,
@FleetAdmin AS VARCHAR(8000) = null,
@IsInActive AS BIT = 0
)  
AS  
/***************************************************************************  
Created by        :     Jignesh Patel  
Created date      :     2022/04/04  
Last modified by  :     Hemendra
Last modified     :     2026/02/27 
Comments          :     Added totalKMTravelled Field
***************************************************************************/  
BEGIN  
if @Length = -1 Set @Length = 9223372036854775807  
  
Declare @Count int=0  
  
Declare @FleetIDs Table  
(  
  FleetID int  
)  
  
IF(ISNULL(@ODOHoursDescription,'') != '')  
BEGIN  
insert into @FleetIDs  
select FleetID from FleetODOAndHours where Description LIKE '%'+@ODOHoursDescription+'%'  
END  
  
IF(ISNULL(@ODOHoursInactiveClosingReadings,'') != '')  
BEGIN  
insert into @FleetIDs  
select FleetID from FleetODOAndHours where CloseReadingNum LIKE '%'+@ODOHoursInactiveClosingReadings+'%'  
END  
  
IF(ISNULL(@ODOHoursStatus,'') != '')  
BEGIN  
insert into @FleetIDs  
select FleetID from FleetODOAndHours where (@Eurospec IS NULL OR CharIndex(',' + convert(varchar,Status) +',' ,  ',' + @ODOHoursStatus + ',') > 0)  
END  
  
IF(@ODOHoursStartDate IS NOT NULL AND @ODOHoursEndDate IS NOT NULL)  
BEGIN  
insert into @FleetIDs  
select FleetID from FleetODOAndHours where CAST(ReadingDate as date) >= CAST(@ODOHoursStartDate as date)  AND CAST(ReadingDate as date) <= CAST(@ODOHoursEndDate as date)  
END  
  
Declare @ServiceTypeID int=(select Top 1 LookupID from Lookup where Class='FleetServiceType' and Value='Service')  
Declare @BrakeServiceTypeID int=(select Top 1 LookupID from Lookup where Class='FleetServiceType' and Value='Brake Service')  
Declare @FridgeServiceTypeID int=(select Top 1 LookupID from Lookup where Class='FleetServiceType' and Value='Fridge Service')  
Declare @VehicleTypeID int=(select Top 1 LookupID from Lookup where Class='ODODescType' and Value='Vehicle')  
Declare @FridgeTypeID int=(select Top 1 LookupID from Lookup where Class='ODODescType' and Value='Fridge') 
Declare @InActiveStatusID int=(select Top 1 ISNULL(TRY_CAST(SettingValue AS INT), 0) from SystemSetting where SettingName='FLEET_INACTIVE_STATUS') 
IF OBJECT_ID(N'tempdb..#LatestFleetCertificate', 'U') IS NOT NULL BEGIN DROP TABLE #LatestFleetCertificate END  
CREATE TABLE #LatestFleetCertificate  
(  
ID int IDENTITY(1,1) NOT NULL,  
FleetID int,  
StartDate datetime,  
EndDate datetime,  
FleetCertificateStatusID int  
)  
  
    
;WITH cte AS    
(    
    SELECT fcert.*,    
    ROW_NUMBER() OVER (PARTITION BY fcert.FleetID ORDER BY fcert.EndDate DESC) AS rn    
    FROM FleetDetailCertificates fcert    
)    
Insert Into #LatestFleetCertificate (FleetID, StartDate, EndDate, FleetCertificateStatusID)  
SELECT FleetID,StartDate,EndDate,FleetCertificateStatusID    
FROM cte    
WHERE rn =1    
  
  IF OBJECT_ID(N'tempdb..#LastODOKms', 'U') IS NOT NULL BEGIN DROP TABLE #LastODOKms END  
CREATE TABLE #LastODOKms  
(  
ID int IDENTITY(1,1) NOT NULL,  
FleetID int,  
ODODescriptionID int,  
CloseReadingNum int,  
ReadingDate datetime,  
ODODescription varchar(max),  
PreviousReading int,  
LatestDistance int  
)  
    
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

Insert Into #LastODOKms (FleetID,ODODescriptionID, CloseReadingNum, ReadingDate, ODODescription, PreviousReading, LatestDistance)  
SELECT FleetID,ODODescriptionID,CloseReadingNum,ReadingDate,ODODescription,PreviousReading,CloseReadingNum-isnull(PreviousReading,CloseReadingNum) LatestDistance  
FROM cte    
WHERE rn =1    
  
  IF OBJECT_ID(N'tempdb..#LastODOHrs', 'U') IS NOT NULL BEGIN DROP TABLE #LastODOHrs END  
CREATE TABLE #LastODOHrs  
(  
ID int IDENTITY(1,1) NOT NULL,  
ODOHourID int,  
FleetID int,  
[Description] varchar(max),  
[Status] varchar(max),  
CloseReadingNum int,  
CaptureDate DateTime,  
ODODescriptionID int,  
ReadingDate datetime,  
[StartDate] DateTime,
[EndDate] DateTime,
PreviousReading int,  
ODODescription varchar(max),  
RN int,
LatestHrs int
)  
    
;WITH cte AS    
(    
    SELECT fh.ODOHourID, fh.FleetID, fh.[Description],fh.ODODescriptionID,fh.[Status]
	,fh.ReadingDate,fh.CloseReadingNum,     
    LAG(fh.CloseReadingNum) OVER (PARTITION BY fh.ODODescriptionID ORDER BY fh.ReadingDate asc,fh.CloseReadingNum asc) as PreviousReading,    
    od.Description as ODODescription,    
    ROW_NUMBER() OVER (PARTITION BY fh.FleetID ORDER BY fh.ReadingDate desc,fh.CloseReadingNum DESC) AS rn    
    FROM FleetODOAndHours fh    
    join ODODescription od on fh.ODODescriptionID=od.ODODescriptionID  
join Lookup st on od.ODODescStatusID=st.LookupID
    where od.ODODescTypeID=@FridgeTypeID and st.Value='Active'  
)    
Insert Into #LastODOHrs (ODOHourID, FleetID, [Description],ODODescriptionID,[Status],ReadingDate,
CloseReadingNum,PreviousReading, ODODescription, RN,LatestHrs)
SELECT *,CloseReadingNum-isnull(PreviousReading,CloseReadingNum)
FROM cte    
WHERE rn = 1  


IF OBJECT_ID(N'tempdb..#TotalFridgeHours', 'U') IS NOT NULL BEGIN DROP TABLE #TotalFridgeHours END  
CREATE TABLE #TotalFridgeHours  
(  
ID int IDENTITY(1,1) NOT NULL,  
FleetID int,  
TotalFridgehours int
)  
    
;WITH cte AS    
(    
    SELECT fh.FleetID,
	MAX(fh.CloseReadingNum)-MIN(fh.CloseReadingNum) Total
    FROM FleetODOAndHours fh    
    join ODODescription od on fh.ODODescriptionID=od.ODODescriptionID  
join Lookup st on od.ODODescStatusID=st.LookupID
    where od.ODODescTypeID=@FridgeTypeID and st.Value='Active'
	Group by fh.FleetID
)    
Insert Into #TotalFridgeHours (FleetID, TotalFridgehours)
SELECT *
FROM cte  
  
  
  IF OBJECT_ID(N'tempdb..#LastService', 'U') IS NOT NULL BEGIN DROP TABLE #LastService END  
  CREATE TABLE #LastService  
  (  
ID int IDENTITY(1,1) NOT NULL,  
FleetID int,  
FleetServiceID int,  
ServiceDate datetime,  
ServiceAt int,  
ODODescriptionID int  
  )  
  
;WITH cte1 AS    
(    
    SELECT *,    
    ROW_NUMBER() OVER (PARTITION BY FleetID ORDER BY ServiceDate desc,ServiceAt desc) AS rn    
    FROM FleetServiceDetails    
    where FleetServiceTypeID=@ServiceTypeID    
)    
Insert into #LastService (FleetID, FleetServiceID, ServiceDate, ServiceAt, ODODescriptionID)  
SELECT ls.FleetID,ls.FleetServiceID,ls.ServiceDate,ls.ServiceAt,ls.ODODescriptionID    
FROM cte1 ls    
WHERE ls.rn = 1    
    
  
IF OBJECT_ID(N'tempdb..#LastBrakeService', 'U') IS NOT NULL BEGIN DROP TABLE #LastBrakeService END  
CREATE TABLE #LastBrakeService  
(  
ID int IDENTITY(1,1) NOT NULL,  
FleetID int,  
FleetServiceID int,  
ServiceDate datetime,  
ServiceAt int,  
ODODescriptionID int  
)  
  
;WITH cte1 AS    
(    
    SELECT *,    
    ROW_NUMBER() OVER (PARTITION BY FleetID ORDER BY ServiceDate desc,ServiceAt desc) AS rn    
    FROM FleetServiceDetails    
    where FleetServiceTypeID=@BrakeServiceTypeID    
)    
Insert Into #LastBrakeService (FleetID, FleetServiceID, ServiceDate, ServiceAt, ODODescriptionID)  
SELECT ls.FleetID,ls.FleetServiceID,ls.ServiceDate,ls.ServiceAt,ls.ODODescriptionID  
FROM cte1 ls    
WHERE rn = 1  
  
  
IF OBJECT_ID(N'tempdb..#LastFridgeService', 'U') IS NOT NULL BEGIN DROP TABLE #LastFridgeService END  
CREATE TABLE #LastFridgeService  
(  
ID int IDENTITY(1,1) NOT NULL,  
FleetID int,  
FleetServiceID int,  
ServiceDate datetime,  
ServiceAt int,  
ODODescriptionID int  
)  
  
;WITH cte1 AS    
(    
    SELECT *,    
    ROW_NUMBER() OVER (PARTITION BY FleetID ORDER BY ServiceDate desc,ServiceAt desc) AS rn    
    FROM FleetServiceDetails    
    where FleetServiceTypeID=@FridgeServiceTypeID    
)    
Insert Into #LastFridgeService (FleetID, FleetServiceID, ServiceDate, ServiceAt, ODODescriptionID)  
SELECT ls.FleetID,ls.FleetServiceID,ls.ServiceDate,ls.ServiceAt,ls.ODODescriptionID  
FROM cte1 ls    
WHERE rn = 1    
  
  
IF OBJECT_ID(N'tempdb..#KmNextServices', 'U') IS NOT NULL BEGIN DROP TABLE #KmNextServices END  
CREATE TABLE #KmNextServices  
(  
ID int IDENTITY(1,1) NOT NULL,  
fleetID int,  
KMSunitNextServiceDue int,  
KMSunitNextBrakeServiceDue int,  
HrsunitNextFridgeServiceDue int  
)  
    
  Insert Into #KmNextServices (FleetID, KMSunitNextServiceDue, KMSunitNextBrakeServiceDue, HrsunitNextFridgeServiceDue)  
select fd.fleetID,    
((isnull(ls.ServiceAt,0)+isnull(fd.ServiceInterval,0))-iif(ld.LatestDistance=0,0,ld.CloseReadingNum)) KMSunitNextServiceDue,    
((isnull(lb.ServiceAt,0)+isnull(fd.BrakesServInterval,0))-iif(ld.LatestDistance=0,0,ld.CloseReadingNum)) KMSunitNextBrakeServiceDue,    
((isnull(lf.ServiceAt,0)+isnull(fd.FridgeServiceInterval,0))-iif(lh.LatestHrs=0,0,lh.CloseReadingNum)) HrsunitNextFridgeServiceDue    
from FleetDetails fd    
left join Lookup st on fd.StatusID=st.LookupID    
left join #LastODOKms ld on fd.fleetID=ld.FleetID    
left join #LastODOHrs lh on fd.fleetID=lh.FleetID    
left join #LastService ls on fd.fleetID=ls.FleetID and ld.ODODescriptionID=ls.ODODescriptionID    
left join #LastBrakeService lb on fd.fleetID=lb.FleetID and ld.ODODescriptionID=lb.ODODescriptionID    
left join #LastFridgeService lf on fd.fleetID=lf.FleetID and lh.ODODescriptionID=lf.ODODescriptionID    
  
IF OBJECT_ID(N'tempdb..#List', 'U') IS NOT NULL BEGIN DROP TABLE #List END  
CREATE TABLE #List    
(    
ID int IDENTITY(1,1) NOT NULL,  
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
BrakesServIntvls int null,
ShortRangeFuelTank varchar(5000),  
LongRangeFuelTank varchar(5000),  
ETag decimal(18,2),  
LeaseAccNo varchar(5000),  
ChassisNo varchar(5000),  
FuelSaver bit,  
CarrierType varchar(5000),  
TrackingDevice varchar(5000),  
LicenceTypeID int, 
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
LatestDistance int,
Tag decimal(18,2),
TrailerRegsV decimal(18,2),
TowbarTailLiftEtc varchar(200),
AvgValExVat decimal(18,2),
SoldInfo decimal(18,2),
Total1 decimal(18,2),
Total2 decimal(18,2),
TotalFridgeHours int,
EntityID int,
CompanyName nvarchar(500),
EntityContactID int,
ContactName nvarchar(500),
AssetName nvarchar(500),
DivisionID int,
Division varchar(500),
SalesRegionID int,
SalesRegion varchar(500),
DriverID int,
Driver varchar(500),
DriverPic varchar(500), 
FleetAdminID int,
FleetAdmin varchar(500),
FleetAdminPic varchar(500),
TotalKMTravelled int
)  
  
insert into #List  
select  
bd.fleetID,  
0,  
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
bd.LicenceTypeID,
lt.Value LicenceTypeName,  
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
odokm.PreviousReading,  
bd.AtClientID,  
ac.Value AtClientName,  
odokm.LatestDistance,
bd.Tag,
bd.TrailerRegsV,
bd.TowbarTailLiftEtc,
bd.AvgValExVat,
bd.SoldInfo,
bd.Total1,
bd.Total2,
odohrs.TotalFridgehours,
ent.EntityID,
ent.Company CompanyName,
entcont.EntityContactID,
entcont.FirstName+' '+entcont.Surname ContactName,
iif(isnull(ast.SerialNo,'') !='',isnull(ast.SerialNo,'')+'-'+acst.StockDescription,acst.StockDescription) AssetName,
bd.DivisionID,
dv.Value as Division,
bd.SalesRegionID,
srn.Value as SalesRegion,
bd.DriverID,
ISNULL(drv.Firstname,'') + ' ' + ISNULL(drv.Surname,'') as Driver,
drv.StaffPicture as DriverPic,
bd.FleetAdminID,
ISNULL(fa.Firstname,'') + ' ' + ISNULL(fa.Surname,'') as FleetAdmin,
fa.StaffPicture as FleetAdminPic,
ISNULL(kmTotal.TotalKMTravelled, 0) as TotalKMTravelled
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
left join Lookup dv on bd.DivisionID = dv.LookupID 
left join Lookup srn on bd.SalesRegionID = srn.LookupID 
left join #LastODOKms odokm on bd.fleetID = odokm.fleetID  
left join #TotalFridgeHours odohrs on bd.fleetID = odohrs.fleetID 
left join #KmNextServices ns on bd.fleetID = ns.fleetID  
left join #LatestFleetCertificate fcert on bd.fleetID = fcert.FleetID  
left join Lookup fcertst on fcert.FleetCertificateStatusID = fcertst.LookupID  
left join Lookup ac on bd.AtClientID = ac.LookupID 
left join Entity ent on bd.EntityID = ent.EntityID 
left join EntityContact entcont on bd.EntityContactID = entcont.EntityContactID 
left join AccASSET ast on bd.AssetID = ast.AssetID 
left join AccStock acst on ast.StockID = acst.StockID 
left join Lookup ct on bd.CarrierTypeID = ct.LookupID 
left join Staff drv on bd.DriverID = drv.StaffID 
left join Staff fa on bd.FleetAdminID = fa.StaffID 
left join ( SELECT   FleetID,  SUM(MaxReading - MinReading) AS TotalKMTravelled  FROM (
        SELECT   FleetID, ODODescriptionID,  MIN(CloseReadingNum) AS MinReading, MAX(CloseReadingNum) AS MaxReading  FROM FleetODOAndHours GROUP BY FleetID, ODODescriptionID ) x  GROUP BY FleetID
		) kmTotal on bd.FleetID = kmTotal.FleetID
where  
(@Category IS NULL OR CharIndex(',' + convert(varchar,bd.CategoryID) +',' ,  ',' + @Category + ',') > 0) AND  
(@Segmets IS NULL OR CharIndex(',' + convert(varchar,bd.SegmentID) +',' ,  ',' + @Segmets + ',') > 0) AND  
(@Groups IS NULL OR CharIndex(',' + convert(varchar,bd.GroupID) +',' ,  ',' + @Groups + ',') > 0) AND  
(@ObjectTypes IS NULL OR CharIndex(',' + convert(varchar,bd.ObjectTypeID) +',' ,  ',' + @ObjectTypes + ',') > 0) AND  
(@RegNum IS NULL OR bd.RegNum LIKE '%'+@RegNum+'%') AND  
(@EngineNumber IS NULL OR bd.EngineNumber LIKE '%'+@EngineNumber+'%') AND  
(@StatusList IS NULL OR CharIndex(',' + convert(varchar,bd.StatusID) +',' ,  ',' + @StatusList + ',') > 0) AND  
(@FullDescription IS NULL OR bd.FullDescription LIKE '%'+@FullDescription+'%') AND  
(@TagAxle IS NULL OR bd.TagAxle LIKE '%'+@TagAxle+'%') AND  
(@TyreSize IS NULL OR bd.TyreSize LIKE '%'+@TyreSize+'%') AND  
(@Tare IS NULL OR bd.Tare LIKE '%'+@Tare+'%') AND  
(@FleetLength IS NULL OR bd.Length LIKE '%'+@FleetLength+'%') AND  
(@Width IS NULL OR bd.Width LIKE '%'+@Width+'%') AND  
(@Height IS NULL OR bd.Height LIKE '%'+@Height+'%') AND  
(@Volume IS NULL OR bd.Volume LIKE '%'+@Volume+'%') AND  
(@GVM IS NULL OR bd.GVM LIKE '%'+@GVM+'%') AND  
(@Payload IS NULL OR bd.Payload LIKE '%'+@Payload+'%') AND  
(@ObjectID IS NULL OR bd.ObjectID LIKE '%'+@ObjectID+'%') AND  
(@ServiceInterval IS NULL OR bd.ServiceInterval=@ServiceInterval) AND  
(@BrakesServIntval IS NULL OR bd.BrakesServInterval=@BrakesServIntval) AND  
(@ShortRangeFuelTankIDs IS NULL OR CharIndex(',' + convert(varchar,bd.ShortRangeFuelTankID) +',' ,  ',' + @ShortRangeFuelTankIDs + ',') > 0) AND  
(@LongRangeFuelTankIDs IS NULL OR CharIndex(',' + convert(varchar,bd.LongRangeFuelTankID) +',' ,  ',' + @LongRangeFuelTankIDs + ',') > 0) AND  
(@ETag IS NULL OR bd.ETag LIKE '%'+@ETag+'%') AND  
(@LeaseAccNo IS NULL OR bd.LeaseAccNo LIKE '%'+@LeaseAccNo+'%') AND  
(@ChassisNo IS NULL OR bd.ChassisNo LIKE '%'+@ChassisNo+'%') AND  
(@FuelSaver IS NULL OR bd.FuelSaver LIKE '%'+@FuelSaver+'%') AND  
(@Tag IS NULL OR bd.Tag LIKE '%'+@Tag+'%') AND
(@TrailerRegsV IS NULL OR bd.TrailerRegsV LIKE '%'+@TrailerRegsV+'%') AND
(@TowbarTailLiftEtc IS NULL OR bd.TowbarTailLiftEtc LIKE '%'+@TowbarTailLiftEtc+'%') AND
(@AvgValExVat IS NULL OR bd.AvgValExVat LIKE '%'+@AvgValExVat+'%') AND
(@SoldInfo IS NULL OR bd.SoldInfo LIKE '%'+@SoldInfo+'%') AND
(@Total1 IS NULL OR bd.Total1 LIKE '%'+@Total1+'%') AND
(@Total2 IS NULL OR bd.Total2 LIKE '%'+@Total2+'%') AND
(@TotalFridgeHours IS NULL OR odohrs.TotalFridgehours LIKE '%'+@TotalFridgeHours+'%') AND
(@ODOHoursDescription IS NULL OR bd.fleetID IN (select FleetID from @FleetIDs)) AND  
(@ODOHoursInactiveClosingReadings IS NULL OR bd.fleetID IN (select FleetID from @FleetIDs)) AND  
(@ODOHoursStatus IS NULL OR bd.fleetID IN (select FleetID from @FleetIDs)) AND  
((@ODOHoursStartDate IS NULL AND @ODOHoursEndDate IS NULL) OR bd.fleetID IN (select FleetID from @FleetIDs)) AND  
(@BodyTypeID IS NULL OR CharIndex(',' + convert(varchar,bd.BodyTypeID) +',' ,  ',' + @BodyTypeID + ',') > 0) AND  
(@CarrierTypeID IS NULL OR CharIndex(',' + convert(varchar,bd.CarrierTypeID) +',' ,  ',' + @CarrierTypeID + ',') > 0) AND  
(@CostCentreID IS NULL OR CharIndex(',' + convert(varchar,bd.CostCentreID) +',' ,  ',' + @CostCentreID + ',') > 0) AND  
(@ManufacturerID IS NULL OR CharIndex(',' + convert(varchar,bd.ManufactureDate) +',' ,  ',' + @ManufacturerID + ',') > 0) AND  
(@TrackingDeviceID IS NULL OR CharIndex(',' + convert(varchar,bd.TrackingDeviceID) +',' ,  ',' + @TrackingDeviceID + ',') > 0) AND  
(@LicenceTypeIDs IS NULL OR CharIndex(',' + convert(varchar,bd.LicenceTypeID) +',' ,  ',' + @LicenceTypeIDs + ',') > 0) AND  
(@NrOfCameras IS NULL OR CharIndex(',' + convert(varchar,bd.NrOfCameras) +',' ,  ',' + @NrOfCameras + ',') > 0) AND  
(@FleetIDList IS NULL OR CharIndex(',' + convert(varchar,bd.fleetID) +',' ,  ',' + @FleetIDList + ',') > 0) AND  
(@Eurospec IS NULL OR CharIndex(',' + convert(varchar,bd.Eurospec) +',' ,  ',' + @Eurospec + ',') > 0) AND  
(@Division IS NULL OR CharIndex(',' + convert(varchar,bd.DivisionID) +',' ,  ',' + @Division + ',') > 0) AND  
(@SalesRegion IS NULL OR CharIndex(',' + convert(varchar,bd.SalesRegionID) +',' ,  ',' + @SalesRegion + ',') > 0) AND  
(@Driver IS NULL OR CharIndex(',' + convert(varchar,bd.DriverID) +',' ,  ',' + @Driver + ',') > 0) AND  
(@FleetAdmin IS NULL OR CharIndex(',' + convert(varchar,bd.FleetAdminID) +',' ,  ',' + @FleetAdmin + ',') > 0) AND  
(@CertificateStatusList IS NULL OR CharIndex(',' + convert(varchar,fcert.FleetCertificateStatusID) +',' ,  ',' + @CertificateStatusList + ',') > 0) AND  
((@CertificateStartDate IS NULL AND @CertificateEndDate IS NULL) OR (CAST(fcert.StartDate as date) >= CAST(@CertificateStartDate as date) AND CAST(fcert.EndDate as date) <= CAST(@CertificateEndDate as date))) AND  
((@ManufactureStartDate IS NULL AND @ManufactureEndDate IS NULL) OR (CAST(bd.ManufactureDate as date) >= CAST(@ManufactureStartDate as date) AND CAST(bd.ManufactureDate as date) <= CAST(@ManufactureEndDate as date))) AND  
((@LicenseExpStartDate IS NULL AND @LicenseExpEndDate IS NULL) OR (CAST(bd.LicenseExp as date) >= CAST(@LicenseExpStartDate as date) AND CAST(bd.LicenseExp as date) <= CAST(@LicenseExpEndDate as date))) AND  
(@AtClientList IS NULL OR CharIndex(',' + convert(varchar,bd.AtClientID) +',' ,  ',' + @AtClientList + ',') > 0) AND
(@IsInActive=0 OR bd.StatusID=@InActiveStatusID)  
  
SET @Count=(Select Count(*) From #List) 
update #List  
set [RowCount] = @Count
  
SELECT * from #List B  
ORDER BY  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 0 THEN B.FleetID END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 0 THEN B.FleetID END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 1 THEN B.RegistrationNo END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 1 THEN B.RegistrationNo END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 2 THEN B.EngineNumber END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 2 THEN B.EngineNumber END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 3 THEN B.SegmentName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 3 THEN B.SegmentName END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 4 THEN B.CategoryName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 4 THEN B.CategoryName END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 5 THEN B.GroupName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 5 THEN B.GroupName END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 6 THEN B.ObjectTypeName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 6 THEN B.ObjectTypeName END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 7 THEN B.Manufacturer END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 7 THEN B.Manufacturer END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 8 THEN B.BodyType END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 8 THEN B.BodyType END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 9 THEN B.CostCentreName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 9 THEN B.CostCentreName END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 10 THEN B.ModifiedDate END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 10 THEN B.ModifiedDate END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 11 THEN B.ModifiedByName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 11 THEN B.ModifiedByName END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 12 THEN B.StatusName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 12 THEN B.StatusName END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 13 THEN B.FullDescription END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 13 THEN B.FullDescription END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 14 THEN B.TagAxle END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 14 THEN B.TagAxle END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 15 THEN B.TyreSize END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 15 THEN B.TyreSize END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 16 THEN B.Tare END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 16 THEN B.Tare END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 17 THEN B.Length END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 17 THEN B.Length END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 18 THEN B.Width END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 18 THEN B.Width END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 19 THEN B.Height END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 19 THEN B.Height END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 20 THEN B.Volume END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 20 THEN B.Volume END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 21 THEN B.GVM END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 21 THEN B.GVM END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 22 THEN B.Payload END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 22 THEN B.Payload END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 23 THEN B.Service END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 23 THEN B.Service END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 24 THEN B.BrakesServIntvls END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 24 THEN B.BrakesServIntvls END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 25 THEN B.ShortRangeFuelTank END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 25 THEN B.ShortRangeFuelTank END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 26 THEN B.LongRangeFuelTank END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 26 THEN B.LongRangeFuelTank END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 27 THEN B.ETag END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 27 THEN B.ETag END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 28 THEN B.LeaseAccNo END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 28 THEN B.LeaseAccNo END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 29 THEN B.ChassisNo END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 29 THEN B.ChassisNo END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 30 THEN B.FuelSaver END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 30 THEN B.FuelSaver END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 31 THEN B.CarrierType END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 31 THEN B.CarrierType END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 32 THEN B.TrackingDevice END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 32 THEN B.TrackingDevice END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 33 THEN B.LicenceTypeName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 33 THEN B.LicenceTypeName END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 34 THEN B.NrOfCameras END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 34 THEN B.NrOfCameras END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 35 THEN B.Eurospec END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 35 THEN B.Eurospec END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 36 THEN B.LicenseExp END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 36 THEN B.LicenseExp END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 37 THEN B.ManufactureDate END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 37 THEN B.ManufactureDate END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 43 THEN B.ObjectID END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 43 THEN B.ObjectID END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 44 THEN B.KMSunitNextServiceDue END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 44 THEN B.KMSunitNextServiceDue END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 45 THEN B.KMSunitNextBrakeServiceDue END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 45 THEN B.KMSunitNextBrakeServiceDue END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 46 THEN B.HrsunitNextFridgeServiceDue END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 46 THEN B.HrsunitNextFridgeServiceDue END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 47 THEN B.CertificateStartDate END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 47 THEN B.CertificateStartDate END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 48 THEN B.CertificateEndDate END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 48 THEN B.CertificateEndDate END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 49 THEN B.CertificateStatusName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 49 THEN B.CertificateStatusName END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 50 THEN B.ReadingDate END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 50 THEN B.ReadingDate END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 51 THEN B.ODODescription END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 51 THEN B.ODODescription END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 52 THEN B.CloseReadingNum END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 52 THEN B.CloseReadingNum END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 53 THEN B.AtClientName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 53 THEN B.AtClientName END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 54 THEN B.LatestDistance END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 54 THEN B.LatestDistance END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 55 THEN B.Tag END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 55 THEN B.Tag END desc, 
CASE WHEN @SortOrder = 'asc' AND @SortBy = 56 THEN B.TrailerRegsV END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 56 THEN B.TrailerRegsV END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 57 THEN B.TowbarTailLiftEtc END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 57 THEN B.TowbarTailLiftEtc END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 58 THEN B.AvgValExVat END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 58 THEN B.AvgValExVat END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 59 THEN B.SoldInfo END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 59 THEN B.SoldInfo END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 60 THEN B.Total1 END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 60 THEN B.Total1 END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 61 THEN B.Total2 END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 61 THEN B.Total2 END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 62 THEN B.TotalFridgeHours END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 62 THEN B.TotalFridgeHours END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 66 THEN B.CompanyName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 66 THEN B.CompanyName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 67 THEN B.ContactName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 67 THEN B.ContactName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 68 THEN B.AssetName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 68 THEN B.AssetName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 69 THEN B.Division END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 69 THEN B.Division END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 70 THEN B.SalesRegion END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 70 THEN B.SalesRegion END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 71 THEN B.Driver END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 71 THEN B.Driver END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 72 THEN B.FleetAdmin END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 72 THEN B.FleetAdmin END desc,
CASE WHEN @SortOrder is null AND @SortBy = 0 THEN B.ModifiedDate END desc  
OFFSET     @Start ROWS       -- skip 10 rows  
FETCH NEXT @Length ROWS ONLY  
  
Declare @StatusViewColumn Table  
(  
StatusID int,  
Color VARCHAR(8000),  
Position int  
)  
  
insert into @StatusViewColumn  
select StatusID,StatusColor,Position from StatusViewColumn  
where UserID=@UserID and ClassType='FleetStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0  
  
Declare @UserCount int=0  
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)  
if @UserCount = 0  
BEGIN  
insert into @StatusViewColumn  
select StatusID,StatusColor,Position from StatusViewColumn  
where RoleID=@RoleID and ClassType='FleetStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0  
END  
  
 SELECT @Count = COUNT(*) FROM #List;

SELECT 
    SL.StatusID,
    UPPER(SL.Status) AS Status,
    CASE 
        WHEN SL.StatusID = 0 THEN @Count
        ELSE ISNULL(SLCOUNT.Count, 0)
    END AS Count,
    REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,
    ISNULL(SVC.Position, 0) AS Position
FROM
(
    SELECT LookupID AS StatusID, 0 AS Count, Value AS Status, 0 AS Value
    FROM lookup 
    WHERE Class = 'FleetStatus'

    UNION ALL

    SELECT 0 AS StatusID, @Count AS Count, 'TOTAL' AS Status, @Count AS Value
) SL
JOIN @StatusViewColumn SVC  
    ON SL.StatusID = SVC.StatusID  
LEFT JOIN  
(
    SELECT StatusID, COUNT(FleetID) AS Count
    FROM #List  
    GROUP BY StatusID
) SLCOUNT  
    ON SL.StatusID = SLCOUNT.StatusID  
ORDER BY SVC.Position;
END
GO