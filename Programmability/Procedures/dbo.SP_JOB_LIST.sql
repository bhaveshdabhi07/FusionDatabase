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
@JobEngineerID nvarchar(max) = null,        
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
@DueStartDate DateTime = NULL,        
@DueEndDate DateTime = NULL,        
@ReleaseStartDate DateTime = null,        
@ReleaseEndDate DateTime = null,        
@ManufactureStartDate DateTime = null,        
@ManufactureEndDate DateTime = null,        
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
@CreatedStartDate DateTime = NULL,        
@CreatedEndDate DateTime = NULL,        
@ShowCanceled as BIT = 0,        
@HoldingCompany nvarchar(max) = null,        
@SalesRegionID nvarchar(max) = null,        
@IncludeCompleted as BIT = 0,        
@IncludeCancelled as BIT = 0,        
@Text nvarchar(max) = null,        
@CreatedBy nvarchar(max) = null,        
@Additional3 nvarchar(max) = null        
)        
        
AS        
        
/***************************************************************************        
Initially Created by        :     Bhavesh Dabhi        
Initially Created date      :     2019/06/17        
        
Recreated By    : Freddy         
Recreated Date    : 27/08/2021        
        
Last modified by   :     Hashir         
Last modified    :     25/06/2024        
Comments     : Latest job was not pulling which have no startdate  
***************************************************************************/        
        
        
--DECLARE @Start INT = 0        
--DECLARE @Length INT = 8        
--DECLARE @SortColumn int = 0        
--DECLARE @SortDir Nvarchar(max)=N'desc'        
--DECLARE @RoleID INT = 1        
--DECLARE @UserID INT = 1        
--DECLARE @IsAdmin bit = 1        
--DECLARE @JobNo Nvarchar(max) = NULL        
--DECLARE @AllEntityID nvarchar(max) = NULL        
--DECLARE @EntityID Int = NULL        
--DECLARE @JobManagerID nvarchar(max) = NULL        
--DECLARE @JobEngineerID nvarchar(max) = null        
--DECLARE @JobTypeID nvarchar(max) = NULL        
--DECLARE @JobSubTypeID nvarchar(max) = NULL        
--DECLARE @ClientTypeID nvarchar(max) = NULL        
--DECLARE @ClientSubTypeID nvarchar(max) = NULL        
--DECLARE @JobStatusID nvarchar(max) = NULL        
--DECLARE @Description nvarchar(max) = NULL        
--DECLARE @FilterStatus nvarchar(max) = NULL        
--DECLARE @JobTechnicians nvarchar(max) = NULL        
--DECLARE @Divisions nvarchar(max) = NULL        
--DECLARE @AssetID nvarchar(max) = NULL        
--DECLARE @StartDate DateTime = NULL        
--DECLARE @EndDate DateTime = NULL        
--DECLARE @DueStartDate DateTime = NULL        
--DECLARE @DueEndDate DateTime = NULL        
--DECLARE @Zones nvarchar(max) = NULL        
--DECLARE @EntityName nvarchar(max) = NULL        
--DECLARE @MachineDetails nvarchar(max) = NULL        
--DECLARE @RNS nvarchar(max) = NULL        
--DECLARE @Vehicle nvarchar(max) = NULL        
--DECLARE @QuoteDescription nvarchar(max) = NULL        
--DECLARE @ProjectName nvarchar(max) = NULL        
--DECLARE @SelectedIDs nvarchar(max) = null        
--DECLARE @ShowCompleted BIT = 0     
--DECLARE @PriorityID nvarchar(max) = null        
--DECLARE @Search nvarchar(max) = null        
--DECLARE @CreatedStartDate DateTime = NULL        
--DECLARE @CreatedEndDate DateTime = NULL        
--DECLARE @ShowCanceled BIT = 0        
    
if @Length = -1 Set @Length = 2147483647        
        
        
DECLARE @StartParam INT = @Start        
DECLARE @LengthParam INT = @Length        
DECLARE @SortColumnParam int = @SortColumn        
DECLARE @SortDirParam Nvarchar(max) = @SortDir        
DECLARE @RoleIDParam INT = @RoleID        
DECLARE @UserIDParam INT = @UserID        
DECLARE @IsAdminParam bit = @IsAdmin        
DECLARE @JobNoParam Nvarchar(max) = @JobNo        
DECLARE @AllEntityIDParam nvarchar(max) = @AllEntityID        
DECLARE @EntityIDParam Int = @EntityID        
DECLARE @JobManagerIDParam nvarchar(max) = @JobManagerID        
DECLARE @SalesRegionIDParam nvarchar(max) = @SalesRegionID        
DECLARE @JobEngineerIDParam nvarchar(max) = @JobEngineerID        
DECLARE @JobTypeIDParam nvarchar(max) = @JobTypeID        
DECLARE @JobSubTypeIDParam nvarchar(max) = @JobSubTypeID        
DECLARE @ClientTypeIDParam nvarchar(max) = @ClientTypeID        
DECLARE @ClientSubTypeIDParam nvarchar(max) = @ClientSubTypeID        
DECLARE @JobStatusIDParam nvarchar(max) = @JobStatusID        
DECLARE @DescriptionParam nvarchar(max) = @Description        
DECLARE @FilterStatusParam nvarchar(max) = @FilterStatus        
DECLARE @JobTechniciansParam nvarchar(max) = @JobTechnicians        
DECLARE @DivisionsParam nvarchar(max) = @Divisions        
DECLARE @AssetIDParam nvarchar(max) = @AssetID        
DECLARE @StartDateParam DateTime = @StartDate        
DECLARE @EndDateParam DateTime = @EndDate        
DECLARE @DueStartDateParam DateTime = @DueStartDate        
DECLARE @DueEndDateParam DateTime = @DueEndDate        
DECLARE @ReleaseStartDateParam DateTime = @ReleaseStartDate        
DECLARE @ReleaseEndDateParam DateTime = @ReleaseEndDate        
DECLARE @ManufactureStartDateParam DateTime = @ManufactureStartDate        
DECLARE @ManufactureEndDateParam DateTime = @ManufactureEndDate        
DECLARE @ZonesParam nvarchar(max) = @Zones        
DECLARE @EntityNameParam nvarchar(max) = @EntityName        
DECLARE @HoldingCompanyParam nvarchar(max) = @HoldingCompany        
DECLARE @MachineDetailsParam nvarchar(max) = @MachineDetails        
DECLARE @RNSParam nvarchar(max) = @RNS        
DECLARE @VehicleParam nvarchar(max) = @Vehicle        
DECLARE @QuoteDescriptionParam nvarchar(max) = @QuoteDescription        
DECLARE @ProjectNameParam nvarchar(max) = @ProjectName        
DECLARE @SelectedIDsParam nvarchar(max) = @SelectedIDs        
DECLARE @ShowCompletedParam BIT = @ShowCompleted        
DECLARE @PriorityIDParam nvarchar(max) = @PriorityID        
DECLARE @SearchParam nvarchar(max) = @Search        
DECLARE @CreatedStartDateParam DateTime = @CreatedStartDate        
DECLARE @CreatedEndDateParam DateTime = @CreatedEndDate        
DECLARE @ShowCanceledParam BIT = @ShowCanceled        
DECLARE @IncludeCompletedParam bit = @IncludeCompleted        
DECLARE @IncludeCancelledParam bit = @IncludeCancelled        
DECLARE @CreatedByParam nvarchar(max) = @CreatedBy        
DECLARE @Additional3Param nvarchar(max) = @Additional3        
        
        
Declare @CanSeeAllJobs varchar(50)        
set @CanSeeAllJobs = (select SettingValue from SystemSetting where SettingName = 'LOAD_ALL_JOBS_FOR_NORMAL_USER')        
        
