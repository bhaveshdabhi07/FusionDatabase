SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_JOB_APP]
AS

----------------------------------------------------------------------------------------------
--Created by         :      UNKOWN
--Created date       :      UNKOWN
--Last modified by   :      Freddy Schlechter
--Last modified      :      2019/11/25 08:00
--Comments      :      SPEED IMPROVEMNETS, if you have ANY chnages for this view contact me first.
----------------------------------------------------------------------------------------------
Select
P.ProjectID AS [JobID],
ISNULL(P.JobCode,'') AS [JobCode],
ISNULL(P.ProjectName,'') AS [ProjectName],
ISNULL(P.ProjectNum,'') AS [JobNo],
ISNULL(P.ProjectStateID,'') AS JobStatusID,
ISNULL(LJS.Value,'') AS [JobStatus],
ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'')  AS [JobTechnicians],
0 AS [TechnicianIDS],
ISNULL(S.StaffPicture,'') as StaffPicture,
ISNULL(P.EntityId,'') AS [EntityID],
ISNULL(E.Company,'') AS [Company],
ISNULL(EC.Email,'') as [Email],
ISNULL(P.ProjectManagerID,'') AS [JobManagerID],--[ProjectManagerID],
ISNULL(U.FirstName + ' ' + U.Surname,'') AS [JobManager],
ISNULL(P.ProjectTypeID,'') AS [JobTypeID],
ISNULL(LJT.Value,'') AS [JobType],
ISNULL(P.ProjectSubTypeID,'') AS [JobSubTypeID],
ISNULL(LL.Value,'') AS [JobSubType],
ISNULL(P.ProjectNotes,'') as [Description],
ISNULL(P.CustomerDueDate,'') AS [DueDate],
ISNULL(EC.FirstName + EC.Surname,'') AS [EntityContacts],
ISNULL(P.DateAdded,'') AS [DateCreated],
ISNULL(P.CompletionNotes,'') AS [CompletionNotes],
ISNULL(P.DateStart,'') AS [DateStart],
ISNULL(P.DateEnd,'') AS [DateEnd],
ISNULL(P.MasterAssetID,'') AS [MasterAssetID],
ISNULL(AC.SerialNo + '-' + AST.StockDescription,'') AS [AssetName],
ISNULL(EA.Address1,'') + ISNULL(EA.Address2,'') + ISNULL(EA.Address3,'') + ISNULL(EA.City,'') + ISNULL(EA.Region,'') + ISNULL(EA.Country,'') AS [Address],
ISNULL(JA.Address1,'') + ' '+ ISNULL(JA.Address2,'') + ' '+ ISNULL(JA.Address3,'') + ' '+ ISNULL(JA.City,'') + ' '+ ISNULL(JA.Region,'') + ' '+ ISNULL(JA.Country,'') + ' ' + ISNULL(JA.City,'') AS [JobAddress],
ISNULL(EZ.ZoneName,'') AS [Zone],
ISNULL(P.SupplierID,0) AS [SupplierID],
ISNULL(SUP.Company,'') AS [Supplier],
STUFF((SELECT ', ' + CAST(ISNULL(md.Serialno,'') AS VARCHAR(max)) [text()]
         FROM JobMachine jm
join MachineDetails md
ON jm.MachineID = md.MachineConfigID
         WHERE jm.JOBID = P.ProjectID AND JM.EntityID = P.EntityID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as MachineSerialNumbers,
ISNULL(P.ClientPO,'') AS [ClientPO],
ISNULL(P.DivID,'') AS [DivID],
--CASE WHEN ECD.Monday = 1 THEN 'Mon'
-- WHEN ECD.Tuesday = 1 THEN 'Tue'
-- WHEN ECD.Wednesday = 1 THEN 'Wed'
-- WHEN ECD.Thursday = 1 THEN 'Thu'
-- WHEN ECD.Friday = 1 THEN 'Fri'
-- WHEN ECD.Saturday = 1 THEN 'Sat'
-- WHEN ECD.Sunday = 1 THEN 'Sun' END AS [ClientAvailableDays],--((select top 1
-- STUFF(
-- ISNULL(',' + (case when Monday=1 then 'Mon' else null end), '') +
--   ISNULL(',' + (case when Tuesday=1 then 'Tue' else null end), '') +
--   ISNULL(',' + (case when Wednesday=1 then 'Wed' else null end), '') +
-- ISNULL(',' + (case when Thursday=1 then'Thu' else null end ), '') +
-- ISNULL(',' + (case when Friday=1 then'Fri'else null end), '') +
-- ISNULL(',' + (case when Saturday=1 then 'Sat' else null end), '') +
-- ISNULL(',' + (case when Sunday=1 then'Sun' else null end ), ''),1,1,'') as [CommentDetails]
-- from EntityContactDays erd where EntityContactID = (select top 1 EntityContactID from EntityContact where EntityID = P.EntityID))+
-- (select top 1 (case when (AvailableTimeFrom is not null or AvailableTimeTo is not null)
-- then ' ('+CONVERT(varchar(15),AvailableTimeFrom,100)+'-'+CONVERT(varchar(15),AvailableTimeTo,100)+')' else '' end)
-- from EntityContact where EntityID = P.EntityID)) as ClientAvailableDays,
'' AS ClientAvailableDays,
ISNULL(v.VehicleRegNo,'') + ISNULL(' - ' + v.VehicleMake,'') + ISNULL(' - ' + v.VehicleModel,'') as VehicleName,
ISNULL(P.Vehicle,'') AS [Vehicle],
ISNULL(P.InvoiceEntityID,'') AS [InvoiceEntityID],
ISNULL(IE.Company,'') AS [InvoiceEntity]
From Projects P
Left Join Lookup LJS
ON P.ProjectStateID = LJS.LookupID AND Class = 'ProjectState'
Left Join (Select Min(StaffID) AS StaffID,ProjectID, COUNT(StaffID) AS Count From JobTechnician Group By ProjectID) JS
ON P.ProjectID = JS.ProjectID
Left Join Staff S
On JS.StaffID = S.StaffID
Left Join Entity E
ON E.EntityID = P.EntityID AND ISNULL(E.IsSupplier,0) = 0
Left Join (Select Min(EntityContactID) AS EntityContactID, ProjectID From ProjContacts Group By ProjectID) PC
ON P.ProjectID = PC.ProjectID
Left Join EntityContact EC
ON PC.EntityContactID = EC.EntityContactID
Left Join Users U
ON P.ProjectManagerID = U.UserID
Left Join Lookup LJT
ON P.ProjectTypeID = LJT.LookupID AND LJT.Class = 'JobType'
Left Join LinkLookup LL
ON P.ProjectSubTypeID = LL.LinkLookupID AND LL.Class = 'JobSubType'
Left Join AccASSET AC
ON P.MasterAssetID = AC.AssetID
Left Join AccStock AST
ON AC.StockID = AST.StockID
Left Join (Select EntityID, MIN(AddressType) AS AddressType, MIN(Address1) AS Address1, MIN(Address2) AS Address2, MIN(Address3) AS Address3, MIN(City) AS City, MIN(Region) AS Region, MIN(Country) AS Country, MIN(Code) AS Code, MIN(ZoneID) AS ZoneID From EntityAddress Group By EntityID) EA
ON E.EntityID = EA.EntityID
Left Join (Select ProjectID, MIN(AddressType) AS AddressType, MIN(Address1) AS Address1, MIN(Address2) AS Address2, MIN(Address3) AS Address3, MIN(City) AS City, MIN(Region) AS Region, MIN(Country) AS Country, MIN(Code) AS Code From JobAddress Where ISNULL(isJobtLocation,0) = 1 Group By ProjectID) JA
ON P.ProjectID = JA.ProjectID
Left Join EntityAddressZone EZ
ON EA.ZoneID = EZ.EntityAddressZoneID
Left Join Entity SUP
ON P.SupplierID = SUP.EntityID AND SUP.IsSupplier = 1
Left Join V_VEHICLE_LIST V
ON P.Vehicle = V.ID
Left Join Entity IE
ON P.InvoiceEntityID = IE.EntityID AND ISNULL(IE.IsSupplier,0)=0
Left Join EntityContactDays ECD
ON EC.EntityContactID = ECD.EntityContactID
Where P.isJob = 1
--Group By P.ProjectID,P.JobCode,P.ProjectName,P.ProjectNum,P.ProjectStateID,LJS.Value,P.EntityID,JS.StaffID,E.Company,P.ProjectManagerID,
--U.FirstName,U.Surname,P.ProjectTypeID,LJT.Value,LL.Value,P.ProjectSubTypeID,P.ProjectNotes,P.CustomerDueDate,P.DateAdded,P.CompletionNotes,
--P.DateStart,P.DateEnd,P.MasterAssetID,AC.AssetID,AC.SerialNo,AST.StockDescription,EZ.ZoneName,P.SupplierID,SUP.Company,P.ClientPO,P.DivID,
--P.Vehicle,P.InvoiceEntityID,IE.Company,ECD.Monday,ECD.Tuesday,ECD.Wednesday,ECD.Thursday,ECD.Friday,ECD.Saturday,ECD.Sunday
GO