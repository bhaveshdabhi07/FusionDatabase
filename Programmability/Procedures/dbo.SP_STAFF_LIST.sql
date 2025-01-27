SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_STAFF_LIST](    
@Start AS INT,    
@Length AS INT,    
@SortBy as int,    
@SortOrder as Nvarchar(max),    
@RoleID AS INT,    
@UserID AS INT,    
@IsAdmin AS BIT,    
@StaffMember as Nvarchar(max),    
@Wildcard as Nvarchar(max),    
@Approver as Nvarchar(max),    
@StaffNum as Nvarchar(max),    
@JobPositionList as Nvarchar(max),    
@DepartmentList as Nvarchar(max),    
@DivisionList as Nvarchar(max),    
@isActive as bit,    
@DateEmployed as datetime,    
@DateEmployedTo as datetime,    
@DateTerminated as datetime,    
@DateTerminatedTo as datetime,    
@StaffTypeList as Nvarchar(max),    
@StaffSiloList as Nvarchar(max),    
@IDPassportNo as Nvarchar(max),    
@GenderList as Nvarchar(max),    
@PhysicallyDisabledList as Nvarchar(max),    
@ContactNo as Nvarchar(max),    
@ReportCategoryList as Nvarchar(max),    
@RaceList as Nvarchar(max),    
@LocationList as Nvarchar(max),    
@StaffIDs as Nvarchar(max) = null,    
@PaypointList as Nvarchar(max) = null,  
@JobRoleList as Nvarchar(max) = null,  
@PreferredLanguageList as Nvarchar(max) = null,  
@ForeignNationalList as Nvarchar(max)=null  
)    
AS    
--------------------------------------------    
--Created By :     
--Created Date :    
--Modified by :  Bhavesh Dabhi    
--Modified Date : 10/03/2021    
--Comments : Resolved the issue of filter    
--------------------------------------------    
BEGIN    
    
if @Length = -1 Set @Length = 2147483647    
  
DECLARE @IsHRManager bit = (select isHRManager from Users where UserID =@UserID)  
    
Declare @tblStaffIDs Table      
(      
  StaffID int      
)      
    
if(@IsAdmin != 1 AND @IsHRManager != 1)      
Begin      
       Insert into @tblStaffIDs      
    select u.StaffID from UserDivisions ud join Users u on ud.UserID = u.UserID AND ud.DivisionID IN (select DivisionID from UserDivisions where UserID = @UserID)    
End      
  
DECLARE @tblJobRoleStaff Table  
(  
 StaffID int  
)  
  
if(ISNULL(@JobRoleList,'') != '')      
Begin      
    Insert into @tblJobRoleStaff      
    select StaffID from StaffJobRoleMapping where CharIndex(',' + convert(varchar,JobRoleID ) +',' ,  ',' + @JobRoleList + ',') > 0   
End   
    
    
    
IF OBJECT_ID('tempdb.dbo.#TEMP', 'U') IS NOT NULL    
  DROP TABLE #TEMP;    
IF OBJECT_ID('tempdb.dbo.#StaffView', 'U') IS NOT NULL    
  DROP TABLE #StaffView;    
    
