SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_SCHEDULE_JOB_LIST](
@RoleID AS INT,
@UserID AS INT,
@IsAdmin as bit,
@JobID as INT,
@JobNo as Nvarchar(max),
@Vehicle nvarchar(max),
@JobTypeID nvarchar(max),
@JobManagerID nvarchar(max),
@JobEngineerID nvarchar(max),
@JobSubTypeID nvarchar(max),
@Divisions nvarchar(max),
@JobStatusID nvarchar(max),
@Technicians nvarchar(max),
@Asset nvarchar(max),
@StartDate DateTime,
@EndDate DateTime,
@DateFrom DateTime,
@DateTo DateTime,
@Zones nvarchar(max),
@Description nvarchar(max),
@EntityName nvarchar(max),
@MachineDetails nvarchar(max),
@RNS nvarchar(max),
@ProjectName nvarchar(max) = null,
@FilterJobsFor varchar(100) = null,
@SalesRegionID nvarchar(max) = null
)

AS

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2019/06/18
Last modified by  :     Bhavesh Dabhi
Last modified      : 10/12/2024      
Comments           : Adde config condition to load job status
***************************************************************************/

Declare @IsJobManager bit
set @IsJobManager = (select ISNULL(ss.isJobManager,0) from Users uu join Staff ss on uu.StaffID = ss.StaffID where uu.UserID = @UserID)

Declare @EnableJobTypeConfig varchar(50)
set @EnableJobTypeConfig = (select SettingValue from SystemSetting where SettingName = 'LOAD_JOBS_BASED_ON_JOB_TYPES')

Declare @UserJobTypeIDs Table
(
  JobTypeID int
)

IF(@EnableJobTypeConfig = 'TRUE')
BEGIN
	Insert into @UserJobTypeIDs(JobTypeID)
	select LookupID from ClientUserConfig where Type = 'JobType' AND UserID = @UserID
END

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

Declare @SecurityJobTechnician Table
(
  JobIDs int
)

Declare @EngineerJobIDs Table
(
  JobID int
)

insert into @SecurityJobTechnician
select jt.ProjectID from ClientUserConfig cu join JobTechnician jt on cu.LookupID = jt.StaffID where UserID=@UserID and Type='JobTechnician'


if(@IsAdmin != 1 AND @IsJobManager != 1)
Begin
       Insert into @DivEntityIDs
       select ed.EntityID from UserDivisions ud join EntityDivision ed on ud.DivisionID = ed.DivisionID
	   where ud.UserID = @UserID
End

if(@Technicians is not null and @Technicians != '')
Begin
		Insert into @JobIDs
		select ProjectID from JobTechnician jt where jt.IsTechnician=1 and
		CharIndex(',' + convert(varchar,jt.StaffID ) +',' ,  ',' + @Technicians + ',') > 0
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
		where (md.MachineDescription LIKE '%'+@MachineDetails+'%' OR ll.Value LIKE '%'+@MachineDetails+'%' OR md.Serialno LIKE '%'+@MachineDetails+'%')
End

if(@RNS is not null and @RNS != '')
Begin
		Insert into @JobIDs
		select am.ProjectID from AccMANUFACTURE_MATERIALS amm join AccMANUFACTURE am on amm.DocID = am.DocID
		where (amm.StockCode LIKE '%'+@RNS+'%' OR amm.StockDescription LIKE '%'+@RNS+'%' OR amm.Serialno LIKE '%'+@RNS+'%')
End

if(@JobEngineerID is not null and @JobEngineerID != '')
Begin
		Insert into @EngineerJobIDs
		select ProjectID from JobTechnician jt where jt.IsEngineer=1 and
		CharIndex(',' + convert(varchar,jt.StaffID ) +',' ,  ',' + @JobEngineerID + ',') > 0
End

Declare @tblJobTypes Table
(
  JobTypeID int
)

Declare @tblJobStatus Table
(
  JobStatusID int
)

if(@IsAdmin != 1 AND @IsJobManager != 1)
Begin
       Insert into @tblJobTypes
       select LookupID from ClientUserConfig where UserID = @UserID AND Type = 'JobType'

	   Insert into @tblJobStatus
       select LookupID from ClientUserConfig where UserID = @UserID AND Type = 'ProjectState'
End

Declare @FilterJobsDates Table
(
  CustomerDueDate datetime
)

