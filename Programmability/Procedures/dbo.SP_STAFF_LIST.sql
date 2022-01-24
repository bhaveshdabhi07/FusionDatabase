SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_STAFF_LIST](
@Start AS INT,
@Length AS INT,
@SortBy as int,
@SortOrder as Nvarchar(max),
@RoleID AS INT,
@UserID AS INT,
@StaffMember as Nvarchar(max),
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
@PaypointList as Nvarchar(max) = null
)
AS
--------------------------------------------
--Created By : 
--Created Date :
--Modified by :  Bhavesh Dabhi
--Modified Date : 10/03/2021
--Comments :	Resolved the issue of filter
--------------------------------------------
BEGIN
Declare @Count int=0
--Staff Count
select @Count=COUNT(StaffID) from V_GET_STAFF_LIST
where (@DateEmployed IS NULL OR CAST(DateEmployed as DATE) >= @DateEmployed)
and (@DateEmployedTo IS NULL OR CAST(DateEmployed as DATE) <= @DateEmployedTo)
and (@DateTerminated IS NULL OR CAST(TerminationDate as DATE) >= @DateTerminated)
and (@DateTerminatedTo IS NULL OR CAST(TerminationDate as DATE) <= @DateTerminatedTo)
and (@StaffMember IS NULL OR (ISNULL(Firstname+' ','')+ISNULL(Surname,'')) like '%'+ @StaffMember + '%')
--and (@Approver IS NULL OR (ISNULL(Firstname+' ','')+ISNULL(Surname,'')) like '%'+ @StaffMember + '%')
and (@StaffNum IS NULL OR StaffNum like '%'+ @StaffNum + '%')
and (@JobPositionList is null or @JobPositionList = '' OR CharIndex(',' + convert(varchar,position ) +',' ,  ',' + @JobPositionList + ',') > 0)
and (@DepartmentList is null or @DepartmentList = '' OR CharIndex(',' + convert(varchar,JobDepartment ) +',' ,  ',' + @DepartmentList + ',') > 0)
and (@StaffSiloList is null or @StaffSiloList = '' OR CharIndex(',' + convert(varchar,StaffTypeID ) +',' ,  ',' + @StaffSiloList + ',') > 0)
AND (@StaffTypeList IS NULL or @StaffTypeList = ''
OR (CASE WHEN CharIndex(',' + '1' +',' ,  ',' + @StaffTypeList + ',') > 0 THEN ISNULL(ispermanent,0) ELSE 0 END) = 1
OR (CASE WHEN CharIndex(',' + '2' +',' ,  ',' + @StaffTypeList + ',') > 0 THEN ISNULL(IsContractor,0) ELSE 0 END)  = 1
OR (CASE WHEN CharIndex(',' + '3' +',' ,  ',' + @StaffTypeList + ',') > 0 THEN ISNULL(isOther,0) ELSE 0 END) = 1
)
and (@DivisionList is null or @DivisionList = '' OR CharIndex(',' + convert(varchar,Departmentid ) +',' ,  ',' + @DivisionList + ',') > 0)
and (@isActive IS NULL OR ISNULL(isActive,0) = @isActive)
and (@IDPassportNo IS NULL OR @IDPassportNo = '' OR (IDNum) like '%'+ @IDPassportNo + '%' OR (PassportNum) like '%'+ @IDPassportNo + '%' )
and (@ContactNo IS NULL OR @ContactNo = '' OR (Tel) like '%'+ @ContactNo + '%' OR (Cell) like '%'+ @ContactNo + '%' OR (BusCell) like '%'+ @ContactNo + '%')
and (@GenderList is null or @GenderList = '' OR CharIndex(',' + convert(varchar,Gender ) +',' ,  ',' + @GenderList + ',') > 0)
and (@PhysicallyDisabledList is null or @PhysicallyDisabledList = '' OR CharIndex(',' + convert(varchar,PhysicallyDisabled ) +',' ,  ',' + @PhysicallyDisabledList + ',') > 0)
and (@ReportCategoryList is null or @ReportCategoryList = '' OR CharIndex(',' + convert(varchar,ProjectReportCategoryID ) +',' ,  ',' + @ReportCategoryList + ',') > 0)
and (@RaceList is null or @RaceList = '' OR CharIndex(',' + convert(varchar,Ethnicity ) +',' ,  ',' + @RaceList + ',') > 0)
and (@LocationList is null or @LocationList = '' OR CharIndex(',' + convert(varchar,LocationID ) +',' ,  ',' + @LocationList + ',') > 0)
and (@PaypointList is null or @PaypointList = '' OR CharIndex(',' + convert(varchar,PaypointID ) +',' ,  ',' + @PaypointList + ',') > 0)
and (@StaffIDs is null or @StaffIDs = '' OR CharIndex(',' + convert(varchar,StaffID ) +',' ,  ',' + @StaffIDs + ',') > 0)