CREATE TABLE #TEMP     
(    
    StaffID INT,    
 Initials varchar(4000),    
 Firstname varchar(4000),    
 FullName varchar(4000),    
 StaffNum varchar(4000),    
 Active bit,    
 IDNum varchar(4000),    
 Tel varchar(4000),    
 Cell varchar(4000),    
 Email varchar(4000),    
 Address1 varchar(4000),    
 Address2 varchar(4000),    
 Address3 varchar(4000),    
 Code varchar(4000),    
 CityID varchar(4000),    
 StateID varchar(4000),    
 CountryID varchar(4000),    
 POAddress1 varchar(4000),    
 Surname varchar(4000),    
 POAddress2 varchar(4000),    
 POAddress3 varchar(4000),    
 POCode varchar(4000),    
 POCityID varchar(4000),    
 POStateID varchar(4000),    
 POCountryID varchar(4000),    
 JobDiscr varchar(4000),    
 SendEmail tinyint,    
 SendSMS tinyint,    
 title varchar(4000),    
 location  varchar(4000),    
 reviewername varchar(4000),    
 JobDepartmentString varchar(4000),    
 MaritalStatusString varchar(4000),    
 BusCell varchar(4000),    
 Dependants varchar(4000),    
 Appr1 int,    
 Appr1String varchar(4000),    
 Appr2 int,    
 Appr2String varchar(4000),    
 Appr3 int,    
 Appr3String varchar(4000),    
 Appr1ClaimsString varchar(4000),    
 Appr2ClaimsString varchar(4000),    
 Appr3ClaimsString varchar(4000),    
 NickName varchar(4000),    
 TaxOffice varchar(4000),    
 TaxRefNo varchar(4000),    
 NKAddress1 varchar(4000),    
 NKAddress2 varchar(4000),    
 NKAddress3 varchar(4000),    
 NKCode varchar(4000),    
 NKCityID varchar(4000),    
 NKStateID varchar(4000),    
 NKCountryID varchar(4000),    
 CountryOfIssue int,    
 CountryOfIssueString varchar(4000),    
 MaritalStatus int,    
 SpouseName varchar(4000),    
 BusinessEmail varchar(4000),    
 BusinessEmail2 varchar(4000),    
 JobDepartment int,    
 OccCat int,    
 OccCatString varchar(4000),    
 OccLevelString varchar(4000),    
 OccLevel int,    
 PassportNum varchar(4000),    
 DateEmployed datetime,    
 Departmentid int,    
 DepName varchar(4000),    
 position int,    
 PositionName varchar(4000),    
 AccountNum varchar(4000),    
 MiSkillLastUpdate datetime,    
 Citizenship int,    
 CitizenshipString  varchar(4000),     
 PhysicallyDisabledString  varchar(4000),    
 Ethnicity int,    
 EthnicityString  varchar(4000),    
 Gender int,    
 GenderString  varchar(4000),    
 isContract bit,    
 ModifiedBy varchar(4000),    
 NoOfChildren  varchar(4000),    
 Relationship varchar(4000),    
 PhysicallyDisabled int,    
 SupplierID int,    
 TerminationDate datetime,    
 SName varchar(4000),    
 SName2 varchar(4000),    
 SCell varchar(4000),    
 sCell2 varchar(4000),    
 sEmail varchar(4000),    
 sEmail2 varchar(4000),    
 BirthDate datetime,    
 DateCreated datetime,    
 DateModified datetime,    
 isActive bit,    
 StaffPic varchar(4000),    
 StaffSilo varchar(4000),    
 StaffType varchar(4000),    
 Appr1Picture varchar(4000),    
 Appr2Picture varchar(4000),    
 Appr3Picture varchar(4000),    
 CAppr1Picture varchar(4000),    
 CAppr2Picture varchar(4000),    
 CAppr3Picture varchar(4000),    
 PaypointName varchar(4000),    
 Accountname varchar(4000),    
 BranchName varchar(4000),    
 BranchCode varchar(4000),    
 AccountType varchar(4000),  
 PositionTypeName varchar(4000),  
 JobRoleName varchar(8000),  
 PreferredLanguage1Name varchar(4000),  
 PreferredLanguage2Name varchar(4000),  
 ForeignNationalName varchar(4000),  
  IBANNumber varchar(4000),  
   SwiftCode varchar(4000)  
)    
    
