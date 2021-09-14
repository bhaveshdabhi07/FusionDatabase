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
@ShowCanceled as BIT = 0,
@IncludeCompleteCancelled as BIT = 0
)

AS

/***************************************************************************
Initially Created by        :     Bhavesh Dabhi
Initially Created date      :     2019/06/17

Recreated By				:	Freddy 
Recreated Date				:	27/08/2021

Last modified by			:     Freddy 
Last modified				:     27/08/2021
Comments					:	Made Quicker
***************************************************************************/

--DECLARE @Start INT = 0
--DECLARE @Length INT = 10
--DECLARE @SortColumn int = NULL
--DECLARE @SortDir Nvarchar(max) = N'DESC'
--DECLARE @RoleID INT = 1
--DECLARE @UserID INT = 1
--DECLARE @IsAdmin bit = 1
--DECLARE @JobNo Nvarchar(max) = NULL
--DECLARE @AllEntityID nvarchar(max) = NULL
--DECLARE @EntityID Int = NULL
--DECLARE @JobManagerID nvarchar(max) = NULL
--DECLARE @JobTypeID nvarchar(max) = NULL
--DECLARE @JobSubTypeID nvarchar(max) = NULL
--DECLARE @ClientTypeID nvarchar(max) = NULL
--DECLARE @ClientSubTypeID nvarchar(max) = NULL
--DECLARE @JobStatusID nvarchar(max) = NULL
--DECLARE @Description nvarchar(max) = NULL
--DECLARE @FilterStatus nvarchar(max) = NULL
--DECLARE @JobTechnicians nvarchar(max) = '1'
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
--DECLARE @IncludeCompleteCancelled bit = 0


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
       select LookupID from ClientUserConfig where UserID = @UserID AND Type = 'JobStatus'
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
	   DivisionID int,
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
	   ClientAvailableDays NVARCHAR(MAX),
	   StatusColour nvarchar(Max)

)

