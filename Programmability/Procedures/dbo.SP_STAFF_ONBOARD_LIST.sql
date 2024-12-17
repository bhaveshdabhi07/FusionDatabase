SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_STAFF_ONBOARD_LIST](    
@Start AS INT,    
@Length AS INT,    
@SortBy as int ,    
@SortOrder as Nvarchar(max),    
@RoleID AS INT,    
@UserID AS INT,    
@IsAdmin AS BIT,    
@CitizenshipList as Nvarchar(max),    
@Name as Nvarchar(max) = null,    
@EmailAddress as Nvarchar(max) = null,    
@PassportNo as Nvarchar(max) = null,    
@RaceList as Nvarchar(max),    
@OnboardStatusList as Nvarchar(max),    
@RegionList as Nvarchar(max),    
@DepartmentList as Nvarchar(max) = null,    
@RefNo as Nvarchar(max) = null,    
@IsRecommandedSearch as bit = 0,    
@RecommendStaffDetailID as Nvarchar(max),    
@StaffDetailIDList as Nvarchar(max),    
@Type as Nvarchar(max) = null,    
@TimelineOnboardStatusList nvarchar(max),    
@InterviewBoardList nvarchar(max),    
@InterviewStatusList nvarchar(max),    
@TimelineInterviewStatusList nvarchar(max),    
@TimelineDateFrom datetime = null,    
@TimelineDateTo datetime = null,    
@TimelineInterviewDateFrom datetime = null,    
@TimelineInterviewDateTo datetime = null,    
@ProjectIDList as Nvarchar(max),    
@HowHereAboutUs nvarchar(max) = null,  
@ShowConverted as BIT = 0,    
@ShowRejected as BIT = 0,  
@AssignedToList as Nvarchar(max) = null,  
@ShowArchived as BIT = 0,
@StaffNumber as Nvarchar(max) = null,
@CellNo as Nvarchar(max) = null,
@IDNumber as Nvarchar(max) = null,
@ReportingToList as Nvarchar(max) = null,
@DateCreatedFromDate datetime = null,    
@DateCreatedToDate datetime = null,
@Wildcard as varchar(1000) = null
)    
as    
BEGIN    
/***************************************************************************    
Created by        :  Mubin Saiyed       
Created date      :        
Last modified by  :  Bhavesh Dabhi    
Last modified     :  2024/12/16    
Comments          :  displayed the department based on the division selected for staff
    
***************************************************************************/    
  
    
  
--DECLARE @Start AS INT = 0  
--DECLARE @Length AS INT = 10  
--DECLARE @SortBy as int = 0  
--DECLARE @SortOrder as Nvarchar(max) = NULL  
--DECLARE @RoleID AS INT = 1  
--DECLARE @UserID AS INT = 1  
--DECLARE @IsAdmin AS BIT = 1  
--DECLARE @CitizenshipList as Nvarchar(max) = ''  
--DECLARE @Name as Nvarchar(max) = NULL  
--DECLARE @EmailAddress as Nvarchar(max) = NULL  
--DECLARE @PassportNo as Nvarchar(max) = NULL  
--DECLARE @RaceList as Nvarchar(max) = ''  
--DECLARE @OnboardStatusList as Nvarchar(max) = ''  
--DECLARE @RegionList as Nvarchar(max) = ''  
--DECLARE @DepartmentList as Nvarchar(max) = ''  
--DECLARE @RefNo as Nvarchar(max)= ''  
--DECLARE @IsRecommandedSearch as bit = 0  
--DECLARE @RecommendStaffDetailID as Nvarchar(max) = ''  
--DECLARE @StaffDetailIDList as Nvarchar(max) = ''  
--DECLARE @Type as Nvarchar(max) = 'OnboardStaffStatus'  
--DECLARE @TimelineOnboardStatusList nvarchar(max) = ''  
--DECLARE @InterviewBoardList nvarchar(max) = ''  
--DECLARE @InterviewStatusList nvarchar(max) = ''  
--DECLARE @TimelineInterviewStatusList nvarchar(max) = ''  
--DECLARE @TimelineDateFrom datetime = null  
--DECLARE @TimelineDateTo datetime = null  
--DECLARE @TimelineInterviewDateFrom datetime = null  
--DECLARE @TimelineInterviewDateTo datetime = null  
--DECLARE @ProjectIDList as Nvarchar(max) = ''  
--DECLARE @HowHereAboutUs nvarchar(max) = ''    
  
  Declare @Count int=0 
  
Declare @IsSSIPManager bit    
set @IsSSIPManager = (select ISNULL(IsSSIPManager,0) from Users where UserID = @UserID)    
    
Declare @DepartmentIDs Table    
(    
  DepartmentID int    
)    
    
