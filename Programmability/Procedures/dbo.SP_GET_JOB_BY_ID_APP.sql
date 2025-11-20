SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_JOB_BY_ID_APP] 
@JobID as int,
@UserID as int
AS  

--Created by : 
--Created date : 
--Modified by : Hemendra Vanpariya
--Last modified : 2025/10/13
--Comments    : added SignOffJobTypeName field

DECLARE @DisplayAccountNumber varchar(10) = (select SettingValue from SystemSetting where SettingName = 'DISPLAY_ACCOUNT_NUMBER_WITH_COMPANY')
Declare @EnableJobTypeConfig varchar(50)    
set @EnableJobTypeConfig = (select SettingValue from SystemSetting where SettingName = 'LOAD_JOBS_BASED_ON_JOB_TYPES') 

DECLARE @RoleID as int
DECLARE @IsAdmin as bit
DECLARE @userLevelName as varchar(100)
set @RoleID = (select UserlevelID from Users where UserID = @UserID)
set @userLevelName = (select Userlevel from UserLevel where UserLevelID = @RoleID)
IF(@userLevelName = 'Administrator')
BEGIN
	set @IsAdmin = 1
END
ELSE
BEGIN
	set @IsAdmin = 0
END

DECLARE @PROJECT_DISPLAY varchar(500)    
DECLARE @SupplierAssignedStatusID int    
DECLARE @SupplierAcknowledgeStatusID int    
DECLARE @TechAssignedStatusID int    
DECLARE @SignedOffStatusID int  
set @PROJECT_DISPLAY = (select SettingValue from SystemSetting where SettingName = 'PROJECT_DISPLAY')  
set @SupplierAssignedStatusID = (select TOP 1 LinkID from ViewColumn where ListType = 'Job' AND ColumnName = 'SupplierAssigned')    
set @SupplierAcknowledgeStatusID = (select TOP 1 LinkID from ViewColumn where ListType = 'Job' AND ColumnName = 'SupplierAcknowledge')    
set @TechAssignedStatusID = (select TOP 1 LinkID from ViewColumn where ListType = 'Job' AND ColumnName = 'TechAssigned')    
set @SignedOffStatusID = (select TOP 1 LinkID from ViewColumn where ListType = 'Job' AND ColumnName = 'SignedOff')  

select  
p.ProjectID as ID,  
p.SupplierID,  
p.SupplierContactID,  
p.ProjectNum as JobNo,  
p.JobCode,  
e.Company as Company,  
hc.Company as HoldingCompany,  
e.Switchboard as MobileNo,  
e.Email,
e.accountnum as AccountNumber,
l.Value as EntityType,  
ll.Value as EntitySubType,  
ec.FirstName + ' ' + ec.Surname as Contact,  
p.ProjectName as JobName,  
p.ProjectNotes as JobDesc,  
CASE WHEN CAST(ISNULL(p.IsComplete,0) as bit) = CAST(1 as bit) THEN CAST(1 as bit) ELSE CAST(0 as bit) END as isComplete,  
p.ProjectTypeID as JobTypeID,  
p.ProjectSubTypeID as JobSubTypeID,  
JSTYPE.Value as [JobSubType],
p.CompletionNotes as JobCompletionNotes,  
p.DeveloperID,  
p.CEDocID,
STUFF((SELECT Distinct ',' + CAST(jt.StaffID AS nvarchar(max)) [text()]  
         FROM JobTechnician jt  
         WHERE ProjectID = p.ProjectID and jt.IsTechnician=1  
         FOR XML PATH(''), TYPE)  
        .value('.','NVARCHAR(MAX)'),1,1,'') as TechIDS, 
STUFF((SELECT Distinct ',' + CAST(pc.EntityContactID AS nvarchar(max)) [text()]  
         FROM ProjContacts pc  
         WHERE ProjectID = p.ProjectID  
         FOR XML PATH(''), TYPE)  
        .value('.','NVARCHAR(MAX)'),1,1,'') as EntityContactIDs,  
