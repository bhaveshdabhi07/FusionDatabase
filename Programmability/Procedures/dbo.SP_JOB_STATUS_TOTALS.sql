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
@JobTypeID nvarchar(max),
@JobSubTypeID nvarchar(max),
@JobStatusID nvarchar(max),
@Description nvarchar(max),
@FilterStatus nvarchar(max),
@JobTechnicians nvarchar(max),
@Divisions nvarchar(max),
@AssetID nvarchar(max),
@StartDate DateTime,
@EndDate DateTime,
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
@IncludeCompleteCancelled as BIT = 0
)

AS

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2019/06/17
Last modified by  :     Mubin Saiyed
Last modified     :     2021/05/22
Comments          :     Added show canceled filter
***************************************************************************/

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
Color nvarchar(max),
Position int
)

insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where UserID=@UserID and ClassType=@PageType and isListStatus=1 and isHidden !=1

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType=@PageType and isListStatus=1 and isHidden !=1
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

INSERT INTO #TEMP
SELECT null, V.JobID,V.JobStatusID,V.JobStatus 
from V_JOB_LIST V
left join COST_ESTIMATE_MASTER cem on V.JobID = cem.ProjectID
left join Projects p on V.CreatedFromProjectID = p.ProjectID
where
(@IsAdmin = 1 OR V.EntityID IN (select DISTINCT EntityID from @DivEntityIDs))
and (@JobNo IS NULL OR Convert(varchar(50), V.JobID) LIKE '%'+@JobNo+'%' OR Convert(varchar(50), V.JobCode) LIKE '%'+@JobNo+'%')
and (@QuoteDescription IS NULL OR Convert(varchar(50), ISNULL(cem.DocID,'')) LIKE '%'+@QuoteDescription+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescription+'%')
and (@ProjectName IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectName+'%' OR p.ProjectNum LIKE '%'+@ProjectName+'%')
and (@AllEntityID is null or @AllEntityID = '' OR CharIndex(',' + convert(varchar,V.EntityID ) +',' ,  ',' + @AllEntityID + ',') > 0)
and (@EntityID IS NULL OR V.EntityID = @EntityID)
and (@JobManagerID is null or @JobManagerID = '' OR CharIndex(',' + convert(varchar,V.JobManagerID) +',' ,  ',' + @JobManagerID + ',') > 0)
and (@JobTypeID is null or @JobTypeID = '' OR CharIndex(',' + convert(varchar,V.JobTypeID ) +',' ,  ',' + @JobTypeID + ',') > 0)
and (@JobSubTypeID is null or @JobSubTypeID = '' OR CharIndex(',' + convert(varchar,V.JobSubTypeID ) +',' ,  ',' + @JobSubTypeID + ',') > 0)
AND ((@ShowCompleted = 1 AND @ShowCanceled = 1 AND (ISNULL(V.JobStatus,'') LIKE '%complete%' OR ISNULL(V.JobStatus,'') LIKE '%cancel%'))
OR ((@ShowCompleted = 1 AND @ShowCanceled = 0 AND ISNULL(V.JobStatus,'') LIKE '%complete%'))
OR ((@ShowCompleted = 0 AND @ShowCanceled = 1 AND ISNULL(V.JobStatus,'') LIKE '%cancel%'))
OR (@ShowCompleted = 0 AND @ShowCanceled = 0 AND (@JobStatusID IS NULL OR @JobStatusID = '') AND 
((@IncludeCompleteCancelled = 0 AND ISNULL(V.JobStatus,'') NOT LIKE '%complete%' AND ISNULL(V.JobStatus,'') NOT LIKE '%cancel%')
OR @IncludeCompleteCancelled = 1))
OR (@JobStatusID is not null AND @JobStatusID != '' AND CharIndex(',' + convert(varchar,V.JobStatusID) +',' ,  ',' + @JobStatusID + ',') > 0))
AND (@IsAdmin = 1 OR (select COUNT(*) from @tblJobTypes) = 0 OR V.JobTypeID IN (select JobTypeID from @tblJobTypes))
AND (@IsAdmin = 1 OR (select COUNT(*) from @tblJobStatus) = 0 OR V.JobStatusID IN (select JobStatusID from @tblJobStatus))
and (@Description is null or @Description = '' OR V.Description LIKE '%'+@Description+'%' OR V.ClientPO LIKE '%'+@Description+'%' OR V.ProjectName LIKE '%'+@Description+'%')
and (@FilterStatus is null or @FilterStatus = '' OR LOWER(V.JobStatus) = LOWER(@FilterStatus))
and (@JobTechnicians is null or @JobTechnicians = '' OR V.JobID IN (select DISTINCT JobID from @JobIDs))
and (@Divisions is null or @Divisions = '' OR CharIndex(',' + convert(varchar,V.DivID ) +',' ,  ',' + @Divisions + ',') > 0)
and (@AssetID is null or @AssetID = '' OR CharIndex(',' + convert(varchar,V.MasterAssetID ) +',' ,  ',' + @AssetID + ',') > 0)
and (@StartDate is null or @StartDate = '' OR CAST(V.DueDate as Date) >= CAST(@StartDate as Date))
and (@EndDate is null or @EndDate = '' OR CAST(V.DueDate as Date) <= CAST(@EndDate as Date))
and (@Zones is null or @Zones = '' OR V.EntityID IN (select DISTINCT EntityID from @EntityIDs))
and (@EntityName is Null OR @EntityName = '' OR V.Company LIKE '%'+@EntityName+'%' OR V.InvoiceEntity LIKE '%'+@EntityName+'%')
and (@MachineDetails is null or @MachineDetails = '' OR V.JobID IN (select DISTINCT JobID from @JobIDs))
and (@RNS is null or @RNS = '' OR V.JobID IN (select DISTINCT JobID from @JobIDs))
and (@Vehicle is null or @Vehicle = '' OR CharIndex(',' + convert(varchar,V.Vehicle ) +',' ,  ',' + @Vehicle + ',') > 0)
and (@SelectedIDs is null or @SelectedIDs = '' OR CharIndex(',' + convert(varchar,V.JobID ) +',' ,  ',' + @SelectedIDs + ',') > 0)
and (@PriorityID is null or @PriorityID = '' OR CharIndex(',' + convert(varchar,V.ProjPriority ) +',' ,  ',' + @PriorityID + ',') > 0)
AND(ISNULL(@search,'') = '' OR (CHARINDEX(@Search,V.Company + ' ' + CAST(V.JobID AS VARCHAR) + /*' ' + V.JobTechnicians +*/ ' ' + V.Description) > 0) )
and (@CreatedStartDate is null or @CreatedStartDate = '' OR CAST(V.DateCreated as Date) >= CAST(@CreatedStartDate as Date))
and (@CreatedEndDate is null or @CreatedEndDate = '' OR CAST(V.DateCreated as Date) <= CAST(@CreatedEndDate as Date))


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