CREATE TABLE #StaffView    
(    
 [RowNumber] INT,    
    [RowCount] INT,    
    StaffID INT,    
 Initials varchar(4000),    
 Firstname varchar(4000),    
 FullName varchar(4000),    
 StaffNum varchar(4000),    
 Active bit,    
 IDNum varchar(4000),    
 Tel varchar(4000),    
 Cell varchar(4000),    
 Email varchar(4000),    
 Address1 varchar(4000),    
 Address2 varchar(4000),    
 Address3 varchar(4000),    
 Code varchar(4000),    
 CityID varchar(4000),    
 StateID varchar(4000),    
 CountryID varchar(4000),    
 POAddress1 varchar(4000),    
 Surname varchar(4000),    
 POAddress2 varchar(4000),    
 POAddress3 varchar(4000),    
 POCode varchar(4000),    
 POCityID varchar(4000),    
 POStateID varchar(4000),    
 POCountryID varchar(4000),    
 JobDiscr varchar(4000),    
 SendEmail tinyint,    
 SendSMS tinyint,    
 title varchar(4000),    
 location  varchar(4000),    
 reviewername varchar(4000),    
 JobDepartmentString varchar(4000),    
 MaritalStatusString varchar(4000),    
 BusCell varchar(4000),    
 Dependants varchar(4000),    
 Appr1 int,    
 Appr1String varchar(4000),    
 Appr2 int,    
 Appr2String varchar(4000),    
 Appr3 int,    
 Appr3String varchar(4000),    
 Appr1ClaimsString varchar(4000),    
 Appr2ClaimsString varchar(4000),    
 Appr3ClaimsString varchar(4000),    
 NickName varchar(4000),    
 TaxOffice varchar(4000),    
 TaxRefNo varchar(4000),    
 NKAddress1 varchar(4000),    
 NKAddress2 varchar(4000),    
 NKAddress3 varchar(4000),    
 NKCode varchar(4000),    
 NKCityID varchar(4000),    
 NKStateID varchar(4000),    
 NKCountryID varchar(4000),    
 CountryOfIssue int,    
 CountryOfIssueString varchar(4000),    
 MaritalStatus int,    
 SpouseName varchar(4000),    
 BusinessEmail varchar(4000),    
 BusinessEmail2 varchar(4000),    
 JobDepartment int,    
 OccCat int,    
 OccCatString varchar(4000),    
 OccLevelString varchar(4000),    
 OccLevel int,    
 PassportNum varchar(4000),    
 DateEmployed datetime,    
 Departmentid int,    
 DepName varchar(4000),    
 position int,    
 PositionName varchar(4000),    
 AccountNum varchar(4000),    
 MiSkillLastUpdate datetime,    
 Citizenship int,    
 CitizenshipString  varchar(4000),     
 PhysicallyDisabledString  varchar(4000),    
 Ethnicity int,    
 EthnicityString  varchar(4000),    
 Gender int,    
 GenderString  varchar(4000),    
 isContract bit,    
 ModifiedBy varchar(4000),    
 NoOfChildren  varchar(4000),    
 Relationship varchar(4000),    
 PhysicallyDisabled int,    
 SupplierID int,    
 TerminationDate datetime,    
 SName varchar(4000),    
 SName2 varchar(4000),    
 SCell varchar(4000),    
 sCell2 varchar(4000),    
 sEmail varchar(4000),    
 sEmail2 varchar(4000),    
 BirthDate datetime,    
 DateCreated datetime,    
 DateModified datetime,    
 isActive bit,    
 StaffPic varchar(4000),    
 StaffSilo varchar(4000),    
 StaffType varchar(4000),    
 Appr1Picture varchar(4000),    
 Appr2Picture varchar(4000),    
 Appr3Picture varchar(4000),    
 CAppr1Picture varchar(4000),    
 CAppr2Picture varchar(4000),    
 CAppr3Picture varchar(4000),    
 PaypointName varchar(4000),    
 Accountname varchar(4000),    
 BranchName varchar(4000),    
 BranchCode varchar(4000),    
 AccountType varchar(4000),  
 PositionTypeName varchar(4000),  
 JobRoleName varchar(8000),  
 PreferredLanguage1Name varchar(4000),  
 PreferredLanguage2Name varchar(4000),  
 ForeignNationalName varchar(4000),  
 IBANNumber varchar(4000),  
 SwiftCode varchar(4000)  
)    
    
Insert Into #TEMP    
    
