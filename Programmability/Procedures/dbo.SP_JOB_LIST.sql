SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_JOB_LIST](
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@RoleID AS INT,
@UserID AS INT,
@IsAdmin as bit,
@JobNo as Nvarchar(max),
@AllEntityID as nvarchar(max),
@EntityID as Int,
@JobManagerID nvarchar(max),
@JobTypeID nvarchar(max),
@JobSubTypeID nvarchar(max),
@ClientTypeID nvarchar(max),
@ClientSubTypeID nvarchar(max),
@JobStatusID nvarchar(max),
@Description nvarchar(max),
@FilterStatus nvarchar(max),
@JobTechnicians nvarchar(max),
@Divisions nvarchar(max),
@AssetID nvarchar(max),
@StartDate DateTime,
@EndDate DateTime,
@DueStartDate DateTime,
@DueEndDate DateTime,
@Zones nvarchar(max),
@EntityName nvarchar(max),
@MachineDetails nvarchar(max),
@RNS nvarchar(max),
@Vehicle nvarchar(max),
@QuoteDescription nvarchar(max),
@ProjectName nvarchar(max),
@SelectedIDs nvarchar(max) = null,
@ShowCompleted as BIT,
@PriorityID nvarchar(max) = null,
@Search nvarchar(max) = null,
@CreatedStartDate DateTime,
@CreatedEndDate DateTime,
@ShowCanceled as BIT = 0
)

AS

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2019/06/17
Last modified by  :     Bhavesh Dabhi
Last modified     :     2021/05/22
Comments		  :		added filter for Show Canceled
***************************************************************************/

if @Length = -1 Set @Length = 2147483647 

DECLARE @PROJECT_DISPLAY varchar(500)
set @PROJECT_DISPLAY = (select SettingValue from SystemSetting where SettingName = 'PROJECT_DISPLAY')


Declare @RowCount int
Declare @JobIDs Table
(
  JobID int
)

Declare @EntityIDs Table
(
  EntityID int
)

Declare @DivEntityIDs Table
(
  EntityID int
)

if(@IsAdmin != 1)
Begin
       Insert into @DivEntityIDs
       select ed.EntityID from UserDivisions ud join EntityDivision ed on ud.DivisionID = ed.DivisionID
	   where ud.UserID = @UserID
End

if(@JobTechnicians is not null and @JobTechnicians != '')
Begin
		Insert into @JobIDs
		select ProjectID from JobTechnician jt where 
		CharIndex(',' + convert(varchar,jt.StaffID ) +',' ,  ',' + @JobTechnicians + ',') > 0
End

if(@Zones is not null and @Zones != '')
Begin
		Insert into @EntityIDs
		select EntityID from EntityAddress ea where 
		CharIndex(',' + convert(varchar,ea.ZoneID ) +',' ,  ',' + @Zones + ',') > 0
End

if(@MachineDetails is not null and @MachineDetails != '')
Begin
		Insert into @JobIDs
		select jm.JOBID from JobMachine jm join MachineDetails md on jm.MachineID = md.MachineConfigID
		left join LinkLookup ll on md.MachineMakeID = ll.LinkLookupID 
		where (md.MachineDescription LIKE '%'+@MachineDetails+'%' OR ll.Value LIKE '%'+@MachineDetails+'%' OR md.Serialno LIKE '%'+@MachineDetails+'%' OR md.MachineNumber LIKE '%'+@MachineDetails+'%')
End

if(@RNS is not null and @RNS != '')
Begin
		Insert into @JobIDs
		select am.ProjectID from AccMANUFACTURE_MATERIALS amm join AccMANUFACTURE am on amm.DocID = am.DocID
		where (amm.StockCode LIKE '%'+@RNS+'%' OR amm.StockDescription LIKE '%'+@RNS+'%' OR amm.Serialno LIKE '%'+@RNS+'%')
End

Declare @tblJobTypes Table
(
  JobTypeID int
)

Declare @tblJobStatus Table
(
  JobStatusID int
)

