SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_JOB_STATUS_TOTALS](  
@RoleID AS INT,  
@UserID AS INT,  
@IsAdmin as bit,  
@JobNo as Nvarchar(max),  
@AllEntityID as nvarchar(max),  
@EntityID as Int,  
@JobManagerID nvarchar(max),  
@JobEngineerID nvarchar(max),  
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
@PageType nvarchar(max),  
@ProjectName nvarchar(max),  
@SelectedIDs nvarchar(max) = null,  
@ShowCompleted as BIT,  
@PriorityID nvarchar(max) = null,  
@Search nvarchar(max) = null,  
@CreatedStartDate DateTime,  
@CreatedEndDate DateTime,  
@ShowCanceled as BIT,  
@HoldingCompany nvarchar(max) = null,  
@SalesRegionID nvarchar(max) = null,  
@IncludeCompleted as BIT = 0,  
@IncludeCancelled as BIT = 0,  
@CreatedBy nvarchar(max) = null,  
@Additional3 nvarchar(max) = null,
@Additional2 nvarchar(max) = null
)  
  
AS  
  
/***************************************************************************  
Created by        :     Bhavesh Dabhi  
Created date      :     2019/06/17  
Last modified by  :  Bhavesh Dabhi 
Last modified      : 11/12/2024      
Comments           : Added Additional 2 search in the SP
***************************************************************************/  
--DECLARE @RoleID INT = 1  
--DECLARE @UserID INT = 1  
--DECLARE @IsAdmin bit = 1  
--DECLARE @JobNo Nvarchar(max) = NULL  
--DECLARE @AllEntityID nvarchar(max) = NULL  
--DECLARE @EntityID Int = NULL  
--DECLARE @JobManagerID nvarchar(max) = NULL  
--DECLARE @JobTypeID nvarchar(max) = NULL  
--DECLARE @JobSubTypeID nvarchar(max) = NULL  
--DECLARE @JobStatusID nvarchar(max) = NULL  
--DECLARE @Description nvarchar(max) = NULL  
--DECLARE @FilterStatus nvarchar(max) = NULL  
--DECLARE @JobTechnicians nvarchar(max) = NULL  
--DECLARE @Divisions nvarchar(max) = NULL  
--DECLARE @AssetID nvarchar(max) = NULL  
--DECLARE @StartDate DateTime = NULL  
--DECLARE @EndDate DateTime = NULL  
--DECLARE @Zones nvarchar(max) = NULL  
--DECLARE @EntityName nvarchar(max) = NULL  
--DECLARE @MachineDetails nvarchar(max) = NULL  
--DECLARE @RNS nvarchar(max) = NULL  
--DECLARE @Vehicle nvarchar(max) = NULL  
--DECLARE @QuoteDescription nvarchar(max) = NULL  
--DECLARE @PageType nvarchar(max) = 'ProjectState'  
--DECLARE @ProjectName nvarchar(max) = NULL  
--DECLARE @SelectedIDs nvarchar(max) = null  
--DECLARE @ShowCompleted BIT = 0  
--DECLARE @PriorityID nvarchar(max) = null  
--DECLARE @Search nvarchar(max) = null  
--DECLARE @CreatedStartDate DateTime = '2021-06-04 00:00:00'  
--DECLARE @CreatedEndDate DateTime = '2021-09-02 00:00:00'  
--DECLARE @ShowCanceled BIT = 0  
--DECLARE @IncludeCompleteCancelled BIT = 0  
  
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
  
if(@IsAdmin != 1 AND @CanSeeAllJobs != 'TRUE')  
Begin  
       Insert into @DivEntityIDs  
       select ed.EntityID from UserDivisions ud join EntityDivision ed on ud.DivisionID = ed.DivisionID  
    where ud.UserID = @UserID  
End  
  
if(@JobTechnicians is not null and @JobTechnicians != '')  
Begin  
  Insert into @JobIDs  
  select ProjectID from JobTechnician jt where jt.IsTechnician=1 and
  CharIndex(',' + convert(varchar,jt.StaffID ) +',' ,  ',' + @JobTechnicians + ',') > 0  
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
  
