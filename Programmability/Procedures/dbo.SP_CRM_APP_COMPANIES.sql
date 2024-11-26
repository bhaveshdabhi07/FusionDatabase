SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_CRM_APP_COMPANIES] (@IsAdmin bit,@UserID int,@TextSearch varchar(500))
AS

---------------------------------------------------------------------
--Created By : Freddy Schlecter
--Created Date : 2020/06/08
--Modified By : Freddy Schlecter
--Modified Date : 2020/09/24

--DECLARE @IsAdmin bit = 0
--DECLARE @UserID int = 23
--DECLARE @TextSearch varchar(500) = NULL

IF (@TextSearch IS NULL)
BEGIN
Set @TextSearch = ''
END

IF(@IsAdmin = 1)
BEGIN
Select
E.EntityID as [EntityID],
EC.EntitycontactID as [EntityContactID],
E.Company as [CompanyName],
E.VendorNumber,
E.AccountNum,
E.SalesConsID,
E.InActive,
TIT.Value as [Title],
EC.Title as [TitleID],
GEN.Value as [Gender],
EC.Gender as [GenderID],
ACSTAT.Value as AccStat,
E.AccStatID as AccStatID,
LJ.Value as [JobTitle],
LJ.LookupID as [JobTitleID],
EC.FirstName as [FirstName],
EC.Surname as [Lastname],
EC.Email as [Email],
EC.Phone1 as [Phone],
EC.Cell as [Mobile],
EA.Address1 + ',' + EA.City + ',' + EA.Region + ',' + EA.Country as [Address],
Z.ZoneName,
EC.Notes as [Notes],
EC.RecurringComment,
CL.[Last Contact] as [LastContact],
E.DateAdded as [DateAdded],
EC.ContactPicture,
E.ClientLogoPath,
S.Firstname + ' ' + S.Surname as [SalesCons],
S.StaffPicture as [SalesConsPic],
LEFT(S.FirstName,1) + LEFT(S.Surname,1) as [SalesConsInitials],
EC.BirthDate,
EC.AnniversaryDate,
EC.Additional1 as [Skype],
EC.Additional2 as [Linkedin],
E.EntityTypeID as ClientTypeID,
E.IsSupplier,
ET.Value as ClientType,
E.entitysubtypeid as ClientSubTypeID,
EST.Value as ClientSubType,
ABC.Value as [ABCRating],
EC.ABCcatid as [ABCRatingID],
BUSCAT.Value as [BusCat],
EC.buscatid as [BusCatID],
MultiSelect1IDs = JSON_VALUE(
REPLACE(
(Select _ = CONVERT(varchar,JT.MultiselectID) From CRMEntityMultiselect JT Where JT.EntityContactID = EC.EntityContactID AND JT.[Type] = 1 FOR JSON PATH)
,'"},{"_":"',', '),'$[0]._'),
MultiSelect1Names = JSON_VALUE(
REPLACE(
(Select _ = CONVERT(varchar,L.Value) From CRMEntityMultiselect JT Left Join Lookup L ON JT.MultiselectID = L.LookupID Where JT.EntityContactID = EC.EntityContactID AND JT.[Type] = 1 FOR JSON PATH)
,'"},{"_":"',', '),'$[0]._'),
MultiSelect2IDs = JSON_VALUE(
REPLACE(
(Select _ = CONVERT(varchar,JT.MultiselectID) From CRMEntityMultiselect JT Where JT.EntityContactID = EC.EntityContactID AND JT.[Type] = 2 FOR JSON PATH)
,'"},{"_":"',', '),'$[0]._'),