Insert Into #TEMP
Select
	NULL as RowNumber,
	NULL AS [RowCount],
	P.ProjectID as [JobID],
	P.ProjectName AS [JobName],
	P.ProjectNum as [JobCode],
	LSTAT.LookupID AS [JobStatusID],
	LSTAT.Value as [JobStatus],
	P.ProjectNotes as [JobDescription],
	P.CustomerDueDate as [DueDate],
	JMAN.StaffID as [JobManagerID],
	JMAN.Firstname + ' ' + JMAN.Surname as [JobManager],
	JMAN.StaffPicture as [JobManagerPicture],
	[JobTechnicians] = JSON_VALUE(
							REPLACE(
								(Select _ = CONVERT(varchar,JT.StaffID) From JobTechnician JT Where JT.ProjectID = P.ProjectID FOR JSON PATH)
								,'"},{"_":"',', '),'$[0]._'),
	[Technicians] = JSON_VALUE(
						REPLACE(
							(Select _ = ISNULL(S.FirstName,'') + ISNULL(' ' + S.Surname,'') From JobTechnician JT Left Join Staff S ON JT.StaffID = S.StaffID Where JT.ProjectID = P.ProjectID FOR JSON PATH)
							,'"},{"_":"',', '),'$[0]._'),
	[TechnicianWithImages1] = JSON_VALUE(
								REPLACE(
									(Select _ = CAST(s.Firstname +' '+ s.Surname +'~'+s.StaffPicture AS VARCHAR(max)) From JobTechnician JT Left Join Staff S ON JT.StaffID = S.StaffID Where JT.ProjectID = P.ProjectID FOR JSON PATH)
									,'"},{"_":"',', '),'$[0]._'),
	E.Company as [Company],
	E.Email as [Email],
	E.Switchboard as [MobileNo],
	JTYPE.Value as [JobType],
	JSTYPE.Value as [JobSubType],
	[EntityContacts] = JSON_VALUE(
							REPLACE(
								(Select _ = ISNULL(EC.FirstName,'') + ISNULL(' ' + EC.Surname,'') From ProjContacts PC Left Join EntityContact EC ON PC.EntityContactID = EC.EntityContactID Where PC.ProjectID = P.ProjectID FOR JSON PATH)
								,'"},{"_":"',', '),'$[0]._'),
	[EntityContactIDs] = JSON_VALUE(
							REPLACE(
								(Select _ = EC.EntityContactID From ProjContacts PC Left Join EntityContact EC ON PC.EntityContactID = EC.EntityContactID Where PC.ProjectID = P.ProjectID FOR JSON PATH)
								,'"},{"_":"',', '),'$[0]._'),
	P.DateAdded as [DateCreated],
	P.CompletionNotes as [CompletionNotes],
	P.DateStart as [DateStart],
	P.DateEnd as [DateEnd],
	JSL.[Date] as [DateChange],
	CASE WHEN N.Note > 0 THEN 1 ELSE 0 END as [IsNoteCaptured],
	CASE WHEN JS.Stock > 0 THEN 1 ELSE 0 END as [IsStockCaptured],
	SUPPL.EntityID as [SupplierID],
	SUPPL.Company as [Supplier],
	ISNULL(ISNULL(ASS.SerialNo,'') + ' - ' + ISNULL(AST.StockDescription,''),'') as [AssetName],
	[MachineSerialNumbers] = JSON_VALUE(
								REPLACE(
									(Select _ = MD.Serialnumbers From JobMachine JM Left Join MachineDetails MD ON JM.MachineID = MD.MachineConfigID Where JM.JOBID = P.ProjectID FOR JSON PATH)
									,'"},{"_":"',', '),'$[0]._'),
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
	CEM.DocID as [QuoteNo],
	CEM.Descr as [QuoteDescription],
	ISNULL(CRB.FirstName,'') + ISNULL(' ' + CRB.Surname,'') as [CreatedBy],
	JENG.UserID as [JobEngineerID],
	ISNULL(JENGS.FirstName,'') + ISNULL(' - ' + JENGS.Surname,'') as [JobEngineer],
	JENGS.StaffPicture as [JobEngineerPicture],
	(select top 1 ISNULL(Address1,'')+' '+ISNULL(Address2,'')+' '+ISNULL(Address3,'')+' '+ISNULL(City,'')
		+' '+ISNULL(Region,'')+' ' +ISNULL(Code,'')+' '+ISNULL(Country,'')+' '+ISNULL(Address4,'')
		from EntityAddress 
		where EntityID=P.EntityID
		order by Case when IsDefault=1 then 1   
		when AddressType='Physical' then 2 
		else 3 end) as [Address],
	(CASE WHEN LOWER(@PROJECT_DISPLAY) = 'project_name' THEN ISNULL(p.ProjectName,'')
		WHEN LOWER(@PROJECT_DISPLAY) = 'project_code' THEN ISNULL(p.ProjectNum,'')
		WHEN LOWER(@PROJECT_DISPLAY) = 'project_code_project_name' THEN ISNULL(p.ProjectNum,'') + ' - ' + (CASE WHEN p.ProjectName IS NULL THEN '' ELSE p.ProjectName END)
		WHEN LOWER(@PROJECT_DISPLAY) = 'project_id_project_name' THEN CONVERT(varchar(50),p.ProjectID) + ' - ' + (CASE WHEN p.ProjectName IS NULL THEN '' ELSE p.ProjectName END)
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
		THEN (select TOP 1 Date from JobStatus_Log where StatusID = @SignedOffStatusID AND JobID = P.ProjectID order by Date desc)
		ELSE null END) as SignedOff,
	PRIO.Value as [PriorityName],
	JTYPE.LookupID as [JobTypeID],
	JSTYPE.LinkLookupID as [JobSubTypeID],
	PRIO.LookupID as [PriorityID],
	JTYPE.Colour as [JobTypeColor],
	'#000000' as [JobSubTypeColor],
	CRBS.StaffPicture as [CreatedByPicture],
	PRIO.Colour as [PriorityColor],
	dbo.JobHasActivity(P.ProjectID,@UserId,@IsAdmin) as [JobHasActivity],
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
	SVC.StatusColor