IF(@CanSeeAllJobs = 'TRUE')        
BEGIN        
 DECLARE @IsTech bit        
 DECLARE @IsJobManager bit        
 select @IsTech = s.isJobTechnician,@IsJobManager = s.isJobManager from Users u join Staff s on u.StaffID = s.StaffID where UserID = @UserID        
        
 IF(@IsTech != 1 AND @IsJobManager != 1)        
 BEGIN        
  set @CanSeeAllJobs = 'TRUE'        
 END        
 ELSE        
 BEGIN        
  set @CanSeeAllJobs = 'FALSE'        
 END        
END        
        
Declare @StaffID int        
set @StaffID = (select StaffID from Users where UserID = @UserID)        
        
DECLARE @UserModuleID int        
SET @UserModuleID = (select TOP 1 UserModuleId from UserModule where ModuleName = 'JOBS')        
        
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
        
        
DECLARE @SupplierAssignedStatusID int        
DECLARE @SupplierAcknowledgeStatusID int        
DECLARE @TechAssignedStatusID int        
DECLARE @SignedOffStatusID int        
DECLARE @PROJECT_DISPLAY varchar(500)        
        
set @PROJECT_DISPLAY = (select SettingValue from SystemSetting where SettingName = 'PROJECT_DISPLAY')        
set @SupplierAssignedStatusID = (select TOP 1 LinkID from ViewColumn where ListType = 'Job' AND ColumnName = 'SupplierAssigned')        
set @SupplierAcknowledgeStatusID = (select TOP 1 LinkID from ViewColumn where ListType = 'Job' AND ColumnName = 'SupplierAcknowledge')        
set @TechAssignedStatusID = (select TOP 1 LinkID from ViewColumn where ListType = 'Job' AND ColumnName = 'TechAssigned')        
set @SignedOffStatusID = (select TOP 1 LinkID from ViewColumn where ListType = 'Job' AND ColumnName = 'SignedOff')        
        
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
        
if(@IsAdminParam != 1 AND @CanSeeAllJobs != 'TRUE')        
Begin        
       Insert into @DivEntityIDs        
       select ed.EntityID from UserDivisions ud join EntityDivision ed on ud.DivisionID = ed.DivisionID        
    where ud.UserID = @UserIDParam        
End        
        
if(@JobTechniciansParam is not null and @JobTechniciansParam != '')        
Begin        
  Insert into @JobIDs        
  select ProjectID from JobTechnician jt where         
  CharIndex(',' + convert(varchar,jt.StaffID ) +',' ,  ',' + @JobTechniciansParam + ',') > 0        
End        
        
if(@Additional3Param is not null and @Additional3Param != '')        
Begin        
  Insert into @JobIDs        
  select LinkedTo from SubLinkLookup jt where         
  jt.Class = 'JobAdditional3' AND        
  CharIndex(',' + jt.Value +',' ,  ',' + @Additional3Param + ',') > 0        
End        
        
if(@ZonesParam is not null and @ZonesParam != '')        
Begin        
  Insert into @EntityIDs        
  select EntityID from EntityAddress ea where         
  CharIndex(',' + convert(varchar,ea.ZoneID ) +',' ,  ',' + @ZonesParam + ',') > 0        
End        
        
if(@MachineDetailsParam is not null and @MachineDetailsParam != '')        
Begin        
  Insert into @JobIDs        
  select jm.JOBID from JobMachine jm join MachineDetails md on jm.MachineID = md.MachineConfigID        
  left join LinkLookup ll on md.MachineMakeID = ll.LinkLookupID         
  where (md.MachineDescription LIKE '%'+@MachineDetailsParam+'%' OR ll.Value LIKE '%'+@MachineDetailsParam+'%' OR md.Serialno LIKE '%'+@MachineDetailsParam+'%' OR md.MachineNumber LIKE '%'+@MachineDetailsParam+'%')        
End        
        
if(@RNSParam is not null and @RNSParam != '')        
Begin        
  Insert into @JobIDs        
  select am.ProjectID from AccMANUFACTURE_MATERIALS amm join AccMANUFACTURE am on amm.DocID = am.DocID        
  where (amm.StockCode LIKE '%'+@RNSParam+'%' OR amm.StockDescription LIKE '%'+@RNSParam+'%' OR amm.Serialno LIKE '%'+@RNSParam+'%')        
End        
        
Declare @tblJobTypes Table        
(        
  JobTypeID int        
)        
        
Declare @tblJobStatus Table        
(        
  JobStatusID int        
)        
        
if(@IsAdminParam != 1 AND @CanSeeAllJobs != 'TRUE')        
Begin        
       Insert into @tblJobTypes        
       select LookupID from ClientUserConfig where UserID = @UserIDParam AND Type = 'JobType'        
        
    Insert into @tblJobStatus        
       select LookupID from ClientUserConfig where UserID = @UserIDParam AND Type = 'JobStatus'        
