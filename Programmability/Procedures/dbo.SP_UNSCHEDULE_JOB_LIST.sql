SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_UNSCHEDULE_JOB_LIST](
@Start AS INT,
@Length AS INT,
@RoleID AS INT,
@UserID AS INT,
@IsAdmin as bit,
@JobNo as Nvarchar(max),
@Vehicle nvarchar(max),
@JobTypeID nvarchar(max),
@JobManagerID nvarchar(max),
@JobEngineerID nvarchar(max),
@JobSubTypeID nvarchar(max),
@Divisions nvarchar(max),
@JobStatusID nvarchar(max),
@Asset nvarchar(max),
@CalendarFromDate DateTime,
@CalendarToDate DateTime,
@DateFrom DateTime,
@DateTo DateTime,
@Zones nvarchar(max),
@Description nvarchar(max),
@EntityName nvarchar(max),
@MachineDetails nvarchar(max),
@RNS nvarchar(max),
@DueStartDate DateTime,
@DueEndDate DateTime,
@ProjectName nvarchar(max) = null,
@FilterJobsFor varchar(100) = null,
@SalesRegionID nvarchar(max) = null
)

AS

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2019/06/17
Last modified by  :     Bhavesh Dabhi	
Last modified      : 10/12/2024      
Comments           : Adde config condition to load job status
***************************************************************************/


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

Declare @EngineerJobIDs Table
(
  JobID int
)

if(@IsAdmin != 1)
Begin
       Insert into @DivEntityIDs
       select ed.EntityID from UserDivisions ud join EntityDivision ed on ud.DivisionID = ed.DivisionID
	   where ud.UserID = @UserID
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

if(@IsAdmin != 1)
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


Declare @StatusViewColumn Table
(
StatusID int,
Color nvarchar(max),
Position int
)

insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where UserID=@UserID and ClassType='ProjectState' and isListStatus=1 and ((@EnableJobTypeConfig = 'TRUE' AND CharIndex(',' + convert(varchar,LinkTo) +',' ,  ',' + @JobTypeID + ',') > 0) OR ((@EnableJobTypeConfig = 'FALSE') AND LinkTo IS NULL))  

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='ProjectState' and isListStatus=1 and ((@EnableJobTypeConfig = 'TRUE' AND CharIndex(',' + convert(varchar,LinkTo) +',' ,  ',' + @JobTypeID + ',') > 0) OR ((@EnableJobTypeConfig = 'FALSE') AND LinkTo IS NULL))  
END

DECLARE @CancelID int
set @CancelID = (select top 1 SettingValue from SystemSetting where SettingName = 'JOB_CANCELLED_STATUS')

IF OBJECT_ID('tempdb.dbo.#TEMP', 'U') IS NOT NULL
  DROP TABLE #TEMP;

--temp table to store pre filtered data
CREATE TABLE #TEMP 
(     
       [RowNumber] INT,
       [RowCount] INT,
       ID INT,
       JobNo VARCHAR(4000),
       JobCode VARCHAR(4000),
	   ProjectName VARCHAR(4000),
	   Company VARCHAR(4000),
	   ProjectNumber VARCHAR(4000),
	   ProjName VARCHAR(4000),
	   ContactName VARCHAR(4000),
	   JobType VARCHAR(4000),
       SubType VARCHAR(4000),
	   Description VARCHAR(4000),
	   Address NVARCHAR(MAX),
	   StartDate datetime,
	   EndDate datetime,
       Status VARCHAR(4000),
       Zone VARCHAR(4000),
       DueDate Datetime,
	   Asset VARCHAR(4000),
	   StatusColor VARCHAR(1000),
	   isExpired bit,
	   ClientAvailableDays VARCHAR(4000),
       VehicleName VARCHAR(4000),
	   MachineDescription VARCHAR(4000),
	   MachineSerialNumber VARCHAR(4000),
	   MachineNumber VARCHAR(4000),
	   TechnicianWithImages nvarchar(max),
	   EntityID int,
	   EntityContactIDs nvarchar(max),
	   AdditionalDate1 datetime,
	   AdditionalDate2 datetime,
	   AdditionalDate3 datetime,
	   DateCreated datetime,
	   HoldingCompany VARCHAR(4000),
	   SalesRegion varchar(2000)
)