From Projects P
Left Join Lookup LSTAT
	ON P.ProjectStateID = LSTAT.LookupID
Left Join (Select Distinct StatusID, RoleID, ClassType, StatusColor From StatusViewColumn) SVC
	ON LSTAT.Class = SVC.ClassType AND LSTAT.LookupID = SVC.StatusID AND SVC.RoleID = @RoleID
Left Join Staff JMAN
	ON P.ProjectManagerID = JMAN.StaffID
Left Join Entity E
	ON P.EntityID = E.EntityID
Left Join Lookup JTYPE
	ON P.ProjectTypeID = JTYPE.LookupID
Left Join LinkLookup JSTYPE
	ON P.ProjectSubTypeID = JSTYPE.LinkLookupID
Left Join (Select COUNT(NoteID) as Note, ProjectID From Notes Group By ProjectID) N
	ON P.ProjectID = N.ProjectID
Left Join (Select COUNT(LineID) as [Stock], DocID From Job_Stock Group By DocID) JS
	ON P.ProjectID = JS.DocID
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
Left Join COST_ESTIMATE_MASTER CEM
	ON P.CEDocID = CEM.DocID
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
Left Join AccAsset ASS
	ON P.MasterAssetID = ASS.AssetID
Left Join AccStock AST
	ON ASS.StockID = AST.StockID
Left Join Entity INVENT
	ON P.InvoiceEntityID = INVENT.EntityID
where P.isJob = 1 
AND (@IsAdmin = 1 OR E.EntityID IN (select DISTINCT EntityID from @DivEntityIDs))

AND ((@ShowCompleted = 1 AND @ShowCanceled = 1 AND (ISNULL(LSTAT.Value,'') LIKE '%complete%' OR ISNULL(LSTAT.Value,'') LIKE '%cancel%'))

OR ((@ShowCompleted = 1 AND @ShowCanceled = 0 AND ISNULL(LSTAT.Value,'') LIKE '%complete%'))

OR ((@ShowCompleted = 0 AND @ShowCanceled = 1 AND ISNULL(LSTAT.Value,'') LIKE '%cancel%'))

OR (@ShowCompleted = 0 AND @ShowCanceled = 0 AND (@JobStatusID IS NULL OR @JobStatusID = '') AND 
((@IncludeCompleteCancelled = 0 AND ISNULL(LSTAT.Value,'') NOT LIKE '%complete%' AND ISNULL(LSTAT.Value,'') NOT LIKE '%cancel%')
OR @IncludeCompleteCancelled = 1))

OR (@JobStatusID is not null AND @JobStatusID != '' AND CharIndex(',' + convert(varchar,P.ProjectStateID) +',' ,  ',' + @JobStatusID + ',') > 0))


AND (@IsAdmin = 1 OR (select COUNT(*) from @tblJobTypes) = 0 OR P.ProjectTypeID IN (select JobTypeID from @tblJobTypes))

AND (@IsAdmin = 1 OR (select COUNT(*) from @tblJobStatus) = 0 OR P.ProjectStateID IN (select JobStatusID from @tblJobStatus))

and (@JobNo IS NULL OR Convert(varchar(50), P.ProjectID) LIKE '%'+@JobNo+'%' OR Convert(varchar(50), P.ProjectNum) LIKE '%'+@JobNo+'%')

--and (@QuoteDescription IS NULL OR Convert(varchar(50), cem.DocID) LIKE '%'+@QuoteDescription+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescription+'%')

--and (@ProjectName IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectName+'%' OR p.ProjectNum LIKE '%'+@ProjectName+'%')

and (@AllEntityID is null or @AllEntityID = '' OR CharIndex(',' + convert(varchar,P.EntityID ) +',' ,  ',' + @AllEntityID + ',') > 0)

and (@EntityID IS NULL OR P.EntityID = @EntityID)

