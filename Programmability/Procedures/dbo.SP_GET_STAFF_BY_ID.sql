SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_GET_STAFF_BY_ID]      
(      
@StaffID int      
)      
AS      
/***************************************************************************      
Created by        :    Bhavesh Dabhi      
Created date      :    20/03/2024      
Last modified by  :    Hemendra Vanpariya
Last modified     :    22/09/2025  
Comments    :          Left join issue resolved for Contract Type Field
***************************************************************************/      
select       
s.StaffID,      
s.StaffDetailID,      
u.UserID,      
s.Initials,      
s.Firstname,      
s.Surname,      
s.NickName,      
s.FullName,      
s.title,
tt.Value TitleString,
s.BirthDate,      
s.DateCreated,      
s.CreatedBy,      
s.IDNum,      
s.CountryOfIssue,      
s.Citizenship,      
s.EmploymentTypeID,      
s.PassportNum,      
s.TaxRefNo,      
s.TaxOffice,      
s.PhysicallyDisabled,      
s.NatureOfDisablity as NatureOfDisability,      
s.ProcessBoardID, 
pb.Value ProcessBoardName,
s.ProcessStatusID,      
s.Gender,      
s.StaffSiloID,
ss.Value StaffSiloName,
s.MaritalStatus,      
s.SpouseName,      
s.SpouseSurname,      
s.SpouseTelNo1,      
s.SpouseTelNo2,      
s.SpouseCellNo,      
s.NoOfChildren,      
s.StaffNum,      
s.SupplierID,    
sup.Company SupplierString,
s.position,
pt.Value PositionName,
s.PositionTypeId as PositionType,
psty.Value PositionTypeName,
s.reviewername,      
s.DateEmployed,      
s.TerminationDate,      
s.Cell,      
s.BusCell,      
s.OccCat,
oca.Value OccCatString,
s.OccLevel,
ocl.Value OccLevelString,
s.Tel,      
s.Ext,      
s.Email,      
s.BusinessEmail,      
s.BusinessEmail2,      
s.Departmentid, 
dv.Value DepartmentString,
s.JobDepartment, 
bu.Value JobDepartmentString,
s.Ethnicity,      
s.HRLocation,
loc.Value HRLocationString,
s.JobDiscr,      
s.isActive,      
s.ispermanent,      
s.isContract,      
s.SendEmail,      
s.SendSMS,      
s.SName,      
s.SSurname,      
s.sTel,      
s.SCell,      
s.sEmail,      
s.Relationship,      
s.sName2,      
s.sSurname2,      
s.sTel2,      
s.sCell2,      
s.sEmail2,      
s.Relationship2,      
 s.Appr1,      