if(@IsAdmin != 1)
Begin
       Insert into @tblJobTypes
       select LookupID from ClientUserConfig where UserID = @UserID AND Type = 'JobType'

	   Insert into @tblJobStatus
       select LookupID from ClientUserConfig where UserID = @UserID AND Type = 'ProjectState'
End


DECLARE @SupplierAssignedStatusID int
DECLARE @SupplierAcknowledgeStatusID int
DECLARE @TechAssignedStatusID int
DECLARE @SignedOffStatusID int

set @SupplierAssignedStatusID = (select TOP 1 LinkID from ViewColumn where ListType = 'Job' AND ColumnName = 'SupplierAssigned')
set @SupplierAcknowledgeStatusID = (select TOP 1 LinkID from ViewColumn where ListType = 'Job' AND ColumnName = 'SupplierAcknowledge')
set @TechAssignedStatusID = (select TOP 1 LinkID from ViewColumn where ListType = 'Job' AND ColumnName = 'TechAssigned')
set @SignedOffStatusID = (select TOP 1 LinkID from ViewColumn where ListType = 'Job' AND ColumnName = 'SignedOff')




IF OBJECT_ID('tempdb.dbo.#TEMP', 'U') IS NOT NULL
  DROP TABLE #JobsView;

CREATE TABLE #JobsView
(JobID int,
JobCode varchar(100),
ProjectName varchar(5000),
JobNo varchar(100),
JobStatusID int,
JobStatus varchar(500),
JobTechnicians varchar(5000),
TechnicianIDS nvarchar(max),
EntityID int,
Company varchar(5000),
Email varchar(5000),
MobileNo varchar(5000),
JobManagerID int,
JobManager varchar(5000),
JobManagerPicture varchar(5000),
JobTypeID int,
JobType varchar(5000),
JobTypeColor varchar(5000),
JobSubTypeID int,
JobSubType varchar(5000),
JobSubTypeColor varchar(5000),
[Description] varchar(5000),
DueDate DateTime,
EntityContacts varchar(5000),
EntityContactIDs nvarchar(MAX),
DateCreated DateTime,
CompletionNotes varchar(5000),
DateStart DateTime,
DateEnd DateTime,
MasterAssetID int,
AssetName varchar(5000),
[Address] varchar(5000),
JobAddress varchar(5000),
[Zone] varchar(5000),
SupplierID int,
Supplier varchar(5000),
MachineSerialNumbers varchar(5000),
MachineMakeAndModel varchar(5000),
MachineNumberAndDescription varchar(5000),
ClientPO varchar(5000),
DivID int,
ClientAvailableDays nvarchar(MAX),
VehicleName varchar(5000),
Vehicle int,
InvoiceEntityID int,
InvoiceEntity varchar(5000),
CreatedBy varchar(5000),
CreatedByPicture varchar(5000),
JobEngineerID int,
JobEngineer varchar(5000),
JobEngineerPicture varchar(5000),
CreatedFromProjectID int,
HoldingCompany varchar(5000),
ProjPriority int,
PriorityName varchar(5000),
PriorityColor varchar(5000),
JobHasActivity varchar(5000)
)