--Division Count
Declare @DivCount int=0
select @DivCount= COUNT(DISTINCT DepName) from V_GET_STAFF_LIST
where (@DateEmployed IS NULL OR CAST(DateEmployed as DATE) >= @DateEmployed)
and (@DateEmployedTo IS NULL OR CAST(DateEmployed as DATE) <= @DateEmployedTo)
and (@DateTerminated IS NULL OR CAST(TerminationDate as DATE) >= @DateTerminated)
and (@DateTerminatedTo IS NULL OR CAST(TerminationDate as DATE) <= @DateTerminatedTo)
and (@StaffMember IS NULL OR (ISNULL(Firstname+' ','')+ISNULL(Surname,'')) like '%'+ @StaffMember + '%')
--and (@Approver IS NULL OR (ISNULL(Firstname+' ','')+ISNULL(Surname,'')) like '%'+ @StaffMember + '%')
and (@StaffNum IS NULL OR StaffNum like '%'+ @StaffNum + '%')
and (@JobPositionList is null or @JobPositionList = '' OR CharIndex(',' + convert(varchar,position ) +',' ,  ',' + @JobPositionList + ',') > 0)
and (@DepartmentList is null or @DepartmentList = '' OR CharIndex(',' + convert(varchar,JobDepartment ) +',' ,  ',' + @DepartmentList + ',') > 0)
and (@StaffSiloList is null or @StaffSiloList = '' OR CharIndex(',' + convert(varchar,StaffTypeID ) +',' ,  ',' + @StaffSiloList + ',') > 0)
AND (@StaffTypeList IS NULL or @StaffTypeList = '' 
OR (CASE WHEN CharIndex(',' + '1' +',' ,  ',' + @StaffTypeList + ',') > 0 THEN ISNULL(ispermanent,0) ELSE 0 END) = 1
OR (CASE WHEN CharIndex(',' + '2' +',' ,  ',' + @StaffTypeList + ',') > 0 THEN ISNULL(IsContractor,0) ELSE 0 END)  = 1
OR (CASE WHEN CharIndex(',' + '3' +',' ,  ',' + @StaffTypeList + ',') > 0 THEN ISNULL(isOther,0) ELSE 0 END) = 1
)
and (@DivisionList is null or @DivisionList = '' OR CharIndex(',' + convert(varchar,Departmentid ) +',' ,  ',' + @DivisionList + ',') > 0)
and (@isActive IS NULL OR ISNULL(isActive,0) = @isActive)
and (@IDPassportNo IS NULL OR @IDPassportNo = '' OR (IDNum) like '%'+ @IDPassportNo + '%' OR (PassportNum) like '%'+ @IDPassportNo + '%' )
and (@ContactNo IS NULL OR @ContactNo = '' OR (Tel) like '%'+ @ContactNo + '%' OR (Cell) like '%'+ @ContactNo + '%' OR (BusCell) like '%'+ @ContactNo + '%')
and (@GenderList is null or @GenderList = '' OR CharIndex(',' + convert(varchar,Gender ) +',' ,  ',' + @GenderList + ',') > 0)
and (@PhysicallyDisabledList is null or @PhysicallyDisabledList = '' OR CharIndex(',' + convert(varchar,PhysicallyDisabled ) +',' ,  ',' + @PhysicallyDisabledList + ',') > 0)
and (@ReportCategoryList is null or @ReportCategoryList = '' OR CharIndex(',' + convert(varchar,ProjectReportCategoryID ) +',' ,  ',' + @ReportCategoryList + ',') > 0)
and (@RaceList is null or @RaceList = '' OR CharIndex(',' + convert(varchar,Ethnicity ) +',' ,  ',' + @RaceList + ',') > 0)
and (@LocationList is null or @LocationList = '' OR CharIndex(',' + convert(varchar,LocationID ) +',' ,  ',' + @LocationList + ',') > 0)
and (@PaypointList is null or @PaypointList = '' OR CharIndex(',' + convert(varchar,PaypointID ) +',' ,  ',' + @PaypointList + ',') > 0)
and (@StaffIDs is null or @StaffIDs = '' OR CharIndex(',' + convert(varchar,StaffID ) +',' ,  ',' + @StaffIDs + ',') > 0)