Declare @DivisionIDs Table    
(    
  DivisionID int    
)    
    
if(@IsAdmin != 1 AND @IsSSIPManager != 1)    
Begin    
       Insert into @DepartmentIDs    
       select osm.DepartmentID from OnboardSiteManager osm     
    join Users u on osm.StaffID = u.StaffID    
    where u.UserID = @UserID    
End    
    
if(@IsAdmin != 1 AND @IsSSIPManager = 1)    
Begin    
       Insert into @DivisionIDs    
       select ud.DivisionID from UserDivisions ud     
    where ud.UserID = @UserID    
End    
  
IF OBJECT_ID(N'tempdb..#OnboardList', 'U') IS NOT NULL BEGIN DROP TABLE #OnboardList END  
CREATE TABLE #OnboardList  
(  
ID int Identity(1,1),  
StaffDetailsID int,  
[RowCount] int,  
FirstName varchar(5000),  
Surname varchar(5000),  
Intials varchar(5000),  
TitleID int,  
StaffNum varchar(5000),  
Title varchar(5000),  
GenderID int,
Gender varchar(5000),  
RaceID int,  
Race varchar(5000),  
IDNumber varchar(5000),  
PassportNo varchar(5000),  
WorkPermitNo varchar(5000),  
IssuedCountryID int,  
IssuedCountry varchar(5000),  
ExpiryDate datetime,  
CitizenshipID int,  
Citizenship varchar(5000),  
TelNumber1 varchar(5000),  
TelNumber2 varchar(5000),  
TelNumber3 varchar(5000),  
EmailAddress varchar(5000),  
Disability  int,  
DisablityName varchar(5000),  
NatureOfDisablility varchar(5000),  
CriminalRecord int,  
CriminalRecordName varchar(5000),  
CriminalCheck int,  
CriminalCheckName varchar(5000),  
CurrentEmployee int,  
CurrentEmployeeName varchar(5000),  
NoticePeriod int,  
NoticePeriodName varchar(5000),  
PeriodOfNotice int,  
PeriodOfNoticeName varchar(5000),  
[Status] varchar(5000),  
StatusID int,  
OnboardStaffStatusID int,  
OnboardStaffStatus varchar(5000),  
StaffPic varchar(5000),  
Department varchar(5000),  
InterviewLocationID int,  
InterviewLocation varchar(5000),  
Interviewer varchar(5000),  
InterviewDate datetime,  
InterviewerPic varchar(5000),  
CustomerName varchar(5000) ,
ProjectName varchar(5000),  
WorkcodeName varchar(5000),
SiteManagerName varchar(5000),
InterviewBoard varchar(5000),
InterviewBoardID int,
Positions varchar(5000),
OnboardStaffStatusColor varchar(5000),
StatusColor varchar(5000),
OnboardStaffStatusDateChange datetime,
OnboardStatusDateChange datetime,
Region varchar(5000),
OnboardingID int,
TotalDoc int,
UploadedDoc int,
HowDidYouHereAboutUsString varchar(200),
IsConverted bit,
AssignedToName varchar(200),
AssignedTo int,
AssignedToPicture varchar(500),
IBANNumber varchar(500),
SwiftCode varchar(500)
)  

