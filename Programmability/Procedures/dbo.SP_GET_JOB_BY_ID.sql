SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_JOB_BY_ID]        
@JobID as int        
AS        
/***************************************************************************
Created by        :    
Created date      :    
Last modified by  :     Bhavesh Dabhi
Last modified     :     2024/10/01
Comments		  :		Resolved the datediff calculation issue in Job Duration.
***************************************************************************/   
DECLARE @DisplayAccountNumber varchar(10) = (select SettingValue from SystemSetting where SettingName = 'DISPLAY_ACCOUNT_NUMBER_WITH_COMPANY')      
    
Declare @StartStatusID int= CONVERT(INT,isnull((select top 1 SettingValue from SystemSetting where SettingName = 'TECHNICIAN_JOBSTART_STATUS'),'-1')) 
Declare @StopStatusID int = CONVERT(INT,isnull((select top 1 SettingValue from SystemSetting where SettingName = 'TECHNICIAN_JOBSTOP_STATUS'),'-1')) 
select 
 top 1 JobID,
MIN(CASE WHEN jl.StatusID = @StartStatusID THEN Date END) AS JobStartDate,
MAX(CASE WHEN jl.StatusID = @StopStatusID THEN Date END) AS JobStopDate,
CAST(DATEDIFF(HOUR, MIN(CASE WHEN jl.StatusID = @StartStatusID THEN Date END), MAX(CASE WHEN jl.StatusID = @StopStatusID THEN Date END)) / 3600 AS VARCHAR(10)) + ' hrs ' +
    CAST(DATEDIFF(MINUTE, MIN(CASE WHEN jl.StatusID = @StartStatusID THEN Date END), MAX(CASE WHEN jl.StatusID = @StopStatusID THEN Date END)) % 60 AS VARCHAR(10)) + ' min' AS JobDuration,
CAST(DATEDIFF(HOUR, jb.DateAdded, MIN(CASE WHEN jl.StatusID = @StartStatusID THEN Date END)) / 3600 AS VARCHAR(10)) + ' hrs ' +
    CAST(DATEDIFF(MINUTE, jb.DateAdded, MIN(CASE WHEN jl.StatusID = @StartStatusID THEN Date END)) % 60 AS VARCHAR(10)) + ' min' AS JobResponse
into #JobDates
from JobStatus_Log jl
join Projects jb on jl.JobID=jb.ProjectID
where (jl.StatusID=@StartStatusID or jl.StatusID=@StopStatusID) and jb.isJob=1 and jb.ProjectID=@JobID
group by jl.JobID,jb.DateAdded

select        
p.ProjectID as ID,        
p.SupplierID,   
sup.Company as Supplier,
supec.FirstName + ' ' + supec.Surname as SupplierContact,
p.SupplierContactID,        
p.ProjectNum as JobNo,        
p.JobCode,        
e.Company + (CASE WHEN @DisplayAccountNumber = 'TRUE' THEN case when e.accountnum is null then '' else ' - ' + COALESCE( e.accountnum, '') end ELSE '' END) as Company,        
hc.Company as HoldingCompany,        
e.Switchboard as CompanyMobileNo,        
l.Value as EntityType,        
ll.Value as EntitySubType,        
ec.FirstName + ' ' + ec.Surname as Contact,        
p.ProjectName as JobName,        
p.ProjectNotes as JobDesc,        
CASE WHEN CAST(ISNULL(p.IsComplete,0) as bit) = CAST(1 as bit) THEN 1 ELSE 0 END as isComplete,        
p.ProjectTypeID as JobTypeID, 
p.ProjectSubTypeID as JobSubTypeID, 
CASE WHEN p.ProjectManagerID = 0 THEN NULL ELSE p.ProjectManagerID END as Manager,    
man.Firstname + ' ' + man.Surname as JobManager,
p.CompletionNotes as CompletionDesc,        
p.DeveloperID,        
p.CEDocID,      
STUFF((SELECT Distinct ',' + CAST(jt.StaffID AS nvarchar(max)) [text()]        
         FROM JobTechnician jt        
         WHERE ProjectID = p.ProjectID AND IsTechnician=1      
         FOR XML PATH(''), TYPE)        
        .value('.','NVARCHAR(MAX)'),1,1,'') as technicianList,       
  STUFF((SELECT Distinct ',' + CAST(jt.StaffID AS nvarchar(max)) [text()]        
         FROM JobTechnician jt        
         WHERE ProjectID = p.ProjectID AND IsTechnician=1           
         FOR XML PATH(''), TYPE)        
        .value('.','NVARCHAR(MAX)'),1,1,'') as AllTechnicians,      
STUFF((SELECT Distinct ',' + CAST(pc.EntityContactID AS nvarchar(max)) [text()]        
         FROM ProjContacts pc        
         WHERE ProjectID = p.ProjectID        
         FOR XML PATH(''), TYPE)        
        .value('.','NVARCHAR(MAX)'),1,1,'') as companycontactList,        