End        
        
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
       JobDescription VARCHAR(8000),        
       DueDate Datetime,        
    ETADate Datetime,        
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
       EntityContacts VARCHAR(4000),        EntityContactIDs NVARCHAR(max),        
       DateCreated Datetime,        
       CompletionNotes VARCHAR(max),        
       DateStart Datetime,        
       DateEnd Datetime,        
       DateChange Datetime,        
       isNoteCaptured bit,        
       isStockCaptured bit,        
    isChecklistCaptured bit,        
    SupplierID INT,        
    Supplier VARCHAR(4000),        
 SupplierContactID int,      
  SupplierContactName VARCHAR(4000),        
 AssetID int,      
    AssetName VARCHAR(4000),        
    MachineSerialNumbers NVARCHAR(MAX),        
 VehicleID int,      
    VehicleName VARCHAR(4000),        
    InvoiceEntity VARCHAR(4000),        
    ClientPO Nvarchar(4000),        
    isMachineDetails bit,        
    EntityID int,        
    MachineMakeAndModel NVARCHAR(MAX),        
    MachineNumberAndDescription NVARCHAR(MAX),        
    Division VARCHAR(4000),        
    DivisionID int,        
    QuoteNo bigint,        
    QuoteDescription NVARCHAR(MAX),        
    QuoteStatus NVARCHAR(MAX),        
    CreatedBy VARCHAR(4000),        
    JobEngineerID int,        
    JobEngineer VARCHAR(4000),        
    JobEngineerPicture VARCHAR(4000),        
    [Address] NVARCHAR(MAX),        
  [AddressID] int,        
 ProjectID int,      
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
    ClientAvailableDays NVARCHAR(MAX),        
    StatusColour nvarchar(Max),        
    ReleaseDate Datetime,        
    DateManufactured Datetime,        
    TotalExcl money,         
    TotalCost money,        
    ClientType VARCHAR(4000),        
       ClientSubType VARCHAR(4000),        
    AccountNumber VARCHAR(4000),        
    QuoteForName VARCHAR(4000),      
 AdditionalDate1 datetime,      
 AdditionalDate2 datetime,      
 AdditionalDate3 datetime,      
 Additional1 VARCHAR(4000),      
 Additional2 VARCHAR(4000),      
  ShippedWithID int,        
   WarrentySupplierID int,        
    TechnicianDroppedOffID int,        
     TechnicianReceivedID int,    
     Additional3 NVARCHAR(MAX),    
  Additional3IDs NVARCHAR(MAX)    
)        
        
Insert Into #TEMP        
Select        
 NULL as RowNumber,        
 NULL AS [RowCount],        
 P.ProjectID as [JobID],        
P.ProjectName AS [JobName],        
 P.JobCode as [JobCode],        
 LSTAT.LookupID AS [JobStatusID],        
 LSTAT.Value as [JobStatus],        
 P.ProjectNotes as [JobDescription],        
 P.CustomerDueDate as [DueDate],        
 P.ReleaseDate as [ETADate],        
 JMAN.StaffID as [JobManagerID],        
 JMAN.Firstname + ' ' + JMAN.Surname as [JobManager],        
 JMAN.StaffPicture as [JobManagerPicture],        
 [JobTechnicians] = JSON_VALUE(        
       REPLACE(        
        (Select _ = CONVERT(varchar,JT.StaffID) From JobTechnician JT Where JT.ProjectID = P.ProjectID FOR JSON PATH)        
        ,'"},{"_":"',','),'$[0]._'),        
 [Technicians] = JSON_VALUE(        
      REPLACE(        
       (Select _ = ISNULL(S.FirstName,'') + ISNULL(' ' + S.Surname,'') From JobTechnician JT Left Join Staff S ON JT.StaffID = S.StaffID Where JT.ProjectID = P.ProjectID FOR JSON PATH)        
       ,'"},{"_":"',', '),'$[0]._'),        
 [TechnicianWithImages1] = JSON_VALUE(        
        REPLACE(        
         (Select _ = CAST(s.Firstname +' '+ s.Surname +'~'+ ISNULL(s.StaffPicture,'') + '~' + CAST(JT.StaffID as varchar(10)) AS VARCHAR(max)) From JobTechnician JT Left Join Staff S ON JT.StaffID = S.StaffID Where JT.ProjectID = P.ProjectID FOR JSON PATH)        
         ,'"},{"_":"',', '),'$[0]._'),        
 E.Company as [Company],        
 E.Email as [Email],        
 (select Top 1 ISNULL(EC.Cell,'') From ProjContacts PC Left Join EntityContact EC ON PC.EntityContactID = EC.EntityContactID Where PC.ProjectID = P.ProjectID) as [MobileNo],        
 JTYPE.Value as [JobType],        
 JSTYPE.Value as [JobSubType],        
 [EntityContacts] = JSON_VALUE(        
       REPLACE(        
        (Select _ = ISNULL(EC.FirstName,'') + ISNULL(' ' + EC.Surname,'') From ProjContacts PC Left Join EntityContact EC ON PC.EntityContactID = EC.EntityContactID Where PC.ProjectID = P.ProjectID FOR JSON PATH)        
        ,'"},{"_":"',', '),'$[0]._'),        
 [EntityContactIDs] = JSON_VALUE(        
       REPLACE(        
        (Select _ = Convert(varchar,EC.EntityContactID) From ProjContacts PC Left Join EntityContact EC ON PC.EntityContactID = EC.EntityContactID Where PC.ProjectID = P.ProjectID FOR JSON PATH)        
        ,'"},{"_":"',', '),'$[0]._'),        
 P.DateAdded as [DateCreated],        
 P.CompletionNotes as [CompletionNotes],        
 P.DateStart as [DateStart],        
 P.DateEnd as [DateEnd],        
 JSL.[Date] as [DateChange],        
 CASE WHEN N.Note > 0 THEN 1 ELSE 0 END as [IsNoteCaptured],        
 CASE WHEN JS.Stock > 0 THEN 1 ELSE 0 END as [IsStockCaptured],        
 CASE WHEN jc.JobChecklistID > 0 THEN 1 ELSE 0 END as [isChecklistCaptured],        
 SUPPL.EntityID as [SupplierID],        
 SUPPL.Company as [Supplier],        
 P.SupplierContactID,      
 SUPPLCONT.FirstName + ' ' + SUPPLCONT.Surname as SupplierContactName,      
 FD.AssetID,      
 ISNULL(ISNULL(ASS.SerialNo,'') + ' - ' + ISNULL(AST.StockDescription,''),'') as [AssetName],        
 [MachineSerialNumbers] = JSON_VALUE(        
        REPLACE(        
         (Select _ = MD.Serialno From JobMachine JM Left Join MachineDetails MD ON JM.MachineID = MD.MachineConfigID Where JM.JOBID = P.ProjectID FOR JSON PATH)        
         ,'"},{"_":"',', '),'$[0]._'),        
