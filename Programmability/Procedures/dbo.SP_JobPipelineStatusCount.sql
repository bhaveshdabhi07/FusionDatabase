SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_JobPipelineStatusCount]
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
Last modified      : 28/11/2024      
Comments           : Changed join to load jobs for invoice entity as well
***************************************************************************/
SET ARITHABORT ON
BEGIN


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

if(@IsAdmin != 1 AND ISNULL(@IsClientUser,0) = 0)
Begin
       Insert into @DivEntityIDs
       select ed.EntityID from UserDivisions ud join EntityDivision ed on ud.DivisionID = ed.DivisionID
	   where ud.UserID = @UserID
End

if(@IsAdmin != 1 AND ISNULL(@IsClientUser,0) = 1 AND @Default_Customer IS NOT NULL)
Begin
       Insert into @DivEntityIDs
       values(@Default_Customer)
End

if(@JobTechnicians is not null and @JobTechnicians != '')
Begin
		Insert into @JobIDs
		select ProjectID from JobTechnician jt where jt.IsTechnician=1 and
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
		Insert into @JobIDs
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


Declare @StatusViewColumn Table
	(
	StatusID int,
	[Status] nvarchar(max),
	Color nvarchar(max),
	Position int,
	UseCustomColor bit
	)

	insert into @StatusViewColumn
	select StatusID,l.Value,StatusColor,Position,UseCustomColor from StatusViewColumn
	JOIN Lookup l on StatusID = l.LookupID
	where UserID=@UserId and ClassType='ProjectState' and ISNULL(isListStatus,0)=0 AND ISNULL(isHidden,0) !=1 AND ((@EnableJobTypeConfig = 'TRUE' AND CharIndex(',' + convert(varchar,LinkTo) +',' ,  ',' + @JobTypeID + ',') > 0) OR (@EnableJobTypeConfig = 'FALSE' AND LinkTo IS NULL))
	 
	Declare @UserCount int=0
	set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
	if @UserCount = 0
	BEGIN
	insert into @StatusViewColumn
	select StatusID,l.Value,StatusColor,Position,UseCustomColor from StatusViewColumn
	JOIN Lookup l on StatusID = l.LookupID
	where RoleID=@RoleID and ClassType='ProjectState' and ISNULL(isListStatus,0)=0 AND ISNULL(isHidden,0)!=1 AND ((@EnableJobTypeConfig = 'TRUE' AND CharIndex(',' + convert(varchar,LinkTo) +',' ,  ',' + @JobTypeID + ',') > 0) OR (@EnableJobTypeConfig = 'FALSE' AND LinkTo IS NULL))
	END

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

	Select svc.StatusID,svc.Status Status,ISNULL(y.Count,0) Count,
		svc.Color as StatusColor, svc.UseCustomColor
		from @StatusViewColumn svc 
		left join 
		(SELECT X.ProjectStateID as StatusID,X.Value as Status,COUNT(X.ProjectID) Count
		 FROM 
		(
			Select DISTINCT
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
			left join @tblEntityIDs UCM 
			on P.EntityID=UCM.EntityID OR P.InvoiceEntityID = UCM.EntityID
			Left join (select tm.ID,tm.TemplateRecordID from RecordTemplate tm JOIN UserModule um on tm.UserModuleID = um.UserModuleId AND um.ModuleName = 'JOBS') temp on P.ProjectID = temp.TemplateRecordID
			where P.IsJob = 1 AND P.ProjectStateID IS NOT NULL AND temp.ID IS NULL
			AND (@IsAdmin = 1 OR P.EntityID IN (select DISTINCT EntityID from @DivEntityIDs))
			and (@JobNo IS NULL OR Convert(varchar(50), P.ProjectID) LIKE '%'+@JobNo+'%' OR Convert(varchar(50), P.JobCode) LIKE '%'+@JobNo+'%')
			and (@QuoteDescription IS NULL OR Convert(varchar(50), ISNULL(cem.DocID,'')) LIKE '%'+@QuoteDescription+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescription+'%')
			and (@ProjectName IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectName+'%' OR p.ProjectNum LIKE '%'+@ProjectName+'%')
			and (@AllEntityID is null or @AllEntityID = '' OR CharIndex(',' + convert(varchar,P.EntityID ) +',' ,  ',' + @AllEntityID + ',') > 0)
			and (@EntityID IS NULL OR P.EntityID = @EntityID)
			and (@JobManagerID is null or @JobManagerID = '' OR CharIndex(',' + convert(varchar,P.ProjectManagerID) +',' ,  ',' + @JobManagerID + ',') > 0)
			and (@JobEngineerID is null or @JobEngineerID = '' OR P.ProjectID IN (select DISTINCT JobID from @EngineerJobIDs))
			and (@JobTypeID is null or @JobTypeID = '' OR CharIndex(',' + convert(varchar,P.ProjectTypeID ) +',' ,  ',' + @JobTypeID + ',') > 0)
			and ((select COUNT(*) from @UserJobTypeIDs) = 0 OR P.ProjectTypeID IN (select JobTypeID from @UserJobTypeIDs))
			and (@JobSubTypeID is null or @JobSubTypeID = '' OR CharIndex(',' + convert(varchar,P.ProjectSubTypeID ) +',' ,  ',' + @JobSubTypeID + ',') > 0)
			AND ((@ShowCompleted = 1 AND @ShowCanceled = 1 AND (ISNULL(LS.Value,'') LIKE '%complete%' OR ISNULL(LS.Value,'') LIKE '%cancel%'))
			OR ((@ShowCompleted = 1 AND @ShowCanceled = 0 AND ISNULL(LS.Value,'') LIKE '%complete%'))
			OR ((@ShowCompleted = 0 AND @ShowCanceled = 1 AND ISNULL(LS.Value,'') LIKE '%cancel%'))
			OR (@ShowCompleted = 0 AND @ShowCanceled = 0 AND (@JobStatusID IS NULL OR @JobStatusID = '')
			OR (@JobStatusID is not null AND @JobStatusID != '' AND CharIndex(',' + convert(varchar,P.ProjectStateID) +',' ,  ',' + @JobStatusID + ',') > 0)))
			AND (@IsAdmin = 1 OR (select COUNT(*) from @tblJobTypes) = 0 OR P.ProjectTypeID IN (select JobTypeID from @tblJobTypes))
			AND (@IsAdmin = 1 OR (select COUNT(*) from @tblJobStatus) = 0 OR P.ProjectStateID IN (select JobStatusID from @tblJobStatus))
			and (@Description is null or @Description = '' OR P.ProjectNotes LIKE '%'+@Description+'%' OR P.ClientPO LIKE '%'+@Description+'%' OR P.ProjectName LIKE '%'+@Description+'%')
			and (@JobTechnicians is null or @JobTechnicians = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))
			and (@Divisions is null or @Divisions = '' OR CharIndex(',' + convert(varchar,P.ProjectID ) +',' ,  ',' + @Divisions + ',') > 0)
			and (@AssetID is null or @AssetID = '' OR CharIndex(',' + convert(varchar,P.MasterAssetID ) +',' ,  ',' + @AssetID + ',') > 0)
			and (@StartDate is null or @StartDate = '' OR CAST(P.CustomerDueDate as Date) >= CAST(@StartDate as Date))
			and (@EndDate is null or @EndDate = '' OR CAST(P.CustomerDueDate as Date) <= CAST(@EndDate as Date))
			and (@Zones is null or @Zones = '' OR P.EntityID IN (select DISTINCT EntityID from @EntityIDs))
			and (@ClientName is Null OR @ClientName = '' OR (E.Company+' - ' +E.accountnum) LIKE '%'+@ClientName+'%' OR (INVE.Company+' - ' +INVE.accountnum) LIKE '%'+@ClientName+'%')
			and (@MachineDetails is null or @MachineDetails = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))
			and (@RNS is null or @RNS = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))
			and (@Vehicle is null or @Vehicle = '' OR CharIndex(',' + convert(varchar,P.Vehicle ) +',' ,  ',' + @Vehicle + ',') > 0)
			and (@PriorityID is null or @PriorityID = '' OR CharIndex(',' + convert(varchar,P.ProjPriority ) +',' ,  ',' + @PriorityID + ',') > 0)
			and (@SalesRegionID is null or @SalesRegionID = '' OR CharIndex(',' + convert(varchar,P.SalesRegionID ) +',' ,  ',' + @SalesRegionID + ',') > 0)
			and (@CreatedStartDate is null or @CreatedStartDate = '' OR CAST(P.DateAdded as Date) >= CAST(@CreatedStartDate as Date))
			and (@CreatedEndDate is null or @CreatedEndDate = '' OR CAST(P.DateAdded as Date) <= CAST(@CreatedEndDate as Date))
			and (@DueStartDate is null or @DueStartDate = '' OR CAST(P.CustomerDueDate as Date) >= CAST(@DueStartDate as Date))
			and (@DueEndDate is null or @DueEndDate = '' OR CAST(P.CustomerDueDate as Date) <= CAST(@DueEndDate as Date))
			and (@ReleaseStartDate is null or @ReleaseStartDate = '' OR CAST(P.ReleaseDate as Date) >= CAST(@ReleaseStartDate as Date))
			and (@ReleaseEndDate is null or @ReleaseEndDate = '' OR CAST(P.ReleaseDate as Date) <= CAST(@ReleaseEndDate as Date))
			and (@ManufactureStartDate is null or @ManufactureStartDate = '' OR CAST(P.DateManufactured as Date) >= CAST(@ManufactureStartDate as Date))
			and (@ManufactureEndDate is null or @ManufactureEndDate = '' OR CAST(P.DateManufactured as Date) <= CAST(@ManufactureEndDate as Date))
			AND (@IsAdmin=1 OR @IsClientUser!=1 OR (UCM.EntityID is not null))
		) X 
		WHERE X.ProjectStateID !=0 
		Group By X.ProjectStateID,X.Value) y
		on svc.StatusID= y.StatusID
		order by svc.Position
END
GO