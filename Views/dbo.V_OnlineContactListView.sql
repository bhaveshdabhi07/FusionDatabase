SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE       VIEW [dbo].[V_OnlineContactListView]
AS
SELECT
 outertbl.*,
ISNULL(eaa.Address1,'') as Address1, 
ISNULL(eaa.Address2,'') as  Address2,
ISNULL(eaa.Address3,'') as  Address3,
ISNULL(eaa.City,'') as City,
ISNULL(eaa.Region,'') as Region,
ISNULL(eaa.Country,'') as Country,
ISNULL(eaa.Code,'') as Code,
ISNULL(ea1.Address1,'') as PostalAddress1, 
ISNULL(ea1.Address2,'') as  PostalAddress2,
ISNULL(ea1.Address3,'') as  PostalAddress3,
ISNULL(ea1.City,'') as PostalCity,
ISNULL(ea1.Region,'') as PostalRegion,
ISNULL(ea1.Country,'') as PostalCountry,
ISNULL(ea1.Code,'') as PostalCode,
ISNULL(ea2.Address5,'') as GPSDirection
from (
SELECT        
EC.EntityContactID, EC.IsSupplier, ET.Value AS Type, E.EntityTypeID, Buscat.Value AS Buscat, EC.buscatid, jobtit.Value AS JobTitle,EC.JobTitle AS JobTitleID, 
E.entitysubtypeid, EST.Value AS SubType,ISNULL(pt.Value,EC.Title) as Title,ISNULL(gen.Value,'') as Gender,
        ISNULL(EC.FirstName,'') + ' ' + ISNULL(EC.Surname,'') AS ContactName, EC.Phone1, EC.Email, E.EntityID, E.Company, EC.Cell, EC.SalesConsID, EC.ABCcatid, ABC.Value AS ABC,
        ISNULL(EC.InActive,1) AS Active, SALREP.Firstname + ' ' + SALREP.Surname AS SalesCons,SALREP1.StaffPicture as SaleRepPicture,EC.Firstname,EC.Surname,EC.ContactPicture,
(select top 1 EntityAddressID from EntityAddress a where (a.AddressType = 'Physical') and EC.EntityID = a.EntityID) AS EntityAddressID,
(select top 1 EntityAddressID from EntityAddress a where ( a.AddressType = 'Postal') and EC.EntityID = a.EntityID) AS EntityAddressID1,
(select top 1 EntityAddressID from EntityAddress a where (a.AddressType = 'GPS') and EC.EntityID = a.EntityID) AS EntityAddressID2,
EC.LastContactedDate,EC.BirthDate,EC.AnniversaryDate,E.accountnum as AccountNumber,EC.Additional1 as SkypeID,EC.Additional2 as LinkedIn,
EC.AccountNum,EC.DateAdded,EC.DateModified,CT.Value AS ContactType,CST.Value AS ContactSubType,machineLink.MachineConfigID as MachineID,
	ISNULL(mchine.Serialno + ' - ','') + mchine.MachineDescription as Machine,EC.Additional3,EC.Additional9,EC.Additional10,EC.AdditionalDate1,EC.AdditionalDate2,
	EC.AdditionalDate3,EC.AdditionalID5,EC.AdditionalID6,EC.AdditionalID7,EC.AdditionalID8, add1.Value as AdditionalDropdown1, add2.Value as AdditionalDropdown2,
	add3.Value as AdditionalDropdown3
FROM            dbo.EntityContact AS EC LEFT OUTER JOIN
                         dbo.Entity AS E ON E.EntityID = EC.EntityID LEFT OUTER JOIN
                         dbo.Lookup AS ABC ON EC.ABCcatid = ABC.LookupID LEFT OUTER JOIN
                         dbo.Users AS SALREP ON EC.SalesConsID = SALREP.StaffID LEFT OUTER JOIN
						 dbo.Staff AS SALREP1 ON SALREP.StaffID = SALREP1.StaffID LEFT OUTER JOIN
                         dbo.Lookup AS ET ON E.EntityTypeID = ET.LookupID LEFT OUTER JOIN
                         dbo.LinkLookup AS EST ON E.entitysubtypeid = EST.LinkLookupID LEFT OUTER JOIN
						 dbo.Lookup AS CT ON EC.EntityTypeID = CT.LookupID LEFT OUTER JOIN
                         dbo.LinkLookup AS CST ON EC.entitysubtypeid = CST.LinkLookupID LEFT OUTER JOIN
                         dbo.Lookup AS Buscat ON EC.buscatid = Buscat.LookupID LEFT OUTER JOIN
                         dbo.Lookup AS jobtit ON EC.JobTitle = jobtit.LookupID LEFT OUTER JOIN
						 dbo.Lookup AS gen ON EC.Gender = gen.LookupID LEFT OUTER JOIN
						 dbo.Lookup AS add1 ON EC.AdditionalID5 = add1.LookupID LEFT OUTER JOIN
						 dbo.Lookup AS add2 ON EC.AdditionalID6 = add2.LookupID LEFT OUTER JOIN
						 dbo.Lookup AS add3 ON EC.AdditionalID7 = add3.LookupID LEFT OUTER JOIN
						 dbo.Lookup pt on (CASE ISNUMERIC(EC.Title) WHEN 1 THEN Convert(int,EC.Title) ELSE 0 END) = pt.LookupID
						LEFT JOIN MachineLink machineLink
						ON EC.EntityContactID = machineLink.EntityContact_EntityContactID
						LEFT JOIN MachineDetails mchine
						ON machineLink.MachineConfigID = mchine.MachineConfigID
) AS outertbl
left join EntityAddress eaa ON eaa.EntityAddressID = outertbl.EntityAddressID
left join EntityAddress ea1 ON ea1.EntityAddressID = outertbl.EntityAddressID1
left join EntityAddress ea2 ON ea2.EntityAddressID = outertbl.EntityAddressID2
GO