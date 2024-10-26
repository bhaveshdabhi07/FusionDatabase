SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_JOB_LIST_APP](
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortDir as Nvarchar(10),
@UserID AS INT,
@IsAdmin as bit,
@JobNo as Nvarchar(1000),
@AllEntityID as nvarchar(1000),
@EntityID as Int,
@JobManagerID nvarchar(1000),
@JobTypeID nvarchar(1000),
@JobSubTypeID nvarchar(1000),
@JobStatusID nvarchar(1000),
@Description nvarchar(1000),
@FilterStatus nvarchar(1000),
@JobTechnicians nvarchar(1000),
@Divisions nvarchar(1000),
@AssetID nvarchar(1000),
@StartDate DateTime,
@EndDate DateTime,
@DueStartDate DateTime,
@DueEndDate DateTime,
@Zones nvarchar(1000),
@EntityName nvarchar(1000),
@MachineDetails nvarchar(1000),
@RNS nvarchar(1000),
@Vehicle nvarchar(1000),
@Search VARCHAR(1000)
)

AS

/***************************************************************************
Created by        :     Dylan Auton
Created date      :     2020/05/06
Last modified by  :     Freddy Schlechter
Last modified     :     2024/05/21
Comments		  :		I did some bad things
***************************************************************************/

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
		select ProjectID from JobTechnician jt where jt.IsTechnician='true' and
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

IF OBJECT_ID('tempdb.dbo.#TEMP', 'U') IS NOT NULL
  DROP TABLE #TEMP;

--temp table to store pre filtered data
CREATE TABLE #TEMP 
(     
       [RowNumber] INT,
       [RowCount] INT,
    --   JobID INT,
    --   JobName VARCHAR(4000),
    --   JobCode VARCHAR(4000),
    --   JobStatusID Int,
    --   JobStatus VARCHAR(4000),
    --   JobDescription VARCHAR(4000),
    --   DueDate Datetime,
    --   JobManager VARCHAR(4000),
    --   TechIDS VARCHAR(4000),
    --   Technicians VARCHAR(4000),
	   --TechnicianWithImages nvarchar(max),
    --   Company VARCHAR(4000),
    --   Email VARCHAR(4000),
    --   JobType VARCHAR(4000),
    --   JobSubType VARCHAR(4000),
    --   EntityContacts VARCHAR(4000),
    --   DateCreated Datetime,
    --   CompletionNotes VARCHAR(4000),
    --   DateStart Datetime,
    --   DateEnd Datetime,
    --   DateChange Datetime,
    --   isNoteCaptured bit,
    --   isStockCaptured bit,
	   --SupplierID INT,
	   --Supplier VARCHAR(4000),
	   --AssetName VARCHAR(4000),
	   --MachineSerialNumbers NVARCHAR(MAX),
	   --VehicleName VARCHAR(4000),
	   --InvoiceEntity VARCHAR(4000),
	   --ClientPO Nvarchar(4000),
	   --isMachineDetails bit,
	   --EntityID int,
	   --MachineMakeAndModel NVARCHAR(MAX),
	   --MachineNumberAndDescription NVARCHAR(MAX),
	   --Division VARCHAR(4000),
	   --QuoteNo bigint,
	   --QuoteDescription NVARCHAR(MAX),
	   --CreatedBy VARCHAR(4000),
	   --JobEngineer VARCHAR(4000),
	   --[Address] NVARCHAR(MAX),
	   --ProjectName NVARCHAR(MAX)
	   
	[JobID] INT, 
    [JobCode] VARCHAR(100), 
    [ProjectName] VARCHAR(200), 
    [JobNo] VARCHAR(100), 
    [JobStatusID] INT, 
    [JobStatus]  VARCHAR(100), 
    [JobTechnicians] VARCHAR(4000),
    [TechnicianIDS] INT,--(4000),     --INT???
    [EntityID] INT, 
    [Company] VARCHAR(1000), 
	[Email] VARCHAR(1000), 
	[JobManagerID] INT, 
	[JobManager] VARCHAR(100), 
	[JobTypeID] INT, 
	[JobType] VARCHAR(100), 
	[JobSubTypeID] INT, 
	[JobSubType] VARCHAR(100), 
	[Description] VARCHAR(4000), 
	[DueDate] DATETIME, 
	[EntityContacts] VARCHAR(4000), 
	[DateCreated] DATETIME, 
	[CompletionNotes] VARCHAR(4000), 
	[DateStart] DATETIME, 
	[DateEnd] DATETIME, 
	[MasterAssetID] INT, 
	[AssetName] VARCHAR(100), 
	[Address] VARCHAR(4000), 
	[JobAddress] VARCHAR(4000), 
	[Zone] VARCHAR(4000), 
	[SupplierID] BIGINT,
	[Supplier] VARCHAR(100), 
	[MachineSerialNumbers] VARCHAR(4000), 
	[ClientPO] VARCHAR(300), 
	[DivID] INT, 
	[ClientAvailableDays] VARCHAR(1000), 
	[VehicleName] VARCHAR(1000), 
	[Vehicle] INT, 
	[InvoiceEntityID] INT, 
	[InvoiceEntity] VARCHAR(100)
)

