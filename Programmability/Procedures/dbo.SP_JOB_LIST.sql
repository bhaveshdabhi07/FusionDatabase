SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
ALTER   PROCEDURE [dbo].[SP_JOB_LIST](      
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
@Additional3 nvarchar(max) = null,
@PremisesType nvarchar(50) = NULL,  
@PremisesValueIDs nvarchar(1000) = NULL,
@IsTemplate bit = 0,
@Additional2 nvarchar(max) = null
) WITH RECOMPILE
      
AS      
      
/***************************************************************************      
Initially Created by        :     Bhavesh Dabhi      
Initially Created date      :     2019/06/17      
      
Recreated By      : Freddy       
Recreated Date    : 27/08/2021      
      
Last modified by   : Bhavesh Dabhi       
Last modified      : 11/12/2024      
Comments           : Added Additional 2 field in list and search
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

Declare @EngineerJobIDs Table      
(      
  JobID int      
)   
      
if(@IsAdmin != 1 AND @CanSeeAllJobs != 'TRUE')      
Begin      
       Insert into @DivEntityIDs      
       select ed.EntityID from UserDivisions ud join EntityDivision ed on ud.DivisionID = ed.DivisionID      
    where ud.UserID = @UserID      
End      
      
if(@Additional3 is not null and @Additional3 != '')      
Begin      
  Insert into @JobIDs      
  select LinkedTo from SubLinkLookup jt where       
  jt.Class = 'JobAdditional3' AND      
  CharIndex(',' + jt.Value +',' ,  ',' + @Additional3 + ',') > 0      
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
      
if(@IsAdmin != 1 AND @CanSeeAllJobs != 'TRUE')      
Begin      
       Insert into @tblJobTypes      
       select LookupID from ClientUserConfig where UserID = @UserID AND Type = 'JobType'      
      
    Insert into @tblJobStatus      
       select LookupID from ClientUserConfig where UserID = @UserID AND Type = 'JobStatus'      
End

Declare @IsClientUser bit=(select top 1 isnull(IsClientUser,'false') from Users where UserID=@UserID)
Declare @DefaultClient int=(select top 1 Default_Customer from Users where UserID=@UserID)
DECLARE @tblEntityIDs TABLE  
(  
 EntityID int  
)
IF @IsClientUser='true'
BEGIN
	Insert into @tblEntityIDs Values(@DefaultClient)
	Insert into @tblEntityIDs
	select ClientID from UserClientMapping where UserID=@UserID
END

--Getting Job Duration and Job Start
Declare @StartStatusID int= CONVERT(INT,isnull((select top 1 SettingValue from SystemSetting where SettingName = 'TECHNICIAN_JOBSTART_STATUS'),'-1')) 
Declare @StopStatusID int = CONVERT(INT,isnull((select top 1 SettingValue from SystemSetting where SettingName = 'TECHNICIAN_JOBSTOP_STATUS'),'-1')) 
      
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
    EntityContacts VARCHAR(4000),        
	EntityContactIDs NVARCHAR(max),      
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
	EngineerIDs VARCHAR(4000), 
	Engineers VARCHAR(4000),
	EngineersWithImages VARCHAR(4000), 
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
	Additional3IDs NVARCHAR(MAX),
	JobStartDate NVARCHAR(50),
	JobStopDate NVARCHAR(50), 
	JobDurationDate datetime,
	JobResponseDate datetime,
	JobDuration NVARCHAR(50),
	JobResponse NVARCHAR(50),
	SalesRegionName VARCHAR(200)
)      
      
Insert Into #TEMP      
Select   DISTINCT   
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
        (Select _ = CONVERT(varchar,JT.StaffID) From JobTechnician JT 
		Where JT.ProjectID = P.ProjectID AND JT.IsTechnician=1 FOR JSON PATH)      
        ,'"},{"_":"',','),'$[0]._'),      
	[Technicians] = JSON_VALUE(      
      REPLACE(      
       (Select _ = ISNULL(S.FirstName,'') + ISNULL(' ' + S.Surname,'') From JobTechnician JT 
	   Left Join Staff S ON JT.StaffID = S.StaffID 
	   Where JT.ProjectID = P.ProjectID AND JT.IsTechnician=1 FOR JSON PATH)      
       ,'"},{"_":"',', '),'$[0]._'),      
	[TechnicianWithImages1] = JSON_VALUE(      
        REPLACE(      
         (Select _ = CAST(s.Firstname +' '+ s.Surname +'~'+ ISNULL(s.StaffPicture,'') + '~' + CAST(JT.StaffID as varchar(10)) AS VARCHAR(max)) From JobTechnician JT 
		 Left Join Staff S ON JT.StaffID = S.StaffID 
		 Where JT.ProjectID = P.ProjectID AND JT.IsTechnician=1 FOR JSON PATH)      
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
	ISNULL(CRB.FirstName,'') + ISNULL(' '+CRB.Surname,'') as [CreatedBy],
	[JobEngineers] = JSON_VALUE(      
       REPLACE(      
        (Select _ = CONVERT(varchar,JT.StaffID) From JobTechnician JT Where JT.ProjectID = P.ProjectID AND IsEngineer=1 FOR JSON PATH)      
        ,'"},{"_":"',','),'$[0]._'),   
	[Engineers] = JSON_VALUE(      
      REPLACE(      
       (Select _ = ISNULL(S.FirstName,'') + ISNULL(' ' + S.Surname,'') From JobTechnician JT 
	   Left Join Staff S ON JT.StaffID = S.StaffID 
	   Where JT.ProjectID = P.ProjectID AND JT.IsEngineer=1 FOR JSON PATH)      
       ,'"},{"_":"',', '),'$[0]._'), 
	[EngineersWithImages] = JSON_VALUE(      
        REPLACE(      
         (Select _ = CAST(s.Firstname +' '+ s.Surname +'~'+ ISNULL(s.StaffPicture,'') + '~' + CAST(JT.StaffID as varchar(10)) AS VARCHAR(max)) From JobTechnician JT
		 Join Staff S ON JT.StaffID = S.StaffID 
		 Where JT.ProjectID = P.ProjectID AND IsEngineer=1 FOR JSON PATH)      
         ,'"},{"_":"',', '),'$[0]._'), 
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
	isnull(JSTYPE.Colour,'#000000') as [JobSubTypeColor],      
	CRBS.StaffPicture as [CreatedByPicture],      
	PRIO.Colour as [PriorityColor],  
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
	ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserId AND StatusID = P.ProjectStateID AND isListStatus = 1 AND ClassType = 'ProjectState' and ((@EnableJobTypeConfig = 'TRUE' AND CharIndex(',' + convert(varchar,LinkTo) +',' , ',' + @JobTypeID + ',') > 0) OR (@EnableJobTypeConfig = 'FALSE' AND LinkTo IS NULL)) ),      
	ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleId AND StatusID = P.ProjectStateID AND isListStatus = 1 AND ClassType = 'ProjectState' and ((@EnableJobTypeConfig = 'TRUE' AND CharIndex(',' + convert(varchar,LinkTo) +',' ,  ',' + @JobTypeID + ',') > 0) OR (@EnableJobTypeConfig = 'FALSE' AND LinkTo IS NULL)) ),'#000000')) as StatusColor,      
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
          (Select _ = ISNULL(addval.Value,'') From SubLinkLookup ad Left Join Lookup addval ON ad.Value = cast(addval.LookupID as Varchar(10)) Where ad.Class = 'JobAdditional3' AND ad.LinkedTo = P.ProjectID FOR JSON PATH)      
          ,'"},{"_":"',', '),'$[0]._'),  
	Additional3IDs = JSON_VALUE(      
         REPLACE(      
          (Select _ = ISNULL(ad.Value,'') From SubLinkLookup ad Where ad.Class = 'JobAdditional3' AND ad.LinkedTo = P.ProjectID FOR JSON PATH)      
          ,'"},{"_":"',', '),'$[0]._'),
	IIF(jd.JobStartDate IS NULL,'',FORMAT(jd.JobStartDate, 'dd/MM/yyyy hh:mm tt')) AS JobStartDate,
	IIF(jd.JobStopDate IS NULL,'',FORMAT(jd.JobStopDate, 'dd/MM/yyyy hh:mm tt')) AS JobStopDate,
	jd.JobDurationDate,
	jd.JobResponseDate,
	jd.JobDuration,
	jd.JobResponse,
	SR.Value as SalesRegionName
From Projects P      
LEFT JOIN JobTechnician JT
	ON JT.ProjectID = P.ProjectID
		AND JT.ISTechnician = 1
LEFT JOIN JobTechnician JE
	ON JE.ProjectID = P.ProjectID
		AND JE.ISEngineer = 1
Left Join Lookup LSTAT      
	ON P.ProjectStateID = LSTAT.LookupID      
Left Join Staff JMAN      
	ON P.ProjectManagerID = JMAN.StaffID      
Left Join Entity E      
	ON P.EntityID = E.EntityID      
LEFT JOIN Lookup AS typ 
	ON E.EntityTypeID = typ.LookupID      
LEFT JOIN LinkLookup AS styp 
	ON E.EntitySubTypeID = styp.LinkLookupID      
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
Left Join Entity HOLENT      
	ON E.AlternateCompanyID = HOLENT.EntityID      
Left Join Lookup PRIO      
	ON P.ProjPriority = PRIO.LookupID 
	Left Join Lookup SR      
	ON P.SalesRegionID = SR.LookupID 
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
left join @tblEntityIDs UCM 
	on e.EntityID=UCM.EntityID OR P.InvoiceEntityID = UCM.EntityID
Left Join (
	 select 
		JobID,
		MIN(CASE WHEN jl.StatusID = (CASE WHEN @EnableJobTypeConfig != 'TRUE' THEN @StartStatusID ELSE ISNULL(strtstat.SettingValue,@StartStatusID) END) THEN Date END) AS JobStartDate,
		MAX(CASE WHEN jl.StatusID = (CASE WHEN @EnableJobTypeConfig != 'TRUE' THEN @StopStatusID ELSE ISNULL(stopstat.SettingValue,@StopStatusID) END) THEN Date END) AS JobStopDate,
		(MAX(CASE WHEN jl.StatusID = (CASE WHEN @EnableJobTypeConfig != 'TRUE' THEN @StopStatusID ELSE ISNULL(stopstat.SettingValue,@StopStatusID) END) THEN Date END)-MIN(CASE WHEN jl.StatusID = (CASE WHEN @EnableJobTypeConfig != 'TRUE' THEN @StartStatusID ELSE ISNULL(strtstat.SettingValue,@StartStatusID) END) THEN Date END)) AS JobDurationDate,
		(MAX(CASE WHEN jl.StatusID = (CASE WHEN @EnableJobTypeConfig != 'TRUE' THEN @StopStatusID ELSE ISNULL(stopstat.SettingValue,@StopStatusID) END) THEN Date END)-MIN(CASE WHEN jl.StatusID = (CASE WHEN @EnableJobTypeConfig != 'TRUE' THEN @StartStatusID ELSE ISNULL(strtstat.SettingValue,@StartStatusID) END) THEN Date END)) AS JobResponseDate,
		CAST(DATEDIFF(HOUR, MIN(CASE WHEN jl.StatusID = (CASE WHEN @EnableJobTypeConfig != 'TRUE' THEN @StartStatusID ELSE ISNULL(strtstat.SettingValue,@StartStatusID) END) THEN Date END), MAX(CASE WHEN jl.StatusID = (CASE WHEN @EnableJobTypeConfig != 'TRUE' THEN @StopStatusID ELSE ISNULL(stopstat.SettingValue,@StopStatusID) END) THEN Date END)) AS VARCHAR(10)) + ' hrs ' +
			CAST(DATEDIFF(MINUTE, MIN(CASE WHEN jl.StatusID = (CASE WHEN @EnableJobTypeConfig != 'TRUE' THEN @StartStatusID ELSE ISNULL(strtstat.SettingValue,@StartStatusID) END) THEN Date END), MAX(CASE WHEN jl.StatusID = (CASE WHEN @EnableJobTypeConfig != 'TRUE' THEN @StopStatusID ELSE ISNULL(stopstat.SettingValue,@StopStatusID) END) THEN Date END)) % 60 AS VARCHAR(10)) + ' min' AS JobDuration,
		CAST(DATEDIFF(HOUR, jb.DateAdded, MIN(CASE WHEN jl.StatusID = (CASE WHEN @EnableJobTypeConfig != 'TRUE' THEN @StartStatusID ELSE ISNULL(strtstat.SettingValue,@StartStatusID) END) THEN Date END)) AS VARCHAR(10)) + ' hrs ' +
			CAST(DATEDIFF(MINUTE, jb.DateAdded, MIN(CASE WHEN jl.StatusID = (CASE WHEN @EnableJobTypeConfig != 'TRUE' THEN @StartStatusID ELSE ISNULL(strtstat.SettingValue,@StartStatusID) END) THEN Date END)) % 60 AS VARCHAR(10)) + ' min' AS JobResponse
		from JobStatus_Log jl
		join Projects jb on jl.JobID=jb.ProjectID
		left join (select slc.LookupID,slc.SettingValue from SystemSettingLookupConfig slc join SystemSetting ss on SystemSettingID = ss.Id where SettingName = 'TECHNICIAN_JOBSTART_STATUS') strtstat on jb.projTypeID = strtstat.LookupID
		left join (select slc.LookupID,slc.SettingValue from SystemSettingLookupConfig slc join SystemSetting ss on SystemSettingID = ss.Id where SettingName = 'TECHNICIAN_JOBSTOP_STATUS') stopstat on jb.projTypeID = stopstat.LookupID
		where (jl.StatusID=(CASE WHEN @EnableJobTypeConfig != 'TRUE' THEN @StartStatusID ELSE ISNULL(strtstat.SettingValue,@StartStatusID) END) or jl.StatusID=(CASE WHEN @EnableJobTypeConfig != 'TRUE' THEN @StopStatusID ELSE ISNULL(stopstat.SettingValue,@StopStatusID) END)) and jb.isJob=1
		group by jl.JobID,jb.DateAdded
	 ) jd
	 on P.ProjectID = jd.JobID
Left Join (Select EntityID, MAX(Address1) as Address1, MAX(Address2) as Address2, MAX(Address3) as Address3, MAX(City) as City, MAX(Region) as Region, MAX(Country) as Country, MAX(Address5) as Address5, MAX(Code) as Code From EntityAddress Where AddressType LIKE '%Physical%' Group By EntityId) Ed      
	ON E.EntityID = Ed.EntityID
LEFT JOIN AddProjectLink APL
	ON p.ProjectID = APL.ProjectID 
Left join (select tm.ID,tm.TemplateRecordID from RecordTemplate tm JOIN UserModule um on tm.UserModuleID = um.UserModuleId AND um.ModuleName = 'JOBS') temp on p.ProjectID = temp.TemplateRecordID
where P.isJob = 1 AND ((ISNULL(@IsTemplate,0) = 1 AND temp.ID IS NOT NULL) OR (ISNULL(@IsTemplate,0) = 0 AND temp.ID IS NULL)) 
AND (@IsAdmin = 1 OR @CanSeeAllJobs = 'TRUE' OR E.EntityID IN (select DISTINCT EntityID from @DivEntityIDs))          
AND ((@ShowCompleted = 1 AND @ShowCanceled = 1 AND (ISNULL(LSTAT.Value,'') LIKE '%complete%' OR ISNULL(LSTAT.Value,'') LIKE '%cancel%'))       
	OR ((@ShowCompleted = 1 AND @ShowCanceled = 0 AND ISNULL(LSTAT.Value,'') LIKE '%complete%'))      
	OR ((@ShowCompleted = 0 AND @ShowCanceled = 1 AND ISNULL(LSTAT.Value,'') LIKE '%cancel%'))      
	OR (@ShowCompleted = 0 AND @ShowCanceled = 0 AND (@JobStatusID IS NULL OR @JobStatusID = '') AND ((@IncludeCompleted = 0 AND @IncludeCancelled = 1 AND ISNULL(LSTAT.Value,'') NOT LIKE '%complete%')      
	OR (@IncludeCancelled = 0 AND @IncludeCompleted = 1 AND ISNULL(LSTAT.Value,'') NOT LIKE '%cancel%')      
	OR (@IncludeCancelled = 0 AND @IncludeCompleted = 0 AND ISNULL(LSTAT.Value,'') NOT LIKE '%complete%' AND ISNULL(LSTAT.Value,'') NOT LIKE '%cancel%')      
	OR (@IncludeCompleted = 1 AND @IncludeCancelled = 1)))      
	OR (@JobStatusID is not null AND @JobStatusID != '' AND CharIndex(',' + convert(varchar,P.ProjectStateID) +',' ,  ',' + @JobStatusID + ',') > 0))      
AND (@IsAdmin = 1 OR @CanSeeAllJobs = 'TRUE' OR (select COUNT(*) from @tblJobTypes) = 0 OR P.ProjectTypeID IN (select JobTypeID from @tblJobTypes))       
AND (@IsAdmin = 1 OR @CanSeeAllJobs = 'TRUE' OR (select COUNT(*) from @tblJobStatus) = 0 OR P.ProjectStateID IN (select JobStatusID from @tblJobStatus))        
and (@JobNo IS NULL OR Convert(varchar(50), P.ProjectID) LIKE '%'+@JobNo+'%' OR Convert(varchar(50), P.ProjectNum) LIKE '%'+@JobNo+'%' OR Convert(varchar(50), P.JobCode) LIKE '%'+@JobNo+'%')      
and (@AllEntityID is null or @AllEntityID = '' OR CharIndex(',' + convert(varchar,P.EntityID ) +',' ,  ',' + @AllEntityID + ',') > 0)      
and (@EntityID IS NULL OR P.EntityID = @EntityID)      
and (@JobManagerID is null or @JobManagerID = '' OR CharIndex(',' + convert(varchar,P.ProjectManagerID) +',' ,  ',' + @JobManagerID + ',') > 0)        
and (@CreatedBy is null or @CreatedBy = '' OR CharIndex(',' + convert(varchar,P.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)      
and (@SalesRegionID is null or @SalesRegionID = '' OR CharIndex(',' + convert(varchar,P.SalesRegionID) +',' ,  ',' + @SalesRegionID + ',') > 0)         

and (@JobEngineerID is null or @JobEngineerID = '' OR JE.StaffID IN (SELECT [jevalue] FROM OPENJSON('[' + @JobEngineerID + ']') WITH ([jevalue] int '$'))) --all checks should use this json method
and (@JobTechnicians is null or @JobTechnicians = '' OR JT.StaffID IN (SELECT [jtvalue] FROM OPENJSON('[' + @JobTechnicians + ']') WITH ([jtvalue] int '$'))) 

and (@JobTypeID is null or @JobTypeID = '' OR CharIndex(',' + convert(varchar,P.ProjectTypeID ) +',' ,  ',' + @JobTypeID + ',') > 0)      
and ((select COUNT(*) from @UserJobTypeIDs) = 0 OR P.ProjectTypeID IN (select JobTypeID from @UserJobTypeIDs))      
and (@PriorityID is null or @PriorityID = '' OR CharIndex(',' + convert(varchar,P.ProjPriority ) +',' ,  ',' + @PriorityID + ',') > 0)      
and (@JobSubTypeID is null or @JobSubTypeID = '' OR CharIndex(',' + convert(varchar,P.ProjectSubTypeID ) +',' ,  ',' + @JobSubTypeID + ',') > 0)      
and (@ClientTypeID is null or @ClientTypeID = '' OR CharIndex(',' + convert(varchar,E.EntityTypeID ) +',' ,  ',' + @ClientTypeID + ',') > 0)      
and (@ClientSubTypeID is null or @ClientSubTypeID = '' OR CharIndex(',' + convert(varchar,E.entitysubtypeid ) +',' ,  ',' + @ClientSubTypeID + ',') > 0)      
and (@Divisions is null or @Divisions = '' OR CharIndex(',' + convert(varchar,P.DivID ) +',' ,  ',' + @Divisions + ',') > 0)      
and (@Description is null or @Description = '' OR P.ProjectNotes LIKE '%'+@Description+'%' OR P.ClientPO LIKE '%'+@Description+'%' OR P.ProjectName LIKE '%'+@Description+'%')      
and (@Additional2 is null or @Additional2 = '' OR P.Additional2 LIKE '%'+@Additional2+'%')      
and (@FilterStatus is null or @FilterStatus = '' OR LOWER(LSTAT.Value) = LOWER(@FilterStatus))          
and (@Additional3 is null or @Additional3 = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))      
and (@AssetID is null or @AssetID = '' OR CharIndex(',' + convert(varchar,P.MasterAssetID ) +',' ,  ',' + @AssetID + ',') > 0)      
and (@Vehicle is null or @Vehicle = '' OR CharIndex(',' + convert(varchar,P.Vehicle ) +',' ,  ',' + @Vehicle + ',') > 0)      
and (@SelectedIDs is null or @SelectedIDs = '' OR CharIndex(',' + convert(varchar,P.ProjectID ) +',' ,  ',' + @SelectedIDs + ',') > 0)      
and (@StartDate is null or @StartDate = '' OR CAST(P.DateStart as Date) >= CAST(@StartDate as Date))      
and (@EndDate is null or @EndDate = '' OR CAST(P.DateEnd as Date) <= CAST(@EndDate as Date))      
and (@DueStartDate is null or @DueStartDate = '' OR CAST(P.CustomerDueDate as Date) >= CAST(@DueStartDate as Date))      
and (@DueEndDate is null or @DueEndDate = '' OR CAST(P.CustomerDueDate as Date) <= CAST(@DueEndDate as Date))      
and (@ReleaseStartDate is null or @ReleaseStartDate = '' OR CAST(P.ReleaseDate as Date) >= CAST(@ReleaseStartDate as Date))      
and (@ReleaseEndDate is null or @ReleaseEndDate = '' OR CAST(P.ReleaseDate as Date) <= CAST(@ReleaseEndDate as Date))      
and (@ManufactureStartDate is null or @ManufactureStartDate = '' OR CAST(P.DateManufactured as Date) >= CAST(@ManufactureStartDate as Date))      
and (@ManufactureEndDate is null or @ManufactureEndDate = '' OR CAST(P.DateManufactured as Date) <= CAST(@ManufactureEndDate as Date))      
and (@CreatedStartDate is null or @CreatedStartDate = '' OR CAST(P.DateAdded as Date) >= CAST(@CreatedStartDate as Date))      
and (@CreatedEndDate is null or @CreatedEndDate = '' OR CAST(P.DateAdded as Date) <= CAST(@CreatedEndDate as Date))      
and (@Zones is null or @Zones = '' OR P.EntityID IN (select DISTINCT EntityID from @EntityIDs))      
and (@EntityName is Null OR @EntityName = '' OR (E.Company+' - ' +E.accountnum) LIKE '%'+@EntityName+'%' OR (INVENT.Company+' - ' +INVENT.accountnum) LIKE '%'+@EntityName+'%')      
and (@HoldingCompany is Null OR @HoldingCompany = '' OR HOLENT.Company LIKE '%'+@HoldingCompany+'%')      
and (@MachineDetails is null or @MachineDetails = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))      
and (@RNS is null or @RNS = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs) OR   CONCAT(ED.Address1,' ',ED.Address2,' ',ED.Address3,' ',ED.city,' ',ED.country,' ',ED.code) LIKE '%'+@RNS+'%')      
AND(ISNULL(@Search,'') = '' OR (CHARINDEX(@Search,E.Company + ' ' + CAST(P.ProjectID AS VARCHAR) + /*' ' + V.JobTechnicians +*/ ' ' + P.ProjectNotes) > 0) )      
AND (@QuoteDescription IS NULL OR Convert(varchar(50), cem.DocID) LIKE '%'+@QuoteDescription+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescription+'%')      
and (@ProjectName IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectName+'%' OR p.ProjectNum LIKE '%'+@ProjectName+'%')      
and (ISNULL(@PremisesValueIDs,'') = '' 
	OR ((ISNULL(@PremisesType,'') = 'Premises' AND CharIndex(',' + convert(varchar,APL.AddPremisesID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)
	OR (ISNULL(@PremisesType,'') = 'MDU' AND CharIndex(',' + convert(varchar,APL.AddMultiDwellingUnitID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)
	OR (ISNULL(@PremisesType,'') = 'Pole' AND CharIndex(',' + convert(varchar,APL.AddPoleID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)
	OR (ISNULL(@PremisesType,'') = 'Block' AND CharIndex(',' + convert(varchar,APL.AddBlockID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)
	OR (ISNULL(@PremisesType,'') = 'City' AND CharIndex(',' + convert(varchar,APL.AddCityID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)
	OR (ISNULL(@PremisesType,'') = 'Fibrehood' AND CharIndex(',' + convert(varchar,APL.AddFibreHoodID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)
	OR (ISNULL(@PremisesType,'') = 'Aggregation' AND CharIndex(',' + convert(varchar,APL.AddAggregationID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)
	OR (ISNULL(@PremisesType,'') = 'Province' AND CharIndex(',' + convert(varchar,APL.AddProvinceID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)
	OR (ISNULL(@PremisesType,'') = 'Country' AND CharIndex(',' + convert(varchar,APL.AddCountryID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)))    
AND (@IsAdmin=1 OR @IsClientUser!=1 OR (UCM.EntityID is not null))
and (@Text is null or @Text = '' OR P.ProjectNotes LIKE '%'+@Text+'%' OR P.ClientPO LIKE '%'+@Text+'%' OR P.ProjectName LIKE '%'+@Text+'%'      
	OR E.Company LIKE '%'+@Text+'%' OR LSTAT.Value LIKE '%'+@Text+'%' OR typ.Value LIKE '%'+@Text+'%' OR styp.Value LIKE '%'+@Text+'%'      
	OR JTYPE.Value LIKE '%'+@Text+'%' OR JMAN.Firstname LIKE '%'+@Text+'%' OR JMAN.Surname LIKE '%'+@Text+'%' OR JSTYPE.Value LIKE '%'+@Text+'%'   
	OR CONCAT(ED.Address1,' ',ED.Address2,' ',ED.Address3,' ',ED.city,' ',ED.country,' ',ED.code) LIKE '%'+@Text+'%'
	OR Convert(varchar(50), P.ProjectID) LIKE '%'+@Text+'%' OR Convert(varchar(50), P.ProjectNum) LIKE '%'+@Text+'%' OR Convert(varchar(50), P.JobCode) LIKE '%'+@Text+'%'
	OR (E.Company+' - ' +E.accountnum) LIKE '%'+@Text+'%' OR INVENT.Company LIKE '%'+@Text+'%')       
      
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
       WHEN 46 THEN 'ReleaseDate'      
        WHEN 47 THEN 'DateManufactured'      
        WHEN 48 THEN 'JobID'      
        WHEN 49 THEN 'JobID'      
        WHEN 50 THEN 'JobID'      
        WHEN 51 THEN 'JobID'      
        WHEN 52 THEN 'AccountNumber'      
        WHEN 53 THEN 'QuoteForName'      
        WHEN 54 THEN 'JobStartDate'
		WHEN 57 THEN 'JobStopDate'
		WHEN 58 THEN 'JobDurationDate'
		WHEN 59 THEN 'JobResponseDate'
		WHEN 60 THEN 'SalesRegion'
		WHEN 61 THEN 'Additional2'
                     WHEN 0 THEN 'JobID' END      
      
SET @DynamicSQL = 'UPDATE #Temp SET [RowNumber] = R FROM(SELECT JOBID, ROW_NUMBER() OVER (ORDER BY ' + @Colname + ' ' + ISNULL(@SortDir,'desc') + ') AS R FROM #TEMP) AS A WHERE A.JobID = #TEMP.JobID'      
      
EXEC sp_executesql @DynamicSQL      
      
SET @RowCount = (Select Count(*) From #TEMP) 

Update #TEMP      
Set [RowCount] = @RowCount      
      
SELECT t.*,      
(CASE WHEN (select COUNT(*) from ToDoList where ISNULL(isComplete,0) != 1 AND UserModuleID = @UserModuleID AND UserID = @UserID AND RecordID =t.JobID) > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsToDoAdded,      
(select top 1 [Date] from JobStatus_Log js      
where js.JobID = t.JobID      
order by [Date] desc) as StatusDate      
FROM #Temp t      
--WHERE RowNumber > @Start AND (RowNumber <= (@Length + @Start))      
ORDER BY [RowNumber]      
OFFSET @Start ROWS FETCH NEXT @Length ROWS ONLY 
      
DROP TABLE #TEMP