MultiSelect2Names = JSON_VALUE(
REPLACE(
(Select _ = CONVERT(varchar,L.Value) From CRMEntityMultiselect JT Left Join Lookup L ON JT.MultiselectID = L.LookupID Where JT.EntityContactID = EC.EntityContactID AND JT.[Type] = 2 FOR JSON PATH)
,'"},{"_":"',', '),'$[0]._'),
GroupIDs = JSON_VALUE(
REPLACE(
(Select _ = CONVERT(varchar,L.LookupID) From EntityContactGroup JT Left Join Lookup L ON JT.GroupID = L.LookupID Where JT.EntityContactID = EC.EntityContactID FOR JSON PATH)
,'"},{"_":"',', '),'$[0]._'),
GroupNames = JSON_VALUE(
REPLACE(
(Select _ = CONVERT(varchar,L.Value) From EntityContactGroup JT Left Join Lookup L ON JT.GroupID = L.LookupID Where JT.EntityContactID = EC.EntityContactID FOR JSON PATH)
,'"},{"_":"',', '),'$[0]._'),
GPS.GPS as GPSLocation,
E.TypeID as EntityTypeID
From Entity E
Left Join EntityContact EC
ON E.EntityID = EC.EntityId
Left Join Staff S
ON E.SalesConsID = S.StaffID
Left Join Lookup LJ
ON EC.JobTitle = LJ.LookupID
Left Join (SElect MIN(EntityID) as [EntityID],MIN(AddressType) as [Address Type],MIN(Address1) as [Address1], MIN(Address2) as [Address2], MIN(City) as [City], MIN(Region) as [Region],MIN(Country) as [Country], MIN(Address4) as [Directions], MIN(Address5) as [GPS], MIN(ZoneID) as ZoneID From EntityAddress Where AddressType LIKE '%Physical%' Group By EntityID) EA
ON E.EntityID = EA.EntityID
Left Join (SElect MIN(EntityID) as [EntityID],MIN(AddressType) as [Address Type], MIN(Address5) as [GPS] From EntityAddress Where AddressType LIKE '%GPS%' Group By EntityID) GPS
ON E.EntityID = GPS.EntityID
Left Join EntityAddressZone Z
ON EA.ZoneID = Z.EntityAddressZoneID
Left Join (Select MAX(EntityContactID) as [EntityContactID], MAX(CallDate) as [Last Contact] From CallLog Group By EntityContactID) CL
ON EC.EntityContactID = CL.EntityContactID
LEFT JOIN Lookup AS ET
ON E.EntityTypeID = ET.LookupID
LEFT JOIN LinkLookup AS EST
ON E.entitysubtypeid = EST.LinkLookupID
Left Join Lookup TIT
ON EC.Title = TIT.LookupID
Left Join Lookup GEN
ON EC.Gender = GEN.LookupID
Left Join Lookup ABC
ON EC.ABCcatid = ABC.LookupID
Left Join Lookup BUSCAT
ON EC.buscatid = BUSCAT.LookupID
Left Join Lookup ACSTAT
ON E.AccStatID = ACSTAT.LookupID
Where E.Company LIKE '%' + @TextSearch + '%' OR EC.FirstName LIKE '%' + @TextSearch + '%' OR EC.Surname LIKE '%' + @TextSearch + '%'
AND (E.InActive = 0 OR E.InActive IS NULL) AND (EC.InActive = 0 OR EC.InActive = NULL)
Order By E.Company
END

IF(@IsAdmin = 0)
BEGIN
Select
E.EntityID as [EntityID],
EC.EntitycontactID as [EntityContactID],
E.Company as [CompanyName],
E.VendorNumber,
E.AccountNum,
E.SalesConsID,
E.InActive,
TIT.Value as [Title],
EC.Title as [TitleID],
GEN.Value as [Gender],
EC.Gender as [GenderID],
ACSTAT.Value as AccStat,
E.AccStatID as AccStatID,
LJ.Value as [JobTitle],
LJ.LookupID as [JobTitleID],
EC.FirstName as [FirstName],
EC.Surname as [Lastname],
EC.Email as [Email],
EC.Phone1 as [Phone],
EC.Cell as [Mobile],
EA.Address1 + ',' + EA.City + ',' + EA.Region + ',' + EA.Country as [Address],
Z.ZoneName,
EC.Notes as [Notes],
EC.RecurringComment,
CL.[Last Contact] as [LastContact],
E.DateAdded as [DateAdded],
EC.ContactPicture,
E.ClientLogoPath,
S.Firstname + ' ' + S.Surname as [SalesCons],
S.StaffPicture as [SalesConsPic],
LEFT(S.FirstName,1) + LEFT(S.Surname,1) as [SalesConsInitials],
EC.BirthDate,
EC.AnniversaryDate,
EC.Additional1 as [Skype],
EC.Additional2 as [Linkedin],
E.EntityTypeID as ClientTypeID,
E.IsSupplier,
ET.Value as ClientType,
E.entitysubtypeid as ClientSubTypeID,
EST.Value as ClientSubType,
ABC.Value as [ABCRating],
EC.ABCcatid as [ABCRatingID],
BUSCAT.Value as [BusCat],
EC.buscatid as [BusCatID],
MultiSelect1IDs = JSON_VALUE(
REPLACE(
(Select _ = CONVERT(varchar,JT.MultiselectID) From CRMEntityMultiselect JT Where JT.EntityContactID = EC.EntityContactID AND JT.[Type] = 1 FOR JSON PATH)
,'"},{"_":"',', '),'$[0]._'),
MultiSelect1Names = JSON_VALUE(
REPLACE(
(Select _ = CONVERT(varchar,L.Value) From CRMEntityMultiselect JT Left Join Lookup L ON JT.MultiselectID = L.LookupID Where JT.EntityContactID = EC.EntityContactID AND JT.[Type] = 1 FOR JSON PATH)
,'"},{"_":"',', '),'$[0]._'),
MultiSelect2IDs = JSON_VALUE(
REPLACE(
(Select _ = CONVERT(varchar,JT.MultiselectID) From CRMEntityMultiselect JT Where JT.EntityContactID = EC.EntityContactID AND JT.[Type] = 2 FOR JSON PATH)
,'"},{"_":"',', '),'$[0]._'),