INSERT INTO #TEMP
SELECT
       NULL,
       NULL,
       JobID,
       V.JobCode,
       ISNULL(V.ProjectName,''),
       V.JobNo,
       V.JobStatusID,
       V.JobStatus,
       V.JobTechnicians,
       V.TechnicianIDS,
       V.EntityID,
       V.Company,
       V.Email,
       ISNULL(V.JobManagerID,0),
       V.JobManager,
       V.JobTypeID,
       V.JobType,
       ISNULL(V.JobSubTypeID,0),
       V.JobSubType,
       V.Description,
       V.DueDate,
       V.EntityContacts,
       V.DateCreated,
       V.CompletionNotes,
       V.DateStart,
       V.DateEnd,
       ISNULL(V.MasterAssetID,0),
       V.AssetName,
	   V.Address,
	   V.JobAddress,
	   V.Zone,
	   ISNULL(V.SupplierID,0),
	   V.Supplier,
       V.MachineSerialNumbers,
       V.ClientPO,
       V.DivID,
       V.ClientAvailableDays,
       V.VehicleName,
       ISNULL(V.Vehicle,0),
       ISNULL(V.InvoiceEntityID,0),
       V.InvoiceEntity,
	   P.QuoteForID,
	   P.InvoiceEntityID,
	   P.SalesRegionID,
	   L.Value as [SalesRegion]
from V_JOB_LIST V
/************************************
I did this against my will
*************************************/
Left Join Projects P
ON V.JobID = P.ProjectID
Left Join Lookup L
On P.SalesRegionID = L.LookupID

where

(@IsAdmin = 1 OR V.EntityID IN (select DISTINCT EntityID from @DivEntityIDs))

and (@JobNo IS NULL OR Convert(varchar(50), V.JobID) LIKE '%'+@JobNo+'%' OR Convert(varchar(50), V.JobCode) LIKE '%'+@JobNo+'%')

and (@AllEntityID is null or @AllEntityID = '' OR CharIndex(',' + convert(varchar,V.EntityID ) +',' ,  ',' + @AllEntityID + ',') > 0)

and (@EntityID IS NULL OR V.EntityID = @EntityID)

and (@JobManagerID is null or @JobManagerID = '0' or @JobManagerID = '' OR CharIndex(',' + convert(varchar,V.JobManagerID) +',' ,  ',' + @JobManagerID + ',') > 0)

and (@JobTypeID is null or @JobTypeID = '' OR CharIndex(',' + convert(varchar,V.JobTypeID ) +',' ,  ',' + @JobTypeID + ',') > 0)

and (@JobSubTypeID is null or @JobSubTypeID = '' OR CharIndex(',' + convert(varchar,V.JobSubTypeID ) +',' ,  ',' + @JobSubTypeID + ',') > 0)

and (@JobStatusID is null or @JobStatusID = '' OR CharIndex(',' + convert(varchar,V.JobStatusID ) +',' ,  ',' + @JobStatusID + ',') > 0)

and (@Divisions is null or @Divisions = '' OR CharIndex(',' + convert(varchar,V.DivID ) +',' ,  ',' + @Divisions + ',') > 0)

and (@Description is null or @Description = '' OR V.Description LIKE '%'+@Description+'%' OR V.ClientPO LIKE '%'+@Description+'%')

and (@FilterStatus is null or @FilterStatus = '' OR LOWER(V.JobStatus) = LOWER(@FilterStatus))

and (@JobTechnicians is null or @JobTechnicians = '' OR V.JobID IN (select DISTINCT JobID from @JobIDs))

and (@AssetID is null or @AssetID = '' OR CharIndex(',' + convert(varchar,V.MasterAssetID ) +',' ,  ',' + @AssetID + ',') > 0)

and (@Vehicle is null or @Vehicle = '' OR CharIndex(',' + convert(varchar,V.Vehicle ) +',' ,  ',' + @Vehicle + ',') > 0)

and (@StartDate is null or @StartDate = '' OR CAST(V.DateStart as Date) >= CAST(@StartDate as Date))

and (@EndDate is null or @EndDate = '' OR CAST(V.DateEnd as Date) <= CAST(@EndDate as Date))

and (@DueStartDate is null or @DueStartDate = '' OR CAST(V.DueDate as Date) >= CAST(@DueStartDate as Date))

and (@DueEndDate is null or @DueEndDate = '' OR CAST(V.DueDate as Date) <= CAST(@DueEndDate as Date))

and (@Zones is null or @Zones = '' OR V.EntityID IN (select DISTINCT EntityID from @EntityIDs))

and (@EntityName is Null OR @EntityName = '' OR V.Company LIKE '%'+@EntityName+'%' OR V.InvoiceEntity LIKE '%'+@EntityName+'%')

and (@MachineDetails is null or @MachineDetails = '' OR V.JobID IN (select DISTINCT JobID from @JobIDs))

and (@RNS is null or @RNS = '' OR V.JobID IN (select DISTINCT JobID from @JobIDs))

AND (@Search = '' OR @Search IS NULL OR CHARINDEX(ISNULL(V.ProjectName,'') + ' ' + ISNULL(V.JobStatus,'') + ' ' + ISNULL(V.Company,'') + ' ' + ISNULL(V.JobType,'') + ' ' + ISNULL(CONVERT(VARCHAR(10),V.JobID),'') + ' ' + ISNULL(V.JobCode,''),@Search) > 0)


SET @RowCount = (SELECT count(*) FROM #TEMP)

UPDATE #Temp Set [Rowcount] = @RowCount

DECLARE @DynamicSQL AS NVARCHAR (1000)
DECLARE @Colname AS VARCHAR(100)

SET @Colname =
CASE ISNULL(@SortColumn,0)
					--i have not modified this and do not expect it to work.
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
                     WHEN 0 THEN 'JobID' END

SET @DynamicSQL = 'UPDATE #TEMP SET [RowNumber] = R FROM(SELECT JOBID, ROW_NUMBER() OVER (ORDER BY ' + @Colname + ' ' + ISNULL(@SortDir,'desc') + ') AS R FROM #TEMP) AS A WHERE A.JobID = #TEMP.JobID'

EXEC sp_executesql @DynamicSQL

SELECT * FROM #Temp
WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start))
ORDER BY [RowNumber]

DROP TABLE #TEMP
GO