SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE     VIEW [dbo].[V_GET_STAFF_LIST]  
AS  
select   
s.StaffID,s.Initials,s.Firstname,s.StaffPicture,s.SName,s.sName2 as SName2,s.SCell as Kin1Cell,s.sCell2 as Kin2Cell,s.sEmail as Kin1Email,  
s.sEmail2 as Kin2Email,s.Surname,s.FullName,s.StaffNum,s.isActive as Active,s.IDNum,s.BirthDate,s.Tel,s.Cell,s.Email,  
s.Address1,s.Address2,s.Address3,s.Code,s.CityID,s.StateID,s.CountryID,s.POAddress1,s.POAddress2,s.POAddress3,s.POCode,  
s.POCityID,s.POStateID,s.POCountryID,s.JobDiscr,s.SendEmail,s.SendSMS,s.title,s.Dependant,s.isActive,  
s.BusCell,s.Appr1,s.Appr2,s.Appr3,s.ClaimAppr1 as Appr1Claims,s.ClaimAppr2 as Appr2Claims,s.ClaimAppr3  as Appr3Claims,  
s.NickName,s.TaxOffice,s.TaxRefNo,s.NKAddress1,s.NKAddress2,s.NKAddress3,s.NKCode,s.NKCityID,s.NKCountryID,s.NKCountryID as NKStateID,  
s.CountryOfIssue,s.MaritalStatus,s.SpouseName,s.BusinessEmail,s.BusinessEmail2,s.JobDepartment,s.OccCat,s.OccLevel,  
s.PassportNum,s.MiSkillsLastUpdate,s.DateEmployed,s.Departmentid,s.position,l.Value as PositionName,s.AccountNum,s.Accountname,ACT.Value AccountType,bnk.Value as BankName,  
s.BranchCode,s.BranchName,s.Citizenship,s.DateCreated,s.DateModified,s.Ethnicity,s.Gender,s.isContract,s.ModifiedBy,s.NoOfChildren,s.Relation,s.PhysicallyDisabled,s.SupplierID,  
CASE WHEN s.TerminationDate < '1970-01-01' THEN NULL ELSE S.TerminationDate END as [TerminationDate],ll.Value as JobDepartmentString,s.Relationship,  
appr1.Firstname +' '+appr1.Surname as Appr1String,  
appr2.Firstname +' '+appr2.Surname as Appr2String,  
appr3.Firstname +' '+appr3.Surname as Appr3String,  
cappr1.Firstname +' '+cappr1.Surname as Appr1ClaimsString,  
cappr2.Firstname +' '+cappr2.Surname as Appr2ClaimsString,  
cappr3.Firstname +' '+cappr3.Surname as Appr3ClaimsString,  
appr1.StaffPicture as Appr1Picture,  
appr2.StaffPicture as Appr2Picture,  
appr3.StaffPicture as Appr3Picture,  
cappr1.StaffPicture as CAppr1Picture,  
cappr2.StaffPicture as CAppr2Picture,  
cappr3.StaffPicture as CAppr3Picture,  
(CASE ISNUMERIC(s.reviewername) WHEN 1 THEN (select Firstname +' '+Surname from Staff where StaffID = s.reviewername) ELSE null END) as reviewername,  
(CASE ISNUMERIC(s.location) WHEN 1 THEN (select Value from Lookup where LookupID = s.location) ELSE null END) as location,  
(CASE ISNUMERIC(s.location) WHEN 1 THEN CAST(s.location as int) ELSE null END) as LocationID,  
CI.Value as CountryOfIssueString,OC.Value as OccCatString,OL.Value as OccLevelString,  
D.Value as DepName,C.Value as CitizenshipString,PD.Value as PhysicallyDisabledString,  
ET.Value as EthnicityString,   
G.Value as GenderString,  
sma.Dependant as DependantsNum,  
spha.Address1 as PHAddress1,  
spha.Address2 as PHAddress2,  
spha.Address3 as PHAddress3,  
spha.AddressType as PHAddressType,  
spha.City as PHCity,  
spha.Code as PHCode,  
spha.Country as PHCountry,  
spha.Region as PHRegion,  
spa.Address1 as POOAddress1,  
spa.Address2 as POOAddress2,  
spa.Address3 as POOAddress3,  
spa.AddressType as POOAddressType,  
spa.City as POOCity,  
spa.Code as POOCode,  
spa.Country as POOCountry,  
spa.Region as POORegion,  
sk1.Address1 as SKAddress1,  
sk1.Address2 as SKAddress2,  
sk1.Address3 as SKAddress3,  
sk1.AddressType as SKAddressType,  
sk1.City as SKCity,  
sk1.Code as SKCode,  
sk1.Country as SKCountry,  
sk1.Region as SKRegion,  
sk2.Address1 as SKKAddress1,  
sk2.Address2 as SKKAddress2,  
sk2.Address3 as SKKAddress3,  
sk2.AddressType as SKKAddressType,  
sk2.City as SKKCity,  
sk2.Code as SKKCode,  
sk2.Country as SKKCountry,  
sk2.Region as SKKRegion,  
mat.Value as MaritalStatusString,  
s.StaffTypeID,  
ST.Value as StaffSilo,  
s.HRLocation,  
s.ProjectReportCategoryID,  
rc.Value as ProjectReportCategory,  
s.PositionTypeId,  
pt.Value as PositionType,  
ISNULL(s.ispermanent,0) as ispermanent,  
ISNULL(s.IsContractor,0) as IsContractor,  
ISNULL(s.isOther,0) as isOther,  
(CASE WHEN ISNULL(s.ispermanent,0) = 1 THEN 'Permanent' ELSE '' END) +   
(CASE WHEN ISNULL(s.IsContractor,0) = 1 THEN (CASE WHEN ISNULL(s.ispermanent,0) = 1 THEN ', ' ELSE '' END) + 'Contractor' ELSE '' END) +   
(CASE WHEN ISNULL(s.isOther,0) = 1 THEN (CASE WHEN ISNULL(s.ispermanent,0) = 1 OR ISNULL(s.IsContractor,0) = 1 THEN ', ' ELSE '' END) + 'Other' ELSE '' END) AS StaffType,  
s.PaypointID,  
pp.Value as PaypointName,
s.BloodTypeID,
bt.Value as BloodType,
s.WageTaxID,
wt.Value as WageTax,
s.TaxFromDate,
s.InternationalID,
s.FathersName,
s.ProvidentFundNumber,
s.PanNumber
 from Staff s  