MultiSelect2Names = JSON_VALUE(
REPLACE(
(Select _ = CONVERT(varchar,L.Value) From CRMEntityMultiselect JT Left Join Lookup L ON JT.MultiselectID = L.LookupID Where JT.EntityContactID = EC.EntityContactID AND JT.[Type] = 2 FOR JSON PATH)
,'"},{"_":"',', '),'$[0]._'),
GroupIDs = JSON_VALUE(
REPLACE(
(Select _ = CONVERT(varchar,L.LookupID) From EntityContactGroup JT Left Join Lookup L ON JT.GroupID = L.LookupID Where JT.EntityContactID = EC.EntityContactID FOR JSON PATH)
,'"},{"_":"',', '),'$[0]._'),
GroupNames = JSON_VALUE(
REPLACE(
(Select _ = CONVERT(varchar,L.Value) From EntityContactGroup JT Left Join Lookup L ON JT.GroupID = L.LookupID Where JT.EntityContactID = EC.EntityContactID FOR JSON PATH)
,'"},{"_":"',', '),'$[0]._'),
GPS.GPS as GPSLocation,
E.TypeID as EntityTypeID
From Entity E
Left Join EntityContact EC
ON E.EntityID = EC.EntityId
Left Join Staff S
ON E.SalesConsID = S.StaffID
Left Join Lookup LJ
ON EC.JobTitle = LJ.LookupID
Left Join (SElect MIN(EntityID) as [EntityID],MIN(AddressType) as [Address Type],MIN(Address1) as [Address1], MIN(Address2) as [Address2], MIN(City) as [City], MIN(Region) as [Region],MIN(Country) as [Country], MIN(Address4) as [Directions], MIN(Address5) as [GPS], MIN(ZoneID) as ZoneID From EntityAddress Where AddressType LIKE '%Physical%' Group By EntityID) EA
ON E.EntityID = EA.EntityID
Left Join (SElect MIN(EntityID) as [EntityID],MIN(AddressType) as [Address Type], MIN(Address5) as [GPS] From EntityAddress Where AddressType LIKE '%GPS%' Group By EntityID) GPS
ON E.EntityID = GPS.EntityID
Left Join EntityAddressZone Z
ON EA.ZoneID = Z.EntityAddressZoneID
Left Join (Select MAX(EntityContactID) as [EntityContactID], MAX(CallDate) as [Last Contact] From CallLog Group By EntityContactID) CL
ON EC.EntityContactID = CL.EntityContactID
LEFT JOIN Lookup AS ET
ON E.EntityTypeID = ET.LookupID
LEFT JOIN LinkLookup AS EST
ON E.entitysubtypeid = EST.LinkLookupID
Left Join Lookup TIT
ON EC.Title = TIT.LookupID
Left Join Lookup GEN
ON EC.Gender = GEN.LookupID
Left Join Lookup ABC
ON EC.ABCcatid = ABC.LookupID
Left Join Lookup BUSCAT
ON EC.buscatid = BUSCAT.LookupID
Left Join (SElect MIN(DivisionID) as DivisionID,UserID From UserDivisions Group By USerID) U
ON U.USerId = @UserID
Left Join EntityDivision ED
ON U.DivisionID = ED.DivisionID AND ED.EntityID = E.EntityID
Left Join Lookup ACSTAT
ON E.AccStatID = ACSTAT.LookupID
Where (E.Company LIKE '%' + @TextSearch + '%' OR EC.FirstName LIKE '%' + @TextSearch + '%' OR EC.Surname LIKE '%' + @TextSearch + '%')
AND U.DivisionID = ED.DivisionID AND ED.EntityID = E.EntityID
AND (E.InActive = 0 OR E.InActive IS NULL) AND (EC.InActive = 0 OR EC.InActive = NULL)
END
GO