Concat(appr1.Firstname, ' ', appr1.Surname) as Appr1String,      
s.Appr2,      
Concat(appr2.Firstname, ' ', appr2.Surname)  as Appr2String,      
s.Appr3,      
Concat(appr3.Firstname, ' ', appr3.Surname)   as Appr3String,      
s.ClaimAppr1 as Appr1Claims,      
Concat(clappr1.Firstname, ' ', clappr1.Surname)  as Appr1ClaimsString,      
s.ClaimAppr2 as Appr2Claims,      
Concat(clappr2.Firstname, ' ', clappr2.Surname)   as Appr2ClaimsString,      
s.ClaimAppr3 as Appr3Claims,      
Concat(clappr3.Firstname, ' ', clappr3.Surname)   as Appr3ClaimsString ,    
s.LeaveStartDate,      
s.UseLeaveStartDate,      
s.LeaveEmailOption1,      
s.LeaveEmailOption2,      
s.LeaveProfileID, 
lp.LeaveName as LeaveProfileString,
s.CycleStart,      
s.LeaveOBDate,      
s.Accountname,      
s.AccountNum,      
s.AccountTypeID,      
s.BankID,      
s.BranchName,      
s.BranchCode,      
s.SwiftCode,      
s.IBANNumber,      
s.ProjectReportCategoryID as ProjectReportCatID,   
prc.Value ProjectReportCatString,
s.StaffPicture as StaffPic,      
s.isOther,      
s.STIPerc,      
kpa.ContractFrom,      
kpa.ContractTo,      
kpa.InterimFrom,      
kpa.InterimTo,      
kpa.FinalFrom,      
kpa.FinalTo,      
s.ContractType,  
ct.Value as ContractTypeString,
s.Profile,      
s.Maidenname as MaidenName,      
s.PaypointID,  
pp.Value as PaypointName, 
s.TerminationReason,
tr.Value TerminationReasonString,
s.NewEmployer,      
s.SalaryRelated, 
sr.Value SalaryRelatedString,
s.PermissionToContact, 
pc.Value PermissionToContactString,
s.CoreTech,      
s.SeniorityLevel,
sl.Value SeniorityLevelString,
s.Rehire,
rh.Value RehireString,
s.ReasonOfRegTermination,      
s.ExpiryDate,      
s.WorkPermitExpiryDate,      
s.Additional1,  
s.Additional2,  
s.Additional3,  
s.Additional4,  
s.Additional5,
add5.Value Additional5String,
s.Additional6, 
add6.Value Additional6Name,
s.Additional7,
s.Additional8,
s.Additional9,
add9.Value Additional9Name,
s.Additional10,
add10.Value Additional10Name,
s.Additional11,
add11.Value Additional11Name,
s.Additional12,
add12.Value Additional12Name,
s.FunctionalDisciplineID,
fd.Value FunctionalDisciplineString,
s.WorkPermitNo,      
s.TrailerExpId,      
s.HazchemExpId as HazchenExpId,      
s.OtherTraining,      
s.PDPTypeID,      
s.PDPExpiryDate,      
s.CriminalRecord,      
s.DoNotShowBDMsgBoard,      
s.PrefferedLanguage1 as PreferredLanguage1,      
s.PrefferedLanguage2 as PreferredLanguage2,      
s.VisaTypeID,      
s.CosttoCompany,      
s.PayRate,      
s.BillingRate,  
s.BloodTypeID,  
s.InternationalID,  
s.TaxFromDate,  
s.WageTaxID,  
s.FathersName,  
s.ProvidentFundNumber,  
s.PanNumber,  
s.IsSexualOffender,  
s.MedicalAdditional1,  
s.MedicalAdditional2,
mdad.Value MedicalAdditional2String,
s.ForeignNationalID,  
lg.Value as GenderName,  
lms.Value as MaritalStatusName,  
lpd.Value as PhysicallyDisabledName,  
lcr.Value as CriminalRecordName,  
le.Value as EthnicityName,  
lemp.Value as EmploymentTypeName,  
lc.Value as CitizenshipName,  
lpl1.Value as PrefferedLanguage1Name,  
lpl2.Value as PrefferedLanguage2Name,  
lbt.Value as BloodTypeName,  
lwt.Value as WageTaxName,  
lfn.Value as ForeignNationalName,  
lci.Value as CountryOfIssueName,  
lvt.Value as VisaTypeName    
from Staff s      
left join PerformanceMgmtKPA kpa on s.StaffID = kpa.StaffID      
left join Users u on s.StaffID = u.StaffID      
left join Staff appr1 on s.Appr1 = appr1.StaffID      
left join Staff appr2 on s.Appr2 = appr2.StaffID      
left join Staff appr3 on s.Appr3 = appr3.StaffID      
left join Staff clappr1 on s.ClaimAppr1 = clappr1.StaffID      
left join Staff clappr2 on s.ClaimAppr2 = clappr2.StaffID      
left join Staff clappr3 on s.ClaimAppr3 = clappr3.StaffID   
left join Lookup pb on pb.LookupID = s.ProcessBoardID  
left join Lookup lg on lg.LookupID = s.Gender  
left join Lookup lms on lms.LookupID = s.MaritalStatus  
left join Lookup lpd on lpd.LookupID = s.PhysicallyDisabled  
left join Lookup lcr on lcr.LookupID = s.CriminalRecord  
left join Lookup le on le.LookupID = s.Ethnicity  
left join Lookup lemp on lemp.LookupID = s.EmploymentTypeID  
left join Lookup lc on lc.LookupID = s.Citizenship  
left join Lookup lpl1 on lpl1.LookupID = s.PrefferedLanguage1  
left join Lookup lpl2 on lpl2.LookupID = s.PrefferedLanguage2  
left join Lookup lbt on lbt.LookupID = s.BloodTypeID  
left join Lookup lwt on lwt.LookupID = s.WageTaxID  
left join Lookup lfn on lfn.LookupID = s.ForeignNationalID  
left join Lookup lci on lci.LookupID = s.CountryOfIssue  
left join Lookup lvt on lvt.LookupID = s.VisaTypeID  
left join Lookup tt on tt.LookupID = s.title  
left join Lookup ss on ss.LookupID = s.StaffSiloID  
left join Lookup dv on dv.LookupID = s.Departmentid  
left join Lookup pt on pt.LookupID = s.position  
left join Lookup bu on bu.LookupID = s.JobDepartment  
left join Lookup fd on fd.LookupID = s.FunctionalDisciplineID  
left join Lookup prc on prc.LookupID = s.ProjectReportCategoryID  
left join Lookup add5 on add5.LookupID = s.Additional5  
left join Lookup add6 on add6.LookupID = s.Additional6  
left join Lookup add9 on add9.LookupID = s.Additional9  
left join Lookup add10 on add10.LookupID = s.Additional10  
left join Lookup add11 on add11.LookupID = s.Additional11 
left join Lookup add12 on add12.LookupID = s.Additional12
left join Lookup loc on loc.LookupID = s.HRLocation
left join Entity sup on sup.EntityID = s.SupplierID
left join Lookup psty on psty.LookupID = s.PositionTypeId
left join Lookup oca on oca.LookupID = s.OccCat
left join Lookup ocl on ocl.LookupID = s.OccLevel
left join Lookup mdad on mdad.LookupID = s.MedicalAdditional2
left join LeaveProfileDetails lp on lp.LeavedefaultID = s.LeaveProfileID
left join Lookup tr on tr.LookupID = s.TerminationReason
left join Lookup sr on sr.LookupID = s.SalaryRelated
left join Lookup pc on pc.LookupID = s.PermissionToContact
left join Lookup sl on sl.LookupID = s.SeniorityLevel
left join Lookup rh on rh.LookupID = s.Rehire
left join Lookup pp on pp.LookupID = s.PaypointID
left join Lookup ct on ct.LookupID = s.ContractType
where s.StaffID = @StaffID
GO