INSERT INTO #TEMP
SELECT
       NULL,
       NULL,
       JobID,
       V.JobNo,
	   V.JobCode,
       V.ProjectName,
       V.Company,
       CAST(V.JobID as VARCHAR(1000)),
       V.JobCode,
       V.EntityContacts,
       V.JobType,
       V.JobSubType,
       V.Description ,
       (CASE WHEN V.JobAddress is not null AND RTRIM(LTRIM(V.JobAddress)) != '' THEN V.JobAddress ELSE V.Address END),
       V.DateStart,
       V.DateEnd,
       V.JobStatus,
       V.Zone,
       V.DueDate,
       V.AssetName,
       ISNULL(svc.Color,'#ccc'),
       (CASE WHEN (V.DateStart >= @CalendarFromDate AND V.DateStart < @CalendarToDate) OR 
	   (V.DateEnd >= @CalendarFromDate AND V.DateEnd < @CalendarToDate) THEN 0 ELSE 1 END),
	   V.ClientAvailableDays,
	   V.VehicleName,
	   STUFF((SELECT ', ' + CAST(ISNULL(md.MachineDescription,'') AS VARCHAR(max)) [text()]
         FROM JobMachine jm
join MachineDetails md
ON jm.MachineID = md.MachineConfigID
         WHERE jm.JOBID = V.JobID AND jm.EntityID = V.EntityID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as MachineDescription,
		STUFF((SELECT ', ' + CAST(ISNULL(md.Serialno,'') AS VARCHAR(max)) [text()]
         FROM JobMachine jm
join MachineDetails md
ON jm.MachineID = md.MachineConfigID
         WHERE jm.JOBID = V.JobID AND jm.EntityID = V.EntityID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as MachineSerialNumber,
		STUFF((SELECT ', ' + CAST(ISNULL(md.MachineNumber,'') AS VARCHAR(max)) [text()]
         FROM JobMachine jm
join MachineDetails md
ON jm.MachineID = md.MachineConfigID
         WHERE jm.JOBID = V.JobID AND jm.EntityID = V.EntityID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as MachineNumber,
		  STUFF((SELECT Distinct ', ' + CAST(s.Firstname +' '+ s.Surname +'~'+s.StaffPicture AS VARCHAR(max)) [text()]
         FROM JobTechnician jt
		join Staff s
		ON jt.StaffID = s.StaffID
         WHERE ProjectID = V.JobID AND jt.IsTechnician=1
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as TechnicianWithImages,
V.EntityID,
STUFF((SELECT ', ' + CAST(pc.EntityContactID AS VARCHAR(max)) [text()]
         FROM ProjContacts pc
         WHERE ProjectID = V.JobID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as EntityContactIDs,
		V.AdditionalDate1,
		V.AdditionalDate2,
		V.AdditionalDate3,
		V.DateCreated,
		V.HoldingCompany,
		V.SalesRegion
from V_JOB_LIST V
Left join @StatusViewColumn svc on V.JobStatusID = svc.StatusID
left join Projects p on V.CreatedFromProjectID = p.ProjectID
left join (select slc.LookupID,slc.SettingValue from SystemSettingLookupConfig slc join SystemSetting ss on SystemSettingID = ss.Id where SettingName = 'JOB_CANCELLED_STATUS') canstat on V.JobTypeID = canstat.LookupID

where
(@CancelID is null OR ISNULL(V.JobStatusID,0) != (CASE WHEN @EnableJobTypeConfig != 'TRUE' THEN @CancelID ELSE ISNULL(canstat.SettingValue,@CancelID) END))

AND (@IsAdmin = 1 OR V.EntityID IN (select DISTINCT EntityID from @DivEntityIDs))

AND ((select TOP 1 StaffID from JobTechnician where ProjectID = V.JobID and IsTechnician=1) IS NULL OR (V.DateStart is null AND V.DateEnd is null))

and (@DateFrom is null or @DateFrom = '' OR CAST(V.DateStart as Date) >= CAST(@DateFrom as Date))

and (@DateTo is null or @DateTo = '' OR CAST(V.DateEnd as Date) <= CAST(@DateTo as Date))

and (@JobNo IS NULL OR Convert(varchar(50), V.JobID) LIKE '%'+@JobNo+'%' OR Convert(varchar(50), V.JobCode) LIKE '%'+@JobNo+'%')

and (@ProjectName IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectName+'%' OR p.ProjectNum LIKE '%'+@ProjectName+'%' OR p.ProjectName LIKE '%'+@ProjectName+'%')

and (@JobTypeID is null or @JobTypeID = '' OR CharIndex(',' + convert(varchar,V.JobTypeID ) +',' ,  ',' + @JobTypeID + ',') > 0)

and ((select COUNT(*) from @UserJobTypeIDs) = 0 OR V.JobTypeID IN (select JobTypeID from @UserJobTypeIDs))

and (@JobStatusID is null or @JobStatusID = '' OR CharIndex(',' + convert(varchar,V.JobStatusID ) +',' ,  ',' + @JobStatusID + ',') > 0)

and (@Divisions is null or @Divisions = '' OR CharIndex(',' + convert(varchar,V.DivID ) +',' ,  ',' + @Divisions + ',') > 0)

and (@Asset is null or @Asset = '' OR CharIndex(',' + convert(varchar,V.MasterAssetID ) +',' ,  ',' + @Asset + ',') > 0)

and (@Vehicle is null or @Vehicle = '' OR CharIndex(',' + convert(varchar,V.Vehicle ) +',' ,  ',' + @Vehicle + ',') > 0)

AND (@IsAdmin = 1 OR (select COUNT(*) from @tblJobTypes) = 0 OR V.JobTypeID IN (select JobTypeID from @tblJobTypes))
AND (@IsAdmin = 1 OR (select COUNT(*) from @tblJobStatus) = 0 OR V.JobStatusID IN (select JobStatusID from @tblJobStatus))

and (@Zones is null or @Zones = '' OR V.EntityID IN (select DISTINCT EntityID from @EntityIDs))

and (@SalesRegionID is null or @SalesRegionID = '' OR CharIndex(',' + convert(varchar,V.SalesRegionID ) +',' ,  ',' + @SalesRegionID + ',') > 0)

and (@JobManagerID is null or @JobManagerID = '' OR CharIndex(',' + convert(varchar,V.JobManagerID) +',' ,  ',' + @JobManagerID + ',') > 0)

and (@JobEngineerID is null or @JobEngineerID = '' OR V.JobID IN (select DISTINCT JobID from @EngineerJobIDs))

and (@JobSubTypeID is null or @JobSubTypeID = '' OR CharIndex(',' + convert(varchar,V.JobSubTypeID ) +',' ,  ',' + @JobSubTypeID + ',') > 0)

and (ISNULL(@FilterJobsFor,'') = '' OR CAST(V.DueDate as date) IN (select CAST(CustomerDueDate as date) from @FilterJobsDates))

and (@Description is null or @Description = '' OR V.Description LIKE '%'+@Description+'%' OR V.ClientPO LIKE '%'+@Description+'%')

and (@EntityName is Null OR @EntityName = '' OR (V.Company+' - ' +V.CompanyAccountNo) LIKE '%'+@EntityName+'%' OR (V.InvoiceEntity+' - ' +V.InvoiceEntityAccountNo) LIKE '%'+@EntityName+'%')

and (@MachineDetails is null or @MachineDetails = '' OR V.JobID IN (select DISTINCT JobID from @JobIDs))

and (@RNS is null or @RNS = '' OR V.JobID IN (select DISTINCT JobID from @JobIDs))

and (@DueStartDate is null or @DueStartDate = '' OR CAST(V.DueDate as Date) >= CAST(@DueStartDate as Date))

and (@DueEndDate is null or @DueEndDate = '' OR CAST(V.DueDate as Date) <= CAST(@DueEndDate as Date))

SET @RowCount = (SELECT count(*) FROM #TEMP)

UPDATE #Temp Set [Rowcount] = @RowCount

DECLARE @DynamicSQL AS NVARCHAR (1000)

SET @DynamicSQL = 'UPDATE #TEMP SET [RowNumber] = R FROM(SELECT ID, ROW_NUMBER() OVER (ORDER BY StartDate) AS R FROM #TEMP) AS A WHERE A.ID = #TEMP.ID'

EXEC sp_executesql @DynamicSQL

SELECT * FROM #Temp
WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start))
ORDER BY [RowNumber]

DROP TABLE #TEMP
GO