if(@IsAdmin != 1 AND @CanSeeAllJobs != 'TRUE')  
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
where UserID=@UserID and ClassType=@PageType and isListStatus=1 and isHidden !=1 and ((@EnableJobTypeConfig = 'TRUE' AND @PageType='ProjectState' AND CharIndex(',' + convert(varchar,LinkTo) +',' ,  ',' + @JobTypeID + ',') > 0) OR ((@EnableJobTypeConfig = 'FALSE' OR @PageType!='ProjectState') AND LinkTo IS NULL))  
 
  
Declare @UserCount int=0  
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)  
if @UserCount = 0  
BEGIN  
insert into @StatusViewColumn  
select StatusID,StatusColor,Position from StatusViewColumn  
where RoleID=@RoleID and ClassType=@PageType and isListStatus=1 and isHidden !=1 and ((@EnableJobTypeConfig = 'TRUE' AND @PageType='ProjectState' AND CharIndex(',' + convert(varchar,LinkTo) +',' ,  ',' + @JobTypeID + ',') > 0) OR ((@EnableJobTypeConfig = 'FALSE' OR @PageType!='ProjectState') AND LinkTo IS NULL))  
 
END  
  
Declare @StatusViewColumn1 Table  
(  
StatusID int,  
Status nvarchar(max),  
Count int  
)  
  
Declare @RowCount int  
IF OBJECT_ID('tempdb.dbo.#TEMP', 'U') IS NOT NULL  
  DROP TABLE #TEMP;  
  
--temp table to store pre filtered data  
CREATE TABLE #TEMP   
(       
       [RowCount] INT,  
       JobID INT,  
       JobStatusID Int,  
       JobStatus VARCHAR(4000)  
)  
  
Insert Into #TEMP  
Select  
 null,   
 P.ProjectID,  
 P.ProjectStateID,  
 LS.Value  
From Projects P  
Left Join COST_ESTIMATE_MASTER CEM  
ON P.CEDocID = CEM.DocID  
Left Join Lookup LS  
ON P.ProjectStateID = LS.LookupID  
Left Join Entity E  
ON P.EntityID = E.EntityID  
Left Join Entity INVE  
ON P.InvoiceEntityID = INVE.EntityID  
Left Join Entity HOLENT  
 ON E.AlternateCompanyID = HOLENT.EntityID  
Left Join Entity INVENT  
 ON P.InvoiceEntityID = INVENT.EntityID  
 Left join (select tm.ID,tm.TemplateRecordID from RecordTemplate tm JOIN UserModule um on tm.UserModuleID = um.UserModuleId AND um.ModuleName = 'JOBS') temp on P.ProjectID = temp.TemplateRecordID
where P.IsJob = 1   AND temp.ID IS NULL
AND (@IsAdmin = 1 OR @CanSeeAllJobs = 'TRUE' OR E.EntityID IN (select DISTINCT EntityID from @DivEntityIDs))  
  
AND ((@ShowCompleted = 1 AND @ShowCanceled = 1 AND (ISNULL(LS.Value,'') LIKE '%complete%' OR ISNULL(LS.Value,'') LIKE '%cancel%'))  
  
OR ((@ShowCompleted = 1 AND @ShowCanceled = 0 AND ISNULL(LS.Value,'') LIKE '%complete%'))  
  
OR ((@ShowCompleted = 0 AND @ShowCanceled = 1 AND ISNULL(LS.Value,'') LIKE '%cancel%'))  
  
OR (@ShowCompleted = 0 AND @ShowCanceled = 0 AND (@JobStatusID IS NULL OR @JobStatusID = '') AND   
((@IncludeCompleted = 0 AND @IncludeCancelled = 1 AND ISNULL(LS.Value,'') NOT LIKE '%complete%')  
OR (@IncludeCancelled = 0 AND @IncludeCompleted = 1 AND ISNULL(LS.Value,'') NOT LIKE '%cancel%')  
OR (@IncludeCancelled = 0 AND @IncludeCompleted = 0 AND ISNULL(LS.Value,'') NOT LIKE '%complete%' AND ISNULL(LS.Value,'') NOT LIKE '%cancel%')  
OR (@IncludeCompleted = 1 AND @IncludeCancelled = 1)))  
  
OR (@JobStatusID is not null AND @JobStatusID != '' AND CharIndex(',' + convert(varchar,P.ProjectStateID) +',' ,  ',' + @JobStatusID + ',') > 0))  
  
  
AND (@IsAdmin = 1 OR @CanSeeAllJobs = 'TRUE' OR (select COUNT(*) from @tblJobTypes) = 0 OR P.ProjectTypeID IN (select JobTypeID from @tblJobTypes))  
  
AND (@IsAdmin = 1 OR @CanSeeAllJobs = 'TRUE' OR (select COUNT(*) from @tblJobStatus) = 0 OR P.ProjectStateID IN (select JobStatusID from @tblJobStatus))  
  
and (@JobNo IS NULL OR Convert(varchar(50), P.ProjectID) LIKE '%'+@JobNo+'%' OR Convert(varchar(50), P.ProjectNum) LIKE '%'+@JobNo+'%' OR Convert(varchar(50), P.JobCode) LIKE '%'+@JobNo+'%')  
  