P.Vehicle,      
 A.SerialNo + ISNULL(' - ' + LM.Value,'') + ISNULL(' - ' + FD.VehicleModel,'') as [VehicleName],        
 INVENT.Company as [InvoiceEntity],        
 P.ClientPO as [ClientPO],        
 CASE WHEN MACCNT.[Machine] > 0 THEN 1 ELSE 0 END [IsMachineDetails],        
 E.EntityID as [EntityID],        
 MachineMakeAndModel = JSON_VALUE(        
        REPLACE(        
         (Select _ = ISNULL(L.Value,'') + ISNULL(' - ' + MM.Value,'') From JobMachine JM Left Join MachineDetails MD ON JM.MachineID = MD.MachineConfigID Left Join Lookup L ON MD.MachineMakeID = L.LookupID Left Join Lookup MM ON MD.ModelTypeID = MM.LookupID Where JM.JOBID = P.ProjectID FOR JSON PATH)        
         ,'"},{"_":"',', '),'$[0]._'),        
 MachineNumberAndDescription = JSON_VALUE(        
         REPLACE(        
          (Select _ = ISNULL(MD.MachineNumber,'') + ISNULL(' - ' + MD.MachineDescription,'') From JobMachine JM Left Join MachineDetails MD ON JM.MachineID = MD.MachineConfigID Where JM.JOBID = P.ProjectID FOR JSON PATH)        
          ,'"},{"_":"',', '),'$[0]._'),        
 DIV.Value as [Division],        
 P.DivID,        
 ISNULL(CEM.DocID,CEMP.DocID)  as [QuoteNo],        
 CEM.Descr as [QuoteDescription],        
 CEM.DocStatus as QuoteStatus,        
 ISNULL(CRB.FirstName,'') + ISNULL(' ' + CRB.Surname,'') as [CreatedBy],        
 JENG.UserID as [JobEngineerID],        
 ISNULL(JENG.FirstName,'') + ISNULL(' ' + JENG.Surname,'') as [JobEngineer],        
 JENGS.StaffPicture as [JobEngineerPicture],        
 (select top 1 ISNULL(Address1,'')+' '+ISNULL(Address2,'')+' '+ISNULL(Address3,'')+' '+ISNULL(City,'')        
  +' '+ISNULL(Region,'')+' ' +ISNULL(Code,'')+' '+ISNULL(Country,'')+' '+ISNULL(Address4,'')        
  from JobAddress ja        
  where ja.ProjectID=P.ProjectID AND        
  AddressType !='Delivery') as [Address],       
   (select top 1 JobAddressID        
  from JobAddress ja        
  where ja.ProjectID=P.ProjectID AND        
  AddressType !='Delivery') as [AddressID],    
  P.CreatedFromProjectID as ProjectID,      
 (CASE WHEN LOWER(@PROJECT_DISPLAY) = 'project_name' THEN ISNULL(PROJ.ProjectName,'')        
  WHEN LOWER(@PROJECT_DISPLAY) = 'project_code' THEN ISNULL(PROJ.ProjectNum,'')        
  WHEN LOWER(@PROJECT_DISPLAY) = 'project_code_project_name' THEN ISNULL(PROJ.ProjectNum,'') + ' - ' + (CASE WHEN PROJ.ProjectName IS NULL THEN '' ELSE PROJ.ProjectName END)        
  WHEN LOWER(@PROJECT_DISPLAY) = 'project_id_project_name' THEN CONVERT(varchar(50),PROJ.ProjectID) + ' - ' + (CASE WHEN PROJ.ProjectName IS NULL THEN '' ELSE PROJ.ProjectName END)        
  ELSE '' END) as [ProjectName],        
 HOLENT.Company as [HoldingCompany],        
 (CASE WHEN @SupplierAssignedStatusID IS NOT NULL         
  THEN (select TOP 1 Date from JobStatus_Log where StatusID = @SupplierAssignedStatusID AND JobID = P.ProjectID order by Date desc)        
  ELSE null END) as SupplierAssigned,        
  (CASE WHEN @SupplierAcknowledgeStatusID IS NOT NULL         
  THEN (select TOP 1 Date from JobStatus_Log where StatusID = @SupplierAcknowledgeStatusID AND JobID = P.ProjectID order by Date desc)        
  ELSE null END) as SupplierAcknowledge,        
  (CASE WHEN @TechAssignedStatusID IS NOT NULL         
  THEN (select TOP 1 Date from JobStatus_Log where StatusID = @TechAssignedStatusID AND JobID = P.ProjectID order by Date desc)        
  ELSE null END) as TechAssigned,        
  (CASE WHEN @SignedOffStatusID IS NOT NULL         
  THEN ISNULL((select TOP 1 Date from JobStatus_Log where StatusID = @SignedOffStatusID AND JobID = P.ProjectID order by Date desc),P.SignOffDate)        
  ELSE P.SignOffDate END) as SignedOff,        
 PRIO.Value as [PriorityName],        
 JTYPE.LookupID as [JobTypeID],        
 JSTYPE.LinkLookupID as [JobSubTypeID],        
 PRIO.LookupID as [PriorityID],        
 JTYPE.Colour as [JobTypeColor],        
 '#000000' as [JobSubTypeColor],        
 CRBS.StaffPicture as [CreatedByPicture],        
 PRIO.Colour as [PriorityColor],        
 dbo.JobHasActivity(P.ProjectID,@UserIDParam, @IsAdminParam) as [JobHasActivity],        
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
  where pc.ProjectID = P.ProjectID        
 FOR XML PATH(''), TYPE)         
      .value('.','NVARCHAR(MAX)'),1,2,' ') as ClientAvailableDays,        
 ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserIdParam AND StatusID = P.ProjectStateID AND isListStatus = 1 AND ClassType = 'ProjectState' and ((@EnableJobTypeConfig = 'TRUE' AND CharIndex(',' + convert(varchar,LinkTo) +',' , 
  
   
       
 ',' + @JobTypeID + ',') > 0) OR (@EnableJobTypeConfig = 'FALSE' AND LinkTo IS NULL)) ),        
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleIdParam AND StatusID = P.ProjectStateID AND isListStatus = 1 AND ClassType = 'ProjectState' and ((@EnableJobTypeConfig = 'TRUE' AND CharIndex(',' + convert(varchar,LinkTo) +',' 
  
    
      
,  ',' + @JobTypeID + ',') > 0) OR (@EnableJobTypeConfig = 'FALSE' AND LinkTo IS NULL)) ),'#000000')) as StatusColor,        
 P.ReleaseDate,        
 P.DateManufactured,        
 (select SUM(ced1.PriceEx * ced1.Qty* ((100 - (ced1.DiscPerc)) / 100)) from COST_ESTIMATE_DETAIL ced1 where ced1.DocID = P.CEDocID) as TotalExcl,        
 (select SUM(ced2.CostPriceEx * ced2.Qty) from COST_ESTIMATE_DETAIL ced2 where ced2.DocID = P.CEDocID) as TotalCost,        
 typ.Value as ClientType,        
 styp.Value as ClientSubType,        
 E.accountnum,        
 QF.Value,      
 P.AdditionalDate1,      
 P.AdditionalDate2,      
 P.AdditionalDate3,      
 P.Additional1,      
P.Additional2,      
P.ShippedWith,      
P.WarrentySupplierID,      
P.TechDroppedOff,      
P.TechReceived,    
Additional3 = JSON_VALUE(        
         REPLACE(        
          (Select _ = ISNULL(addval.Value,'') From SubLinkLookup ad Left Join Lookup addval ON Cast(ad.Value as int) = addval.LookupID Where ad.Class = 'JobAdditional3' AND ad.LinkedTo = P.ProjectID FOR JSON PATH)        
          ,'"},{"_":"',', '),'$[0]._'),    