p.EntityID,  
p.ProjectStateID as StatusID,  
s.Value as JobStatus,  
p.DateStart,  
p.DateEnd,  
CAST(p.ManufacturingTime as varchar) as ManufacturingTime,  
CONVERT(varchar,p.DateManufactured,105) as ManufacturingDate,  
p.DateAdded as DateCreated,  
p.MasterAssetID,  
STUFF((SELECT Distinct ',' + CAST(jt.StaffID AS nvarchar(max)) [text()]        
         FROM JobTechnician jt        
         WHERE ProjectID = p.ProjectID and jt.IsEngineer=1    
         FOR XML PATH(''), TYPE)        
        .value('.','NVARCHAR(MAX)'),1,1,'') as EngineerList,
p.ClientPO as PONumber,  
p.Vehicle,  
p.CustomerDueDate,  
p.ReleaseDate,
p.DateManufactured,
p.SignOffJobTitle,  
p.SignOffContactNo,  
p.SignOffComments,  
p.SignOffDate,  
p.InvoiceEntityID,  
ie.Company as InvoiceEntity,  
p.DivID as DivisionID,  
p.CreatedFromProjectID,  
p.ProjPriority as PriorityID,  
(select TOP 1 ContainerID from ProjectContainers where ProjectID = p.ProjectID) as ProjectorContainerID,
p.QuoteForID,
p.ShippedWith as ShippedWithID,
SW.Company as ShippedWithName,
p.WarrentySupplierID,
WS.Company as WarrentySupplierName,
p.TechDroppedOff as TechnicianDroppedOffID,
ISNULL(TD.Firstname,'') + ' ' + ISNULL(TD.Surname,'') as TechnicianDroppedOffName,
p.TechReceived as TechnicianReceivedID,
ISNULL(TR.Firstname,'') + ' ' + ISNULL(TR.Surname,'') as TechnicianReceivedName, 
p.AdditionalDate1,
p.AdditionalDate2,
p.AdditionalDate3,
p.SalesRegionID,
SR.Value as [SalesRegion],
p.Additional1,
p.Additional2,
u.FirstName + ' ' + u.Surname as CreatedBy,
p.LeadID,
p.GpsLocation as GeoLocation,
jt.Value as JobType,
ISNULL(jt.Colour,'#000000') as JobTypeColor,
'#000000' as [JobSubTypeColor],  
 typ.Value as ClientType,    
 styp.Value as ClientSubType,  
 DIV.Value as [Division],  
  ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = P.ProjectStateID AND isListStatus = 1 AND ClassType = 'ProjectState' and ((@EnableJobTypeConfig = 'TRUE' AND CharIndex(',' + convert(varchar,LinkTo) +',' ,
 ',' + CAST(p.ProjectTypeID as varchar(50)) + ',') > 0) OR (@EnableJobTypeConfig = 'FALSE' AND LinkTo IS NULL)) ),    
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = P.ProjectStateID AND isListStatus = 1 AND ClassType = 'ProjectState' and ((@EnableJobTypeConfig = 'TRUE' AND CharIndex(',' + convert(varchar,LinkTo) +',' 
,  ',' + CAST(p.ProjectTypeID as varchar(50)) + ',') > 0) OR (@EnableJobTypeConfig = 'FALSE' AND LinkTo IS NULL)) ),'#000000')) as StatusColour, 
 JMAN.StaffID as [JobManagerID],    
 JMAN.Firstname + ' ' + JMAN.Surname as [JobManager],    
 JMAN.StaffPicture as [JobManagerPicture],   
  [Technicians] = JSON_VALUE(    
      REPLACE(    
       (Select _ = ISNULL(S.FirstName,'') + ISNULL(' ' + S.Surname,'') From JobTechnician JT 
	   Left Join Staff S ON JT.StaffID = S.StaffID 
	   Where JT.ProjectID = P.ProjectID and JT.IsTechnician=1 FOR JSON PATH)    
       ,'"},{"_":"',', '),'$[0]._'),    
 [TechnicianWithImages] = JSON_VALUE(    
        REPLACE(    
         (Select _ = CAST(ISNULL(s.Firstname, '') +' '+ ISNULL(s.Surname, '') +'~'+ ISNULL(s.StaffPicture,'') + '~' + CAST(JT.StaffID as varchar(10)) AS VARCHAR(max)) From JobTechnician JT 
		 Left Join Staff S ON JT.StaffID = S.StaffID 
		 Where JT.ProjectID = P.ProjectID and JT.IsTechnician=1 FOR JSON PATH)    
         ,'"},{"_":"',', '),'$[0]._'),   
 [Engineers] = JSON_VALUE(    
      REPLACE(    
       (Select _ = ISNULL(S.FirstName,'') + ISNULL(' ' + S.Surname,'') From JobTechnician JT 
	   Left Join Staff S ON JT.StaffID = S.StaffID 
	   Where JT.ProjectID = P.ProjectID and JT.IsEngineer=1 FOR JSON PATH)    
       ,'"},{"_":"',', '),'$[0]._'),    
 [EngineerWithImages] = JSON_VALUE(    
        REPLACE(    
         (Select _ = CAST(ISNULL(s.Firstname, '') +' '+ ISNULL(s.Surname, '') +'~'+ ISNULL(s.StaffPicture,'') + '~' + CAST(JT.StaffID as varchar(10)) AS VARCHAR(max)) From JobTechnician JT 
		 Left Join Staff S ON JT.StaffID = S.StaffID 
		 Where JT.ProjectID = P.ProjectID and JT.IsEngineer=1 FOR JSON PATH)    
         ,'"},{"_":"',', '),'$[0]._'),  
 JSL.[Date] as [DateChange],   
 SUPPL.Company as [Supplier],  
 SUPPLCONT.FirstName + ' ' + SUPPLCONT.Surname as SupplierContactName,
 ISNULL(ISNULL(ASS.SerialNo,'') + ' - ' + ISNULL(AST.StockDescription,''),'') as [AssetName],  
  [MachineSerialNumbers] = JSON_VALUE(    
        REPLACE(    
         (Select _ = MD.Serialno From JobMachine JM Left Join MachineDetails MD ON JM.MachineID = MD.MachineConfigID Where JM.JOBID = P.ProjectID FOR JSON PATH)    
         ,'"},{"_":"',', '),'$[0]._'),  
		  MachineMakeAndModel = JSON_VALUE(    
        REPLACE(    
         (Select _ = ISNULL(L.Value,'') + ISNULL(' - ' + MM.Value,'') From JobMachine JM Left Join MachineDetails MD ON JM.MachineID = MD.MachineConfigID Left Join Lookup L ON MD.MachineMakeID = L.LookupID Left Join Lookup MM ON MD.ModelTypeID = MM.LookupID Where JM.JOBID = P.ProjectID FOR JSON PATH)    
         ,'"},{"_":"',', '),'$[0]._'),    
 MachineNumberAndDescription = JSON_VALUE(    
         REPLACE(    
          (Select _ = ISNULL(MD.MachineNumber,'') + ISNULL(' - ' + MD.MachineDescription,'') From JobMachine JM Left Join MachineDetails MD ON JM.MachineID = MD.MachineConfigID Where JM.JOBID = P.ProjectID FOR JSON PATH)    
          ,'"},{"_":"',', '),'$[0]._'), 
 A.SerialNo + ISNULL(' - ' + LM.Value,'') + ISNULL(' - ' + FD.VehicleModel,'') as [VehicleName], 
 INVENT.Company as [InvoiceEntity],    
 P.ClientPO as [ClientPO], 
 qf.Value as QuoteForName,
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
 (CASE WHEN LOWER(@PROJECT_DISPLAY) = 'project_name' THEN ISNULL(PROJ.ProjectName,'')    
  WHEN LOWER(@PROJECT_DISPLAY) = 'project_code' THEN ISNULL(PROJ.ProjectNum,'')    
  WHEN LOWER(@PROJECT_DISPLAY) = 'project_code_project_name' THEN ISNULL(PROJ.ProjectNum,'') + ' - ' + (CASE WHEN PROJ.ProjectName IS NULL THEN '' ELSE PROJ.ProjectName END)    
  WHEN LOWER(@PROJECT_DISPLAY) = 'project_id_project_name' THEN CONVERT(varchar(50),PROJ.ProjectID) + ' - ' + (CASE WHEN PROJ.ProjectName IS NULL THEN '' ELSE PROJ.ProjectName END)    
  ELSE '' END) as [ProjectName],   
   PRIO.Value as [PriorityName],  
    CRBS.StaffPicture as [CreatedByPicture],    
 PRIO.Colour as [PriorityColor],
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
	JSL.[Date] as StatusDate,
	 (select SUM(ced1.PriceEx * ced1.Qty* ((100 - (ced1.DiscPerc)) / 100)) from COST_ESTIMATE_DETAIL ced1 where ced1.DocID = P.CEDocID) as TotalExcl,    
 (select SUM(ced2.CostPriceEx * ced2.Qty) from COST_ESTIMATE_DETAIL ced2 where ced2.DocID = P.CEDocID) as TotalCost, 
 Additional3IDs = JSON_VALUE(    
         REPLACE(    
          (Select _ = ISNULL(ad.Value,'') From SubLinkLookup ad Where ad.Class = 'JobAdditional3' AND ad.LinkedTo = P.ProjectID FOR JSON PATH)    
          ,'"},{"_":"',', '),'$[0]._'),