--and (@QuoteDescription IS NULL OR Convert(varchar(50), cem.DocID) LIKE '%'+@QuoteDescription+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescription+'%')  
  
--and (@ProjectName IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectName+'%' OR p.ProjectNum LIKE '%'+@ProjectName+'%')  
  
and (@AllEntityID is null or @AllEntityID = '' OR CharIndex(',' + convert(varchar,P.EntityID ) +',' ,  ',' + @AllEntityID + ',') > 0)  
  
and (@EntityID IS NULL OR P.EntityID = @EntityID)  
  
and (@JobManagerID is null or @JobManagerID = '' OR CharIndex(',' + convert(varchar,P.ProjectManagerID) +',' ,  ',' + @JobManagerID + ',') > 0)  
  
and (@CreatedBy is null or @CreatedBy = ''  OR CharIndex(',' + convert(varchar,P.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)  

  
and (@SalesRegionID is null or @SalesRegionID = '' OR CharIndex(',' + convert(varchar,P.SalesRegionID) +',' ,  ',' + @SalesRegionID + ',') > 0)  
  
and (@JobEngineerID is null or @JobEngineerID = '' OR CharIndex(',' + convert(varchar,P.EngineerID) +',' ,  ',' + @JobEngineerID + ',') > 0)  
  
and (@JobTypeID is null or @JobTypeID = '' OR CharIndex(',' + convert(varchar,P.ProjectTypeID ) +',' ,  ',' + @JobTypeID + ',') > 0)  
  
and ((select COUNT(*) from @UserJobTypeIDs) = 0 OR P.ProjectTypeID IN (select JobTypeID from @UserJobTypeIDs))  
  
and (@PriorityID is null or @PriorityID = '' OR CharIndex(',' + convert(varchar,P.ProjPriority ) +',' ,  ',' + @PriorityID + ',') > 0)  
  
and (@JobSubTypeID is null or @JobSubTypeID = '' OR CharIndex(',' + convert(varchar,P.ProjectSubTypeID ) +',' ,  ',' + @JobSubTypeID + ',') > 0)  
  
and (@ClientTypeID is null or @ClientTypeID = '' OR CharIndex(',' + convert(varchar,E.EntityTypeID ) +',' ,  ',' + @ClientTypeID + ',') > 0)  
  
and (@ClientSubTypeID is null or @ClientSubTypeID = '' OR CharIndex(',' + convert(varchar,E.entitysubtypeid ) +',' ,  ',' + @ClientSubTypeID + ',') > 0)  
  
and (@Divisions is null or @Divisions = '' OR CharIndex(',' + convert(varchar,P.DivID ) +',' ,  ',' + @Divisions + ',') > 0)  
  
and (@Description is null or @Description = '' OR P.ProjectNotes LIKE '%'+@Description+'%' OR P.ClientPO LIKE '%'+@Description+'%' OR P.ProjectName LIKE '%'+@Description+'%')  

and (@Additional2 is null or @Additional2 = '' OR P.Additional2 LIKE '%'+@Additional2+'%')  
  
and (@FilterStatus is null or @FilterStatus = '' OR LOWER(LS.Value) = LOWER(@FilterStatus))  
  
and (@JobTechnicians is null or @JobTechnicians = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))  
  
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
  
and (@RNS is null or @RNS = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))  
  
AND(ISNULL(@Search,'') = '' OR (CHARINDEX(@Search,E.Company + ' ' + CAST(P.ProjectID AS VARCHAR) + /*' ' + V.JobTechnicians +*/ ' ' + P.ProjectNotes) > 0) )  
  
AND (@QuoteDescription IS NULL OR Convert(varchar(50), cem.DocID) LIKE '%'+@QuoteDescription+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescription+'%')  
  
and (@ProjectName IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectName+'%' OR p.ProjectNum LIKE '%'+@ProjectName+'%')  
  
SET @RowCount = (SELECT count(*) FROM #TEMP)  
UPDATE #Temp Set [Rowcount] = @RowCount  
  
Insert into @StatusViewColumn1   
select l.LookupID,l.Value,COUNT(t.JobID)  
from Lookup l   
left join #TEMP t on l.LookupID = t.JobStatusID  
where Class = 'ProjectState'  
group by l.LookupID,l.Value  
  
Insert into @StatusViewColumn1   
values(0,'TOTAL JOBS',@RowCount)  
  
select  
       sc1.StatusID,  
       sc.Color,sc1.Status,  
       sc1.Count,  
       CAST(0 as decimal(18,2)) as Value,  
       sc.Position  
from @StatusViewColumn sc  
join @StatusViewColumn1 sc1 on sc.StatusID=sc1.StatusID  
order by sc.Position  
DROP TABLE #TEMP
GO