Additional3IDs = JSON_VALUE(        
         REPLACE(        
          (Select _ = ISNULL(ad.Value,'') From SubLinkLookup ad Where ad.Class = 'JobAdditional3' AND ad.LinkedTo = P.ProjectID FOR JSON PATH)        
          ,'"},{"_":"',', '),'$[0]._')     
From Projects P        
Left Join Lookup LSTAT        
 ON P.ProjectStateID = LSTAT.LookupID        
Left Join Staff JMAN        
 ON P.ProjectManagerID = JMAN.StaffID        
Left Join Entity E        
 ON P.EntityID = E.EntityID        
LEFT JOIN dbo.Lookup AS typ ON E.EntityTypeID = typ.LookupID        
LEFT JOIN dbo.LinkLookup AS styp ON E.EntitySubTypeID = styp.LinkLookupID        
Left Join Lookup JTYPE        
 ON P.ProjectTypeID = JTYPE.LookupID        
Left Join LinkLookup JSTYPE        
 ON P.ProjectSubTypeID = JSTYPE.LinkLookupID        
Left Join (Select COUNT(NoteID) as Note, ProjectID From Notes Group By ProjectID) N        
 ON P.ProjectID = N.ProjectID        
Left Join (Select COUNT(LineID) as [Stock], DocID From Job_Stock Group By DocID) JS        
 ON P.ProjectID = JS.DocID        
Left Join (Select COUNT(JobChecklistID) as JobChecklistID, JobID From JobChecklist Group By JobID) jc        
 ON P.ProjectID = jc.JobID        
Left Join (Select COUNT(JobMachineID) as [Machine], JOBID From JobMachine Group By JOBID) MACCNT        
 ON P.ProjectID = MACCNT.JOBID        
Left Join FleetDetails FD        
 ON P.Vehicle = FD.fleetID        
Left Join AccASSET A        
 ON FD.AssetID = A.AssetID        
Left Join Lookup LM        
 ON FD.VehicleMakeID = LM.LookupID        
Left Join Lookup DIV        
 ON P.DivID = DIV.LookupID        
Left Join Lookup QF        
 ON P.QuoteForID = QF.LookupID        
Left Join COST_ESTIMATE_MASTER CEM        
 ON P.CEDocID = CEM.DocID        
Left Join COST_ESTIMATE_MASTER CEMP        
 ON P.ProjectID = CEMP.ProjectID        
Left Join Users CRB        
 ON P.CreatedBy = CRB.UserID        
Left Join Staff CRBS        
 ON CRB.StaffID = CRBS.StaffID        
Left Join Users JENG        
 ON P.EngineerID = JENG.UserID        
Left Join Staff JENGS        
 ON JENG.StaffID = JENGS.StaffID        
Left Join Entity HOLENT        
 ON E.AlternateCompanyID = HOLENT.EntityID        
Left Join Lookup PRIO        
 ON P.ProjPriority = PRIO.LookupID        
Left Join (Select MAX(DATE) as [Date], JobID From JobStatus_Log Group By JobID) JSL        
 ON P.ProjectID = JSL.JobID        
Left Join Entity SUPPL        
 ON P.SupplierID = SUPPL.EntityID        
 Left Join EntityContact SUPPLCONT      
 ON P.SupplierContactID = SUPPLCONT.EntityContactID        
Left Join AccAsset ASS        
 ON P.MasterAssetID = ASS.AssetID        
Left Join AccStock AST        
 ON ASS.StockID = AST.StockID        
Left Join Entity INVENT        
 ON P.InvoiceEntityID = INVENT.EntityID       
 Left Join Projects PROJ        
 ON P.CreatedFromProjectID = PROJ.ProjectID        
where P.isJob = 1         
AND (@IsAdminParam = 1 OR @CanSeeAllJobs = 'TRUE' OR E.EntityID IN (select DISTINCT EntityID from @DivEntityIDs))        
        
AND ((@ShowCompletedParam = 1 AND @ShowCanceledParam = 1 AND (ISNULL(LSTAT.Value,'') LIKE '%complete%' OR ISNULL(LSTAT.Value,'') LIKE '%cancel%'))        
        
OR ((@ShowCompletedParam = 1 AND @ShowCanceledParam = 0 AND ISNULL(LSTAT.Value,'') LIKE '%complete%'))        
        
OR ((@ShowCompletedParam = 0 AND @ShowCanceledParam = 1 AND ISNULL(LSTAT.Value,'') LIKE '%cancel%'))        
        
OR (@ShowCompletedParam = 0 AND @ShowCanceledParam = 0 AND (@JobStatusIDParam IS NULL OR @JobStatusIDParam = '') AND         
((@IncludeCompletedParam = 0 AND @IncludeCancelledParam = 1 AND ISNULL(LSTAT.Value,'') NOT LIKE '%complete%')        
OR (@IncludeCancelledParam = 0 AND @IncludeCompletedParam = 1 AND ISNULL(LSTAT.Value,'') NOT LIKE '%cancel%')        
OR (@IncludeCancelledParam = 0 AND @IncludeCompletedParam = 0 AND ISNULL(LSTAT.Value,'') NOT LIKE '%complete%' AND ISNULL(LSTAT.Value,'') NOT LIKE '%cancel%')        
OR (@IncludeCompletedParam = 1 AND @IncludeCancelledParam = 1)))        
        
OR (@JobStatusIDParam is not null AND @JobStatusIDParam != '' AND CharIndex(',' + convert(varchar,P.ProjectStateID) +',' ,  ',' + @JobStatusIDParam + ',') > 0))        
        
        
AND (@IsAdminParam = 1 OR @CanSeeAllJobs = 'TRUE' OR (select COUNT(*) from @tblJobTypes) = 0 OR P.ProjectTypeID IN (select JobTypeID from @tblJobTypes))        
        
AND (@IsAdminParam = 1 OR @CanSeeAllJobs = 'TRUE' OR (select COUNT(*) from @tblJobStatus) = 0 OR P.ProjectStateID IN (select JobStatusID from @tblJobStatus))        
        
and (@JobNoParam IS NULL OR Convert(varchar(50), P.ProjectID) LIKE '%'+@JobNoParam+'%' OR Convert(varchar(50), P.ProjectNum) LIKE '%'+@JobNoParam+'%' OR Convert(varchar(50), P.JobCode) LIKE '%'+@JobNoParam+'%')        
        
--and (@QuoteDescriptionParam IS NULL OR Convert(varchar(50), cem.DocID) LIKE '%'+@QuoteDescriptionParam+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescriptionParam+'%')        
        
