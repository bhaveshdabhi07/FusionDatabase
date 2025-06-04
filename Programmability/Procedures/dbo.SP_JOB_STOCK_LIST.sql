SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_JOB_STOCK_LIST](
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
@ShowCanceled as BIT = 0
)

AS

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2019/06/17
Last modified by  :     Bhavesh Dabhi
Last modified     :     2025/05/28
Comments		  :		Changed the STatus variable name
***************************************************************************/

DECLARE @PROJECT_DISPLAY varchar(500)
set @PROJECT_DISPLAY = (select SettingValue from SystemSetting where SettingName = 'PROJECT_DISPLAY')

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
		where (md.MachineDescription LIKE '%'+@MachineDetails+'%' OR ll.Value LIKE '%'+@MachineDetails+'%' OR md.Serialno LIKE '%'+@MachineDetails+'%' OR md.MachineNumber LIKE '%'+@MachineDetails+'%')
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

DECLARE @SupplierAssignedStatusID int
DECLARE @SupplierAcknowledgeStatusID int
DECLARE @TechAssignedStatusID int
DECLARE @SignedOffStatusID int

set @SupplierAssignedStatusID = (select TOP 1 LinkID from ViewColumn where ListType = 'Job' AND ColumnName = 'SupplierAssigned')
set @SupplierAcknowledgeStatusID = (select TOP 1 LinkID from ViewColumn where ListType = 'Job' AND ColumnName = 'SupplierAcknowledge')
set @TechAssignedStatusID = (select TOP 1 LinkID from ViewColumn where ListType = 'Job' AND ColumnName = 'TechAssigned')
set @SignedOffStatusID = (select TOP 1 LinkID from ViewColumn where ListType = 'Job' AND ColumnName = 'SignedOff')

select 
proj.ProjectID as JobID,
hc.Company as HoldingCompany,
proj.ClientPO,
js.StockCode,
js.Qty as Qty,
js.PriceEx as PriceEx,
st.Value as JobStatus,
proj.ProjectName as JobName,
comp.Company as CompanyName,
js.StockDescription,
js.Comments,
sr.Value SalesRegion,
ic.Company ContractName,
JSON_VALUE(      
      REPLACE(      
       (Select _ = ISNULL(S.FirstName,'') + ISNULL(' ' + S.Surname,'') From JobTechnician JT 
	   Left Join Staff S ON JT.StaffID = S.StaffID 
	   Where JT.ProjectID = proj.ProjectID AND JT.IsTechnician=1 FOR JSON PATH)      
       ,'"},{"_":"',', '),'$[0]._') as Technicians,
ct.Value Container,
js.ActQty as ActQty,
dv.Value Division,
jd.Value Department,
jt.Value JobType,
(select top 1 ISNULL(Address1,'')+' '+ISNULL(Address2,'')+' '+ISNULL(Address3,'')+' '+ISNULL(City,'')      
	+' '+ISNULL(Region,'')+' ' +ISNULL(Code,'')+' '+ISNULL(Country,'')+' '+ISNULL(Address4,'')      
	from EntityAddress ja      
	where ja.EntityID=P.EntityID AND      
	AddressType ='Physical') as ClientAddress,
proj.DateEnd TechCompletedDate
from Projects proj
LEFT JOIN Job_Stock js on proj.ProjectID = js.ProjectID
left join lookup st on proj.ProjectStateID = st.LookupID
left join Entity comp on proj.EntityID = comp.EntityID
left join Entity hc on comp.AlternateCompanyID = hc.EntityID
left join COST_ESTIMATE_MASTER cem on proj.ProjectID = cem.ProjectID
left join Projects p on proj.CreatedFromProjectID = p.ProjectID
left join Lookup sr on proj.SalesRegionID=sr.LookupID
left join Staff th on proj.technicianID=th.StaffID
left join LinkLookup ct on js.ContainerID=ct.LinkLookupID
left join Lookup dv on js.DivisionID=dv.LookupID
left join Lookup jd on proj.JobDepartmentID=jd.LookupID
left join Lookup jt on proj.ProjectTypeID=jt.LookupID
left join Entity ic on proj.InvoiceEntityID=ic.EntityID
where proj.isJob = 1 
AND (@IsAdmin = 1 OR comp.EntityID IN (select DISTINCT EntityID from @DivEntityIDs))

AND ((@ShowCompleted = 1 AND @ShowCanceled = 1 AND (ISNULL(st.Value,'') LIKE '%complete%' OR ISNULL(st.Value,'') LIKE '%cancel%'))

OR ((@ShowCompleted = 1 AND @ShowCanceled = 0 AND ISNULL(st.Value,'') LIKE '%complete%'))

OR ((@ShowCompleted = 0 AND @ShowCanceled = 1 AND ISNULL(st.Value,'') LIKE '%cancel%'))

OR (@ShowCompleted = 0 AND @ShowCanceled = 0 AND (@JobStatusID IS NULL OR @JobStatusID = '') AND ISNULL(st.Value,'') NOT LIKE '%complete%' AND ISNULL(st.Value,'') NOT LIKE '%cancel%')

OR (@JobStatusID is not null AND @JobStatusID != '' AND CharIndex(',' + convert(varchar,proj.ProjectStateID) +',' ,  ',' + @JobStatusID + ',') > 0))

AND (@IsAdmin = 1 OR (select COUNT(*) from @tblJobTypes) = 0 OR proj.ProjectTypeID IN (select JobTypeID from @tblJobTypes))