p.EntityID,        
p.ProjectStateID as StatusID,        
p.ProjectStateID as DropdownStatusID,        
s.Value as JobStatus,        
p.DateStart,        
p.DateEnd,        
CAST(p.ManufacturingTime as varchar) as ManufacturingTime,        
CONVERT(varchar,p.DateManufactured,105) as ManufacturingDate,        
p.DateAdded,        
p.MasterAssetID,        
STUFF((SELECT Distinct ',' + CAST(jt.StaffID AS nvarchar(max)) [text()]        
         FROM JobTechnician jt        
         WHERE ProjectID = p.ProjectID and IsEngineer=1    
         FOR XML PATH(''), TYPE)        
        .value('.','NVARCHAR(MAX)'),1,1,'') as EngineerList,
en.FirstName + ' ' + en.Surname as Engineer,
p.ClientPO as PONumber,        
p.Vehicle,   
v.VehicleRegNo + ISNULL(' - ' + v.VehicleMake,'') + ISNULL(' - ' + v.VehicleModel,'') as VehicleName,
p.CustomerDueDate as CustomerDDate,        
p.ReleaseDate as RDate,      
p.DateManufactured as MDate,      
p.SignOffJobTitle,        
p.SignOffContactNo,        
p.SignOffComments,        
p.SignOffDate,        
p.InvoiceEntityID,        
ie.Company as InvoiceEntity,    
ie.accountnum as InvoiceEntityAccountNum,
p.DivID,        
p.CreatedFromProjectID,        
p.ProjPriority as PriorityID,        
(select TOP 1 ContainerID from ProjectContainers where ProjectID = p.ProjectID) as ProjectorContainerID,      
p.QuoteForID,      
p.ShippedWith as ShippedWithID,   
sw.Company as ShippedWithName,
p.WarrentySupplierID,    
ws.Company as WarrentySupplierName,
p.TechDroppedOff as TechnicianDroppedOffID,  
tdo.Firstname + ' ' + tdo.Surname as TechnicianDroppedOff,
p.TechReceived as TechnicianReceivedID,      
tr.Firstname + ' ' + tr.Surname as TechnicianReceived,
p.AdditionalDate1,      
p.AdditionalDate2,      
p.AdditionalDate3,      
p.SalesRegionID,      
p.Additional1,      
p.Additional2,      
STUFF((SELECT Distinct ',' + pc.Value [text()]        
         FROM SubLinkLookup pc        
         WHERE pc.Class = 'JobAdditional3' AND pc.LinkedTo = p.ProjectID        
         FOR XML PATH(''), TYPE)        
        .value('.','NVARCHAR(MAX)'),1,1,'') as AllAdditional3,      
u.FirstName + ' ' + u.Surname as CreatedBy,      
p.LeadID,
IIF(jd.JobStartDate IS NULL,'',FORMAT(jd.JobStartDate, 'dd/MM/yyyy hh:mm tt')) AS JobStartDate,
IIF(jd.JobStopDate IS NULL,'',FORMAT(jd.JobStopDate, 'dd/MM/yyyy hh:mm tt')) AS JobStopDate,
jd.JobDuration,
jd.JobResponse,
ISNULL(ast.SerialNo + ' - ','') + stk.StockDescription as AssetName,
e.PriceListID as PriceCategoryID,
p.TicketID
from Projects p         
left join Entity e on p.EntityID = e.EntityID        
left join Entity hc on e.AlternateCompanyID = hc.EntityID        
left join Lookup l on e.EntityTypeID = l.LookupID        
left join LinkLookup ll on e.entitysubtypeid = ll.LinkLookupID        
left join EntityContact ec on p.EntityContactID = ec.EntityContactID        
left join Lookup s on p.ProjectStateID = s.LookupID
left join Entity ie on p.InvoiceEntityID = ie.EntityID  
left join Entity sup on p.SupplierID = sup.EntityID  
left join EntityContact supec on p.SupplierContactID = supec.EntityContactID 
left join Users u on p.CreatedBy = u.UserID      
left join Users en on p.EngineerID = en.UserID 
left join Staff man on p.ProjectManagerID = man.StaffID 
left join Entity sw on p.ShippedWith = sw.EntityID  
left join Entity ws on p.WarrentySupplierID = ws.EntityID  
left join Staff tdo on p.TechDroppedOff = tdo.StaffID  
left join Staff tr on p.TechReceived = tr.StaffID
left join #JobDates jd on p.ProjectID=jd.JobID
left join V_VEHICLE_LIST v on p.Vehicle = v.ID  
left join AccAsset ast on p.MasterAssetID = ast.AssetID
left join AccStock stk on ast.StockID = stk.StockID
left join Projects cfp on p.CreatedFromProjectID = cfp.ProjectID
where p.ProjectID = @JobID
GO