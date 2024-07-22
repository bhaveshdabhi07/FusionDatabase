SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE   VIEW [dbo].[V_MACHINE_LIST]
AS
select 
m.MachineConfigID,
E.EntityID,
E.Company as CompanyName,
EC.EntityContactID,
EC.FirstName + ' ' + EC.Surname AS ContactName,
m.Framalink as ComputerName,
m.Serialno as SerialNumber,
m.MachineDescription,
m.StatusID,
LMD.Value AS [Status],
MM.Value as MakeModel,
m.MachineNumber,
m.CDNo as OS_CD_KEY,
STK.StockCode as ItemName,
STK.StockDescription,
ST.Value AS AccStockResourceType,
SST.Value as AccStockResourceSubType,
m.Instalationdate as InstallDate,
m.Licenceno as OS,
m.Other5 as CPU,
m.Other6 as RAM,
m.Other7 as CurrentUser,
m.Other8 as HDD,
m.BranchName as Branch,
m.RMSDate as WarrantyExpire,
m.Options as OfficeSuite,
m.InterfaceScale as MSKey,
m.Other1,
m.Other2,
m.Other3,
m.Other4,
m.IPAddress,
m.Guaranteedate as RentalEndDate,
m.URL as LinkUrl,
m.IsLoanUnit,
m.Installed,
D.Value as Division,
S.Firstname + ' ' + S.Surname as StaffName,
P.ProjectName,
af9.Value AdditionalField9Name,
af10.Value AdditionalField10Name,
af11.Value AdditionalField11Name,
af12.Value AdditionalField12Name,
af13.Value AdditionalField13Name,
af14.Value AdditionalField14Name,
af15.Value AdditionalField15Name
from MachineDetails m
left join Entity e on m.EntityID = e.EntityID
left join EntityContact ec on m.EntityContactID = ec.EntityContactID
left join AccStock STK on m.StockID = STK.StockID
Left Join Lookup LMD
On m.StatusID = LMD.LookupID
Left Join Lookup D
ON m.DivisionID = D.LookupID
Left Join Lookup ST
ON STK.StockType = ST.LookupID
Left Join LinkLookup SST
ON STK.SubTypeID = SST.LinkLookupID
Left Join Lookup MM
On m.MachineMakeID = MM.LookupID
Left Join Projects P
On m.ProjectID = P.ProjectID
Left Join Staff S
On m.StaffMemberID = S.StaffID
Left Join Lookup af9
On m.Additional9 = af9.LookupID
Left Join Lookup af10
On m.Additional10 = af10.LookupID
Left Join Lookup af11
On m.Additional11 = af11.LookupID
Left Join Lookup af12
On m.Additional12 = af12.LookupID
Left Join Lookup af13
On m.Additional13 = af13.LookupID
Left Join Lookup af14
On m.Additional14 = af14.LookupID
Left Join Lookup af15
On m.Additional15 = af15.LookupID
GO