;WITH LookupDetails (LookupID, Value)
AS
(
    SELECT LookupID, Value
    FROM Lookup
    WHERE Class IN ('title','gender','race','country','citizenship','disability','NoticePeriod','OnboardStatus','OnboardStaffStatus','InterviewLocation',
	'InterviewBoard','HowDidYouHereAboutUs')
)
insert into #OnboardList
select 
s.StaffDetailsID, 
0,
s.Firstname FirstName,  
s.Surname,  
s.Intials,  
s.TitleID,  
s.StaffNum,  
ttl.Value Title,  s.GenderID,  
gn.Value Gender,  
s.RaceID,  
rc.Value Race,  
s.IDNumber,  
s.PassportNo,  
s.WorkPermitNo,    
 s.IssuedCountryID,  
 cn.Value IssuedCountry,  
 s.ExpiryDate,  
 s.CitizenshipID,  
 ctz.Value Citizenship,  
 s.TelNumber1,  
 s.TelNumber2,  
 s.TelNumber3,  
 s.EmailAddress,    
 s.Disability,  
 ds.Value DisablityName,  
 s.NatureOfDisablility,  
 s.CriminalRecord,  
 cm.Value CriminalRecordName,  
 s.CriminalCheck,  
 ck.Value CriminalCheckName,    
 s.CurrentEmployee,  
 ce.Value CurrentEmployeeName,  
 s.NoticePeriod,  
 np.Value NoticePeriodName,  
 s.PeriodOfNotice,  
 pn.Value PeriodOfNoticeName,  
 st.Value Status,  
 ob.StatusID,  
 s.OnboardStaffStatusID,  
 os.Value OnboardStaffStatus,    
 s.StaffPicture as StaffPic,  
 ojd.DepartmentName Department,  
 ob.InterviewLocationID,  
 il.Value InterviewLocation,  
 iv.FirstName+' '+iv.Surname Interviewer,  
 ob.OnboardNextDate InterviewDate,  
 stf.StaffPicture InterviewerPic,    
 en.Company CustomerName,  
 pr.ProjectName,  
 md.ModuleName WorkcodeName,    
 [SiteManagerName] = JSON_VALUE(    
      REPLACE(    
       (Select _ = s.FirstName + ' ' + s.Surname From OnboardSiteManager sm join Staff s on sm.StaffID = s.StaffID    
       Where sm.DepartmentID = ob.DepartmentID FOR JSON PATH)    
       ,'"},{"_":"',','),'$[0]._'),    
 ib.Value as InterviewBoard, 
 ob.InterviewBoardID,
 [Positions] = JSON_VALUE(    
      REPLACE(    
       (Select _ = sop.PositionName From PreAssessmentStatus pas join StaffOnboardPositions sop on pas.OnboardPositionID = sop.OnboardPositionID    
       Where pas.StaffID = s.StaffDetailsID AND sop.DepartmentID = ob.DepartmentID FOR JSON PATH)    
       ,'"},{"_":"',','),'$[0]._'),    
 ISNULL((select TOP 1 StatusColor from StatusViewColumn where ISNULL(isListStatus,0) = 1 AND UserID = @UserID AND ClassType = 'OnboardStaffStatus' AND StatusID = s.OnboardStaffStatusID),    
 ISNULL((select TOP 1 StatusColor from StatusViewColumn where ISNULL(isListStatus,0) = 1 AND RoleID = @RoleID AND ClassType = 'OnboardStaffStatus' AND StatusID = s.OnboardStaffStatusID),'#000000')) as OnboardStaffStatusColor,    
 ISNULL((select TOP 1 StatusColor from StatusViewColumn where ISNULL(isListStatus,0) = 0 AND UserID = @UserID AND ClassType = 'OnboardStatus' AND StatusID = ob.StatusID AND LinkTo = ob.InterviewBoardID),    
 ISNULL((select TOP 1 StatusColor from StatusViewColumn where ISNULL(isListStatus,0) = 0 AND RoleID = @RoleID AND ClassType = 'OnboardStatus' AND StatusID = ob.StatusID AND LinkTo = ob.InterviewBoardID),'#000000')) as StatusColor,    
 OSSDC.Date as OnboardStaffStatusDateChange,  
 OBSDC.Date as OnboardStatusDateChange,  
 ISNULL(sopa.Region,sopoa.Region) as Region,ob.OnboardingID,    
 (select COUNT(*) from Lookup where Class = 'StaffDoc' AND value2 LIKE '%Onboard%') as TotalDoc,    
 (select COUNT(*) from StaffDoc where StaffDetailId = s.StaffDetailsID AND OnboardingID = ob.OnboardingID) as UploadedDoc,    
 hh.Value as HowDidYouHereAboutUsString,ob.IsConverted,  
 ass.FirstName + ' ' + ass.Surname as AssignedToName,  
 ob.AssignedTo,  
 assstf.StaffPicture as AssignedToPicture,
 sbd.IBANNumber,
 sbd.SwiftCode
 from StaffDetails s     
 Left Join (Select MAX(Date) as [Date], StaffDetailID From OnboardStatus_Log Where StatusType = 'OnboardStaff' Group by StaffDetailID) OSSDC  
 ON S.StaffDetailsID = OSSDC.StaffDetailID  
 left join StaffBankDetails sbd on s.StaffDetailsID = sbd.StaffDetailID
 left join LookupDetails ttl    
 on s.TitleID=ttl.LookupID    
 left join LookupDetails gn    
 on s.GenderID=gn.LookupID    
 left join LookupDetails rc    
 on s.RaceID=rc.LookupID    
 left join LookupDetails cn    
 on s.IssuedCountryID=cn.LookupID    
 left join LookupDetails ctz    
 on s.CitizenshipID=ctz.LookupID    
 left join LookupDetails ds    
 on s.Disability=ds.LookupID    
 left join LookupDetails cm    
 on s.CriminalRecord=cm.LookupID    
 left join LookupDetails ck    
 on s.CriminalCheck=ck.LookupID    
 left join LookupDetails ce    
 on s.CurrentEmployee=ce.LookupID    
 left join LookupDetails np    
 on s.NoticePeriod=np.LookupID    
 left join LookupDetails pn    
 on s.PeriodOfNotice=pn.LookupID     
 left join Onboarding ob    
 on s.StaffDetailsID=ob.StaffDetailID     
 Left Join (Select MAX(Date) as [Date], StaffDetailID, OnboardingID From OnboardStatus_Log Where StatusType = 'Onboard' Group By StaffDetailID, OnboardingID) OBSDC  
 ON (ISNULL(OBSDC.OnboardingID,0) = 0 OR OBSDC.OnboardingID = ob.OnboardingID) AND OBSDC.StaffDetailID = s.StaffDetailsID  
 left join LookupDetails st    
 on ob.StatusID=st.LookupID     
 left join LookupDetails os    
 on s.OnboardStaffStatusID=os.LookupID    
 left join LookupDetails il    
 on ob.InterviewLocationID=il.LookupID    
 left join LookupDetails ib    
 on ob.InterviewBoardID=ib.LookupID    
 left join Register r    
 on s.RegisterID=r.ID     
 left join LookupDetails hh    
 on r.HowDidYouHereAboutUs=hh.LookupID     
 left join Users iv    
 on ob.InterviewerID=iv.UserID    
 left join Staff stf    
 on iv.StaffID=stf.StaffID    
  left join Users ass    
 on ob.AssignedTo=ass.UserID    
  left join Staff assstf    
 on ass.StaffID=assstf.StaffID  
 left join (Select MIN(OnboardJobDepID) as [DepartmentID], DivisionID From OnboardJobDeparment Group by DivisionID) ojdd    
  on s.DepartmentID = ojdd.DivisionID 
 left join OnboardJobDeparment ojd    
 on ob.DepartmentID = ojd.OnboardJobDepID OR ojdd.DepartmentID = ojd.OnboardJobDepID
 left join Entity en    
 on ojd.EntityID=en.EntityID    
 left join Projects pr    
 on ojd.ProjectID=pr.ProjectID    
 left join Modules md    
 on ojd.ModuleID=md.ModuleID    
    
 left join (select * from StaffOnboardAddress where AddressType = 'Physical Address') sopa    
 on s.StaffDetailsID=sopa.StaffDetailID    
 left join (select * from StaffOnboardAddress where AddressType = 'Postal Address') sopoa    
 on s.StaffDetailsID=sopoa.StaffDetailID    
 where (s.InActive is null or s.InActive != 1)      
 and (@CitizenshipList is null or @CitizenshipList = '' OR CharIndex(',' + convert(varchar,s.CitizenshipID ) +',' ,  ',' + @CitizenshipList + ',') > 0)     
  and (@EmailAddress IS NULL OR s.EmailAddress like '%'+ @EmailAddress + '%')    
  and (@Name IS NULL OR (ISNULL(s.Firstname+' ','')+ISNULL(s.Surname,'')) like '%'+ @Name + '%')
  and (@StaffNumber IS NULL OR s.StaffNum like '%'+ @StaffNumber + '%')
    and (@CellNo IS NULL OR s.TelNumber1 like '%'+ @CellNo + '%' OR s.TelNumber2 like '%'+ @CellNo + '%' OR s.TelNumber3 like '%'+ @CellNo + '%')
  and (@IDNumber IS NULL OR s.IDNumber like '%'+ @IDNumber + '%')
  and (@RefNo IS NULL OR Cast(s.StaffDetailsID as nvarchar(max)) like '%'+ @RefNo + '%')    
    AND ((@ShowConverted = 1 AND ob.IsConverted = 1) OR (@ShowConverted = 0 AND ob.IsConverted IS NULL))    
  AND ((@ShowRejected = 1 AND ob.IsConverted = 0) OR @ShowRejected = 0)    
     AND ((@ShowArchived = 1 AND ob.IsArchived = 1) OR (@ShowArchived = 0 AND ISNULL(ob.IsArchived,0) = 0))    
  and (@PassportNo IS NULL OR s.PassportNo like '%'+ @PassportNo + '%' OR s.IDNumber like '%'+ @PassportNo + '%')    
  and (@RaceList is null or @RaceList = '' OR CharIndex(',' + convert(varchar,s.RaceID ) +',' ,  ',' + @RaceList + ',') > 0)     
  and (@HowHereAboutUs is null or @HowHereAboutUs = '' OR CharIndex(',' + convert(varchar,r.HowDidYouHereAboutUs ) +',' ,  ',' + @HowHereAboutUs + ',') > 0)    
  and (@OnboardStatusList is null or @OnboardStatusList = '' OR CharIndex(',' + convert(varchar,s.OnboardStaffStatusID ) +',' ,  ',' + @OnboardStatusList + ',') > 0)    
  and (@RegionList is null or @RegionList = '' OR CharIndex(',' + convert(varchar,sopa.Region) +',' ,  ',' + @RegionList + ',') > 0    
   OR CharIndex(',' + convert(varchar,sopoa.Region) +',' ,  ',' + @RegionList + ',') > 0)    