--Business Unit Count
Declare @BusCount int=0
select  @BusCount=COUNT(DISTINCT JobDepartmentString) from V_GET_STAFF_LIST
where (@DateEmployed IS NULL OR CAST(DateEmployed as DATE) >= @DateEmployed)
and (@DateEmployedTo IS NULL OR CAST(DateEmployed as DATE) <= @DateEmployedTo)
and (@DateTerminated IS NULL OR CAST(TerminationDate as DATE) >= @DateTerminated)
and (@DateTerminatedTo IS NULL OR CAST(TerminationDate as DATE) <= @DateTerminatedTo)
and (@StaffMember IS NULL OR (ISNULL(Firstname+' ','')+ISNULL(Surname,'')) like '%'+ @StaffMember + '%')
--and (@Approver IS NULL OR (ISNULL(Firstname+' ','')+ISNULL(Surname,'')) like '%'+ @StaffMember + '%')
and (@StaffNum IS NULL OR StaffNum like '%'+ @StaffNum + '%')
and (@JobPositionList is null or @JobPositionList = '' OR CharIndex(',' + convert(varchar,position ) +',' ,  ',' + @JobPositionList + ',') > 0)
and (@DepartmentList is null or @DepartmentList = '' OR CharIndex(',' + convert(varchar,JobDepartment ) +',' ,  ',' + @DepartmentList + ',') > 0)
and (@StaffSiloList is null or @StaffSiloList = '' OR CharIndex(',' + convert(varchar,StaffTypeID ) +',' ,  ',' + @StaffSiloList + ',') > 0)
AND (@StaffTypeList IS NULL or @StaffTypeList = '' 
OR (CASE WHEN CharIndex(',' + '1' +',' ,  ',' + @StaffTypeList + ',') > 0 THEN ISNULL(ispermanent,0) ELSE 0 END) = 1
OR (CASE WHEN CharIndex(',' + '2' +',' ,  ',' + @StaffTypeList + ',') > 0 THEN ISNULL(IsContractor,0) ELSE 0 END)  = 1
OR (CASE WHEN CharIndex(',' + '3' +',' ,  ',' + @StaffTypeList + ',') > 0 THEN ISNULL(isOther,0) ELSE 0 END) = 1
)
and (@DivisionList is null or @DivisionList = '' OR CharIndex(',' + convert(varchar,Departmentid ) +',' ,  ',' + @DivisionList + ',') > 0)
and (@isActive IS NULL OR ISNULL(isActive,0) = @isActive)
and (@IDPassportNo IS NULL OR @IDPassportNo = '' OR (IDNum) like '%'+ @IDPassportNo + '%' OR (PassportNum) like '%'+ @IDPassportNo + '%' )
and (@ContactNo IS NULL OR @ContactNo = '' OR (Tel) like '%'+ @ContactNo + '%' OR (Cell) like '%'+ @ContactNo + '%' OR (BusCell) like '%'+ @ContactNo + '%')
and (@GenderList is null or @GenderList = '' OR CharIndex(',' + convert(varchar,Gender ) +',' ,  ',' + @GenderList + ',') > 0)
and (@PhysicallyDisabledList is null or @PhysicallyDisabledList = '' OR CharIndex(',' + convert(varchar,PhysicallyDisabled ) +',' ,  ',' + @PhysicallyDisabledList + ',') > 0)
and (@ReportCategoryList is null or @ReportCategoryList = '' OR CharIndex(',' + convert(varchar,ProjectReportCategoryID ) +',' ,  ',' + @ReportCategoryList + ',') > 0)
and (@RaceList is null or @RaceList = '' OR CharIndex(',' + convert(varchar,Ethnicity ) +',' ,  ',' + @RaceList + ',') > 0)
and (@LocationList is null or @LocationList = '' OR CharIndex(',' + convert(varchar,LocationID ) +',' ,  ',' + @LocationList + ',') > 0)
and (@PaypointList is null or @PaypointList = '' OR CharIndex(',' + convert(varchar,PaypointID ) +',' ,  ',' + @PaypointList + ',') > 0)
and (@StaffIDs is null or @StaffIDs = '' OR CharIndex(',' + convert(varchar,StaffID ) +',' ,  ',' + @StaffIDs + ',') > 0)