AND (@IsAdmin = 1 OR (select COUNT(*) from @tblJobStatus) = 0 OR proj.ProjectStateID IN (select JobStatusID from @tblJobStatus))

and (@JobNo IS NULL OR Convert(varchar(50), proj.ProjectID) LIKE '%'+@JobNo+'%' OR Convert(varchar(50), proj.ProjectNum) LIKE '%'+@JobNo+'%')

and (@AllEntityID is null or @AllEntityID = '' OR CharIndex(',' + convert(varchar,proj.EntityID ) +',' ,  ',' + @AllEntityID + ',') > 0)

and (@EntityID IS NULL OR proj.EntityID = @EntityID)

and (@JobManagerID is null or @JobManagerID = '' OR CharIndex(',' + convert(varchar,proj.ProjectManagerID) +',' ,  ',' + @JobManagerID + ',') > 0)

and (@JobEngineerID is null or @JobEngineerID = '' OR proj.ProjectID IN (select DISTINCT JobID from @EngineerJobIDs))

and (@JobTypeID is null or @JobTypeID = '' OR CharIndex(',' + convert(varchar,proj.ProjectTypeID ) +',' ,  ',' + @JobTypeID + ',') > 0)

and (@PriorityID is null or @PriorityID = '' OR CharIndex(',' + convert(varchar,proj.ProjPriority ) +',' ,  ',' + @PriorityID + ',') > 0)

and (@JobSubTypeID is null or @JobSubTypeID = '' OR CharIndex(',' + convert(varchar,proj.ProjectSubTypeID ) +',' ,  ',' + @JobSubTypeID + ',') > 0)

and (@ClientTypeID is null or @ClientTypeID = '' OR CharIndex(',' + convert(varchar,comp.EntityTypeID ) +',' ,  ',' + @ClientTypeID + ',') > 0)

and (@ClientSubTypeID is null or @ClientSubTypeID = '' OR CharIndex(',' + convert(varchar,comp.entitysubtypeid ) +',' ,  ',' + @ClientSubTypeID + ',') > 0)

and (@Divisions is null or @Divisions = '' OR CharIndex(',' + convert(varchar,proj.DivID ) +',' ,  ',' + @Divisions + ',') > 0)

and (@Description is null or @Description = '' OR proj.ProjectNotes LIKE '%'+@Description+'%' OR proj.ClientPO LIKE '%'+@Description+'%' OR proj.ProjectName LIKE '%'+@Description+'%')

and (@FilterStatus is null or @FilterStatus = '' OR LOWER(st.Value) = LOWER(@FilterStatus))

and (@JobTechnicians is null or @JobTechnicians = '' OR proj.ProjectID IN (select DISTINCT JobID from @JobIDs))

and (@AssetID is null or @AssetID = '' OR CharIndex(',' + convert(varchar,proj.MasterAssetID ) +',' ,  ',' + @AssetID + ',') > 0)

and (@Vehicle is null or @Vehicle = '' OR CharIndex(',' + convert(varchar,proj.Vehicle ) +',' ,  ',' + @Vehicle + ',') > 0)

and (@SelectedIDs is null or @SelectedIDs = '' OR CharIndex(',' + convert(varchar,proj.ProjectID ) +',' ,  ',' + @SelectedIDs + ',') > 0)

and (@StartDate is null or @StartDate = '' OR CAST(proj.DateStart as Date) >= CAST(@StartDate as Date))

and (@EndDate is null or @EndDate = '' OR CAST(proj.DateEnd as Date) <= CAST(@EndDate as Date))

and (@DueStartDate is null or @DueStartDate = '' OR CAST(proj.CustomerDueDate as Date) >= CAST(@DueStartDate as Date))

and (@DueEndDate is null or @DueEndDate = '' OR CAST(proj.CustomerDueDate as Date) <= CAST(@DueEndDate as Date))

and (@CreatedStartDate is null or @CreatedStartDate = '' OR CAST(proj.DateAdded as Date) >= CAST(@CreatedStartDate as Date))

and (@CreatedEndDate is null or @CreatedEndDate = '' OR CAST(proj.DateAdded as Date) <= CAST(@CreatedEndDate as Date))

and (@Zones is null or @Zones = '' OR proj.EntityID IN (select DISTINCT EntityID from @EntityIDs))

and (@EntityName is Null OR @EntityName = '' OR comp.Company LIKE '%'+@EntityName+'%' OR proj.InvoiceEntityID LIKE '%'+@EntityName+'%')

and (@MachineDetails is null or @MachineDetails = '' OR proj.ProjectID IN (select DISTINCT JobID from @JobIDs))

and (@RNS is null or @RNS = '' OR proj.ProjectID IN (select DISTINCT JobID from @JobIDs))

AND(ISNULL(@search,'') = '' OR (CHARINDEX(@Search,comp.Company + ' ' + CAST(proj.ProjectID AS VARCHAR) + /*' ' + V.JobTechnicians +*/ ' ' + proj.ProjectNotes) > 0) )

AND (@QuoteDescription IS NULL OR Convert(varchar(50), cem.DocID) LIKE '%'+@QuoteDescription+'%' OR Convert(varchar(50), cem.Descr) LIKE '%'+@QuoteDescription+'%')

and (@ProjectName IS NULL OR Convert(varchar(50), p.ProjectID) LIKE '%'+@ProjectName+'%' OR p.ProjectNum LIKE '%'+@ProjectName+'%')
GO