and (@AssignedToList is null or @AssignedToList = '' OR CharIndex(',' + convert(varchar,ob.AssignedTo) +',' ,  ',' + @AssignedToList + ',') > 0)    
  and (@InterviewBoardList is null or @InterviewBoardList = '' OR CharIndex(',' + convert(varchar,ob.InterviewBoardID ) +',' ,  ',' + @InterviewBoardList + ',') > 0)    
  and (@InterviewStatusList is null or @InterviewStatusList = '' OR CharIndex(',' + convert(varchar,ob.StatusID ) +',' ,  ',' + @InterviewStatusList + ',') > 0)    
  and (@DepartmentList is null or @DepartmentList = '' OR ojd.DepartmentName LIKE '%' + @DepartmentList+ '%')    
  and ((@DateCreatedFromDate IS NULL AND @DateCreatedToDate IS NULL) OR (CAST(ob.DateCreated as date) >= CAST(@DateCreatedFromDate as date) AND CAST(ob.DateCreated as date) <= CAST(@DateCreatedToDate as date)))
  and (@IsAdmin = 1 OR (@IsAdmin != 1 AND @IsSSIPManager != 1 AND ob.DepartmentID IN (select DepartmentID from @DepartmentIDs))    
 OR (@IsAdmin != 1 AND @IsSSIPManager = 1 AND (s.DepartmentID IN (select DivisionID from @DivisionIDs) OR ob.DepartmentID IS NULL))) 
  and (@StaffDetailIDList is null or @StaffDetailIDList = '' OR CharIndex(',' + (convert(varchar, s.StaffDetailsID) + (CASE WHEN ob.OnboardingID IS NULL THEN '' ELSE '~' + convert(varchar, ob.OnboardingID) END)) +',' ,  ',' + @StaffDetailIDList + ',') > 
0  
)    
  and (@IsRecommandedSearch = 0 OR CharIndex(',' + convert(varchar, s.StaffDetailsID) +',' ,  ',' + @RecommendStaffDetailID + ',') > 0)    
  AND ((@TimelineOnboardStatusList ='' AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL) OR    
(@TimelineOnboardStatusList !='' AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL AND s.StaffDetailsID IN (select lst.StaffDetailID from OnboardStatus_Log lst where lst.StatusType = 'OnboardStaff' AND CHARINDEX(','+ convert(varchar,lst.StatusID)+
  
',',','+@TimelineOnboardStatusList+',')>0)) OR    
(@TimelineOnboardStatusList = '' AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND s.StaffDetailsID IN (select lst.StaffDetailID from OnboardStatus_Log lst where lst.StatusType = 'OnboardStaff' AND CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE))) OR  (@TimelineOnboardStatusList !='' AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND s.StaffDetailsID IN (select lst.StaffDetailID from OnboardStatus_Log lst where lst.StatusType = 'OnboardStaff' AND  CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE) AND  CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineOnboardStatusList+',')>0))   )    
AND ((@TimelineInterviewStatusList ='' AND @TimelineInterviewDateFrom IS NULL AND @TimelineInterviewDateTo IS NULL) OR    
(@TimelineInterviewStatusList !='' AND @TimelineInterviewDateFrom IS NULL AND @TimelineInterviewDateTo IS NULL AND s.StaffDetailsID IN (select lst.StaffDetailID from OnboardStatus_Log lst where lst.StatusType = 'Onboard' AND CHARINDEX(','+ convert(varchar
  
,lst.StatusID)+',',','+@TimelineInterviewStatusList+',')>0)) OR    
(@TimelineInterviewStatusList ='' AND @TimelineInterviewDateFrom IS NOT NULL AND @TimelineInterviewDateTo IS NOT NULL AND s.StaffDetailsID IN (select lst.StaffDetailID from OnboardStatus_Log lst where lst.StatusType = 'Onboard' AND CAST(lst.Date as DATE) 
  
>= CAST(@TimelineInterviewDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineInterviewDateTo as DATE))) OR    
(@TimelineInterviewStatusList !='' AND @TimelineInterviewDateFrom IS NOT NULL AND @TimelineInterviewDateTo IS NOT NULL AND s.StaffDetailsID IN (select lst.StaffDetailID from OnboardStatus_Log lst where lst.StatusType = 'Onboard' AND CAST(lst.Date as DATE)
  
 >= CAST(@TimelineInterviewDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineInterviewDateTo as DATE) AND  CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineInterviewStatusList+',')>0))    
)    
AND (@ProjectIDList ='' OR ob.DepartmentID in (select OnboardJobDepID from OnboardJobDeparment where CHARINDEX(','+ convert(varchar,ProjectID)+',',','+@ProjectIDList+',')>0))    
AND (@ReportingToList is null or @ReportingToList = '' OR CharIndex(',' + convert(varchar,ob.ReportingTo) +',' ,  ',' + @ReportingToList + ',') > 0)

