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
@ProjectName nvarchar(max) = null
)

AS

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2019/06/18
Last modified by  :     Bhavesh Dabhi
Last modified     :     2020/11/23
Comments          :     Added job type and job status security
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
  JobTechnician int
)
Declare @TechCount int
select @TechCount=Count(LookupID) from ClientUserConfig where UserID=@UserID and Type='JobTechnician'

if(@IsAdmin != 1 AND @IsJobManager != 1)
Begin
       Insert into @DivEntityIDs
       select ed.EntityID from UserDivisions ud join EntityDivision ed on ud.DivisionID = ed.DivisionID
	   where ud.UserID = @UserID
End

if(@Technicians is not null and @Technicians != '')
Begin
		Insert into @JobIDs
		select ProjectID from JobTechnician jt where 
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


Declare @StatusViewColumn Table
(
StatusID int,
Color nvarchar(max),
Position int
)

insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where UserID=@UserID and ClassType='ProjectState' and isListStatus=1

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='ProjectState' and isListStatus=1
END

DECLARE @CancelID int
set @CancelID = (select LookupID from Lookup where Class = 'ProjectState' AND Value = 'Cancelled')

SELECT
       JobID,
       V.ProjectName as JobName,
	   V.DateStart as StartDate,
       V.DateEnd as EndDate,
	   s.StaffID,
	   s.Firstname +' '+s.Surname as StaffName,
	   s.StaffPicture,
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
	   jt.JobTechnicianID as JobTechID,
	   V.JobEngineer,
	   ISNULL(svc.Color,'#ccc') as StatusColor,
	   V.ClientPO,
	   (CASE WHEN V.JobAddress is not null AND RTRIM(LTRIM(V.JobAddress)) != '' THEN V.JobAddress ELSE V.Address END) as Address,
       V.DueDate as CustomerDueDate,
      (CASE WHEN @JobID is not null AND V.JobID = @JobID THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsDefault,
	  dbo.JobHasActivity(V.JobID,@UserID,(CASE WHEN @IsAdmin = 1 OR @IsJobManager = 1 THEN CAST(1 as bit) ELSE @IsAdmin END)) as JobHasActivity,
V.EntityID,
(SELECT TOP 1 pc.EntityContactID FROM ProjContacts pc WHERE ProjectID = V.JobID) as EntityContactID
from V_JOB_LIST V
JOIN JobTechnician jt on V.JobID = jt.ProjectID
JOIN Staff s on jt.StaffID = s.StaffID
Left join @StatusViewColumn svc on V.JobStatusID = svc.StatusID
left join Projects p on V.CreatedFromProjectID = p.ProjectID

where
(@TechCount = 0 or jt.StaffID in (select LookupID from ClientUserConfig where UserID=@UserID and Type='JobTechnician'))

AND (@CancelID is null OR V.JobStatusID != @CancelID)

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

and (V.DateStart is not null AND V.DateEnd is not null AND 
((CAST(V.DateStart as Date) >= CAST(@StartDate as Date) AND CAST(V.DateStart as Date) < CAST(@EndDate as Date)) OR
(CAST(V.DateEnd as Date) >= CAST(@StartDate as Date) AND CAST(V.DateEnd as Date) < CAST(@EndDate as Date)) OR
(CAST(@StartDate as Date) >= CAST(V.DateStart as Date) AND CAST(@EndDate as Date) <= CAST(V.DateEnd as Date))))

and (@Zones is null or @Zones = '' OR V.EntityID IN (select DISTINCT EntityID from @EntityIDs))

and (@JobManagerID is null or @JobManagerID = '' OR CharIndex(',' + convert(varchar,V.JobManagerID) +',' ,  ',' + @JobManagerID + ',') > 0)

and (@JobEngineerID is null or @JobEngineerID = '' OR CharIndex(',' + convert(varchar,V.EngineerID) +',' ,  ',' + @JobEngineerID + ',') > 0)

and (@JobSubTypeID is null or @JobSubTypeID = '' OR CharIndex(',' + convert(varchar,V.JobSubTypeID ) +',' ,  ',' + @JobSubTypeID + ',') > 0)

and (@Description is null or @Description = '' OR V.Description LIKE '%'+@Description+'%' OR V.ClientPO LIKE '%'+@Description+'%')

and (@EntityName is Null OR @EntityName = '' OR V.Company LIKE '%'+@EntityName+'%' OR V.InvoiceEntity LIKE '%'+@EntityName+'%')

and (@MachineDetails is null or @MachineDetails = '' OR V.JobID IN (select DISTINCT JobID from @JobIDs))

and (@RNS is null or @RNS = '' OR V.JobID IN (select DISTINCT JobID from @JobIDs))
GO