and (@JobManagerID is null or @JobManagerID = '' OR CharIndex(',' + convert(varchar,P.ProjectManagerID) +',' ,  ',' + @JobManagerID + ',') > 0)

and (@JobTypeID is null or @JobTypeID = '' OR CharIndex(',' + convert(varchar,P.ProjectTypeID ) +',' ,  ',' + @JobTypeID + ',') > 0)

and (@PriorityID is null or @PriorityID = '' OR CharIndex(',' + convert(varchar,P.ProjPriority ) +',' ,  ',' + @PriorityID + ',') > 0)

and (@JobSubTypeID is null or @JobSubTypeID = '' OR CharIndex(',' + convert(varchar,P.ProjectSubTypeID ) +',' ,  ',' + @JobSubTypeID + ',') > 0)

and (@ClientTypeID is null or @ClientTypeID = '' OR CharIndex(',' + convert(varchar,E.EntityTypeID ) +',' ,  ',' + @ClientTypeID + ',') > 0)

and (@ClientSubTypeID is null or @ClientSubTypeID = '' OR CharIndex(',' + convert(varchar,E.entitysubtypeid ) +',' ,  ',' + @ClientSubTypeID + ',') > 0)

and (@Divisions is null or @Divisions = '' OR CharIndex(',' + convert(varchar,P.DivID ) +',' ,  ',' + @Divisions + ',') > 0)

and (@Description is null or @Description = '' OR P.ProjectNotes LIKE '%'+@Description+'%' OR P.ClientPO LIKE '%'+@Description+'%' OR P.ProjectName LIKE '%'+@Description+'%')

and (@FilterStatus is null or @FilterStatus = '' OR LOWER(LSTAT.Value) = LOWER(@FilterStatus))

and (@JobTechnicians is null or @JobTechnicians = '' OR @IsAdmin = 1 OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))

and (@AssetID is null or @AssetID = '' OR CharIndex(',' + convert(varchar,P.MasterAssetID ) +',' ,  ',' + @AssetID + ',') > 0)

and (@Vehicle is null or @Vehicle = '' OR CharIndex(',' + convert(varchar,P.Vehicle ) +',' ,  ',' + @Vehicle + ',') > 0)

and (@SelectedIDs is null or @SelectedIDs = '' OR CharIndex(',' + convert(varchar,P.ProjectID ) +',' ,  ',' + @SelectedIDs + ',') > 0)

and (@StartDate is null or @StartDate = '' OR CAST(P.DateStart as Date) >= CAST(@StartDate as Date))

and (@EndDate is null or @EndDate = '' OR CAST(P.DateEnd as Date) <= CAST(@EndDate as Date))

and (@DueStartDate is null or @DueStartDate = '' OR CAST(P.CustomerDueDate as Date) >= CAST(@DueStartDate as Date))

and (@DueEndDate is null or @DueEndDate = '' OR CAST(P.CustomerDueDate as Date) <= CAST(@DueEndDate as Date))

and (@CreatedStartDate is null or @CreatedStartDate = '' OR CAST(P.DateAdded as Date) >= CAST(@CreatedStartDate as Date))

and (@CreatedEndDate is null or @CreatedEndDate = '' OR CAST(P.DateAdded as Date) <= CAST(@CreatedEndDate as Date))

and (@Zones is null or @Zones = '' OR P.EntityID IN (select DISTINCT EntityID from @EntityIDs))

and (@EntityName is Null OR @EntityName = '' OR E.Company LIKE '%'+@EntityName+'%' OR P.InvoiceEntityID LIKE '%'+@EntityName+'%')

and (@MachineDetails is null or @MachineDetails = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))

and (@RNS is null or @RNS = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))

AND(ISNULL(@search,'') = '' OR (CHARINDEX(@Search,E.Company + ' ' + CAST(P.ProjectID AS VARCHAR) + /*' ' + V.JobTechnicians +*/ ' ' + P.ProjectNotes) > 0) )

AND (@QuoteDescription IS NULL OR Convert(varchar(50), cem.DocID) LIKE '%'+@QuoteDescription+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescription+'%')