AND (@Wildcard IS NULL OR s.EmailAddress like '%'+ @Wildcard + '%'    
  OR (ISNULL(s.Firstname+' ','')+ISNULL(s.Surname,'')) like '%'+ @Wildcard + '%' OR s.StaffNum like '%'+ @Wildcard + '%'
  OR s.TelNumber1 like '%'+ @Wildcard + '%' OR s.TelNumber2 like '%'+ @Wildcard + '%' OR s.TelNumber3 like '%'+ @Wildcard + '%'
  OR s.IDNumber like '%'+ @Wildcard + '%' OR Cast(s.StaffDetailsID as nvarchar(max)) like '%'+ @Wildcard + '%'
  OR s.PassportNo like '%'+ @Wildcard + '%' OR s.IDNumber like '%'+ @Wildcard + '%' OR ttl.Value like '%'+ @Wildcard + '%'
   OR gn.Value like '%'+ @Wildcard + '%' OR rc.Value like '%'+ @Wildcard + '%' OR s.WorkPermitNo like '%'+ @Wildcard + '%'
    OR cn.Value like '%'+ @Wildcard + '%' OR ctz.Value like '%'+ @Wildcard + '%' OR ds.Value like '%'+ @Wildcard + '%'
	 OR s.NatureOfDisablility like '%'+ @Wildcard + '%' OR cm.Value like '%'+ @Wildcard + '%' OR ck.Value like '%'+ @Wildcard + '%'
	  OR ce.Value like '%'+ @Wildcard + '%' OR np.Value like '%'+ @Wildcard + '%' OR pn.Value like '%'+ @Wildcard + '%'
	   OR st.Value like '%'+ @Wildcard + '%' OR os.Value like '%'+ @Wildcard + '%' OR ojd.DepartmentName like '%'+ @Wildcard + '%'
	    OR il.Value like '%'+ @Wildcard + '%' OR iv.FirstName+' '+iv.Surname like '%'+ @Wildcard + '%' OR en.Company like '%'+ @Wildcard + '%'
		 OR  pr.ProjectName like '%'+ @Wildcard + '%' OR md.ModuleName like '%'+ @Wildcard + '%' OR ib.Value like '%'+ @Wildcard + '%'
		  OR ISNULL(sopa.Region,sopoa.Region) like '%'+ @Wildcard + '%' OR hh.Value like '%'+ @Wildcard + '%' OR ass.FirstName + ' ' + ass.Surname like '%'+ @Wildcard + '%'
		   OR sbd.IBANNumber like '%'+ @Wildcard + '%' OR sbd.SwiftCode like '%'+ @Wildcard + '%'
)   