SELECT  *
FROM  (select  ROW_NUMBER() OVER (order by StaffID) AS 'RowNumber',Count(*) Over() as 'RowCount',StaffID, Initials,isNull(Firstname,'') as Firstname,FullName,
StaffNum,Active,IDNum,Tel,Cell,Email,Address1,Address2,Address3,Code,CityID,StateID,CountryID,POAddress1,isNull(Surname,'') as Surname,
POAddress2,POAddress3,POCode,POCityID,POStateID,POCountryID,JobDiscr,SendEmail,SendSMS,title,location,reviewername,JobDepartmentString,MaritalStatusString,
BusCell,DependantsNum as Dependants,Appr1,Appr1String,Appr2,Appr2String,Appr3,Appr3String,Appr1ClaimsString,Appr2ClaimsString,Appr3ClaimsString,NickName,TaxOffice,TaxRefNo,
NKAddress1,NKAddress2,NKAddress3,NKCode,NKCityID,NKStateID,NKCountryID,CountryOfIssue,CountryOfIssueString,MaritalStatus,SpouseName,BusinessEmail,BusinessEmail2,
JobDepartment,OccCat,OccCatString,OccLevelString,OccLevel,PassportNum,DateEmployed,Departmentid,DepName,position,PositionName,AccountNum,MiSkillsLastUpdate,
Citizenship,CitizenshipString, PhysicallyDisabledString,Ethnicity,EthnicityString,Gender,GenderString,isContract,ModifiedBy,NoOfChildren,Relationship,
PhysicallyDisabled,SupplierID,TerminationDate,SName,SName2,Kin1Cell as SCell,Kin2Cell AS sCell2,Kin1Email as sEmail,Kin2Email as sEmail2,BirthDate,DateCreated,DateModified,isActive,StaffPicture StaffPic,
StaffSilo,StaffType,Appr1Picture,Appr2Picture,Appr3Picture,CAppr1Picture,CAppr2Picture,CAppr3Picture,PaypointName
from V_GET_STAFF_LIST
where (@DateEmployed IS NULL OR CAST(DateEmployed as DATE) >= @DateEmployed)
and (@DateEmployedTo IS NULL OR CAST(DateEmployed as DATE) <= @DateEmployedTo)
and (@DateTerminated IS NULL OR CAST(TerminationDate as DATE) >= @DateTerminated)
and (@DateTerminatedTo IS NULL OR CAST(TerminationDate as DATE) <= @DateTerminatedTo)
and (@StaffMember IS NULL OR (ISNULL(Firstname+' ','')+ISNULL(Surname,'')) like '%'+ @StaffMember + '%')
--and (@Approver IS NULL OR (ISNULL(Firstname+' ','')+ISNULL(Surname,'')) like '%'+ @StaffMember + '%')
and (@StaffNum IS NULL OR StaffNum like '%'+ @StaffNum + '%')
and (@JobPositionList is null or @JobPositionList = '' OR CharIndex(',' + convert(varchar,position ) +',' ,  ',' + @JobPositionList + ',') > 0)
and (@DepartmentList is null or @DepartmentList = '' OR CharIndex(',' + convert(varchar,JobDepartment ) +',' ,  ',' + @DepartmentList + ',') > 0)
and (@StaffSiloList is null or @StaffSiloList = '' OR CharIndex(',' + convert(varchar,StaffTypeID ) +',' ,  ',' + @StaffSiloList + ',') > 0)
AND (@StaffTypeList IS NULL or @StaffTypeList = ''
OR (CASE WHEN CharIndex(',' + '1' +',' ,  ',' + @StaffTypeList + ',') > 0 THEN ISNULL(ispermanent,0) ELSE 0 END) = 1
OR (CASE WHEN CharIndex(',' + '2' +',' ,  ',' + @StaffTypeList + ',') > 0 THEN ISNULL(IsContractor,0) ELSE 0 END)  = 1
OR (CASE WHEN CharIndex(',' + '3' +',' ,  ',' + @StaffTypeList + ',') > 0 THEN ISNULL(isOther,0) ELSE 0 END) = 1
)
and (@DivisionList is null or @DivisionList = '' OR CharIndex(',' + convert(varchar,Departmentid ) +',' ,  ',' + @DivisionList + ',') > 0)
and (@isActive IS NULL OR ISNULL(isActive,0) = @isActive)
and (@IDPassportNo IS NULL OR @IDPassportNo = '' OR (IDNum) like '%'+ @IDPassportNo + '%' OR (PassportNum) like '%'+ @IDPassportNo + '%' )
and (@ContactNo IS NULL OR @ContactNo = '' OR (Tel) like '%'+ @ContactNo + '%' OR (Cell) like '%'+ @ContactNo + '%' OR (BusCell) like '%'+ @ContactNo + '%')
and (@GenderList is null or @GenderList = '' OR CharIndex(',' + convert(varchar,Gender ) +',' ,  ',' + @GenderList + ',') > 0)
and (@PhysicallyDisabledList is null or @PhysicallyDisabledList = '' OR CharIndex(',' + convert(varchar,PhysicallyDisabled ) +',' ,  ',' + @PhysicallyDisabledList + ',') > 0)
and (@ReportCategoryList is null or @ReportCategoryList = '' OR CharIndex(',' + convert(varchar,ProjectReportCategoryID ) +',' ,  ',' + @ReportCategoryList + ',') > 0)
and (@RaceList is null or @RaceList = '' OR CharIndex(',' + convert(varchar,Ethnicity ) +',' ,  ',' + @RaceList + ',') > 0)
and (@LocationList is null or @LocationList = '' OR CharIndex(',' + convert(varchar,LocationID ) +',' ,  ',' + @LocationList + ',') > 0)
and (@PaypointList is null or @PaypointList = '' OR CharIndex(',' + convert(varchar,PaypointID ) +',' ,  ',' + @PaypointList + ',') > 0)
and (@StaffIDs is null or @StaffIDs = '' OR CharIndex(',' + convert(varchar,StaffID ) +',' ,  ',' + @StaffIDs + ',') > 0)
) A
order by
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN (ISNULL(Firstname+' ','')+ISNULL(Surname,'')) END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN (ISNULL(Firstname+' ','')+ISNULL(Surname,'')) END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN StaffNum END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN StaffNum END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN PositionName END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN PositionName END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
            THEN AccountNum END ASC,
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
            THEN AccountNum END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
            THEN isActive END ASC,
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
            THEN isActive END DESC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'
            THEN Address1 END ASC,
      CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'
            THEN Address1 END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
            THEN Address2 END ASC,
      CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
            THEN Address2 END DESC,
CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'
            THEN Address3 END ASC,
      CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'
            THEN Address3 END DESC,
CASE WHEN @SortBy = 9 AND @SortOrder = 'ASC'
            THEN Appr1String END ASC,
      CASE WHEN @SortBy = 9 AND @SortOrder = 'DESC'
            THEN Appr1String END DESC,
CASE WHEN @SortBy = 10 AND @SortOrder = 'ASC'
            THEN Appr2String END ASC,
      CASE WHEN @SortBy = 10 AND @SortOrder = 'DESC'
            THEN Appr2String END DESC,
CASE WHEN @SortBy = 11 AND @SortOrder = 'ASC'
            THEN Appr3String END ASC,
      CASE WHEN @SortBy = 11 AND @SortOrder = 'DESC'
            THEN Appr3String END DESC,
CASE WHEN @SortBy = 12 AND @SortOrder = 'ASC'
            THEN BirthDate END ASC,
      CASE WHEN @SortBy = 12 AND @SortOrder = 'DESC'
            THEN BirthDate END DESC,
CASE WHEN @SortBy = 13 AND @SortOrder = 'ASC'
            THEN JobDepartmentString END ASC,
      CASE WHEN @SortBy = 13 AND @SortOrder = 'DESC'
            THEN JobDepartmentString END DESC,
CASE WHEN @SortBy = 14 AND @SortOrder = 'ASC'
            THEN BusCell END ASC,
      CASE WHEN @SortBy = 14 AND @SortOrder = 'DESC'
            THEN BusCell END DESC,
CASE WHEN @SortBy = 15 AND @SortOrder = 'ASC'
            THEN BusinessEmail END ASC,