select     
s.StaffID,    
s.Initials,    
s.Firstname,    
s.FullName,    
s.StaffNum,    
s.isActive as Active,    
s.IDNum,    
s.Tel,    
s.Cell,    
s.Email,    
spha.Address1,    
spha.Address2,    
spha.Address3,    
spha.Code,    
spha.City CityID,    
spha.Region StateID,    
spha.Country CountryID,    
spa.Address1 POAddress1,    
s.Surname,    
spa.Address2 POAddress2,    
spa.Address3 POAddress3,    
spa.Code POCode,    
spa.City POCityID,    
spa.Region POStateID,    
spa.Country POCountryID,    
s.JobDiscr,    
s.SendEmail,    
s.SendSMS,    
s.title,    
(CASE ISNUMERIC(s.location) WHEN 1 THEN (select Value from Lookup where LookupID = s.location) ELSE null END) as location,    
(CASE ISNUMERIC(s.reviewername) WHEN 1 THEN (select Firstname +' '+Surname from Staff where StaffID = s.reviewername) ELSE null END) as reviewername,    
ll.Value as JobDepartmentString,    
mat.Value as MaritalStatusString,    
s.BusCell,    
s.Dependant,    
s.Appr1,    
appr1.Firstname +' '+appr1.Surname as Appr1String,    
s.Appr2,    
appr2.Firstname +' '+appr2.Surname as Appr2String,    
s.Appr3,    
appr3.Firstname +' '+appr3.Surname as Appr3String,    
cappr1.Firstname +' '+cappr1.Surname as Appr1ClaimsString,    
cappr2.Firstname +' '+cappr2.Surname as Appr2ClaimsString,    
cappr3.Firstname +' '+cappr3.Surname as Appr3ClaimsString,    
s.NickName,    
s.TaxOffice,    
s.TaxRefNo,    
s.NKAddress1,    
s.NKAddress2,    
s.NKAddress3,    
s.NKCode,    
s.NKCityID,    
s.NKCountryID as NKStateID,    
s.NKCountryID,    
s.CountryOfIssue,    
CI.Value as CountryOfIssueString,    
s.MaritalStatus,    
s.SpouseName,    
s.BusinessEmail,    
s.BusinessEmail2,    
s.JobDepartment,    
s.OccCat,    
OC.Value as OccCatString,    
OL.Value as OccLevelString,    
s.OccLevel,    
s.PassportNum,    
s.DateEmployed,    
s.Departmentid,    
D.Value as DepName,    
s.position,    
l.Value as PositionName,    
s.AccountNum,    
s.MiSkillsLastUpdate,    
s.Citizenship,    
C.Value as CitizenshipString,    
PD.Value as PhysicallyDisabledString,    
s.Ethnicity,    
ET.Value as EthnicityString,     
s.Gender,    
G.Value as GenderString,    
s.isContract,    
s.ModifiedBy,    
s.NoOfChildren,    
s.Relationship,    
s.PhysicallyDisabled,    
s.SupplierID,    
CASE WHEN s.TerminationDate < '1970-01-01' THEN NULL ELSE S.TerminationDate END as [TerminationDate],    
s.SName,    
s.sName2 as SName2,    
s.SCell as Kin1Cell,    
s.sCell2 as Kin2Cell,    
s.sEmail as Kin1Email,    
s.sEmail2 as Kin2Email,    
s.BirthDate,    
s.DateCreated,    
s.DateModified,    
s.isActive,    
s.StaffPicture,    
ST.Value as StaffSilo,    
(CASE WHEN ISNULL(s.ispermanent,0) = 1 THEN 'Permanent' ELSE '' END) +     
(CASE WHEN ISNULL(s.IsContractor,0) = 1 THEN (CASE WHEN ISNULL(s.ispermanent,0) = 1 THEN ', ' ELSE '' END) + 'Contractor' ELSE '' END) +     
(CASE WHEN ISNULL(s.isOther,0) = 1 THEN (CASE WHEN ISNULL(s.ispermanent,0) = 1 OR ISNULL(s.IsContractor,0) = 1 THEN ', ' ELSE '' END) + 'Other' ELSE '' END) AS StaffType,    
appr1.StaffPicture as Appr1Picture,    
appr2.StaffPicture as Appr2Picture,    
appr3.StaffPicture as Appr3Picture,    
cappr1.StaffPicture as CAppr1Picture,    
cappr2.StaffPicture as CAppr2Picture,    
cappr3.StaffPicture as CAppr3Picture,    
pp.Value as PaypointName,    
s.Accountname,    
s.BranchName,    
s.BranchCode,    
ACT.Value AccountType,  
pt.Value as PositionTypeName,  
 [JobRoleName] = JSON_VALUE(    
       REPLACE(    
        (Select _ = ISNULL(l.Value,'') From StaffJobRoleMapping SJM Left Join Lookup l ON SJM.JobRoleID = l.LookupID Where SJM.StaffID = s.StaffID FOR JSON PATH)    
        ,'"},{"_":"',', '),'$[0]._'),  