--and (@ProjectNameParam IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectNameParam+'%' OR p.ProjectNum LIKE '%'+@ProjectNameParam+'%')        
        
and (@AllEntityIDParam is null or @AllEntityIDParam = '' OR CharIndex(',' + convert(varchar,P.EntityID ) +',' ,  ',' + @AllEntityIDParam + ',') > 0)        
        
and (@EntityIDParam IS NULL OR P.EntityID = @EntityIDParam)        
        
and (@JobManagerIDParam is null or @JobManagerIDParam = '' OR CharIndex(',' + convert(varchar,P.ProjectManagerID) +',' ,  ',' + @JobManagerIDParam + ',') > 0)        
        
and (@CreatedByParam is null or @CreatedByParam = '' OR CharIndex(',' + convert(varchar,P.CreatedBy) +',' ,  ',' + @CreatedByParam + ',') > 0)        
        
and (@SalesRegionIDParam is null or @SalesRegionIDParam = '' OR CharIndex(',' + convert(varchar,P.SalesRegionID) +',' ,  ',' + @SalesRegionIDParam + ',') > 0)        
        
and (@JobEngineerIDParam is null or @JobEngineerIDParam = '' OR CharIndex(',' + convert(varchar,P.EngineerID) +',' ,  ',' + @JobEngineerIDParam + ',') > 0)        
        
and (@JobTypeIDParam is null or @JobTypeIDParam = '' OR CharIndex(',' + convert(varchar,P.ProjectTypeID ) +',' ,  ',' + @JobTypeIDParam + ',') > 0)        
        
and ((select COUNT(*) from @UserJobTypeIDs) = 0 OR P.ProjectTypeID IN (select JobTypeID from @UserJobTypeIDs))        
        
and (@PriorityIDParam is null or @PriorityIDParam = '' OR CharIndex(',' + convert(varchar,P.ProjPriority ) +',' ,  ',' + @PriorityIDParam + ',') > 0)        
        
and (@JobSubTypeIDParam is null or @JobSubTypeIDParam = '' OR CharIndex(',' + convert(varchar,P.ProjectSubTypeID ) +',' ,  ',' + @JobSubTypeIDParam + ',') > 0)        
        
and (@ClientTypeIDParam is null or @ClientTypeIDParam = '' OR CharIndex(',' + convert(varchar,E.EntityTypeID ) +',' ,  ',' + @ClientTypeIDParam + ',') > 0)        
        
and (@ClientSubTypeIDParam is null or @ClientSubTypeIDParam = '' OR CharIndex(',' + convert(varchar,E.entitysubtypeid ) +',' ,  ',' + @ClientSubTypeIDParam + ',') > 0)        
        
and (@DivisionsParam is null or @DivisionsParam = '' OR CharIndex(',' + convert(varchar,P.DivID ) +',' ,  ',' + @DivisionsParam + ',') > 0)        
        
and (@DescriptionParam is null or @DescriptionParam = '' OR P.ProjectNotes LIKE '%'+@DescriptionParam+'%' OR P.ClientPO LIKE '%'+@DescriptionParam+'%' OR P.ProjectName LIKE '%'+@DescriptionParam+'%')        
        
and (@FilterStatusParam is null or @FilterStatusParam = '' OR LOWER(LSTAT.Value) = LOWER(@FilterStatusParam))        
        
and (@JobTechniciansParam is null or @JobTechniciansParam = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))        
        
and (@Additional3Param is null or @Additional3Param = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))        
        
and (@AssetIDParam is null or @AssetIDParam = '' OR CharIndex(',' + convert(varchar,P.MasterAssetID ) +',' ,  ',' + @AssetIDParam + ',') > 0)        
        
and (@VehicleParam is null or @VehicleParam = '' OR CharIndex(',' + convert(varchar,P.Vehicle ) +',' ,  ',' + @VehicleParam + ',') > 0)        
        
and (@SelectedIDsParam is null or @SelectedIDsParam = '' OR CharIndex(',' + convert(varchar,P.ProjectID ) +',' ,  ',' + @SelectedIDsParam + ',') > 0)        
        
and (@StartDateParam is null or @StartDateParam = '' OR CAST(P.DateStart as Date) >= CAST(@StartDateParam as Date))        
        
and (@EndDateParam is null or @EndDateParam = '' OR CAST(P.DateEnd as Date) <= CAST(@EndDateParam as Date))        
        
and (@DueStartDateParam is null or @DueStartDateParam = '' OR CAST(P.CustomerDueDate as Date) >= CAST(@DueStartDateParam as Date))        
        
and (@DueEndDateParam is null or @DueEndDateParam = '' OR CAST(P.CustomerDueDate as Date) <= CAST(@DueEndDateParam as Date))        
        
and (@ReleaseStartDateParam is null or @ReleaseStartDateParam = '' OR CAST(P.ReleaseDate as Date) >= CAST(@ReleaseStartDateParam as Date))        
        
and (@ReleaseEndDateParam is null or @ReleaseEndDateParam = '' OR CAST(P.ReleaseDate as Date) <= CAST(@ReleaseEndDateParam as Date))        
        
and (@ManufactureStartDateParam is null or @ManufactureStartDateParam = '' OR CAST(P.DateManufactured as Date) >= CAST(@ManufactureStartDateParam as Date))        
        
and (@ManufactureEndDateParam is null or @ManufactureEndDateParam = '' OR CAST(P.DateManufactured as Date) <= CAST(@ManufactureEndDateParam as Date))        
        
and (@CreatedStartDateParam is null or @CreatedStartDateParam = '' OR CAST(P.DateAdded as Date) >= CAST(@CreatedStartDateParam as Date))        
        
and (@CreatedEndDateParam is null or @CreatedEndDateParam = '' OR CAST(P.DateAdded as Date) <= CAST(@CreatedEndDateParam as Date))        
        
and (@ZonesParam is null or @ZonesParam = '' OR P.EntityID IN (select DISTINCT EntityID from @EntityIDs))        
        
and (@EntityNameParam is Null OR @EntityNameParam = '' OR E.Company LIKE '%'+@EntityNameParam+'%' OR INVENT.Company LIKE '%'+@EntityNameParam+'%')        
        
and (@HoldingCompanyParam is Null OR @HoldingCompanyParam = '' OR HOLENT.Company LIKE '%'+@HoldingCompanyParam+'%')        
        
and (@MachineDetailsParam is null or @MachineDetailsParam = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))        
        
and (@RNSParam is null or @RNSParam = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))        
        
AND(ISNULL(@SearchParam,'') = '' OR (CHARINDEX(@SearchParam,E.Company + ' ' + CAST(P.ProjectID AS VARCHAR) + /*' ' + V.JobTechnicians +*/ ' ' + P.ProjectNotes) > 0) )        
        