Insert Into #JobsView
select
ISNULL(convert(int, proj.ProjectID),-999) as JobID,
proj.JobCode,
proj.ProjectName,
proj.ProjectNum as JobNo,
proj.ProjectStateID as JobStatusID,
st.Value as JobStatus,
STUFF((SELECT Distinct ', ' + CAST(s.Firstname+' '+s.Surname AS VARCHAR(max)) [text()]
         FROM JobTechnician jt
join Staff s
ON jt.StaffID = s.StaffID
         WHERE ProjectID = proj.ProjectID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as JobTechnicians,
STUFF((SELECT Distinct ',' + CAST(jt.StaffID AS nvarchar(max)) [text()]
         FROM JobTechnician jt
         WHERE ProjectID = proj.ProjectID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,1,'') as TechnicianIDS,
proj.EntityID,
comp.Company,
comp.Email,
comp.Switchboard as MobileNo,
proj.ProjectManagerID as JobManagerID,
stf.Firstname+' '+stf.Surname as JobManager,
stf.StaffPicture as JobManagerPicture,
proj.ProjectTypeID as JobTypeID,
jt.Value as JobType,
ISNULL(jt.Colour,'#000000') as JobTypeColor,
proj.ProjectSubTypeID as JobSubTypeID,
ll.Value as JobSubType,
'#000000' as JobSubTypeColor,
proj.ProjectNotes as Description,
proj.CustomerDueDate as DueDate,
STUFF((SELECT ', ' + CAST(ISNULL(ec.Firstname,'')+' '+ISNULL(ec.Surname,'') AS VARCHAR(max)) [text()]
         FROM ProjContacts pc
join EntityContact ec
ON pc.EntityContactID = ec.EntityContactID
         WHERE ProjectID = proj.ProjectID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as EntityContacts,
STUFF((SELECT ', ' + CAST(pc.EntityContactID AS VARCHAR(max)) [text()]
         FROM ProjContacts pc
         WHERE ProjectID = proj.ProjectID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as EntityContactIDs,
proj.DateAdded as DateCreated,
proj.CompletionNotes,
proj.DateStart,
proj.DateEnd,
proj.MasterAssetID,
ISNULL((select (CASE WHEN a.SerialNo is null THEN '' ELSE (a.SerialNo + ' - ') END) + aas.StockDescription from AccASSET a join AccStock aas on a.StockID = aas.StockID where a.AssetID = proj.MasterAssetID),'') as AssetName,
(select top 1 ISNULL(Address1,'')+' '+ISNULL(Address2,'')+' '+ISNULL(Address3,'')+' '+ISNULL(City,'')
+' '+ISNULL(Region,'')+' ' +ISNULL(Code,'')+' '+ISNULL(Country,'')+' '+ISNULL(Address4,'')
from EntityAddress 
where EntityID=proj.EntityID
order by Case when IsDefault=1 then 1   
when AddressType='Physical' then 2 
else 3 end) as Address,
(select top 1 ISNULL(Address1,'')+' '+ISNULL(Address2,'')+' '+ISNULL(Address3,'')+' '+ISNULL(City,'')
+' '+ISNULL(Region,'')+' ' +ISNULL(Code,'')+' '+ISNULL(Country,'')+' '+ISNULL(Address4,'')
from JobAddress 
where ProjectID = proj.ProjectID) as JobAddress,
(select top 1 eaz.ZoneName
from EntityAddress ea
left join EntityAddressZone eaz
on ea.ZoneID = eaz.EntityAddressZoneID 
where ea.EntityID=proj.EntityID
order by Case when IsDefault=1 then 1   
when AddressType='Physical' then 2 
else 3 end) as Zone,
CONVERT(int,proj.SupplierID) as SupplierID,
supplier.Company as Supplier,
STUFF((SELECT ', ' + CAST(ISNULL(md.Serialno,'') AS VARCHAR(max)) [text()]
         FROM JobMachine jm
join MachineDetails md
ON jm.MachineID = md.MachineConfigID
         WHERE jm.JOBID = proj.ProjectID AND jm.EntityID = proj.EntityID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as MachineSerialNumbers,
	   STUFF((SELECT ', ' + CAST(ISNULL(l.Value,'') AS VARCHAR(max)) [text()]
         FROM JobMachine jm
join MachineDetails md
ON jm.MachineID = md.MachineConfigID
Left Join Lookup l on md.MachineMakeID = l.LookupID
         WHERE jm.JOBID = proj.ProjectID AND jm.EntityID = proj.EntityID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as MachineMakeAndModel,
		STUFF((SELECT ', ' + CAST(ISNULL(md.MachineNumber +' - ' + md.MachineDescription,'') AS VARCHAR(max)) [text()]
         FROM JobMachine jm
join MachineDetails md
ON jm.MachineID = md.MachineConfigID
         WHERE jm.JOBID = proj.ProjectID AND jm.EntityID = proj.EntityID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as MachineNumberAndDescription,
proj.ClientPO,
proj.DivID,

STUFF((SELECT '~ ' + 
STUFF(
ISNULL(',' + (case when Monday=1 then 'Mon' else null end), '') + 
  ISNULL(',' + (case when Tuesday=1 then 'Tue' else null end), '') + 
  ISNULL(',' + (case when Wednesday=1 then 'Wed' else null end), '') + 
ISNULL(',' + (case when Thursday=1 then'Thu' else null end ), '') +
ISNULL(',' + (case when Friday=1 then'Fri'else null end), '') +
ISNULL(',' + (case when Saturday=1 then 'Sat' else null end), '') +
ISNULL(',' + (case when Sunday=1 then'Sun' else null end ), ''),1,1,'')
+ (case when (ec.AvailableTimeFrom is not null or ec.AvailableTimeTo is not null) 
then ' ('+CONVERT(varchar(15),ec.AvailableTimeFrom,100)+'-'+CONVERT(varchar(15),ec.AvailableTimeTo,100)+')' else '' end) 
from ProjContacts pc
join EntityContact ec on pc.EntityContactID = ec.EntityContactID
left join EntityContactDays erd on pc.EntityContactID = erd.EntityContactID
where pc.ProjectID = proj.ProjectID
FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as ClientAvailableDays,
v.VehicleRegNo + ISNULL(' - ' + v.VehicleMake,'') + ISNULL(' - ' + v.VehicleModel,'') as VehicleName,
proj.Vehicle,
proj.InvoiceEntityID,
IE.Company as InvoiceEntity,
cb.FirstName +' '+cb.Surname as CreatedBy,
cbs.StaffPicture as CreatedByPicture,
proj.EngineerID as JobEngineerID,
je.FirstName +' '+je.Surname as JobEngineer,
jes.StaffPicture as JobEngineerPicture,
proj.CreatedFromProjectID,
hc.Company as HoldingCompany,
proj.ProjPriority,
pp.Value as PriorityName,
ISNULL(pp.Colour,'#000000') as PriorityColor,
dbo.JobHasActivity(proj.ProjectID,@UserId,@IsAdmin) as JobHasActivity
from Projects proj
left join Staff stf on proj.ProjectManagerID = stf.StaffID
left join Users cb on proj.CreatedBy = cb.UserID
left join Staff cbs on cb.StaffID = cbs.StaffID
left join Users je on proj.EngineerID = je.UserID
left join Staff jes on je.StaffID = jes.StaffID
left join lookup st on proj.ProjectStateID = st.LookupID
left join Entity comp on proj.EntityID = comp.EntityID
left join Entity IE on proj.InvoiceEntityID = IE.EntityID
left join Entity hc on comp.AlternateCompanyID = hc.EntityID
left join lookup jt on proj.ProjectTypeID = jt.LookupID
left join LinkLookup ll on proj.ProjectSubTypeID = ll.LinkLookupID
left join (select * from Entity sup where IsSupplier=1) supplier on proj.SupplierID = supplier.EntityID
left join V_VEHICLE_LIST v on proj.Vehicle = v.ID
left join lookup pp on proj.ProjPriority = pp.LookupID
where proj.isJob = 1 
AND (@IsAdmin = 1 OR comp.EntityID IN (select DISTINCT EntityID from @DivEntityIDs))

AND ((@ShowCompleted = 1 AND @ShowCanceled = 1 AND (ISNULL(st.Value,'') LIKE '%complete%' OR ISNULL(st.Value,'') LIKE '%cancel%'))

OR ((@ShowCompleted = 1 AND @ShowCanceled = 0 AND ISNULL(st.Value,'') LIKE '%complete%'))

OR ((@ShowCompleted = 0 AND @ShowCanceled = 1 AND ISNULL(st.Value,'') LIKE '%cancel%'))

OR (@ShowCompleted = 0 AND @ShowCanceled = 0 AND (@JobStatusID IS NULL OR @JobStatusID = '') AND ISNULL(st.Value,'') NOT LIKE '%complete%' AND ISNULL(st.Value,'') NOT LIKE '%cancel%')

OR (@JobStatusID is not null AND @JobStatusID != '' AND CharIndex(',' + convert(varchar,proj.ProjectStateID) +',' ,  ',' + @JobStatusID + ',') > 0))


AND (@IsAdmin = 1 OR (select COUNT(*) from @tblJobTypes) = 0 OR proj.ProjectTypeID IN (select JobTypeID from @tblJobTypes))

AND (@IsAdmin = 1 OR (select COUNT(*) from @tblJobStatus) = 0 OR proj.ProjectStateID IN (select JobStatusID from @tblJobStatus))

and (@JobNo IS NULL OR Convert(varchar(50), proj.ProjectID) LIKE '%'+@JobNo+'%' OR Convert(varchar(50), proj.ProjectNum) LIKE '%'+@JobNo+'%')

--and (@QuoteDescription IS NULL OR Convert(varchar(50), cem.DocID) LIKE '%'+@QuoteDescription+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescription+'%')

--and (@ProjectName IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectName+'%' OR p.ProjectNum LIKE '%'+@ProjectName+'%')

and (@AllEntityID is null or @AllEntityID = '' OR CharIndex(',' + convert(varchar,proj.EntityID ) +',' ,  ',' + @AllEntityID + ',') > 0)

and (@EntityID IS NULL OR proj.EntityID = @EntityID)

and (@JobManagerID is null or @JobManagerID = '' OR CharIndex(',' + convert(varchar,proj.ProjectManagerID) +',' ,  ',' + @JobManagerID + ',') > 0)

and (@JobTypeID is null or @JobTypeID = '' OR CharIndex(',' + convert(varchar,proj.ProjectTypeID ) +',' ,  ',' + @JobTypeID + ',') > 0)

and (@PriorityID is null or @PriorityID = '' OR CharIndex(',' + convert(varchar,proj.ProjPriority ) +',' ,  ',' + @PriorityID + ',') > 0)

and (@JobSubTypeID is null or @JobSubTypeID = '' OR CharIndex(',' + convert(varchar,proj.ProjectSubTypeID ) +',' ,  ',' + @JobSubTypeID + ',') > 0)

and (@ClientTypeID is null or @ClientTypeID = '' OR CharIndex(',' + convert(varchar,comp.EntityTypeID ) +',' ,  ',' + @ClientTypeID + ',') > 0)

and (@ClientSubTypeID is null or @ClientSubTypeID = '' OR CharIndex(',' + convert(varchar,comp.entitysubtypeid ) +',' ,  ',' + @ClientSubTypeID + ',') > 0)

and (@Divisions is null or @Divisions = '' OR CharIndex(',' + convert(varchar,proj.DivID ) +',' ,  ',' + @Divisions + ',') > 0)

and (@Description is null or @Description = '' OR proj.ProjectNotes LIKE '%'+@Description+'%' OR proj.ClientPO LIKE '%'+@Description+'%' OR proj.ProjectName LIKE '%'+@Description+'%')

and (@FilterStatus is null or @FilterStatus = '' OR LOWER(st.Value) = LOWER(@FilterStatus))

and (@JobTechnicians is null or @JobTechnicians = '' OR proj.ProjectID IN (select DISTINCT JobID from @JobIDs))

and (@AssetID is null or @AssetID = '' OR CharIndex(',' + convert(varchar,proj.MasterAssetID ) +',' ,  ',' + @AssetID + ',') > 0)

and (@Vehicle is null or @Vehicle = '' OR CharIndex(',' + convert(varchar,proj.Vehicle ) +',' ,  ',' + @Vehicle + ',') > 0)

and (@SelectedIDs is null or @SelectedIDs = '' OR CharIndex(',' + convert(varchar,proj.ProjectID ) +',' ,  ',' + @SelectedIDs + ',') > 0)

and (@StartDate is null or @StartDate = '' OR CAST(proj.DateStart as Date) >= CAST(@StartDate as Date))

and (@EndDate is null or @EndDate = '' OR CAST(proj.DateEnd as Date) <= CAST(@EndDate as Date))

and (@DueStartDate is null or @DueStartDate = '' OR CAST(proj.CustomerDueDate as Date) >= CAST(@DueStartDate as Date))

and (@DueEndDate is null or @DueEndDate = '' OR CAST(proj.CustomerDueDate as Date) <= CAST(@DueEndDate as Date))

and (@CreatedStartDate is null or @CreatedStartDate = '' OR CAST(proj.DateAdded as Date) >= CAST(@CreatedStartDate as Date))

and (@CreatedEndDate is null or @CreatedEndDate = '' OR CAST(proj.DateAdded as Date) <= CAST(@CreatedEndDate as Date))

and (@Zones is null or @Zones = '' OR proj.EntityID IN (select DISTINCT EntityID from @EntityIDs))

and (@EntityName is Null OR @EntityName = '' OR comp.Company LIKE '%'+@EntityName+'%' OR proj.InvoiceEntityID LIKE '%'+@EntityName+'%')

and (@MachineDetails is null or @MachineDetails = '' OR proj.ProjectID IN (select DISTINCT JobID from @JobIDs))

and (@RNS is null or @RNS = '' OR proj.ProjectID IN (select DISTINCT JobID from @JobIDs))

AND(ISNULL(@search,'') = '' OR (CHARINDEX(@Search,comp.Company + ' ' + CAST(proj.ProjectID AS VARCHAR) + /*' ' + V.JobTechnicians +*/ ' ' + proj.ProjectNotes) > 0) )


IF OBJECT_ID('tempdb.dbo.#TEMP', 'U') IS NOT NULL
  DROP TABLE #TEMP;

--temp table to store pre filtered data
CREATE TABLE #TEMP 
(     
       [RowNumber] INT,
       [RowCount] INT,
       JobID INT,
       JobName VARCHAR(4000),
       JobCode VARCHAR(4000),
       JobStatusID Int,
       JobStatus VARCHAR(4000),
       JobDescription VARCHAR(4000),
       DueDate Datetime,
	   JobManagerID int,
       JobManager VARCHAR(4000),
	   JobManagerPicture VARCHAR(4000),
       TechIDS VARCHAR(4000),
       Technicians VARCHAR(4000),
	   TechnicianWithImages nvarchar(max),
       Company VARCHAR(4000),
       Email VARCHAR(4000),
	   MobileNo varchar(50),
       JobType VARCHAR(4000),
       JobSubType VARCHAR(4000),
       EntityContacts VARCHAR(4000),
	   EntityContactIDs NVARCHAR(max),
       DateCreated Datetime,
       CompletionNotes VARCHAR(4000),
       DateStart Datetime,
       DateEnd Datetime,
       DateChange Datetime,
       isNoteCaptured bit,
       isStockCaptured bit,
	   SupplierID INT,
	   Supplier VARCHAR(4000),
	   AssetName VARCHAR(4000),
	   MachineSerialNumbers NVARCHAR(MAX),
	   VehicleName VARCHAR(4000),
	   InvoiceEntity VARCHAR(4000),
	   ClientPO Nvarchar(4000),
	   isMachineDetails bit,
	   EntityID int,
	   MachineMakeAndModel NVARCHAR(MAX),
	   MachineNumberAndDescription NVARCHAR(MAX),
	   Division VARCHAR(4000),
	   QuoteNo bigint,
	   QuoteDescription NVARCHAR(MAX),
	   CreatedBy VARCHAR(4000),
	   JobEngineerID int,
	   JobEngineer VARCHAR(4000),
	   JobEngineerPicture VARCHAR(4000),
	   [Address] NVARCHAR(MAX),
	   ProjectName NVARCHAR(MAX),
	   HoldingCompany NVARCHAR(MAX),
	   SupplierAssigned DateTime,
	   SupplierAcknowledge DateTime,
	   TechAssigned DateTime,
	   SignedOff DateTime,
	   PriorityName NVARCHAR(MAX),
	   JobTypeID int,
	   JobSubTypeID int,
	   PriorityID int,
	   JobTypeColor NVARCHAR(MAX),
	   JobSubTypeColor NVARCHAR(MAX),
	   CreatedByPicture NVARCHAR(MAX),
	   PriorityColor NVARCHAR(MAX),
	   JobHasActivity NVARCHAR(MAX),
	   ClientAvailableDays NVARCHAR(MAX)
)

INSERT INTO #TEMP
SELECT
       NULL,
       NULL,
       JobID,
       ISNULL(V.ProjectName,'') as JobName,
       V.JobCode,
       V.JobStatusID,
       V.JobStatus,
       V.Description as JobDescription,
       V.DueDate,
	   V.JobManagerID,
       V.JobManager,
	   V.JobManagerPicture,
       V.TechnicianIDS as TechIDS,
       V.JobTechnicians as Technicians,
	   STUFF((SELECT Distinct ', ' + CAST(s.Firstname +' '+ s.Surname +'~'+s.StaffPicture AS VARCHAR(max)) [text()]
         FROM JobTechnician jt
		join Staff s
		ON jt.StaffID = s.StaffID
         WHERE ProjectID = V.JobID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as TechnicianWithImages,
       V.Company,
       V.Email,
	   V.MobileNo,
       V.JobType,
       V.JobSubType,
       V.EntityContacts,
	   V.EntityContactIDs,
       V.DateCreated,
       V.CompletionNotes,
       V.DateStart,
       V.DateEnd,
       (select Top 1 Date from JobStatus_Log where JobID = V.JobID order by Date desc) as DateChange,
       (CASE WHEN (select COUNT(*) from Notes where ProjectID = V.JobID) > 0 THEN 1 ELSE 0 END) as isNoteCaptured,
       (CASE WHEN (select COUNT(*) from Job_Stock where DocID = V.JobID) > 0 THEN 1 ELSE 0 END) as isStockCaptured,
	   V.SupplierID,
	   V.Supplier,
	   V.AssetName,
	   V.MachineSerialNumbers,
	   V.VehicleName,
	   V.InvoiceEntity,
	   V.ClientPO,
	   (CASE WHEN (select COUNT(*) from MachineDetails md join JobMachine jm on md.MachineConfigID = jm.MachineID where JOBID = V.JobID) > 0 THEN 1 ELSE 0 END) as isMachineDetails,
	   V.EntityID,
	   V.MachineMakeAndModel,
	   V.MachineNumberAndDescription,
		l.Value as Division,
		cem.DocID as QuoteNo,
		ISNULL(cem.Descr,'') as QuoteDescription,
		V.CreatedBy,
		V.JobEngineerID,
		V.JobEngineer,
		V.JobEngineerPicture,
		V.JobAddress as Address,
		(CASE WHEN LOWER(@PROJECT_DISPLAY) = 'project_name' THEN ISNULL(p.ProjectName,'')
		WHEN LOWER(@PROJECT_DISPLAY) = 'project_code' THEN ISNULL(p.ProjectNum,'')
		WHEN LOWER(@PROJECT_DISPLAY) = 'project_code_project_name' THEN ISNULL(p.ProjectNum,'') + ' - ' + (CASE WHEN p.ProjectName IS NULL THEN '' ELSE p.ProjectName END)
		WHEN LOWER(@PROJECT_DISPLAY) = 'project_id_project_name' THEN CONVERT(varchar(50),p.ProjectID) + ' - ' + (CASE WHEN p.ProjectName IS NULL THEN '' ELSE p.ProjectName END)
		ELSE '' END) as ProjectName,
		V.HoldingCompany,
		(CASE WHEN @SupplierAssignedStatusID IS NOT NULL 
		THEN (select TOP 1 Date from JobStatus_Log where StatusID = @SupplierAssignedStatusID AND JobID = V.JobID order by Date desc)
		ELSE null END) as SupplierAssigned,
		(CASE WHEN @SupplierAcknowledgeStatusID IS NOT NULL 
		THEN (select TOP 1 Date from JobStatus_Log where StatusID = @SupplierAcknowledgeStatusID AND JobID = V.JobID order by Date desc)
		ELSE null END) as SupplierAcknowledge,
		(CASE WHEN @TechAssignedStatusID IS NOT NULL 
		THEN (select TOP 1 Date from JobStatus_Log where StatusID = @TechAssignedStatusID AND JobID = V.JobID order by Date desc)
		ELSE null END) as TechAssigned,
		(CASE WHEN @SignedOffStatusID IS NOT NULL 
		THEN (select TOP 1 Date from JobStatus_Log where StatusID = @SignedOffStatusID AND JobID = V.JobID order by Date desc)
		ELSE null END) as SignedOff,
		V.PriorityName,
		V.JobTypeID,
		V.JobSubTypeID,
		V.ProjPriority,
		V.JobTypeColor,
		V.JobSubTypeColor,
		V.CreatedByPicture,
		V.PriorityColor,
		V.JobHasActivity,
		V.ClientAvailableDays
from #JobsView V
left join Entity e on V.EntityID = e.EntityID
left join Lookup l on V.DivID = l.LookupID
left join COST_ESTIMATE_MASTER cem on V.JobID = cem.ProjectID
left join Projects p on V.CreatedFromProjectID = p.ProjectID
where
(@QuoteDescription IS NULL OR Convert(varchar(50), cem.DocID) LIKE '%'+@QuoteDescription+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescription+'%')

and (@ProjectName IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectName+'%' OR p.ProjectNum LIKE '%'+@ProjectName+'%')




SET @RowCount = (SELECT count(*) FROM #TEMP)

UPDATE #Temp Set [Rowcount] = @RowCount

DECLARE @DynamicSQL AS NVARCHAR (1000)
DECLARE @Colname AS VARCHAR(100)

SET @Colname =
CASE ISNULL(@SortColumn,0)
                     WHEN 1 THEN 'JobID'
                     WHEN 2 THEN 'JobCode'
                     WHEN 3 THEN 'Company '
                     WHEN 4 THEN 'JobStatus'
                     WHEN 5 THEN 'Description'
                     WHEN 6 THEN 'JobType'
                     WHEN 7 THEN 'JobManager'
                     WHEN 8 THEN 'Technicians'
                     WHEN 9 THEN 'DueDate'
                     WHEN 10 THEN 'EntityContacts'
                     WHEN 11 THEN 'DateCreated'
                     WHEN 12 THEN 'CompletionNotes'
                     WHEN 13 THEN 'DateStart'
                     WHEN 14 THEN 'JobSubType'
					 WHEN 15 THEN 'JobID'
                     WHEN 16 THEN 'ProjectName'
					 WHEN 16 THEN 'JobID'
					 WHEN 17 THEN 'JobID'
					 WHEN 18 THEN 'JobID'
					 WHEN 19 THEN 'JobID'
					 WHEN 20 THEN 'JobID'
                     WHEN 21 THEN 'MachineSerialNumbers'
                     WHEN 22 THEN 'AssetName'
                     WHEN 23 THEN 'VehicleName'
                     WHEN 24 THEN 'InvoiceEntity'
					 WHEN 25 THEN 'ClientPO'
					 WHEN 26 THEN 'JobID'
					 WHEN 27 THEN 'MachineMakeAndModel'
					 WHEN 28 THEN 'MachineNumberAndDescription'
					 WHEN 29 THEN 'Division'
					 WHEN 30 THEN 'QuoteNo'
					 WHEN 31 THEN 'QuoteDescription'
					 WHEN 32 THEN 'CreatedBy'
					 WHEN 33 THEN 'JobEngineer'
					 WHEN 34 THEN 'Address'
					 WHEN 35 THEN 'ProjectName'
					 WHEN 36 THEN 'JobID'
					 WHEN 37 THEN 'JobID'
					 WHEN 38 THEN 'HoldingCompany'
					 WHEN 39 THEN 'SupplierAssigned'
					 WHEN 40 THEN 'SupplierAcknowledge'
					 WHEN 41 THEN 'TechAssigned'
					 WHEN 42 THEN 'SignedOff'
					 WHEN 43 THEN 'PriorityName'
					 WHEN 44 THEN 'JobID'
					 WHEN 45 THEN 'ClientAvailableDays'
                     WHEN 0 THEN 'JobID' END

SET @DynamicSQL = 'UPDATE #TEMP SET [RowNumber] = R FROM(SELECT JOBID, ROW_NUMBER() OVER (ORDER BY ' + @Colname + ' ' + ISNULL(@SortDir,'desc') + ') AS R FROM #TEMP) AS A WHERE A.JobID = #TEMP.JobID'

EXEC sp_executesql @DynamicSQL

SELECT * FROM #Temp
WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start))
ORDER BY [RowNumber]

DROP TABLE #TEMP
GO