CASE WHEN @SortBy = 15 AND @SortOrder = 'DESC'
            THEN BusinessEmail END DESC,
CASE WHEN @SortBy = 16 AND @SortOrder = 'ASC'
            THEN BusinessEmail2 END ASC,
CASE WHEN @SortBy = 16 AND @SortOrder = 'DESC'
            THEN BusinessEmail2 END DESC,
CASE WHEN @SortBy = 17 AND @SortOrder = 'ASC'
            THEN Tel END ASC,
CASE WHEN @SortBy = 17 AND @SortOrder = 'DESC'
            THEN Tel END DESC,
CASE WHEN @SortBy = 18 AND @SortOrder = 'ASC'
            THEN Cell END ASC,
CASE WHEN @SortBy = 18 AND @SortOrder = 'DESC'
            THEN Cell END DESC,
CASE WHEN @SortBy = 19 AND @SortOrder = 'ASC'
            THEN CitizenshipString END ASC,
CASE WHEN @SortBy = 19 AND @SortOrder = 'DESC'
            THEN CitizenshipString END DESC,
CASE WHEN @SortBy = 20 AND @SortOrder = 'ASC'
            THEN CityID END ASC,
      CASE WHEN @SortBy = 20 AND @SortOrder = 'DESC'
            THEN CityID END DESC,
CASE WHEN @SortBy = 21 AND @SortOrder = 'ASC'
            THEN Appr1ClaimsString END ASC,
      CASE WHEN @SortBy = 21 AND @SortOrder = 'DESC'
            THEN Appr1ClaimsString END DESC,
CASE WHEN @SortBy = 22 AND @SortOrder = 'ASC'
            THEN Appr2ClaimsString END ASC,
      CASE WHEN @SortBy = 22 AND @SortOrder = 'DESC'
            THEN Appr2ClaimsString END DESC,
CASE WHEN @SortBy = 23 AND @SortOrder = 'ASC'
            THEN Appr3ClaimsString END ASC,
      CASE WHEN @SortBy = 23 AND @SortOrder = 'DESC'
            THEN Appr3ClaimsString END DESC,
CASE WHEN @SortBy = 24 AND @SortOrder = 'ASC'
            THEN Code END ASC,
      CASE WHEN @SortBy = 24 AND @SortOrder = 'DESC'
            THEN Code END DESC,
CASE WHEN @SortBy = 25 AND @SortOrder = 'ASC'
            THEN CountryID END ASC,
      CASE WHEN @SortBy = 25 AND @SortOrder = 'DESC'
            THEN CountryID END DESC,
CASE WHEN @SortBy = 26 AND @SortOrder = 'ASC'
            THEN CountryOfIssueString END ASC,
      CASE WHEN @SortBy = 26 AND @SortOrder = 'DESC'
            THEN CountryOfIssueString END DESC,
CASE WHEN @SortBy = 27 AND @SortOrder = 'ASC'
            THEN DateCreated END ASC,
      CASE WHEN @SortBy = 27 AND @SortOrder = 'DESC'
            THEN DateCreated END DESC,
CASE WHEN @SortBy = 28 AND @SortOrder = 'ASC'
            THEN DateModified END ASC,
      CASE WHEN @SortBy = 28 AND @SortOrder = 'DESC'
            THEN DateModified END DESC,
CASE WHEN @SortBy = 29 AND @SortOrder = 'ASC'
            THEN Dependants END ASC,
      CASE WHEN @SortBy = 29 AND @SortOrder = 'DESC'
            THEN Dependants END DESC,
CASE WHEN @SortBy = 30 AND @SortOrder = 'ASC'
            THEN PositionName END ASC,
      CASE WHEN @SortBy = 30 AND @SortOrder = 'DESC'
            THEN PositionName END DESC,
CASE WHEN @SortBy = 31 AND @SortOrder = 'ASC'
            THEN Email END ASC,
      CASE WHEN @SortBy = 31 AND @SortOrder = 'DESC'
            THEN Email END DESC,
CASE WHEN @SortBy = 32 AND @SortOrder = 'ASC'
            THEN EthnicityString END ASC,
      CASE WHEN @SortBy = 32 AND @SortOrder = 'DESC'
            THEN EthnicityString END DESC,
CASE WHEN @SortBy = 33 AND @SortOrder = 'ASC'
            THEN GenderString END ASC,
      CASE WHEN @SortBy = 33 AND @SortOrder = 'DESC'
            THEN GenderString END DESC,
CASE WHEN @SortBy = 34 AND @SortOrder = 'ASC'
            THEN Tel END ASC,
      CASE WHEN @SortBy = 34 AND @SortOrder = 'DESC'
            THEN Tel END DESC,
CASE WHEN @SortBy = 35 AND @SortOrder = 'ASC'
            THEN IDNum END ASC,
CASE WHEN @SortBy = 35 AND @SortOrder = 'DESC'
            THEN IDNum END DESC,
CASE WHEN @SortBy = 36 AND @SortOrder = 'ASC'
            THEN Initials END ASC,
CASE WHEN @SortBy = 36 AND @SortOrder = 'DESC'
            THEN Initials END DESC,
CASE WHEN @SortBy = 37 AND @SortOrder = 'ASC'
            THEN isContract END ASC,
CASE WHEN @SortBy = 37 AND @SortOrder = 'DESC'
            THEN isContract END DESC,