pl1.Value PreferredLanguage1Name,  
pl2.Value PreferredLanguage2Name,  
fn.Value ForeignNationalName,  
s.IBANNumber,  
s.SwiftCode  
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
left join Lookup ST on s.StaffSiloID = ST.LookupID    
left join Lookup pp on s.PaypointID = pp.LookupID    
left join Lookup rc on s.ProjectReportCategoryID = rc.LookupID    
left join Lookup pt on s.PositionTypeId = pt.LookupID    
left join Lookup pl1 on s.PrefferedLanguage1 = pl1.LookupID    
left join Lookup pl2 on s.PrefferedLanguage2 = pl2.LookupID    
left join Lookup fn on s.ForeignNationalID = fn.LookupID  
left join (select StaffID, Address1, Address2, Address3, Code, City, Region, Country from StaffAddress where AddressType = 'Physical Address')spha on s.StaffID = spha.StaffID    
left join (select StaffID, Address1, Address2, Address3, Code, City, Region, Country from StaffAddress where AddressType = 'Postal Address') spa on s.StaffID = spa.StaffID    
left join (select * from staffMedical_ApprovalPending) sma on s.StaffID = sma.StaffID    
left join Lookup mat on s.MaritalStatus = mat.LookupID    
left join (select StaffID,Firstname,Surname,StaffPicture from Staff) appr1 on s.Appr1 = appr1.StaffID    
left join (select StaffID,Firstname,Surname,StaffPicture from Staff) appr2 on s.Appr2 = appr2.StaffID    
left join (select StaffID,Firstname,Surname,StaffPicture from Staff) appr3 on s.Appr3 = appr3.StaffID    
left join (select StaffID,Firstname,Surname,StaffPicture from Staff) cappr1 on s.ClaimAppr1 = cappr1.StaffID    
left join (select StaffID,Firstname,Surname,StaffPicture from Staff) cappr2 on s.ClaimAppr2 = cappr2.StaffID    
left join (select StaffID,Firstname,Surname,StaffPicture from Staff) cappr3 on s.ClaimAppr3 = cappr3.StaffID    
where (@DateEmployed IS NULL OR CAST(DateEmployed as DATE) >= @DateEmployed)    
and (@DateEmployedTo IS NULL OR CAST(DateEmployed as DATE) <= @DateEmployedTo)    
and (@DateTerminated IS NULL OR CAST(TerminationDate as DATE) >= @DateTerminated)    
and (@DateTerminatedTo IS NULL OR CAST(TerminationDate as DATE) <= @DateTerminatedTo)    
and (@StaffMember IS NULL OR (ISNULL(s.Firstname+' ','')+ISNULL(s.Surname,'')) like '%'+ @StaffMember + '%')    
and (@Wildcard IS NULL OR (ISNULL(s.Firstname+' ','')+ISNULL(s.Surname,'')) like '%'+ @Wildcard + '%' OR s.StaffNum like '%'+ @Wildcard + '%'    
 OR DepName like '%'+ @Wildcard + '%' OR ll.Value like '%'+ @Wildcard + '%' OR IDNum like '%'+ @Wildcard + '%'    
  OR JobDiscr like '%'+ @Wildcard + '%' OR l.Value like '%'+ @Wildcard + '%' OR rc.Value like '%'+ @Wildcard + '%'    
   OR ET.Value like '%'+ @Wildcard + '%' OR pp.Value like '%'+ @Wildcard + '%' OR location like '%'+ @Wildcard + '%'    
    OR pt.Value like '%'+ @Wildcard + '%' OR ST.Value like '%'+ @Wildcard + '%')    
and (@StaffNum IS NULL OR S.StaffNum like '%'+ @StaffNum + '%')    
and (@JobPositionList is null or @JobPositionList = '' OR CharIndex(',' + convert(varchar,s.position ) +',' ,  ',' + @JobPositionList + ',') > 0)    
and (@DepartmentList is null or @DepartmentList = '' OR CharIndex(',' + convert(varchar,s.JobDepartment ) +',' ,  ',' + @DepartmentList + ',') > 0)    
and (@StaffSiloList is null or @StaffSiloList = '' OR CharIndex(',' + convert(varchar,s.StaffTypeID ) +',' ,  ',' + @StaffSiloList + ',') > 0)    
and (@JobRoleList is null or @JobRoleList = '' OR s.StaffID IN (select StaffID from @tblJobRoleStaff))    
AND (@StaffTypeList IS NULL or @StaffTypeList = ''    
OR (CASE WHEN CharIndex(',' + '1' +',' ,  ',' + @StaffTypeList + ',') > 0 THEN ISNULL(ispermanent,0) ELSE 0 END) = 1    
OR (CASE WHEN CharIndex(',' + '2' +',' ,  ',' + @StaffTypeList + ',') > 0 THEN ISNULL(IsContractor,0) ELSE 0 END)  = 1    
OR (CASE WHEN CharIndex(',' + '3' +',' ,  ',' + @StaffTypeList + ',') > 0 THEN ISNULL(isOther,0) ELSE 0 END) = 1    
)    
and (@IsAdmin = 1 OR @IsHRManager = 1 OR s.StaffID IN (select StaffID from @tblStaffIDs))    
and (@DivisionList is null or @DivisionList = '' OR CharIndex(',' + convert(varchar,s.Departmentid ) +',' ,  ',' + @DivisionList + ',') > 0)    
and (@IDPassportNo IS NULL OR @IDPassportNo = '' OR (s.IDNum) like '%'+ @IDPassportNo + '%' OR (s.PassportNum) like '%'+ @IDPassportNo + '%' )    
and (@ContactNo IS NULL OR @ContactNo = '' OR (s.Tel) like '%'+ @ContactNo + '%' OR (Cell) like '%'+ @ContactNo + '%' OR (s.BusCell) like '%'+ @ContactNo + '%')    
and (@GenderList is null or @GenderList = '' OR CharIndex(',' + convert(varchar,s.Gender ) +',' ,  ',' + @GenderList + ',') > 0)    
and (@PhysicallyDisabledList is null or @PhysicallyDisabledList = '' OR CharIndex(',' + convert(varchar,s.PhysicallyDisabled ) +',' ,  ',' + @PhysicallyDisabledList + ',') > 0)    
and (@ReportCategoryList is null or @ReportCategoryList = '' OR CharIndex(',' + convert(varchar,s.ProjectReportCategoryID ) +',' ,  ',' + @ReportCategoryList + ',') > 0)    
and (@RaceList is null or @RaceList = '' OR CharIndex(',' + convert(varchar,s.Ethnicity ) +',' ,  ',' + @RaceList + ',') > 0)    
and (@LocationList is null or @LocationList = '' OR CharIndex(',' + convert(varchar,s.HRLocation) +',' ,  ',' + @LocationList + ',') > 0)    
and (@PaypointList is null or @PaypointList = '' OR CharIndex(',' + convert(varchar,s.PaypointID ) +',' ,  ',' + @PaypointList + ',') > 0)    
and (@StaffIDs is null or @StaffIDs = '' OR CharIndex(',' + convert(varchar,s.StaffID ) +',' ,  ',' + @StaffIDs + ',') > 0)  
and (@PreferredLanguageList is null or @PreferredLanguageList = '' OR (CharIndex(',' + convert(varchar,s.PrefferedLanguage1 ) +',' ,  ',' + @PreferredLanguageList + ',') > 0  
 OR CharIndex(',' + convert(varchar,s.PrefferedLanguage2 ) +',' ,  ',' + @PreferredLanguageList + ',') > 0))  