AND (@QuoteDescriptionParam IS NULL OR Convert(varchar(50), cem.DocID) LIKE '%'+@QuoteDescriptionParam+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescriptionParam+'%')        
        
and (@ProjectNameParam IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectNameParam+'%' OR p.ProjectNum LIKE '%'+@ProjectNameParam+'%')        
        
and (@Text is null or @Text = '' OR P.ProjectNotes LIKE '%'+@Text+'%' OR P.ClientPO LIKE '%'+@Text+'%' OR P.ProjectName LIKE '%'+@Text+'%'        
 OR E.Company LIKE '%'+@Text+'%' OR LSTAT.Value LIKE '%'+@Text+'%' OR typ.Value LIKE '%'+@Text+'%' OR styp.Value LIKE '%'+@Text+'%'        
  OR JTYPE.Value LIKE '%'+@Text+'%' OR JMAN.Firstname LIKE '%'+@Text+'%' OR JMAN.Surname LIKE '%'+@Text+'%' OR JENGS.Firstname LIKE '%'+@Text+'%'        
   OR JENGS.Surname LIKE '%'+@Text+'%' OR JSTYPE.Value LIKE '%'+@Text+'%')        
        
ORDER BY p.StartDate, P.DateAdded DESC     
OFFSET @StartParam ROWS FETCH NEXT @LengthParam ROWS ONLY        
        
DECLARE @DynamicSQL AS NVARCHAR (1000)        
DECLARE @Colname AS VARCHAR(100)        
        
SET @Colname =        
CASE ISNULL(@SortColumnParam,0)        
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
       WHEN 46 THEN 'ReleaseDate'        
        WHEN 47 THEN 'DateManufactured'        
        WHEN 48 THEN 'JobID'        
        WHEN 49 THEN 'JobID'        
        WHEN 50 THEN 'JobID'        
        WHEN 51 THEN 'JobID'        
        WHEN 52 THEN 'JobID'        
        WHEN 53 THEN 'AccountNumber'        
         WHEN 54 THEN 'QuoteForName'        
                     WHEN 0 THEN 'JobID' END        
        
SET @DynamicSQL = 'UPDATE #Temp SET [RowNumber] = R FROM(SELECT JOBID, ROW_NUMBER() OVER (ORDER BY ' + @Colname + ' ' + ISNULL(@SortDirParam,'desc') + ') AS R FROM #TEMP) AS A WHERE A.JobID = #TEMP.JobID'        
        
EXEC sp_executesql @DynamicSQL        
        
SET @RowCount = (Select Count(P.ProjectID) From Projects P        
Left Join Lookup LSTAT        
 ON P.ProjectStateID = LSTAT.LookupID        
Left Join Entity E        
 ON P.EntityID = E.EntityID        
Left Join COST_ESTIMATE_MASTER CEM        
 ON P.CEDocID = CEM.DocID        
Left Join Entity HOLENT        
 ON E.AlternateCompanyID = HOLENT.EntityID        
Left Join Entity INVENT        
 ON P.InvoiceEntityID = INVENT.EntityID        
where P.isJob = 1         
AND (@IsAdminParam = 1 OR @CanSeeAllJobs = 'TRUE' OR E.EntityID IN (select DISTINCT EntityID from @DivEntityIDs))        
        
AND ((@ShowCompletedParam = 1 AND @ShowCanceledParam = 1 AND (ISNULL(LSTAT.Value,'') LIKE '%complete%' OR ISNULL(LSTAT.Value,'') LIKE '%cancel%'))        
        
OR ((@ShowCompletedParam = 1 AND @ShowCanceledParam = 0 AND ISNULL(LSTAT.Value,'') LIKE '%complete%'))        
        
OR ((@ShowCompletedParam = 0 AND @ShowCanceledParam = 1 AND ISNULL(LSTAT.Value,'') LIKE '%cancel%'))        
        
OR (@ShowCompletedParam = 0 AND @ShowCanceledParam = 0 AND (@JobStatusIDParam IS NULL OR @JobStatusIDParam = '') AND         
((@IncludeCompletedParam = 0 AND @IncludeCancelledParam = 1 AND ISNULL(LSTAT.Value,'') NOT LIKE '%complete%')        
OR (@IncludeCancelledParam = 0 AND @IncludeCompletedParam = 1 AND ISNULL(LSTAT.Value,'') NOT LIKE '%cancel%')        
OR (@IncludeCancelledParam = 0 AND @IncludeCompletedParam = 0 AND ISNULL(LSTAT.Value,'') NOT LIKE '%complete%' AND ISNULL(LSTAT.Value,'') NOT LIKE '%cancel%')        
OR (@IncludeCompletedParam = 1 AND @IncludeCancelledParam = 1)))        
        
OR (@JobStatusIDParam is not null AND @JobStatusIDParam != '' AND CharIndex(',' + convert(varchar,P.ProjectStateID) +',' ,  ',' + @JobStatusIDParam + ',') > 0))        
        
        
AND (@IsAdminParam = 1 OR @CanSeeAllJobs = 'TRUE' OR (select COUNT(*) from @tblJobTypes) = 0 OR P.ProjectTypeID IN (select JobTypeID from @tblJobTypes))        
        
AND (@IsAdminParam = 1 OR @CanSeeAllJobs = 'TRUE' OR (select COUNT(*) from @tblJobStatus) = 0 OR P.ProjectStateID IN (select JobStatusID from @tblJobStatus))        
        
and (@JobNoParam IS NULL OR Convert(varchar(50), P.ProjectID) LIKE '%'+@JobNoParam+'%' OR Convert(varchar(50), P.ProjectNum) LIKE '%'+@JobNoParam+'%' OR Convert(varchar(50), P.JobCode) LIKE '%'+@JobNoParam+'%')        
        
--and (@QuoteDescriptionParam IS NULL OR Convert(varchar(50), cem.DocID) LIKE '%'+@QuoteDescriptionParam+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescriptionParam+'%')        
        
--and (@ProjectNameParam IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectNameParam+'%' OR p.ProjectNum LIKE '%'+@ProjectNameParam+'%')        
        
and (@AllEntityIDParam is null or @AllEntityIDParam = '' OR CharIndex(',' + convert(varchar,P.EntityID ) +',' ,  ',' + @AllEntityIDParam + ',') > 0)        
        
and (@EntityIDParam IS NULL OR P.EntityID = @EntityIDParam)        
        
and (@JobManagerIDParam is null or @JobManagerIDParam = '' OR CharIndex(',' + convert(varchar,P.ProjectManagerID) +',' ,  ',' + @JobManagerIDParam + ',') > 0)        
        
and (@CreatedByParam is null or @CreatedByParam = '' OR CharIndex(',' + convert(varchar,P.CreatedBy) +',' ,  ',' + @CreatedByParam + ',') > 0)        
        
and (@SalesRegionIDParam is null or @SalesRegionIDParam = '' OR CharIndex(',' + convert(varchar,P.SalesRegionID) +',' ,  ',' + @SalesRegionIDParam + ',') > 0)        
        
and (@JobEngineerIDParam is null or @JobEngineerIDParam = '' OR CharIndex(',' + convert(varchar,P.EngineerID) +',' ,  ',' + @JobEngineerIDParam + ',') > 0)        
        
and (@JobTypeIDParam is null or @JobTypeIDParam = '' OR CharIndex(',' + convert(varchar,P.ProjectTypeID ) +',' ,  ',' + @JobTypeIDParam + ',') > 0)        
        
and ((select COUNT(*) from @UserJobTypeIDs) = 0 OR P.ProjectTypeID IN (select JobTypeID from @UserJobTypeIDs))        
        
and (@PriorityIDParam is null or @PriorityIDParam = '' OR CharIndex(',' + convert(varchar,P.ProjPriority ) +',' ,  ',' + @PriorityIDParam + ',') > 0)        
        
and (@JobSubTypeIDParam is null or @JobSubTypeIDParam = '' OR CharIndex(',' + convert(varchar,P.ProjectSubTypeID ) +',' ,  ',' + @JobSubTypeIDParam + ',') > 0)        
        
and (@ClientTypeIDParam is null or @ClientTypeIDParam = '' OR CharIndex(',' + convert(varchar,E.EntityTypeID ) +',' ,  ',' + @ClientTypeIDParam + ',') > 0)        
        
and (@ClientSubTypeIDParam is null or @ClientSubTypeIDParam = '' OR CharIndex(',' + convert(varchar,E.entitysubtypeid ) +',' ,  ',' + @ClientSubTypeIDParam + ',') > 0)        
        
and (@DivisionsParam is null or @DivisionsParam = '' OR CharIndex(',' + convert(varchar,P.DivID ) +',' ,  ',' + @DivisionsParam + ',') > 0)        
        
and (@DescriptionParam is null or @DescriptionParam = '' OR P.ProjectNotes LIKE '%'+@DescriptionParam+'%' OR P.ClientPO LIKE '%'+@DescriptionParam+'%' OR P.ProjectName LIKE '%'+@DescriptionParam+'%')        
        
and (@FilterStatusParam is null or @FilterStatusParam = '' OR LOWER(LSTAT.Value) = LOWER(@FilterStatusParam))        
        
and (@JobTechniciansParam is null or @JobTechniciansParam = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))        
        