CASE WHEN @SortBy = 38 AND @SortOrder = 'ASC'
            THEN JobDiscr END ASC,
CASE WHEN @SortBy = 38 AND @SortOrder = 'DESC'
            THEN JobDiscr END DESC,
CASE WHEN @SortBy = 39 AND @SortOrder = 'ASC'
            THEN location END ASC,
CASE WHEN @SortBy = 39 AND @SortOrder = 'DESC'
            THEN location END DESC,
CASE WHEN @SortBy = 40 AND @SortOrder = 'ASC'
            THEN MaritalStatusString END ASC,
      CASE WHEN @SortBy = 40 AND @SortOrder = 'DESC'
            THEN MaritalStatusString END DESC,
CASE WHEN @SortBy = 41 AND @SortOrder = 'ASC'
            THEN MiSkillsLastUpdate END ASC,
      CASE WHEN @SortBy = 41 AND @SortOrder = 'DESC'
            THEN MiSkillsLastUpdate END DESC,
CASE WHEN @SortBy = 42 AND @SortOrder = 'ASC'
            THEN ModifiedBy END ASC,
      CASE WHEN @SortBy = 42 AND @SortOrder = 'DESC'
            THEN ModifiedBy END DESC,
CASE WHEN @SortBy = 43 AND @SortOrder = 'ASC'
            THEN NKAddress1 END ASC,
      CASE WHEN @SortBy = 43 AND @SortOrder = 'DESC'
            THEN NKAddress1 END DESC,
CASE WHEN @SortBy = 44 AND @SortOrder = 'ASC'
            THEN NKAddress2 END ASC,
      CASE WHEN @SortBy = 44 AND @SortOrder = 'DESC'
            THEN NKAddress2 END DESC,
CASE WHEN @SortBy = 45 AND @SortOrder = 'ASC'
            THEN NKAddress3 END ASC,
      CASE WHEN @SortBy = 45 AND @SortOrder = 'DESC'
            THEN NKAddress3 END DESC,
CASE WHEN @SortBy = 46 AND @SortOrder = 'ASC'
            THEN NKCode END ASC,
      CASE WHEN @SortBy = 46 AND @SortOrder = 'DESC'
            THEN NKCode END DESC,
CASE WHEN @SortBy = 47 AND @SortOrder = 'ASC'
            THEN NKCityID END ASC,
      CASE WHEN @SortBy = 47 AND @SortOrder = 'DESC'
            THEN NKCityID END DESC,
CASE WHEN @SortBy = 48 AND @SortOrder = 'ASC'
            THEN NKCountryID END ASC,
      CASE WHEN @SortBy = 48 AND @SortOrder = 'DESC'
            THEN NKCountryID END DESC,
CASE WHEN @SortBy = 49 AND @SortOrder = 'ASC'
            THEN NKStateID END ASC,
      CASE WHEN @SortBy = 49 AND @SortOrder = 'DESC'
            THEN NKStateID END DESC,
CASE WHEN @SortBy = 50 AND @SortOrder = 'ASC'
            THEN NoOfChildren END ASC,
      CASE WHEN @SortBy = 50 AND @SortOrder = 'DESC'
            THEN NoOfChildren END DESC,
CASE WHEN @SortBy = 51 AND @SortOrder = 'ASC'
            THEN OccLevelString END ASC,
      CASE WHEN @SortBy = 51 AND @SortOrder = 'DESC'
            THEN OccLevelString END DESC,
CASE WHEN @SortBy = 52 AND @SortOrder = 'ASC'
            THEN OccCatString END ASC,
      CASE WHEN @SortBy = 52 AND @SortOrder = 'DESC'
            THEN OccCatString END DESC,
CASE WHEN @SortBy = 53 AND @SortOrder = 'ASC'
            THEN PassportNum END ASC,
      CASE WHEN @SortBy = 53 AND @SortOrder = 'DESC'
            THEN PassportNum END DESC,
CASE WHEN @SortBy = 54 AND @SortOrder = 'ASC'
            THEN Relationship END ASC,
      CASE WHEN @SortBy = 54 AND @SortOrder = 'DESC'
            THEN Relationship END DESC,
CASE WHEN @SortBy = 55 AND @SortOrder = 'ASC'
            THEN PhysicallyDisabledString END ASC,
CASE WHEN @SortBy = 55 AND @SortOrder = 'DESC'
            THEN PhysicallyDisabledString END DESC,
CASE WHEN @SortBy = 56 AND @SortOrder = 'ASC'
            THEN POAddress1 END ASC,
CASE WHEN @SortBy = 56 AND @SortOrder = 'DESC'
            THEN POAddress1 END DESC,
CASE WHEN @SortBy = 57 AND @SortOrder = 'ASC'
            THEN POAddress2 END ASC,
CASE WHEN @SortBy = 57 AND @SortOrder = 'DESC'
            THEN POAddress2 END DESC,
CASE WHEN @SortBy = 58 AND @SortOrder = 'ASC'
            THEN POAddress3 END ASC,
CASE WHEN @SortBy = 58 AND @SortOrder = 'DESC'
            THEN POAddress3 END DESC,
CASE WHEN @SortBy = 59 AND @SortOrder = 'ASC'
            THEN POCityID END ASC,
CASE WHEN @SortBy = 59 AND @SortOrder = 'DESC'
            THEN POCityID END DESC,