IF(ISNULL(@FilterJobsFor,'') != '')
BEGIN
	IF(@FilterJobsFor = 'today')
	BEGIN
		insert into @FilterJobsDates
		values(GETDATE())
	END
	ELSE IF(@FilterJobsFor = 'tomorrow')
	BEGIN
		insert into @FilterJobsDates
		values(DATEADD(day, 1, GETDATE()))
	END
	ELSE IF(@FilterJobsFor = 'todaytomorrow')
	BEGIN
		insert into @FilterJobsDates
		values(GETDATE()),
		(DATEADD(day, 1, GETDATE()))
	END
	ELSE IF(@FilterJobsFor = 'next3days')
	BEGIN
		insert into @FilterJobsDates
		values(GETDATE()),
		(DATEADD(day, 1, GETDATE())),
		(DATEADD(day, 2, GETDATE()))
	END
	ELSE IF(@FilterJobsFor = 'next4days')
	BEGIN
		insert into @FilterJobsDates
		values(GETDATE()),
		(DATEADD(day, 1, GETDATE())),
		(DATEADD(day, 2, GETDATE())),
		(DATEADD(day, 3, GETDATE()))
	END
END

DECLARE @CancelID int
set @CancelID = (select top 1 SettingValue from SystemSetting where SettingName = 'JOB_CANCELLED_STATUS')