Additional3Values = JSON_VALUE(    
         REPLACE(    
          (Select _ = ISNULL(L.Value,'') From SubLinkLookup ad Left Join Lookup L ON ad.Value = L.LookupID Where ad.Class = 'JobAdditional3' AND ad.LinkedTo = P.ProjectID FOR JSON PATH)    
          ,'"},{"_":"',', '),'$[0]._'),
		  (select top 1 ISNULL(Address1,'')+' '+ISNULL(Address2,'')+' '+ISNULL(Address3,'')+' '+ISNULL(City,'')    
  +' '+ISNULL(Region,'')+' ' +ISNULL(Code,'')+' '+ISNULL(Country,'')+' '+ISNULL(Address4,'')    
  from JobAddress ja    
  where ja.ProjectID=P.ProjectID AND    
  AddressType ='Delivery') as [DeliveryAddress],   
   (select top 1 JobAddressID    
  from JobAddress ja    
  where ja.ProjectID=P.ProjectID AND    
  AddressType ='Delivery') as [DeliveryAddressID],
  p.SignOffJobTypeName as ContactNameSurname
from Projects p   
left join Entity e 
on p.EntityID = e.EntityID  
left join Entity hc 
on e.AlternateCompanyID = hc.EntityID  
left join Lookup l 
on e.EntityTypeID = l.LookupID  
left join LinkLookup ll 
on e.entitysubtypeid = ll.LinkLookupID  
left join EntityContact ec 
on p.EntityContactID = ec.EntityContactID  
left join Lookup s 
on p.ProjectStateID = s.LookupID  
left join Lookup jt 
on p.ProjectTypeID = jt.LookupID  
Left Join LinkLookup JSTYPE 
ON P.ProjectSubTypeID = JSTYPE.LinkLookupID  
left join Entity ie 
on p.InvoiceEntityID = ie.EntityID  
left join Users u 
on p.CreatedBy = u.UserID
LEFT JOIN dbo.Lookup AS typ 
ON E.EntityTypeID = typ.LookupID    
LEFT JOIN dbo.LinkLookup AS styp 
ON E.EntitySubTypeID = styp.LinkLookupID  
Left Join Lookup DIV 
ON P.DivID = DIV.LookupID 
Left Join Lookup qf 
ON P.QuoteForID = qf.LookupID 
Left Join Staff JMAN 
ON P.ProjectManagerID = JMAN.StaffID   
Left Join Staff TD 
ON P.TechDroppedOff = TD.StaffID   
Left Join Staff TR 
ON P.TechReceived = TR.StaffID   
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
Left Join FleetDetails FD    
ON P.Vehicle = FD.fleetID    
Left Join AccASSET A    
ON FD.AssetID = A.AssetID    
Left Join Lookup LM    
ON FD.VehicleMakeID = LM.LookupID 
Left Join Entity INVENT    
ON P.InvoiceEntityID = INVENT.EntityID   
Left Join Projects PROJ    
ON P.CreatedFromProjectID = PROJ.ProjectID   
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
Left Join Lookup PRIO    
ON P.ProjPriority = PRIO.LookupID   
Left Join Lookup SR
ON P.SalesRegionID = SR.LookupID
Left Join Entity SW    
ON P.ShippedWith = SW.EntityID
Left Join Entity WS    
ON P.WarrentySupplierID = WS.EntityID
where p.ProjectID = @JobID
GO