CASE WHEN @SortBy = 60 AND @SortOrder = 'ASC'
            THEN POCode END ASC,
      CASE WHEN @SortBy = 60 AND @SortOrder = 'DESC'
            THEN POCode END DESC,
CASE WHEN @SortBy = 61 AND @SortOrder = 'ASC'
            THEN POCountryID END ASC,
      CASE WHEN @SortBy = 61 AND @SortOrder = 'DESC'
            THEN POCountryID END DESC,
CASE WHEN @SortBy = 62 AND @SortOrder = 'ASC'
            THEN POStateID END ASC,
      CASE WHEN @SortBy = 62 AND @SortOrder = 'DESC'
            THEN POStateID END DESC,
CASE WHEN @SortBy = 63 AND @SortOrder = 'ASC'
            THEN NickName END ASC,
      CASE WHEN @SortBy = 63 AND @SortOrder = 'DESC'
            THEN NickName END DESC,
CASE WHEN @SortBy = 64 AND @SortOrder = 'ASC'
            THEN reviewername END ASC,
      CASE WHEN @SortBy = 64 AND @SortOrder = 'DESC'
            THEN reviewername END DESC,
CASE WHEN @SortBy = 65 AND @SortOrder = 'ASC'
            THEN SendEmail END ASC,
      CASE WHEN @SortBy = 65 AND @SortOrder = 'DESC'
            THEN SendEmail END DESC,
CASE WHEN @SortBy = 66 AND @SortOrder = 'ASC'
            THEN SendSMS END ASC,
      CASE WHEN @SortBy = 66 AND @SortOrder = 'DESC'
            THEN SendSMS END DESC,
CASE WHEN @SortBy = 67 AND @SortOrder = 'ASC'
            THEN StateID END ASC,
      CASE WHEN @SortBy = 67 AND @SortOrder = 'DESC'
            THEN StateID END DESC,
CASE WHEN @SortBy = 68 AND @SortOrder = 'ASC'
            THEN SupplierID END ASC,
      CASE WHEN @SortBy = 68 AND @SortOrder = 'DESC'
            THEN SupplierID END DESC,
CASE WHEN @SortBy = 69 AND @SortOrder = 'ASC'
            THEN TaxOffice END ASC,
      CASE WHEN @SortBy = 69 AND @SortOrder = 'DESC'
            THEN TaxOffice END DESC,
CASE WHEN @SortBy = 70 AND @SortOrder = 'ASC'
            THEN TaxRefNo END ASC,
      CASE WHEN @SortBy = 70 AND @SortOrder = 'DESC'
            THEN TaxRefNo END DESC,
CASE WHEN @SortBy = 71 AND @SortOrder = 'ASC'
            THEN TerminationDate END ASC,
      CASE WHEN @SortBy = 71 AND @SortOrder = 'DESC'
            THEN TerminationDate END DESC,
CASE WHEN @SortBy = 72 AND @SortOrder = 'ASC'
            THEN title END ASC,
      CASE WHEN @SortBy = 72 AND @SortOrder = 'DESC'
            THEN title END DESC,
CASE WHEN @SortBy = 73 AND @SortOrder = 'ASC'
            THEN DateEmployed END ASC,
      CASE WHEN @SortBy = 73 AND @SortOrder = 'DESC'
            THEN DateEmployed END DESC,
CASE WHEN @SortBy = 74 AND @SortOrder = 'ASC'
            THEN DepName END ASC,
      CASE WHEN @SortBy = 74 AND @SortOrder = 'DESC'
            THEN DepName END DESC,
CASE WHEN @SortBy = 75 AND @SortOrder = 'ASC'
            THEN SName END ASC,
CASE WHEN @SortBy = 75 AND @SortOrder = 'DESC'
            THEN SName END DESC,
CASE WHEN @SortBy =76 AND @SortOrder = 'ASC'
            THEN SName2 END ASC,
CASE WHEN @SortBy = 76 AND @SortOrder = 'DESC'
            THEN SName2 END DESC,
CASE WHEN @SortBy = 77 AND @SortOrder = 'ASC'
            THEN SCell END ASC,
CASE WHEN @SortBy = 77 AND @SortOrder = 'DESC'
            THEN SCell END DESC,
CASE WHEN @SortBy = 78 AND @SortOrder = 'ASC'
            THEN sCell2 END ASC,
CASE WHEN @SortBy = 78 AND @SortOrder = 'DESC'
            THEN sCell2 END DESC,
CASE WHEN @SortBy = 79 AND @SortOrder = 'ASC'
            THEN sEmail END ASC,
CASE WHEN @SortBy = 79 AND @SortOrder = 'DESC'
            THEN sEmail END DESC,
CASE WHEN @SortBy = 80 AND @SortOrder = 'ASC'
            THEN sEmail2 END ASC,
      CASE WHEN @SortBy = 80 AND @SortOrder = 'DESC'
            THEN sEmail2 END DESC,