and (@ProjectName IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectName+'%' OR p.ProjectNum LIKE '%'+@ProjectName+'%')
ORDER BY P.ProjectID DESC
OFFSET @Start ROWS FETCH NEXT @Length ROWS ONLY

--SET @RowCount = (SELECT count(*) FROM #TEMP)

--UPDATE #Temp Set [Rowcount] = @RowCount
	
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

SET @DynamicSQL = 'UPDATE #Temp SET [RowNumber] = R FROM(SELECT JOBID, ROW_NUMBER() OVER (ORDER BY ' + @Colname + ' ' + ISNULL(@SortDir,'desc') + ') AS R FROM #TEMP) AS A WHERE A.JobID = #TEMP.JobID'

EXEC sp_executesql @DynamicSQL

SET @RowCount = (Select Count(P.ProjectID) From Projects P
Left Join Lookup LSTAT
	ON P.ProjectStateID = LSTAT.LookupID
Left Join Entity E
	ON P.EntityID = E.EntityID
Left Join COST_ESTIMATE_MASTER CEM
	ON P.CEDocID = CEM.DocID
where P.isJob = 1 
AND (@IsAdmin = 1 OR E.EntityID IN (select DISTINCT EntityID from @DivEntityIDs))

AND ((@ShowCompleted = 1 AND @ShowCanceled = 1 AND (ISNULL(LSTAT.Value,'') LIKE '%complete%' OR ISNULL(LSTAT.Value,'') LIKE '%cancel%'))

OR ((@ShowCompleted = 1 AND @ShowCanceled = 0 AND ISNULL(LSTAT.Value,'') LIKE '%complete%'))

OR ((@ShowCompleted = 0 AND @ShowCanceled = 1 AND ISNULL(LSTAT.Value,'') LIKE '%cancel%'))

OR (@ShowCompleted = 0 AND @ShowCanceled = 0 AND (@JobStatusID IS NULL OR @JobStatusID = '') AND 
((@IncludeCompleteCancelled = 0 AND ISNULL(LSTAT.Value,'') NOT LIKE '%complete%' AND ISNULL(LSTAT.Value,'') NOT LIKE '%cancel%')
OR @IncludeCompleteCancelled = 1))

OR (@JobStatusID is not null AND @JobStatusID != '' AND CharIndex(',' + convert(varchar,P.ProjectStateID) +',' ,  ',' + @JobStatusID + ',') > 0))


AND (@IsAdmin = 1 OR (select COUNT(*) from @tblJobTypes) = 0 OR P.ProjectTypeID IN (select JobTypeID from @tblJobTypes))

AND (@IsAdmin = 1 OR (select COUNT(*) from @tblJobStatus) = 0 OR P.ProjectStateID IN (select JobStatusID from @tblJobStatus))

and (@JobNo IS NULL OR Convert(varchar(50), P.ProjectID) LIKE '%'+@JobNo+'%' OR Convert(varchar(50), P.ProjectNum) LIKE '%'+@JobNo+'%')

--and (@QuoteDescription IS NULL OR Convert(varchar(50), cem.DocID) LIKE '%'+@QuoteDescription+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescription+'%')

--and (@ProjectName IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectName+'%' OR p.ProjectNum LIKE '%'+@ProjectName+'%')

and (@AllEntityID is null or @AllEntityID = '' OR CharIndex(',' + convert(varchar,P.EntityID ) +',' ,  ',' + @AllEntityID + ',') > 0)

and (@EntityID IS NULL OR P.EntityID = @EntityID)

and (@JobManagerID is null or @JobManagerID = '' OR CharIndex(',' + convert(varchar,P.ProjectManagerID) +',' ,  ',' + @JobManagerID + ',') > 0)

and (@JobTypeID is null or @JobTypeID = '' OR CharIndex(',' + convert(varchar,P.ProjectTypeID ) +',' ,  ',' + @JobTypeID + ',') > 0)

and (@PriorityID is null or @PriorityID = '' OR CharIndex(',' + convert(varchar,P.ProjPriority ) +',' ,  ',' + @PriorityID + ',') > 0)

and (@JobSubTypeID is null or @JobSubTypeID = '' OR CharIndex(',' + convert(varchar,P.ProjectSubTypeID ) +',' ,  ',' + @JobSubTypeID + ',') > 0)

and (@ClientTypeID is null or @ClientTypeID = '' OR CharIndex(',' + convert(varchar,E.EntityTypeID ) +',' ,  ',' + @ClientTypeID + ',') > 0)

and (@ClientSubTypeID is null or @ClientSubTypeID = '' OR CharIndex(',' + convert(varchar,E.entitysubtypeid ) +',' ,  ',' + @ClientSubTypeID + ',') > 0)

and (@Divisions is null or @Divisions = '' OR CharIndex(',' + convert(varchar,P.DivID ) +',' ,  ',' + @Divisions + ',') > 0)

and (@Description is null or @Description = '' OR P.ProjectNotes LIKE '%'+@Description+'%' OR P.ClientPO LIKE '%'+@Description+'%' OR P.ProjectName LIKE '%'+@Description+'%')

and (@FilterStatus is null or @FilterStatus = '' OR LOWER(LSTAT.Value) = LOWER(@FilterStatus))

and (@JobTechnicians is null OR @IsAdmin = 1 or @JobTechnicians = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))

and (@AssetID is null or @AssetID = '' OR CharIndex(',' + convert(varchar,P.MasterAssetID ) +',' ,  ',' + @AssetID + ',') > 0)

and (@Vehicle is null or @Vehicle = '' OR CharIndex(',' + convert(varchar,P.Vehicle ) +',' ,  ',' + @Vehicle + ',') > 0)

and (@SelectedIDs is null or @SelectedIDs = '' OR CharIndex(',' + convert(varchar,P.ProjectID ) +',' ,  ',' + @SelectedIDs + ',') > 0)

and (@StartDate is null or @StartDate = '' OR CAST(P.DateStart as Date) >= CAST(@StartDate as Date))

and (@EndDate is null or @EndDate = '' OR CAST(P.DateEnd as Date) <= CAST(@EndDate as Date))

and (@DueStartDate is null or @DueStartDate = '' OR CAST(P.CustomerDueDate as Date) >= CAST(@DueStartDate as Date))

and (@DueEndDate is null or @DueEndDate = '' OR CAST(P.CustomerDueDate as Date) <= CAST(@DueEndDate as Date))

and (@CreatedStartDate is null or @CreatedStartDate = '' OR CAST(P.DateAdded as Date) >= CAST(@CreatedStartDate as Date))

and (@CreatedEndDate is null or @CreatedEndDate = '' OR CAST(P.DateAdded as Date) <= CAST(@CreatedEndDate as Date))

and (@Zones is null or @Zones = '' OR P.EntityID IN (select DISTINCT EntityID from @EntityIDs))

and (@EntityName is Null OR @EntityName = '' OR E.Company LIKE '%'+@EntityName+'%' OR P.InvoiceEntityID LIKE '%'+@EntityName+'%')

and (@MachineDetails is null or @MachineDetails = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))

and (@RNS is null or @RNS = '' OR P.ProjectID IN (select DISTINCT JobID from @JobIDs))

AND(ISNULL(@search,'') = '' OR (CHARINDEX(@Search,E.Company + ' ' + CAST(P.ProjectID AS VARCHAR) + /*' ' + V.JobTechnicians +*/ ' ' + P.ProjectNotes) > 0) )

AND (@QuoteDescription IS NULL OR Convert(varchar(50), cem.DocID) LIKE '%'+@QuoteDescription+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescription+'%')

and (@ProjectName IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectName+'%' OR p.ProjectNum LIKE '%'+@ProjectName+'%'))

Update #TEMP
Set [RowCount] = @RowCount

SELECT * FROM #Temp
--WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start))
ORDER BY [RowNumber]

DROP TABLE #TEMP
GO