and (@ForeignNationalList is null or @ForeignNationalList = '' OR CharIndex(',' + convert(varchar,s.ForeignNationalID ) +',' ,  ',' + @ForeignNationalList + ',') > 0)   
  
insert into #StaffView    
(StaffID,Initials,Firstname,FullName,StaffNum,Active,IDNum,Tel,Cell,Email,Address1,Address2,Address3,Code,CityID,StateID,CountryID,POAddress1,Surname,POAddress2,    
POAddress3,POCode,POCityID,POStateID,POCountryID,JobDiscr,SendEmail,SendSMS,title ,location ,reviewername,JobDepartmentString,MaritalStatusString,BusCell,Dependants,    
Appr1,Appr1String,Appr2,Appr2String,Appr3,Appr3String,Appr1ClaimsString,Appr2ClaimsString,Appr3ClaimsString,NickName,TaxOffice,TaxRefNo ,NKAddress1,NKAddress2,    
NKAddress3,NKCode,NKCityID,NKStateID,NKCountryID,CountryOfIssue,CountryOfIssueString,MaritalStatus,SpouseName,BusinessEmail,BusinessEmail2,JobDepartment,OccCat,    
OccCatString,OccLevelString,OccLevel,PassportNum,DateEmployed,Departmentid,DepName,position,PositionName,AccountNum,MiSkillLastUpdate,Citizenship,    
CitizenshipString,PhysicallyDisabledString,Ethnicity,EthnicityString,Gender,GenderString,isContract,ModifiedBy,NoOfChildren,Relationship,PhysicallyDisabled,SupplierID,    
TerminationDate,SName,SName2,SCell,sCell2,sEmail,sEmail2,BirthDate,DateCreated,DateModified,isActive,StaffPic,StaffSilo,StaffType,Appr1Picture,Appr2Picture,Appr3Picture,    
CAppr1Picture,CAppr2Picture,CAppr3Picture,PaypointName,Accountname,BranchName,BranchCode,AccountType,PositionTypeName,JobRoleName,PreferredLanguage1Name,PreferredLanguage2Name,  
ForeignNationalName,IBANNumber,SwiftCode)    
select StaffID, Initials,isNull(Firstname,'') as Firstname,FullName,    
StaffNum,Active,IDNum,Tel,Cell,Email,Address1,Address2,Address3,Code,CityID,StateID,CountryID,POAddress1,isNull(Surname,'') as Surname,    
POAddress2,POAddress3,POCode,POCityID,POStateID,POCountryID,JobDiscr,SendEmail,SendSMS,title,location,reviewername,JobDepartmentString,MaritalStatusString,    
BusCell,Dependants,Appr1,Appr1String,Appr2,Appr2String,Appr3,Appr3String,Appr1ClaimsString,Appr2ClaimsString,Appr3ClaimsString,NickName,TaxOffice,TaxRefNo,    
NKAddress1,NKAddress2,NKAddress3,NKCode,NKCityID,NKStateID,NKCountryID,CountryOfIssue,CountryOfIssueString,MaritalStatus,SpouseName,BusinessEmail,BusinessEmail2,    
JobDepartment,OccCat,OccCatString,OccLevelString,OccLevel,PassportNum,DateEmployed,Departmentid,DepName,position,PositionName,AccountNum,MiSkillLastUpdate,    
Citizenship,CitizenshipString, PhysicallyDisabledString,Ethnicity,EthnicityString,Gender,GenderString,isContract,ModifiedBy,NoOfChildren,Relationship,    
PhysicallyDisabled,SupplierID,TerminationDate,SName,SName2,SCell,sCell2,sEmail,sEmail2,BirthDate,DateCreated,DateModified,isActive,StaffPic,    
StaffSilo,StaffType,Appr1Picture,Appr2Picture,Appr3Picture,CAppr1Picture,CAppr2Picture,CAppr3Picture,PaypointName,Accountname,BranchName,BranchCode,AccountType,  
PositionTypeName,JobRoleName,PreferredLanguage1Name,PreferredLanguage2Name,ForeignNationalName,IBANNumber,SwiftCode  
FROM #TEMP    
where (@isActive IS NULL OR ISNULL(isActive,0) = @isActive)    
ORDER BY StaffID DESC    
OFFSET @Start ROWS FETCH NEXT @Length ROWS ONLY    
    