left join Lookup l on s.position = l.LookupID  
left join Lookup ll on s.JobDepartment = ll.LookupID  
left join Lookup CI on s.CountryOfIssue = CI.LookupID  
left join Lookup OC on s.OccCat = OC.LookupID  
left join Lookup OL on s.OccLevel = OL.LookupID  
left join Lookup D on s.Departmentid = D.LookupID  
left join Lookup C on s.Citizenship = C.LookupID  
left join Lookup PD on s.PhysicallyDisabled = PD.LookupID  
left join Lookup ET on s.Ethnicity = ET.LookupID  
left join Lookup G on s.Gender = G.LookupID  
left join Lookup ACT on s.AccountTypeID = ACT.LookupID  
left join Lookup ST on s.StaffTypeID = ST.LookupID  
left join Lookup pp on s.PaypointID = pp.LookupID  
left join Lookup rc on s.ProjectReportCategoryID = rc.LookupID  
left join Lookup pt on s.PositionTypeId = pt.LookupID 
left join Lookup bnk on s.BankID = bnk.LookupID  
left join Lookup bt on s.BloodTypeID = bt.LookupID  
left join Lookup wt on s.WageTaxID = wt.LookupID  
left join (select TOP 1 * from StaffAddress where AddressType = 'Physical Address')spha on s.StaffID = spha.StaffID  
left join (select TOP 1 * from StaffAddress where AddressType = 'Postal Address') spa on s.StaffID = spa.StaffID  
left join (select TOP 1 * from StaffAddress where AddressType = 'Next Of Kin Address') sk1 on s.StaffID = sk1.StaffID  
left join (select TOP 1 * from StaffAddress where AddressType = 'Next Of Kin 2 Address') sk2 on s.StaffID = sk2.StaffID  
left join (select TOP 1 * from staffMedical_ApprovalPending) sma on s.StaffID = sma.StaffID  
left join Lookup mat on s.MaritalStatus = mat.LookupID  
left join (select StaffID,Firstname,Surname,StaffPicture from Staff) appr1 on s.Appr1 = appr1.StaffID  
left join (select StaffID,Firstname,Surname,StaffPicture from Staff) appr2 on s.Appr2 = appr2.StaffID  
left join (select StaffID,Firstname,Surname,StaffPicture from Staff) appr3 on s.Appr3 = appr3.StaffID  
left join (select StaffID,Firstname,Surname,StaffPicture from Staff) cappr1 on s.ClaimAppr1 = cappr1.StaffID  
left join (select StaffID,Firstname,Surname,StaffPicture from Staff) cappr2 on s.ClaimAppr2 = cappr2.StaffID  
left join (select StaffID,Firstname,Surname,StaffPicture from Staff) cappr3 on s.ClaimAppr3 = cappr3.StaffID
GO