SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE   VIEW [dbo].[V_JOB_LIST]
AS
select 
--Distinct
ISNULL(convert(int, proj.ProjectID),-999) as JobID,
proj.JobCode,
proj.ProjectName,
proj.ProjectNum as JobNo,
proj.ProjectStateID as JobStatusID,
st.Value as JobStatus,
tech.JobTechnicians,
techImg.JobTechniciansWithImages,
techIds.TechnicianIDS,
proj.EntityID,
comp.Company,
comp.accountnum as CompanyAccountNo,
comp.Email,
comp.Switchboard as MobileNo,
proj.ProjectManagerID as JobManagerID,
stf.Firstname+' '+stf.Surname as JobManager,
proj.ProjectTypeID as JobTypeID,
jt.Value as JobType,
isnull(jt.Colour,'#000000') as JobTypeColor,
proj.ProjectSubTypeID as JobSubTypeID,
ll.Value as JobSubType,
proj.ProjectNotes as Description,
proj.CustomerDueDate as DueDate,
contacts.EntityContacts,
proj.DateAdded as DateCreated,
proj.CompletionNotes,
proj.DateStart,
proj.DateEnd,
proj.MasterAssetID,
asset.AssetName,
addr.[Address],
jobAddr.JobAddress,
zone.ZoneName as Zone,
CONVERT(int,proj.SupplierID) as SupplierID,
supplier.Company as Supplier,
machines1.MachineSerialNumbers,
machines2.MachineMakeAndModel,
machines3.MachineNumberAndDescription,
proj.ClientPO,
proj.DivID,
avail.ClientAvailableDays,
v.VehicleRegNo + ISNULL(' - ' + v.VehicleMake,'') + ISNULL(' - ' + v.VehicleModel,'') as VehicleName,
proj.Vehicle,
proj.InvoiceEntityID,
IE.Company as InvoiceEntity,
IE.accountnum as InvoiceEntityAccountNo,
cb.FirstName +' '+cb.Surname as CreatedBy,
engIds.EngineerIDS,
engNames.JobEngineers,
proj.CreatedFromProjectID,
hc.Company as HoldingCompany,
proj.ProjPriority,
pp.Value as PriorityName,
proj.LeadID,
proj.AdditionalDate1,
proj.AdditionalDate2,
proj.AdditionalDate3,
proj.SalesRegionID,
sr.Value as SalesRegion
from Projects proj
left join Staff stf on proj.ProjectManagerID = stf.StaffID
left join Users cb on proj.CreatedBy = cb.UserID
left join lookup st on proj.ProjectStateID = st.LookupID
left join Entity comp on proj.EntityID = comp.EntityID
left join Entity IE on proj.InvoiceEntityID = IE.EntityID
left join Entity hc on comp.AlternateCompanyID = hc.EntityID
left join lookup jt on proj.ProjectTypeID = jt.LookupID
left join LinkLookup ll on proj.ProjectSubTypeID = ll.LinkLookupID
left join (select * from Entity sup where IsSupplier=1) supplier on proj.SupplierID = supplier.EntityID
left join V_VEHICLE_LIST v on proj.Vehicle = v.ID
left join lookup pp on proj.ProjPriority = pp.LookupID
left join lookup sr on proj.SalesRegionID = sr.LookupID
Left join (select tm.ID,tm.TemplateRecordID from RecordTemplate tm JOIN UserModule um on tm.UserModuleID = um.UserModuleId AND um.ModuleName = 'JOBS') temp on proj.ProjectID = temp.TemplateRecordID
OUTER APPLY (
    SELECT
        STUFF((
            SELECT DISTINCT ', ' + s.Firstname + ' ' + s.Surname
            FROM JobTechnician jt
            JOIN Staff s ON jt.StaffID = s.StaffID
            WHERE jt.ProjectID = proj.ProjectID
              AND jt.IsTechnician = 1
            FOR XML PATH(''), TYPE
        ).value('.','nvarchar(max)'),1,2,'') AS JobTechnicians
) tech
OUTER APPLY (
    SELECT
        STUFF((
            SELECT DISTINCT ', ' +
                   s.Firstname + ' ' + s.Surname +
                   '~' + ISNULL(s.StaffPicture,'')
            FROM JobTechnician jt
            JOIN Staff s ON jt.StaffID = s.StaffID
            WHERE jt.ProjectID = proj.ProjectID
              AND jt.IsTechnician = 1
            FOR XML PATH(''), TYPE
        ).value('.','nvarchar(max)'),1,2,'') AS JobTechniciansWithImages
) techImg
OUTER APPLY (
    SELECT
        STUFF((
            SELECT DISTINCT ',' + CAST(jt.StaffID AS nvarchar(max))
            FROM JobTechnician jt
            WHERE jt.ProjectID = proj.ProjectID
              AND jt.IsTechnician = 1
            FOR XML PATH(''), TYPE
        ).value('.','nvarchar(max)'),1,1,'') AS TechnicianIDS
) techIds
OUTER APPLY (
    SELECT
        STUFF((
            SELECT ', ' + ISNULL(ec.Firstname,'') + ' ' + ISNULL(ec.Surname,'')
            FROM ProjContacts pc
            JOIN EntityContact ec ON pc.EntityContactID = ec.EntityContactID
            WHERE pc.ProjectID = proj.ProjectID
            FOR XML PATH(''), TYPE
        ).value('.','nvarchar(max)'),1,2,'') AS EntityContacts
) contacts
OUTER APPLY (
    SELECT
        STUFF((
            SELECT ', ' + ISNULL(md.SerialNo,'')
            FROM JobMachine jm
            JOIN MachineDetails md ON jm.MachineID = md.MachineConfigID
            WHERE jm.JobID = proj.ProjectID
              AND jm.EntityID = proj.EntityID
            FOR XML PATH(''), TYPE
        ).value('.','nvarchar(max)'),1,2,'') AS MachineSerialNumbers
) machines1
OUTER APPLY (
    SELECT
        STUFF((
            SELECT ', ' + ISNULL(l.Value,'')
            FROM JobMachine jm
            JOIN MachineDetails md ON jm.MachineID = md.MachineConfigID
            LEFT JOIN Lookup l ON md.MachineMakeID = l.LookupID
            WHERE jm.JobID = proj.ProjectID
              AND jm.EntityID = proj.EntityID
            FOR XML PATH(''), TYPE
        ).value('.','nvarchar(max)'),1,2,'') AS MachineMakeAndModel
) machines2
OUTER APPLY (
    SELECT
        STUFF((
            SELECT ', ' + ISNULL(md.MachineNumber + ' - ' + md.MachineDescription,'')
            FROM JobMachine jm
            JOIN MachineDetails md ON jm.MachineID = md.MachineConfigID
            WHERE jm.JobID = proj.ProjectID
              AND jm.EntityID = proj.EntityID
            FOR XML PATH(''), TYPE
        ).value('.','nvarchar(max)'),1,2,'') AS MachineNumberAndDescription
) machines3
OUTER APPLY (
    SELECT
        STUFF((
            SELECT DISTINCT ',' + CAST(jt.StaffID AS nvarchar(max))
            FROM JobTechnician jt
            WHERE jt.ProjectID = proj.ProjectID
              AND jt.IsEngineer = 1
            FOR XML PATH(''), TYPE
        ).value('.','nvarchar(max)'),1,1,'') AS EngineerIDS
) engIds
OUTER APPLY (
    SELECT
        STUFF((
            SELECT DISTINCT ', ' + s.Firstname + ' ' + s.Surname
            FROM JobTechnician jt
            JOIN Staff s ON jt.StaffID = s.StaffID
            WHERE jt.ProjectID = proj.ProjectID
              AND jt.IsEngineer = 1
            FOR XML PATH(''), TYPE
        ).value('.','nvarchar(max)'),1,2,'') AS JobEngineers
) engNames
OUTER APPLY (
    SELECT
        (CASE WHEN a.SerialNo IS NULL THEN '' ELSE a.SerialNo + ' - ' END)
        + aas.StockDescription AS AssetName
    FROM AccASSET a
    JOIN AccStock aas ON a.StockID = aas.StockID
    WHERE a.AssetID = proj.MasterAssetID
) asset
OUTER APPLY (
    SELECT TOP 1
        ISNULL(Address1,'') + ' ' +
        ISNULL(Address2,'') + ' ' +
        ISNULL(Address3,'') + ' ' +
        ISNULL(City,'') + ' ' +
        ISNULL(Region,'') + ' ' +
        ISNULL(Code,'') + ' ' +
        ISNULL(Country,'') AS Address
    FROM EntityAddress
    WHERE EntityID = proj.EntityID
    ORDER BY
        CASE
            WHEN IsDefault = 1 THEN 1
            WHEN AddressType = 'Physical' THEN 2
            ELSE 3
        END
) addr
OUTER APPLY (
    SELECT TOP 1
        ISNULL(Address1,'') + ' ' +
        ISNULL(Address2,'') + ' ' +
        ISNULL(Address3,'') + ' ' +
        ISNULL(City,'') + ' ' +
        ISNULL(Region,'') + ' ' +
        ISNULL(Code,'') + ' ' +
        ISNULL(Country,'') AS JobAddress
    FROM JobAddress
    WHERE ProjectID = proj.ProjectID
) jobAddr
OUTER APPLY (
    SELECT TOP 1
        eaz.ZoneName
    FROM EntityAddress ea
    LEFT JOIN EntityAddressZone eaz
           ON ea.ZoneID = eaz.EntityAddressZoneID
    WHERE ea.EntityID = proj.EntityID
    ORDER BY
        CASE
            WHEN ea.IsDefault = 1 THEN 1
            WHEN ea.AddressType = 'Physical' THEN 2
            ELSE 3
        END
) zone
OUTER APPLY (
    SELECT
        STUFF(
            ISNULL(',' + CASE WHEN Monday = 1 THEN 'Mon' END,'') +
            ISNULL(',' + CASE WHEN Tuesday = 1 THEN 'Tue' END,'') +
            ISNULL(',' + CASE WHEN Wednesday = 1 THEN 'Wed' END,'') +
            ISNULL(',' + CASE WHEN Thursday = 1 THEN 'Thu' END,'') +
            ISNULL(',' + CASE WHEN Friday = 1 THEN 'Fri' END,'') +
            ISNULL(',' + CASE WHEN Saturday = 1 THEN 'Sat' END,'') +
            ISNULL(',' + CASE WHEN Sunday = 1 THEN 'Sun' END,'')
        ,1,1,'')
        +
        ISNULL(
            (
                SELECT
                    ' (' + CONVERT(varchar(15), AvailableTimeFrom, 100)
                    + '-' + CONVERT(varchar(15), AvailableTimeTo, 100) + ')'
                FROM EntityContact ec
                WHERE ec.EntityID = proj.EntityID
            ), ''
        ) AS ClientAvailableDays
    FROM EntityContactDays erd
    WHERE erd.EntityContactID = (
        SELECT TOP 1 EntityContactID
        FROM EntityContact
        WHERE EntityID = proj.EntityID
    )
) avail
where proj.isJob = 1 AND temp.ID IS NULL
GO