DECLARE @DynamicSQL AS NVARCHAR (1000)    
DECLARE @Colname AS VARCHAR(100)    
    
SET @Colname =    
CASE ISNULL(@SortBy,0)    
                     WHEN 1 THEN 'FullName'    
                     WHEN 2 THEN 'StaffNum'    
                     WHEN 3 THEN 'PositionName '    
                     WHEN 4 THEN 'AccountNum'    
                     WHEN 5 THEN 'isActive'    
                     WHEN 6 THEN 'Address1'    
                     WHEN 7 THEN 'Address2'    
                     WHEN 8 THEN 'Address3'    
                     WHEN 9 THEN 'Appr1String'    
                     WHEN 10 THEN 'Appr2String'    
                     WHEN 11 THEN 'Appr3String'    
                     WHEN 12 THEN 'BirthDate'    
                     WHEN 13 THEN 'JobDepartmentString'    
                     WHEN 14 THEN 'BusCell'    
      WHEN 15 THEN 'BusinessEmail'    
                     WHEN 16 THEN 'BusinessEmail2'    
      WHEN 17 THEN 'Tel'    
      WHEN 18 THEN 'Cell'    
      WHEN 19 THEN 'CitizenshipString'    
      WHEN 20 THEN 'CityID'    
      WHEN 21 THEN 'Appr1ClaimsString'    
                     WHEN 22 THEN 'Appr2ClaimsString'    
                     WHEN 23 THEN 'Appr3ClaimsString'    
                     WHEN 24 THEN 'Code'    
     WHEN 25 THEN 'CountryID'    
      WHEN 26 THEN 'CountryOfIssueString'    
      WHEN 27 THEN 'DateCreated'    
      WHEN 28 THEN 'DateModified'    
      WHEN 29 THEN 'Dependants'    
      WHEN 30 THEN 'PositionName'    
      WHEN 31 THEN 'Email'    
      WHEN 32 THEN 'EthnicityString'    
      WHEN 33 THEN 'GenderString'    
      WHEN 34 THEN 'Tel'    
      WHEN 35 THEN 'IDNum'    
      WHEN 36 THEN 'Initials'    
      WHEN 37 THEN 'isContract'    
      WHEN 38 THEN 'JobDiscr'    
      WHEN 39 THEN 'location'    
      WHEN 40 THEN 'MaritalStatusString'    
      WHEN 41 THEN 'MiSkillsLastUpdate'    
      WHEN 42 THEN 'ModifiedBy'    
      WHEN 43 THEN 'NKAddress1'    
      WHEN 44 THEN 'NKAddress2'    
      WHEN 45 THEN 'NKAddress3'    
      WHEN 46 THEN 'NKCode'    
      WHEN 47 THEN 'NKCityID'    
      WHEN 48 THEN 'NKCountryID'    
      WHEN 49 THEN 'NKStateID'    
      WHEN 50 THEN 'NoOfChildren'    
      WHEN 51 THEN 'OccLevelString'    
      WHEN 52 THEN 'OccCatString'    
      WHEN 53 THEN 'PassportNum'    
      WHEN 54 THEN 'Relationship'    
      WHEN 55 THEN 'PhysicallyDisabledString'    
      WHEN 56 THEN 'POAddress1'    
      WHEN 57 THEN 'POAddress2'    
      WHEN 58 THEN 'POAddress3'    
      WHEN 59 THEN 'POCityID'    
      WHEN 60 THEN 'POCode'    
      WHEN 61 THEN 'POCountryID'    
      WHEN 62 THEN 'POStateID'    
      WHEN 63 THEN 'NickName'    
      WHEN 64 THEN 'reviewername'    
      WHEN 65 THEN 'SendEmail'    
      WHEN 66 THEN 'SendSMS'    
      WHEN 67 THEN 'StateID'    
      WHEN 68 THEN 'SupplierID'    
      WHEN 69 THEN 'TaxOffice'    
      WHEN 70 THEN 'TaxRefNo'    
      WHEN 71 THEN 'TerminationDate'    
      WHEN 72 THEN 'title'    
      WHEN 73 THEN 'DateEmployed'    
      WHEN 74 THEN 'DepName'    
      WHEN 75 THEN 'SName'    
      WHEN 76 THEN 'SName2'    
      WHEN 77 THEN 'SCell'    
      WHEN 78 THEN 'sCell2'    
      WHEN 79 THEN 'sEmail'    
      WHEN 80 THEN 'sEmail2'    
      WHEN 81 THEN 'SpouseName'    
      WHEN 82 THEN 'StaffID'    
      WHEN 83 THEN 'StaffType'    
      WHEN 84 THEN 'StaffSilo'    
      WHEN 85 THEN 'Firstname'    
      WHEN 86 THEN 'Surname'    
      WHEN 87 THEN 'FullName'    
      WHEN 88 THEN 'PaypointName'    
      WHEN 89 THEN 'Accountname'    
      WHEN 90 THEN 'BranchName'    
      WHEN 91 THEN 'BranchCode'    
      WHEN 92 THEN 'AccountType'    
   WHEN 93 THEN 'PositionTypeName'    
    WHEN 94 THEN 'JobRoleName'    
     WHEN 97 THEN 'PreferredLanguage1Name'    
  WHEN 98 THEN 'PreferredLanguage2Name'  
  WHEN 99 THEN 'ForeignNationalName'  
  WHEN 100 THEN 'IBANNumber'  
  WHEN 101 THEN 'SwiftCode'  
                     WHEN 0 THEN 'StaffID' END    
    