set @Count = (select COUNT(StaffDetailsID) from #OnboardList)  
  
update #OnboardList  
set [RowCount] = @Count 

select * from #OnboardList s 
  order by    
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'    
            THEN s.Firstname END ASC,    
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'    
            THEN s.Firstname END DESC,    
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'    
            THEN s.Surname END ASC,    
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'    
            THEN s.Surname END DESC,    
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'    
            THEN s.Intials END ASC,    
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'    
            THEN s.Intials END DESC,    
   CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'    
            THEN s.Title END ASC,    
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'    
            THEN s.Title END DESC,    
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'    
            THEN s.Gender END ASC,    
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'    
            THEN s.Gender END DESC,    
CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'    
            THEN s.Race END ASC,    
      CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'    
            THEN s.Race END DESC,    
CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'    
            THEN s.IDNumber END ASC,    
      CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'    
            THEN s.IDNumber END DESC,    
CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'    
            THEN s.PassportNo END ASC,    
      CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'    
            THEN s.PassportNo END DESC,    
CASE WHEN @SortBy = 9 AND @SortOrder = 'ASC'    
            THEN s.WorkPermitNo END ASC,    
      CASE WHEN @SortBy = 9 AND @SortOrder = 'DESC'    
            THEN s.WorkPermitNo END DESC,    
CASE WHEN @SortBy = 10 AND @SortOrder = 'ASC'    
            THEN s.IssuedCountry END ASC,    
      CASE WHEN @SortBy = 10 AND @SortOrder = 'DESC'    
            THEN s.IssuedCountry END DESC,    
CASE WHEN @SortBy = 11 AND @SortOrder = 'ASC'    
            THEN s.ExpiryDate END ASC,    
      CASE WHEN @SortBy = 11 AND @SortOrder = 'DESC'    
            THEN s.ExpiryDate END DESC,    
CASE WHEN @SortBy = 12 AND @SortOrder = 'ASC'    
            THEN s.Citizenship END ASC,    
      CASE WHEN @SortBy = 12 AND @SortOrder = 'DESC'    
            THEN s.Citizenship END DESC,    
CASE WHEN @SortBy = 13 AND @SortOrder = 'ASC'    
            THEN s.TelNumber1 END ASC,    
      CASE WHEN @SortBy = 13 AND @SortOrder = 'DESC'    
            THEN s.TelNumber1 END DESC,    
CASE WHEN @SortBy = 14 AND @SortOrder = 'ASC'    
            THEN s.TelNumber2 END ASC,    
      CASE WHEN @SortBy = 14 AND @SortOrder = 'DESC'    
            THEN s.TelNumber2 END DESC,    
CASE WHEN @SortBy = 15 AND @SortOrder = 'ASC'    
            THEN s.TelNumber3 END ASC,    
      CASE WHEN @SortBy = 15 AND @SortOrder = 'DESC'    
            THEN s.TelNumber3 END DESC,    
CASE WHEN @SortBy = 16 AND @SortOrder = 'ASC'    
            THEN s.EmailAddress END ASC,    
   CASE WHEN @SortBy = 16 AND @SortOrder = 'DESC'    
            THEN s.EmailAddress END DESC,    
CASE WHEN @SortBy = 17 AND @SortOrder = 'ASC'    
            THEN s.DisablityName END ASC,    
   CASE WHEN @SortBy = 17 AND @SortOrder = 'DESC'    
            THEN s.DisablityName END DESC,    
CASE WHEN @SortBy = 18 AND @SortOrder = 'ASC'    
            THEN s.NatureOfDisablility END ASC,    
   CASE WHEN @SortBy = 18 AND @SortOrder = 'DESC'    
            THEN s.NatureOfDisablility END DESC,    
CASE WHEN @SortBy = 19 AND @SortOrder = 'ASC'    
            THEN s.CriminalRecordName END ASC,    
   CASE WHEN @SortBy = 19 AND @SortOrder = 'DESC'    
            THEN s.CriminalRecordName END DESC,    
CASE WHEN @SortBy = 20 AND @SortOrder = 'ASC'    
            THEN s.CriminalCheckName END ASC,    
   CASE WHEN @SortBy = 20 AND @SortOrder = 'DESC'    
            THEN s.CriminalCheckName END DESC,    
CASE WHEN @SortBy = 21 AND @SortOrder = 'ASC'    
            THEN s.CurrentEmployeeName END ASC,    
      CASE WHEN @SortBy = 21 AND @SortOrder = 'DESC'    
            THEN s.CurrentEmployeeName END DESC,    
CASE WHEN @SortBy = 22 AND @SortOrder = 'ASC'    
            THEN s.NoticePeriodName END ASC,    
      CASE WHEN @SortBy = 22 AND @SortOrder = 'DESC'    
            THEN s.NoticePeriodName END DESC,    
CASE WHEN @SortBy = 23 AND @SortOrder = 'ASC'    
            THEN s.PeriodOfNoticeName END ASC,    
      CASE WHEN @SortBy = 23 AND @SortOrder = 'DESC'    
  THEN s.PeriodOfNoticeName END DESC,    
  CASE WHEN @SortBy = 24 AND @SortOrder = 'ASC'    
            THEN s.OnboardStaffStatus END ASC,    
      CASE WHEN @SortBy = 24 AND @SortOrder = 'DESC'    
  THEN s.OnboardStaffStatus END DESC,    
  CASE WHEN @SortBy = 26 AND @SortOrder = 'ASC'    
            THEN s.[Status] END ASC,    
      CASE WHEN @SortBy = 26 AND @SortOrder = 'DESC'    
  THEN s.[Status] END DESC,    
  CASE WHEN @SortBy = 28 AND @SortOrder = 'ASC'    
            THEN s.OnboardStaffStatus END ASC,    
      CASE WHEN @SortBy = 28 AND @SortOrder = 'DESC'    
  THEN s.OnboardStaffStatus END DESC,    
  CASE WHEN @SortBy = 31 AND @SortOrder = 'ASC'    
            THEN s.Department END ASC,    
      CASE WHEN @SortBy = 31 AND @SortOrder = 'DESC'    
  THEN s.Department END DESC,    
   CASE WHEN @SortBy = 32 AND @SortOrder = 'ASC'    
            THEN s.StaffDetailsID END ASC,    
      CASE WHEN @SortBy = 32 AND @SortOrder = 'DESC'    
  THEN s.StaffDetailsID END DESC,    
   CASE WHEN @SortBy = 33 AND @SortOrder = 'ASC'    
            THEN s.InterviewLocation END ASC,    
      CASE WHEN @SortBy = 33 AND @SortOrder = 'DESC'    
  THEN s.InterviewLocation END DESC,    
  CASE WHEN @SortBy = 34 AND @SortOrder = 'ASC'    
            THEN s.Interviewer END ASC,    
      CASE WHEN @SortBy = 34 AND @SortOrder = 'DESC'    
  THEN s.Interviewer END DESC,    
  CASE WHEN @SortBy = 35 AND @SortOrder = 'ASC'    
            THEN s.InterviewDate END ASC,    
      CASE WHEN @SortBy = 35 AND @SortOrder = 'DESC'    
  THEN s.InterviewDate END DESC,    
 CASE WHEN @SortBy = 37 AND @SortOrder = 'ASC'    
            THEN s.CustomerName END ASC,    
      CASE WHEN @SortBy = 37 AND @SortOrder = 'DESC'    
  THEN s.CustomerName END DESC,    
 CASE WHEN @SortBy = 38 AND @SortOrder = 'ASC'    
            THEN s.ProjectName END ASC,    
      CASE WHEN @SortBy = 38 AND @SortOrder = 'DESC'    
  THEN s.ProjectName END DESC,    
  CASE WHEN @SortBy = 39 AND @SortOrder = 'ASC'    
            THEN s.WorkcodeName END ASC,    
      CASE WHEN @SortBy = 39 AND @SortOrder = 'DESC'    
  THEN s.WorkcodeName END DESC,    
  CASE WHEN @SortBy = 40 AND @SortOrder = 'ASC'    
            THEN s.OnboardingID END ASC,    
      CASE WHEN @SortBy = 40 AND @SortOrder = 'DESC'    
  THEN s.OnboardingID END DESC,    
  CASE WHEN @SortBy = 41 AND @SortOrder = 'ASC'    
            THEN s.Region END ASC,    
      CASE WHEN @SortBy = 41 AND @SortOrder = 'DESC'    
  THEN s.Region END DESC,    
 CASE WHEN @SortBy = 43 AND @SortOrder = 'ASC'    
            THEN s.HowDidYouHereAboutUsString END ASC,    
      CASE WHEN @SortBy = 43 AND @SortOrder = 'DESC'    
  THEN s.HowDidYouHereAboutUsString END DESC,    
   CASE WHEN @SortBy = 44 AND @SortOrder = 'ASC'    
            THEN s.AssignedToName END ASC,    
      CASE WHEN @SortBy = 44 AND @SortOrder = 'DESC'    
  THEN s.AssignedToName END DESC, 
    CASE WHEN @SortBy = 48 AND @SortOrder = 'ASC'    
            THEN s.StaffNum END ASC,    
      CASE WHEN @SortBy = 48 AND @SortOrder = 'DESC'    
  THEN s.StaffNum END DESC, 
    CASE WHEN @SortBy = 49 AND @SortOrder = 'ASC'    
            THEN s.IBANNumber END ASC,    
      CASE WHEN @SortBy = 49 AND @SortOrder = 'DESC'    
  THEN s.IBANNumber END DESC, 
    CASE WHEN @SortBy = 50 AND @SortOrder = 'ASC'    
            THEN s.SwiftCode END ASC,    
      CASE WHEN @SortBy = 50 AND @SortOrder = 'DESC'    
  THEN s.SwiftCode END DESC,
   CASE WHEN @SortBy = 0      
            THEN s.Firstname+' '+s.Surname  END     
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
where UserID=@UserID and ClassType=@Type and isListStatus=1 AND ISNULL(isHidden,0) = 0    
    
Declare @UserCount int=0    
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)    
if @UserCount = 0    
BEGIN    
insert into @StatusViewColumn    
select StatusID,StatusColor,Position from StatusViewColumn    
where RoleID=@RoleID and ClassType=@Type and isListStatus=1 AND ISNULL(isHidden,0) = 0    
END    
    
select SL.StatusID,    
(Case WHEN SL.StatusID=0 THEN CONVERT(decimal(18,2),SL.Value) ELSE CONVERT(decimal(18,2),ISNULL(SLCOUNT.Value,0)) END) as Value,    
SL.Status as Status,ISNULL(SLCOUNT.Count, SL.Count) as Count,    
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from    
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='OnboardStaffStatus'    
union select 0 as StatusID,@Count as Count, 'Total Onboard' as Status,@Count as Value) SL    
JOIN @StatusViewColumn SVC    
ON SL.StatusID = SVC.StatusID    
lEFT JOIN (    
Select Count(S.StaffDetailsID) as Count,    
null as Value,    
s.[Status] as Status     
from #OnboardList s 
Group by s.Status   
) SLCOUNT    
ON SL.Status=SLCOUNT.Status    
order by SVC.Position    
    
END
GO