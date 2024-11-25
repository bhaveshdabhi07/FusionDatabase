SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[JOBPipelineList]
(
@start BIGINT = null,
@end BIGINT = null,
@Order Int = null,
@Column varchar(max) = null,
@IsAdmin bit = null,
@UserId int = null,
@RoleID int = null,
@IsClientUser bit = null,
@Default_Customer int = null,
@Status int = null,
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
@ClientName nvarchar(max),
@MachineDetails nvarchar(max),
@RNS nvarchar(max),
@Vehicle nvarchar(max),
@QuoteDescription nvarchar(max),
@ProjectName nvarchar(max),
@ShowCompleted as BIT,
@PriorityID nvarchar(max) = null,
@CreatedStartDate DateTime,
@CreatedEndDate DateTime,
@ShowCanceled as BIT = 0,
@SalesRegionID nvarchar(max)
)
AS
/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     11/02/2022
Last modified by  :     Bhavesh Dabhi
Last modified     :     25/11/2024
Comments		  :		Added Sales region filter
***************************************************************************/
SET ARITHABORT ON
BEGIN

DECLARE @UserModuleID int
SET @UserModuleID = (select TOP 1 UserModuleId from UserModule where ModuleName = 'JOBS')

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

if(@IsAdmin != 1 AND ISNULL(@IsClientUser,0) = 0 AND @IsJobManager != 1)
Begin
       Insert into @DivEntityIDs
       select ed.EntityID from UserDivisions ud join EntityDivision ed on ud.DivisionID = ed.DivisionID
	   where ud.UserID = @UserID
End

if(@IsAdmin != 1 AND ISNULL(@IsClientUser,0) = 1 AND @Default_Customer IS NOT NULL AND @IsJobManager != 1)
Begin
       Insert into @DivEntityIDs
       values(@Default_Customer)
End

if(@JobTechnicians is not null and @JobTechnicians != '')
Begin
		Insert into @JobIDs
		select ProjectID from JobTechnician jt where IsTechnician=1 and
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
		select ProjectID from JobTechnician jt where IsEngineer=1 and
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