SET @DynamicSQL = 'UPDATE #StaffView SET [RowNumber] = R FROM(SELECT StaffID, ROW_NUMBER() OVER (ORDER BY ' + @Colname + ' ' + ISNULL(@SortOrder,'desc') + ') AS R FROM #StaffView) AS A WHERE A.StaffID = #StaffView.StaffID'    
    
EXEC sp_executesql @DynamicSQL    
    
Declare @Count int=0    
select @Count=COUNT(StaffID) from #TEMP    
    
Declare @RCount int=0    
select @RCount=COUNT(StaffID) from #TEMP where    
(@isActive IS NULL OR ISNULL(isActive,0) = @isActive)    
    
--Division Count    
Declare @DivCount int=0    
select @DivCount= COUNT(DISTINCT DepName) from #TEMP    
    
    
--Business Unit Count    
Declare @BusCount int=0    
select  @BusCount=COUNT(DISTINCT JobDepartmentString) from #TEMP    
    
Update #StaffView    
Set [RowCount] = @RCount    
    
SELECT t.*    
FROM #StaffView t    
ORDER BY [RowNumber]    
    
Declare @StatusViewColumn Table    
(    
StatusID int,    
Color nvarchar(max),    
Position int    
)    
    
insert into @StatusViewColumn    
select StatusID,StatusColor,Position from StatusViewColumn    
where UserID=@UserID and ClassType='StaffStatus' and isListStatus=1 and isHidden != 1    
order by Position    
    
Declare @UserCount int=0    
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)    
if @UserCount = 0    
BEGIN    
insert into @StatusViewColumn    
select StatusID,StatusColor,Position from StatusViewColumn    
where RoleID=@RoleID and ClassType='StaffStatus' and isListStatus=1 and isHidden != 1    
order by Position    
END    
    
select SL.StatusID,    
(Case WHEN SL.StatusID=0 or SL.StatusID=-1 or SL.StatusID=-2 THEN CAST(SL.Value AS decimal) ELSE ISNULL(SLCOUNT.Value,0) END) as Value,    
SL.Status as Status,ISNULL(SLCOUNT.Count, SL.Count) as Count,    
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from    
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='StaffStatus'    
union select 0 as StatusID,ISNULL(@Count,0) as Count, 'Total Staff' as Status,0 as Value    
union select -1 as StatusID,ISNULL(@DivCount,0) as Count, 'Total Division' as Status,0 as Value    
union select -2 as StatusID,ISNULL(@BusCount,0) as Count, 'Total Business Unit' as Status,0 as Value) SL    
JOIN @StatusViewColumn SVC    
ON SL.StatusID = SVC.StatusID    
lEFT JOIN (    
Select Count(StaffID) as Count,0 as Value,iif(isnull(Active,0)=0,'Inactive','Active') Status from #TEMP    
    
Group by isnull(Active,0)    
) SLCOUNT    
ON SL.Status=SLCOUNT.Status    
    
DROP TABLE #TEMP    
DROP TABLE #StaffView    
    
END
GO