CASE WHEN @SortBy = 81 AND @SortOrder = 'ASC'
            THEN SpouseName END ASC,
    CASE WHEN @SortBy = 81 AND @SortOrder = 'DESC'
          THEN SpouseName END DESC,
	CASE WHEN @SortBy = 83 AND @SortOrder = 'ASC'
          THEN StaffType END ASC,
    CASE WHEN @SortBy = 83 AND @SortOrder = 'DESC'
            THEN StaffType END DESC,
			CASE WHEN @SortBy = 84 AND @SortOrder = 'ASC'
          THEN StaffSilo END ASC,
    CASE WHEN @SortBy = 84 AND @SortOrder = 'DESC'
            THEN StaffSilo END DESC,
	CASE WHEN @SortBy = 85 AND @SortOrder = 'ASC'
          THEN Firstname END ASC,
    CASE WHEN @SortBy = 85 AND @SortOrder = 'DESC'
            THEN Firstname END DESC,
	CASE WHEN @SortBy = 86 AND @SortOrder = 'ASC'
          THEN Surname END ASC,
    CASE WHEN @SortBy = 86 AND @SortOrder = 'DESC'
            THEN Surname END DESC,
	CASE WHEN @SortBy = 87 AND @SortOrder = 'ASC'
          THEN (ISNULL(Firstname+' ','')+ISNULL(Surname,'')) END ASC,
    CASE WHEN @SortBy = 87 AND @SortOrder = 'DESC'
            THEN (ISNULL(Firstname+' ','')+ISNULL(Surname,'')) END DESC,
			CASE WHEN @SortBy = 88 AND @SortOrder = 'ASC'
          THEN PaypointName END ASC,
    CASE WHEN @SortBy = 88 AND @SortOrder = 'DESC'
            THEN PaypointName END DESC,
CASE WHEN @SortBy = 0  
            THEN (ISNULL(Firstname+' ','')+ISNULL(Surname,'')) END
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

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
SL.Status as Status,ISNULL(SLCOUNT.Count, 0) as Count,
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='StaffStatus'
union select 0 as StatusID,0 as Count, 'Total Staff' as Status,ISNULL(@Count,0) as Value
union select -1 as StatusID,0 as Count, 'Total Division' as Status,ISNULL(@DivCount,0) as Value
union select -2 as StatusID,0 as Count, 'Total Business Unit' as Status,ISNULL(@BusCount,0) as Value) SL
JOIN @StatusViewColumn SVC
ON SL.StatusID = SVC.StatusID
lEFT JOIN (
Select Count(StaffID) as Count,0 as Value,iif(isnull(Active,0)=0,'Inactive','Active') Status from V_GET_STAFF_LIST
where (@DateEmployed IS NULL OR CAST(DateEmployed as DATE) >= @DateEmployed)
and (@DateEmployedTo IS NULL OR CAST(DateEmployed as DATE) <= @DateEmployedTo)
and (@DateTerminated IS NULL OR CAST(TerminationDate as DATE) >= @DateTerminated)
and (@DateTerminatedTo IS NULL OR CAST(TerminationDate as DATE) <= @DateTerminatedTo)
and (@StaffMember IS NULL OR (ISNULL(Firstname+' ','')+ISNULL(Surname,'')) like '%'+ @StaffMember + '%')
--and (@Approver IS NULL OR (ISNULL(Firstname+' ','')+ISNULL(Surname,'')) like '%'+ @StaffMember + '%')
and (@StaffNum IS NULL OR StaffNum like '%'+ @StaffNum + '%')
and (@JobPositionList is null or @JobPositionList = '' OR CharIndex(',' + convert(varchar,position ) +',' ,  ',' + @JobPositionList + ',') > 0)
and (@DepartmentList is null or @DepartmentList = '' OR CharIndex(',' + convert(varchar,JobDepartment ) +',' ,  ',' + @DepartmentList + ',') > 0)
and (@DivisionList is null or @DivisionList = '' OR CharIndex(',' + convert(varchar,Departmentid ) +',' ,  ',' + @DivisionList + ',') > 0)
and (@isActive IS NULL OR ISNULL(isActive,0) = @isActive)
and (@IDPassportNo IS NULL OR @IDPassportNo = '' OR (IDNum) like '%'+ @IDPassportNo + '%' OR (PassportNum) like '%'+ @IDPassportNo + '%' )
and (@ContactNo IS NULL OR @ContactNo = '' OR (Tel) like '%'+ @ContactNo + '%' OR (Cell) like '%'+ @ContactNo + '%' OR (BusCell) like '%'+ @ContactNo + '%')
and (@GenderList is null or @GenderList = '' OR CharIndex(',' + convert(varchar,Gender ) +',' ,  ',' + @GenderList + ',') > 0)
and (@PhysicallyDisabledList is null or @PhysicallyDisabledList = '' OR CharIndex(',' + convert(varchar,PhysicallyDisabled ) +',' ,  ',' + @PhysicallyDisabledList + ',') > 0)
and (@ReportCategoryList is null or @ReportCategoryList = '' OR CharIndex(',' + convert(varchar,ProjectReportCategoryID ) +',' ,  ',' + @ReportCategoryList + ',') > 0)
and (@RaceList is null or @RaceList = '' OR CharIndex(',' + convert(varchar,Ethnicity ) +',' ,  ',' + @RaceList + ',') > 0)
and (@LocationList is null or @LocationList = '' OR CharIndex(',' + convert(varchar,LocationID ) +',' ,  ',' + @LocationList + ',') > 0)
and (@PaypointList is null or @PaypointList = '' OR CharIndex(',' + convert(varchar,PaypointID ) +',' ,  ',' + @PaypointList + ',') > 0)
and (@StaffIDs is null or @StaffIDs = '' OR CharIndex(',' + convert(varchar,StaffID ) +',' ,  ',' + @StaffIDs + ',') > 0)

Group by isnull(Active,0)
) SLCOUNT
ON SL.Status=SLCOUNT.Status

END
GO