select outtbl.* into #tmptbl
from (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @Order = 0 THEN ISNULL(X.StatusDate,X.ID) END desc,
CASE WHEN @Order = 1 AND @Column = 'company' THEN X.Company END,
CASE WHEN @Order = 2 AND @Column = 'company' THEN X.Company END desc,
CASE WHEN @Order = 1 AND @Column = 'jobno' THEN X.JobNo END,
CASE WHEN @Order = 2 AND @Column = 'jobno' THEN X.JobNo END desc,
CASE WHEN @Order = 1 AND @Column = 'jobmanager' THEN X.JobManager END,
CASE WHEN @Order = 2 AND @Column = 'jobmanager' THEN X.JobManager END desc,
CASE WHEN @Order = 1 AND @Column = 'jobstatus' THEN X.JobStatus END,
CASE WHEN @Order = 2 AND @Column = 'jobstatus' THEN X.JobStatus END desc,
CASE WHEN @Order = 1 AND @Column = 'description' THEN X.Description END,
CASE WHEN @Order = 2 AND @Column = 'description' THEN X.Description END desc,
CASE WHEN @Order = 1 AND @Column = 'datecreated' THEN X.CreatedDate END,
CASE WHEN @Order = 2 AND @Column = 'datecreated' THEN X.CreatedDate END desc,
CASE WHEN @Order = 1 AND @Column = 'jobtechnician' THEN X.TechnicianWithImage END,
CASE WHEN @Order = 2 AND @Column = 'jobtechnician' THEN X.TechnicianWithImage END desc,
CASE WHEN @Order = 1 AND @Column = 'salesregion' THEN X.SalesRegionName END,
CASE WHEN @Order = 2 AND @Column = 'salesregion' THEN X.SalesRegionName END desc
) AS [Key],*
FROM 
(
	Select DISTINCT
	P.ProjectID as ID,
	P.ProjectNum as JobNo,
	P.EntityID,
	(SELECT TOP 1 pc.EntityContactID FROM ProjContacts pc WHERE ProjectID = P.ProjectID) as EntityContactID,
	E.Company,
	stf.Firstname + ' ' + stf.Surname as JobManager,
	STUFF((SELECT ',' + (t2.Firstname+' '+t2.Surname + '~'+t2.StaffPicture)
	FROM JobTechnician t1
	join Staff t2
	on t1.StaffID =t2.StaffID
	where t1.ProjectID = P.ProjectID and t1.IsTechnician=1
	order by t2.Firstname,t2.Surname
	FOR XML PATH ('')), 1, 1, '') as TechnicianWithImage,
	LS.Value as JobStatus,
	P.ProjectStateID as StatusID,
	P.ProjectNotes as Description,
	CONVERT(bit, 'false') AS isExpired,
	P.DateAdded as CreatedDate,
	E.Email,
	(select TOP 1 Date from JobStatus_Log where JobID = P.ProjectID order by Date desc) as StatusDate,
	ISNULL(EA.Address1,'') + ISNULL(', ' + EA.Address2,'') + ISNULL(', ' + EA.City,'') + ISNULL(', ' + EA.Province, '') + ISNULL(', ' + EA.Country,'') as [CompanyAddress],
	SR.Value as SalesRegionName
	From Projects P
	Left Join COST_ESTIMATE_MASTER CEM
	ON P.CEDocID = CEM.DocID
	Left Join Lookup LS
	ON P.ProjectStateID = LS.LookupID
	Left Join Lookup SR
	ON P.SalesRegionID = SR.LookupID
	Left Join Entity E
	ON P.EntityID = E.EntityID
	left join Staff stf
	on P.ProjectManagerID =stf.StaffID
	Left Join Entity INVE
	ON P.InvoiceEntityID = INVE.EntityID
	LEFT JOIN (Select EntityID, MAX(Address1) as [Address1], MAX(Address2) as Address2, MAX(City) as City, MAX(Region) as Province, MAX(Country) as Country From EntityAddress Where AddressType LIKE '%Physical%' Group By EntityID) EA
	ON P.EntityID = EA.EntityID
	left join @tblEntityIDs UCM 
	on P.EntityID=UCM.EntityID
	Left join (select tm.ID,tm.TemplateRecordID from RecordTemplate tm JOIN UserModule um on tm.UserModuleID = um.UserModuleId AND um.ModuleName = 'JOBS') temp on P.ProjectID = temp.TemplateRecordID
	where P.IsJob = 1 AND P.ProjectStateID IS NOT NULL  AND temp.ID IS NULL AND
	(@IsAdmin = 1 OR @IsJobManager = 1 OR P.EntityID IN (select DISTINCT EntityID from @DivEntityIDs))
	and (@JobNo IS NULL OR Convert(varchar(50), P.ProjectID) LIKE '%'+@JobNo+'%' OR Convert(varchar(50), P.JobCode) LIKE '%'+@JobNo+'%')
	and (@QuoteDescription IS NULL OR Convert(varchar(50), ISNULL(cem.DocID,'')) LIKE '%'+@QuoteDescription+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescription+'%')
	and (@ProjectName IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectName+'%' OR p.ProjectNum LIKE '%'+@ProjectName+'%')
	and (@AllEntityID is null or @AllEntityID = '' OR CharIndex(',' + convert(varchar,P.EntityID ) +',' ,  ',' + @AllEntityID + ',') > 0)
	and (@EntityID IS NULL OR P.EntityID = @EntityID)
	and (@JobManagerID is null or @JobManagerID = '' OR CharIndex(',' + convert(varchar,P.ProjectManagerID) +',' ,  ',' + @JobManagerID + ',') > 0)
	and (@JobEngineerID is null or @JobEngineerID = '' OR P.ProjectID IN (select DISTINCT JobID from @EngineerJobIDs))
	and (@JobTypeID is null or @JobTypeID = '' OR CharIndex(',' + convert(varchar,P.ProjectTypeID ) +',' ,  ',' + @JobTypeID + ',') > 0)
	and ((select COUNT(*) from @UserJobTypeIDs) = 0 OR P.ProjectTypeID IN (select JobTypeID from @UserJobTypeIDs))
	AND (@Status IS NULL OR P.ProjectStateID = @Status)
	and (@JobSubTypeID is null or @JobSubTypeID = '' OR CharIndex(',' + convert(varchar,P.ProjectSubTypeID ) +',' ,  ',' + @JobSubTypeID + ',') > 0)
	AND ((@ShowCompleted = 1 AND @ShowCanceled = 1 AND (ISNULL(LS.Value,'') LIKE '%complete%' OR ISNULL(LS.Value,'') LIKE '%cancel%'))
	OR ((@ShowCompleted = 1 AND @ShowCanceled = 0 AND ISNULL(LS.Value,'') LIKE '%complete%'))
	OR ((@ShowCompleted = 0 AND @ShowCanceled = 1 AND ISNULL(LS.Value,'') LIKE '%cancel%'))
	OR (@ShowCompleted = 0 AND @ShowCanceled = 0 AND (@JobStatusID IS NULL OR @JobStatusID = '')
	OR (@JobStatusID is not null AND @JobStatusID != '' AND CharIndex(',' + convert(varchar,P.ProjectStateID) +',' ,  ',' + @JobStatusID + ',') > 0)))
	AND (@IsAdmin = 1 OR @IsJobManager = 1 OR (select COUNT(*) from @tblJobTypes) = 0 OR P.ProjectTypeID IN (select JobTypeID from @tblJobTypes))
	AND (@IsAdmin = 1 OR @IsJobManager = 1 OR (select COUNT(*) from @tblJobStatus) = 0 OR P.ProjectStateID IN (select JobStatusID from @tblJobStatus))
	and (@Description is null or @Description = '' OR P.ProjectNotes LIKE '%'+@Description+'%' OR P.ClientPO LIKE '%'+@Description+'%' OR P.ProjectName LIKE '%'+@Description+'%')
	and (@JobTechnicians is null or @JobTechnicians = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))
	and (@Divisions is null or @Divisions = '' OR CharIndex(',' + convert(varchar,P.ProjectID ) +',' ,  ',' + @Divisions + ',') > 0)
	and (@AssetID is null or @AssetID = '' OR CharIndex(',' + convert(varchar,P.MasterAssetID ) +',' ,  ',' + @AssetID + ',') > 0)
	and (@StartDate is null or @StartDate = '' OR CAST(P.CustomerDueDate as Date) >= CAST(@StartDate as Date))
	and (@EndDate is null or @EndDate = '' OR CAST(P.CustomerDueDate as Date) <= CAST(@EndDate as Date))
	and (@Zones is null or @Zones = '' OR P.EntityID IN (select DISTINCT EntityID from @EntityIDs))
	and (@ClientName is Null OR @ClientName = '' OR (E.Company+' - ' +E.accountnum) LIKE '%'+@ClientName+'%' OR INVE.Company LIKE '%'+@ClientName+'%')
	and (@MachineDetails is null or @MachineDetails = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))
	and (@RNS is null or @RNS = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))
	and (@Vehicle is null or @Vehicle = '' OR CharIndex(',' + convert(varchar,P.Vehicle ) +',' ,  ',' + @Vehicle + ',') > 0)
	and (@SalesRegionID is null or @SalesRegionID = '' OR CharIndex(',' + convert(varchar,P.SalesRegionID) +',' ,  ',' + @SalesRegionID + ',') > 0)
	and (@PriorityID is null or @PriorityID = '' OR CharIndex(',' + convert(varchar,P.ProjPriority ) +',' ,  ',' + @PriorityID + ',') > 0)
	and (@CreatedStartDate is null or @CreatedStartDate = '' OR CAST(P.DateAdded as Date) >= CAST(@CreatedStartDate as Date))
	and (@CreatedEndDate is null or @CreatedEndDate = '' OR CAST(P.DateAdded as Date) <= CAST(@CreatedEndDate as Date))
	and (@DueStartDate is null or @DueStartDate = '' OR CAST(P.CustomerDueDate as Date) >= CAST(@DueStartDate as Date))
	and (@DueEndDate is null or @DueEndDate = '' OR CAST(P.CustomerDueDate as Date) <= CAST(@DueEndDate as Date))
	and (@ReleaseStartDate is null or @ReleaseStartDate = '' OR CAST(P.ReleaseDate as Date) >= CAST(@ReleaseStartDate as Date))
	and (@ReleaseEndDate is null or @ReleaseEndDate = '' OR CAST(P.ReleaseDate as Date) <= CAST(@ReleaseEndDate as Date))
	and (@ManufactureStartDate is null or @ManufactureStartDate = '' OR CAST(P.DateManufactured as Date) >= CAST(@ManufactureStartDate as Date))
	and (@ManufactureEndDate is null or @ManufactureEndDate = '' OR CAST(P.DateManufactured as Date) <= CAST(@ManufactureEndDate as Date))
	AND (@IsAdmin=1 OR @IsClientUser!=1 OR (UCM.EntityID is not null))
)X
) outtbl


SELECT C.*, dbo.JobHasActivity(C.ID,@UserId,(CASE WHEN @IsAdmin = 1 OR @IsJobManager = 1 THEN CAST(1 as bit) ELSE @IsAdmin END)) as JobHasActivity,
(CASE WHEN (select COUNT(*) from ToDoList where ISNULL(isComplete,0) != 1 AND UserModuleID = @UserModuleID AND UserID = @UserID AND RecordID = C.ID) > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsToDoAdded
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@end + @Start) OR @end = -1)

If (OBJECT_ID('tempdb..#tmptbl') Is Not Null)
Begin
Drop Table #tmptbl
End

END

SET ARITHABORT OFF
GO