SELECT
       JobID,
       V.ProjectName as JobName,
	   V.DateStart as StartDate,
       V.DateEnd as EndDate,
	   V.JobType as JobTypeName,
	   V.JobSubType as JobSubTypeName,
	   V.EntityContacts as CompanyContact,
	   V.JobNo as ProjectNum,
       V.Company,
       V.Description,
       V.Address as Location,
	   V.JobCode,
       V.JobStatus,
	   V.EntityID,
	   V.TechnicianIDS,
	   V.JobEngineers,
	  ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = V.JobStatusID AND isListStatus = 1 AND ClassType = 'ProjectState' and ((@EnableJobTypeConfig = 'TRUE' AND LinkTo = V.JobTypeID) OR (@EnableJobTypeConfig = 'FALSE' AND LinkTo IS NULL)) ),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = V.JobStatusID AND isListStatus = 1 AND ClassType = 'ProjectState' and ((@EnableJobTypeConfig = 'TRUE' AND LinkTo = V.JobTypeID) OR (@EnableJobTypeConfig = 'FALSE' AND LinkTo IS NULL)) ),'#000000')) as StatusColor,
	   V.ClientPO,
	   (CASE WHEN V.JobAddress is not null AND RTRIM(LTRIM(V.JobAddress)) != '' THEN V.JobAddress ELSE V.Address END) as Address,
       V.DueDate as CustomerDueDate,
      (CASE WHEN @JobID is not null AND V.JobID = @JobID THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsDefault,
V.EntityID,
(SELECT TOP 1 pc.EntityContactID FROM ProjContacts pc WHERE ProjectID = V.JobID) as EntityContactID,
V.AdditionalDate1,
V.AdditionalDate2,
V.AdditionalDate3,
V.DateCreated,
V.SalesRegion,
V.HoldingCompany
from V_JOB_LIST V
left join Projects p on V.CreatedFromProjectID = p.ProjectID
left join (select slc.LookupID,slc.SettingValue from SystemSettingLookupConfig slc join SystemSetting ss on SystemSettingID = ss.Id where SettingName = 'JOB_CANCELLED_STATUS') canstat on p.projTypeID = canstat.LookupID
where ISNULL(V.TechnicianIDS,'') != '' AND
((select count(*) from @SecurityJobTechnician) = 0 or V.JobID in (select JobID from @SecurityJobTechnician))
AND (@CancelID is null OR ISNULL(V.JobStatusID,0) != (CASE WHEN @EnableJobTypeConfig != 'TRUE' THEN @CancelID ELSE ISNULL(canstat.SettingValue,@CancelID) END))
AND (@IsAdmin = 1 OR @IsJobManager = 1 OR V.EntityID IN (select DISTINCT EntityID from @DivEntityIDs))
and (@DateFrom is null or @DateFrom = '' OR CAST(V.DateStart as Date) >= CAST(@DateFrom as Date))
and (@DateTo is null or @DateTo = '' OR CAST(V.DateEnd as Date) <= CAST(@DateTo as Date))
and (@JobNo IS NULL OR Convert(varchar(50), V.JobID) LIKE '%'+@JobNo+'%' OR Convert(varchar(50), V.JobCode) LIKE '%'+@JobNo+'%')
and (@ProjectName IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectName+'%' OR p.ProjectNum LIKE '%'+@ProjectName+'%' OR p.ProjectName LIKE '%'+@ProjectName+'%')
and (@JobTypeID is null or @JobTypeID = '' OR CharIndex(',' + convert(varchar,V.JobTypeID ) +',' ,  ',' + @JobTypeID + ',') > 0)
and ((select COUNT(*) from @UserJobTypeIDs) = 0 OR V.JobTypeID IN (select JobTypeID from @UserJobTypeIDs))
and (@JobStatusID is null or @JobStatusID = '' OR CharIndex(',' + convert(varchar,V.JobStatusID ) +',' ,  ',' + @JobStatusID + ',') > 0)
AND (@IsAdmin = 1 OR @IsJobManager = 1 OR (select COUNT(*) from @tblJobTypes) = 0 OR V.JobTypeID IN (select JobTypeID from @tblJobTypes))
AND (@IsAdmin = 1 OR @IsJobManager = 1 OR (select COUNT(*) from @tblJobStatus) = 0 OR V.JobStatusID IN (select JobStatusID from @tblJobStatus))
and (@Technicians is null or @Technicians = '' OR V.JobID IN (select DISTINCT JobID from @JobIDs))
and (@Divisions is null or @Divisions = '' OR CharIndex(',' + convert(varchar,V.DivID ) +',' ,  ',' + @Divisions + ',') > 0)
and (@Asset is null or @Asset = '' OR CharIndex(',' + convert(varchar,V.MasterAssetID ) +',' ,  ',' + @Asset + ',') > 0)
and (@Vehicle is null or @Vehicle = '' OR CharIndex(',' + convert(varchar,V.Vehicle ) +',' ,  ',' + @Vehicle + ',') > 0)
and (ISNULL(@FilterJobsFor,'') = '' OR CAST(V.DueDate as date) IN (select CAST(CustomerDueDate as date) from @FilterJobsDates))
and (V.DateStart is not null AND V.DateEnd is not null AND 
((CAST(V.DateStart as Date) >= CAST(@StartDate as Date) AND CAST(V.DateStart as Date) < CAST(@EndDate as Date)) OR
(CAST(V.DateEnd as Date) >= CAST(@StartDate as Date) AND CAST(V.DateEnd as Date) < CAST(@EndDate as Date)) OR
(CAST(@StartDate as Date) >= CAST(V.DateStart as Date) AND CAST(@EndDate as Date) <= CAST(V.DateEnd as Date))))
and (@Zones is null or @Zones = '' OR V.EntityID IN (select DISTINCT EntityID from @EntityIDs))
and (@SalesRegionID is null or @SalesRegionID = '' OR CharIndex(',' + convert(varchar,V.SalesRegionID) +',' ,  ',' + @SalesRegionID + ',') > 0)
and (@JobManagerID is null or @JobManagerID = '' OR CharIndex(',' + convert(varchar,V.JobManagerID) +',' ,  ',' + @JobManagerID + ',') > 0)
and (@JobEngineerID is null or @JobEngineerID = '' OR V.JobID IN (select DISTINCT JobID from @EngineerJobIDs))
and (@JobSubTypeID is null or @JobSubTypeID = '' OR CharIndex(',' + convert(varchar,V.JobSubTypeID ) +',' ,  ',' + @JobSubTypeID + ',') > 0)
and (@Description is null or @Description = '' OR V.Description LIKE '%'+@Description+'%' OR V.ClientPO LIKE '%'+@Description+'%')
and (@EntityName is Null OR @EntityName = '' OR (V.Company+' - ' +V.CompanyAccountNo) LIKE '%'+@EntityName+'%' OR (V.InvoiceEntity+' - ' +V.InvoiceEntityAccountNo) LIKE '%'+@EntityName+'%')
and (@MachineDetails is null or @MachineDetails = '' OR V.JobID IN (select DISTINCT JobID from @JobIDs))
and (@RNS is null or @RNS = '' OR V.JobID IN (select DISTINCT JobID from @JobIDs))
GO