and (@AssetIDParam is null or @AssetIDParam = '' OR CharIndex(',' + convert(varchar,P.MasterAssetID ) +',' ,  ',' + @AssetIDParam + ',') > 0)        
        
and (@VehicleParam is null or @VehicleParam = '' OR CharIndex(',' + convert(varchar,P.Vehicle ) +',' ,  ',' + @VehicleParam + ',') > 0)        
        
and (@SelectedIDsParam is null or @SelectedIDsParam = '' OR CharIndex(',' + convert(varchar,P.ProjectID ) +',' ,  ',' + @SelectedIDsParam + ',') > 0)        
        
and (@StartDateParam is null or @StartDateParam = '' OR CAST(P.DateStart as Date) >= CAST(@StartDateParam as Date))        
        
and (@EndDateParam is null or @EndDateParam = '' OR CAST(P.DateEnd as Date) <= CAST(@EndDateParam as Date))        
        
and (@DueStartDateParam is null or @DueStartDateParam = '' OR CAST(P.CustomerDueDate as Date) >= CAST(@DueStartDateParam as Date))        
        
and (@DueEndDateParam is null or @DueEndDateParam = '' OR CAST(P.CustomerDueDate as Date) <= CAST(@DueEndDateParam as Date))        
        
and (@ReleaseStartDateParam is null or @ReleaseStartDateParam = '' OR CAST(P.ReleaseDate as Date) >= CAST(@ReleaseStartDateParam as Date))        
        
and (@ReleaseEndDateParam is null or @ReleaseEndDateParam = '' OR CAST(P.ReleaseDate as Date) <= CAST(@ReleaseEndDateParam as Date))        
        
and (@ManufactureStartDateParam is null or @ManufactureStartDateParam = '' OR CAST(P.DateManufactured as Date) >= CAST(@ManufactureStartDateParam as Date))        
        
and (@ManufactureEndDateParam is null or @ManufactureEndDateParam = '' OR CAST(P.DateManufactured as Date) <= CAST(@ManufactureEndDateParam as Date))        
        
and (@CreatedStartDateParam is null or @CreatedStartDateParam = '' OR CAST(P.DateAdded as Date) >= CAST(@CreatedStartDateParam as Date))        
        
and (@CreatedEndDateParam is null or @CreatedEndDateParam = '' OR CAST(P.DateAdded as Date) <= CAST(@CreatedEndDateParam as Date))        
        
and (@ZonesParam is null or @ZonesParam = '' OR P.EntityID IN (select DISTINCT EntityID from @EntityIDs))        
        
and (@EntityNameParam is Null OR @EntityNameParam = '' OR E.Company LIKE '%'+@EntityNameParam+'%' OR INVENT.Company LIKE '%'+@EntityNameParam+'%')        
        
and (@HoldingCompanyParam is Null OR @HoldingCompanyParam = '' OR HOLENT.Company LIKE '%'+@HoldingCompanyParam+'%')        
        
and (@MachineDetailsParam is null or @MachineDetailsParam = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))        
        
and (@RNSParam is null or @RNSParam = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))        
        
AND(ISNULL(@SearchParam,'') = '' OR (CHARINDEX(@SearchParam,E.Company + ' ' + CAST(P.ProjectID AS VARCHAR) + /*' ' + V.JobTechnicians +*/ ' ' + P.ProjectNotes) > 0) )        
        
AND (@QuoteDescriptionParam IS NULL OR Convert(varchar(50), cem.DocID) LIKE '%'+@QuoteDescriptionParam+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescriptionParam+'%')        
        
and (@ProjectNameParam IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectNameParam+'%' OR p.ProjectNum LIKE '%'+@ProjectNameParam+'%'))        
         
Update #TEMP        
Set [RowCount] = @RowCount        
        
SELECT t.*,        
(CASE WHEN (select COUNT(*) from ToDoList where ISNULL(isComplete,0) != 1 AND UserModuleID = @UserModuleID AND UserID = @UserID AND RecordID =t.JobID) > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsToDoAdded,        
(select top 1 [Date] from JobStatus_Log js        
where js.JobID = t.JobID        
order by [Date] desc) as StatusDate        
FROM #Temp t        
--WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start))        
ORDER BY [RowNumber]        
        
DROP TABLE #TEMP
GO