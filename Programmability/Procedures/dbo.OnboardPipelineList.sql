SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[OnboardPipelineList]  
(  
@start BIGINT = null,  
@end BIGINT = null,  
@Order Int = null,  
@Column varchar(8000) = null,  
@Name as varchar(8000) = null, 
@StatusID  as varchar(8000) = null, 
@CustomerName as varchar(8000) = null, 
@ProjectName as varchar(8000) = null, 
@Workcode as varchar(8000) = null, 
@ProjectManager as varchar(8000) = null, 
@InterviewTypeIDs as varchar(8000) = null,  
@InterviewerIDs as varchar(8000) = null, 
@InterviewNameIDs as varchar(8000) = null, 
@InterviewLocationIDs as varchar(8000) = null,  
@PassportNumber as varchar(8000) = null,   
@RefNo as varchar(8000) = null, 
@Regions as varchar(8000) = null, 
@Positions as varchar(8000) = null, 
@AssignedToList as varchar(8000) = null, 
@ReportingToList as varchar(8000) = null, 
@DateCreatedFromDate datetime = null,    
@DateCreatedToDate datetime = null,
@DivisionList as varchar(8000) = null,
@TimelineInterviewStatusList as varchar(8000) = null, 
@TimelineInterviewDateFrom datetime = null,    
@TimelineInterviewDateTo datetime = null,
@Wildcard as varchar(1000) = null
)  
AS  
/***************************************************************************  
Created by        :     Mubin Saiyed  
Created date      :     25/09/2020  
Last modified by  :     Bhavesh Dabhi
Last modified     :     28/08/2024
Comments		  :		Added wildcard search
***************************************************************************/  
SET ARITHABORT ON  
BEGIN  

IF(@TimelineInterviewDateFrom IS NOT NULL AND @TimelineInterviewDateTo IS NOT NULL)
BEGIN
	SET @TimelineInterviewDateFrom = CONVERT(DATETIME, CONVERT(CHAR(8), @TimelineInterviewDateFrom, 112) + ' 00:00:00')
	SET @TimelineInterviewDateTo = CONVERT(DATETIME, CONVERT(CHAR(8), @TimelineInterviewDateTo, 112) + ' 23:59:59')
END
  
DECLARE @PositionList TABLE  
(  
StaffID int null,  
PositionID int,  
DepartmentID int null,  
InterviewName nvarchar(max) null  
)  
  
Insert into @PositionList  
select ps.StaffID,  
sop.DepartmentID,  
ps.OnboardPositionID,  
sop.PositionName as InterviewName  
from PreAssessmentStatus ps  
left join StaffOnboardPositions sop  
on ps.OnboardPositionID=sop.OnboardPositionID  
where ps.OnboardPositionID is not null  
  
  
;WITH LookupDetails (LookupID, Value)
AS
(
    SELECT LookupID, Value
    FROM Lookup
    WHERE Class IN ('gender','race','country','citizenship','disability','NoticePeriod','OnboardStatus','OnboardStaffStatus','InterviewLocation',
	'InterviewBoard','InterviewType','HowDidYouHereAboutUs')
)
select outtbl.* into #tmptbl  
from (  
SELECT  
COUNT (*) OVER () AS ROW_COUNT,  
ROW_NUMBER() OVER (ORDER BY  
CASE WHEN @Order = 0 THEN X.StaffDetailsID END desc,  
CASE WHEN @Order = 1 AND @Column = 'staff' THEN X.Name END,  
CASE WHEN @Order = 2 AND @Column = 'staff' THEN X.Name END desc,  
CASE WHEN @Order = 1 AND @Column = 'interviewtype' THEN X.InterviewType END,  
CASE WHEN @Order = 2 AND @Column = 'interviewtype' THEN X.InterviewType END desc,  
CASE WHEN @Order = 1 AND @Column = 'nextdate' THEN X.OnboardNextDate END,  
CASE WHEN @Order = 2 AND @Column = 'nextdate' THEN X.OnboardNextDate END desc  
) AS [Key],*  
FROM  
(  
select s.StaffDetailsID,st.Value Status,ob.StatusID,isnull(s.Firstname,'')+' '+isnull(s.Surname,'') Name,inttyp.Value InterviewType,ob.OnboardNextDate,s.EmailAddress,  
s.TelNumber1 as MobileNo,s.StaffPicture as StaffPic,ojd.DepartmentName Department,pl.InterviewName InterviewName,isnull(usr.Firstname,'')+' '+isnull(usr.Surname,'') Interviewer,  
istf.StaffPicture InterviewerPic,ojd.ProjectID,ojd.ModuleID,ojd.EntityID,ojd.SiteManagerID,  
p.ProjectName, m.ModuleName,manager.Firstname+ ' ' + manager.Surname as SiteManagerName,e.Company,ob.OnboardingID,  
ob.AssignedTo,assstf.StaffPicture as AssignToStaffPic,ass.FirstName + ' ' + ass.Surname as AssignedToName,
ob.ReportingTo,rpt.StaffPicture as ReportingToStaffPic,rpt.FirstName + ' ' + rpt.Surname as ReportingToName,
ob.InterviewBoardID,
div.Value as Division
from StaffDetails s  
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
left join LookupDetails st  
on s.OnboardStaffStatusID=st.LookupID  
 left join LookupDetails il    
 on ob.InterviewLocationID=il.LookupID 
  left join LookupDetails ib    
 on ob.InterviewBoardID=ib.LookupID   
  left join Register r    
 on s.CreatedBy=r.ID     
 left join LookupDetails hh    
 on r.HowDidYouHereAboutUs=hh.LookupID 
left join LookupDetails inttyp  
on ob.InterviewTypeID=inttyp.LookupID  
left join Users usr  
on ob.InterviewerID=usr.UserID  
left join Staff istf  
on istf.StaffID=usr.StaffID  
left join Users ass  
on ob.AssignedTo=ass.UserID  
left join Staff assstf  
on ass.StaffID=assstf.StaffID  
left join Staff rpt  
on ob.ReportingTo=rpt.StaffID  
left join Lookup div 
on s.DepartmentID = div.LookupID
left join OnboardJobDeparment ojd  
on ob.DepartmentID=ojd.OnboardJobDepID  
left join @PositionList pl  
on ob.StaffDetailID=pl.StaffID AND ob.DepartmentID = pl.DepartmentID  
left join Projects p on ojd.ProjectID = p.ProjectID  
left join Modules m on ojd.ModuleID = m.ModuleID  
left join Staff manager on ojd.SiteManagerID = manager.StaffID  
left join Entity e on ojd.EntityID = e.EntityID  
left join (select * from StaffOnboardAddress where AddressType = 'Physical Address') sopa  
on s.StaffDetailsID=sopa.StaffDetailID  
left join (select * from StaffOnboardAddress where AddressType = 'Postal Address') sopoa  
on s.StaffDetailsID=sopoa.StaffDetailID
left join (select * from OnboardStatus_Log where StatusType = 'Onboard')  sl
on s.StaffDetailsID = sl.StaffDetailID
where 
--ob.StatusID=@StatusID  
(@StatusID is null or @StatusID = '' OR CharIndex(',' + convert(varchar,ob.StatusID) +',' ,  ',' + @StatusID + ',') > 0)    
and (@Name IS NULL OR (ISNULL(s.Firstname+' ','')+ISNULL(s.Surname,'')) like '%'+ @Name + '%')  
and (@CustomerName IS NULL OR ISNULL(e.Company,'') like '%'+ @CustomerName + '%')  
and (@ProjectName IS NULL OR ISNULL(p.ProjectName,'') like '%'+ @ProjectName + '%' OR ISNULL(p.ProjectNum,'') like '%'+ @ProjectName + '%')  
and (@Workcode IS NULL OR ISNULL(m.ModuleName,'') like '%'+ @Workcode + '%')  
and (@Workcode IS NULL OR ISNULL(m.ModuleName,'') like '%'+ @Workcode + '%')  
and (@RefNo IS NULL OR Cast(s.StaffDetailsID as nvarchar(max)) like '%'+ @RefNo + '%')  
and (@PassportNumber IS NULL OR s.PassportNo like '%'+ @PassportNumber + '%' OR s.IDNumber like '%'+ @PassportNumber + '%')  
and (@Regions is null or @Regions = '' OR CharIndex(',' + convert(varchar,sopa.Region) +',' ,  ',' + @Regions + ',') > 0  
OR CharIndex(',' + convert(varchar,sopoa.Region) +',' ,  ',' + @Regions + ',') > 0)  
and (@ProjectManager IS NULL OR ISNULL(manager.Firstname,'') like '%'+ @ProjectManager + '%' OR ISNULL(manager.Surname,'') like '%'+ @ProjectManager + '%')  
and (@InterviewTypeIDs is null or @InterviewTypeIDs = '' OR CharIndex(',' + convert(varchar,ob.InterviewTypeID) +',' ,  ',' + @InterviewTypeIDs + ',') > 0)  
and (@InterviewerIDs is null or @InterviewerIDs = '' OR CharIndex(',' + convert(varchar,ob.InterviewerID) +',' ,  ',' + @InterviewerIDs + ',') > 0)  
and (@InterviewLocationIDs is null or @InterviewLocationIDs = '' OR CharIndex(',' + convert(varchar,ob.InterviewLocationID) +',' ,  ',' + @InterviewLocationIDs + ',') > 0)  
and (@AssignedToList is null or @AssignedToList = '' OR CharIndex(',' + convert(varchar,ob.AssignedTo) +',' ,  ',' + @AssignedToList + ',') > 0)  
and (@Positions is null or @Positions = '' OR CharIndex(',' + convert(varchar,pl.PositionID) +',' ,  ',' + @Positions + ',') > 0) 
and ((@DateCreatedFromDate IS NULL AND @DateCreatedToDate IS NULL) OR (CAST(ob.DateCreated as date) >= CAST(@DateCreatedFromDate as date) AND CAST(ob.DateCreated as date) <= CAST(@DateCreatedToDate as date)))
and (@DivisionList is null or @DivisionList = '' OR CharIndex(',' + convert(varchar,s.DepartmentID) +',' ,  ',' + @DivisionList + ',') > 0)
	AND ((@TimelineInterviewStatusList ='' AND @TimelineInterviewDateFrom IS NULL AND @TimelineInterviewDateTo IS NULL) OR    
(@TimelineInterviewStatusList !='' AND @TimelineInterviewDateFrom IS NULL AND @TimelineInterviewDateTo IS NULL AND CHARINDEX(','+ convert(varchar
,sl.StatusID)+',',','+@TimelineInterviewStatusList+',')>0) OR    
(@TimelineInterviewStatusList ='' AND @TimelineInterviewDateFrom IS NOT NULL AND @TimelineInterviewDateTo IS NOT NULL AND sl.Date 
>= @TimelineInterviewDateFrom AND sl.Date <= @TimelineInterviewDateTo) OR    
(@TimelineInterviewStatusList !='' AND @TimelineInterviewDateFrom IS NOT NULL AND @TimelineInterviewDateTo IS NOT NULL AND sl.Date
 >= @TimelineInterviewDateFrom AND sl.Date <= @TimelineInterviewDateTo AND  CHARINDEX(','+ convert(varchar,sl.StatusID)+',',','+@TimelineInterviewStatusList+',')>0)) 
and (@InterviewNameIDs is null or @InterviewNameIDs = '' OR  
s.StaffDetailsID in (select StaffID from PreAssessmentStatus  
where OnboardPositionID is not null and CharIndex(',' + convert(varchar,OnboardPositionID) +',' ,  ',' + @InterviewNameIDs + ',') > 0)) 
and (@ReportingToList is null or @ReportingToList = '' OR CharIndex(',' + convert(varchar,ob.ReportingTo) +',' ,  ',' + @ReportingToList + ',') > 0)
AND (@Wildcard IS NULL OR s.EmailAddress like '%'+ @Wildcard + '%'    
  OR (ISNULL(s.Firstname+' ','')+ISNULL(s.Surname,'')) like '%'+ @Wildcard + '%' OR s.StaffNum like '%'+ @Wildcard + '%'
  OR s.TelNumber1 like '%'+ @Wildcard + '%' OR s.TelNumber2 like '%'+ @Wildcard + '%' OR s.TelNumber3 like '%'+ @Wildcard + '%'
  OR s.IDNumber like '%'+ @Wildcard + '%' OR Cast(s.StaffDetailsID as nvarchar(max)) like '%'+ @Wildcard + '%'
  OR s.PassportNo like '%'+ @Wildcard + '%' OR s.IDNumber like '%'+ @Wildcard + '%' OR ttl.Value like '%'+ @Wildcard + '%'
   OR gn.Value like '%'+ @Wildcard + '%' OR rc.Value like '%'+ @Wildcard + '%' OR s.WorkPermitNo like '%'+ @Wildcard + '%'
    OR cn.Value like '%'+ @Wildcard + '%' OR ctz.Value like '%'+ @Wildcard + '%' OR ds.Value like '%'+ @Wildcard + '%'
	 OR s.NatureOfDisablility like '%'+ @Wildcard + '%' OR cm.Value like '%'+ @Wildcard + '%' OR ck.Value like '%'+ @Wildcard + '%'
	  OR ce.Value like '%'+ @Wildcard + '%' OR np.Value like '%'+ @Wildcard + '%' OR pn.Value like '%'+ @Wildcard + '%'
	   OR st.Value like '%'+ @Wildcard + '%' OR st.Value like '%'+ @Wildcard + '%' OR ojd.DepartmentName like '%'+ @Wildcard + '%'
	    OR il.Value like '%'+ @Wildcard + '%' OR usr.FirstName+' '+usr.Surname like '%'+ @Wildcard + '%' OR e.Company like '%'+ @Wildcard + '%'
		 OR  p.ProjectName like '%'+ @Wildcard + '%' OR m.ModuleName like '%'+ @Wildcard + '%' OR ib.Value like '%'+ @Wildcard + '%'
		  OR ISNULL(sopa.Region,sopoa.Region) like '%'+ @Wildcard + '%' OR hh.Value like '%'+ @Wildcard + '%' OR ass.FirstName + ' ' + ass.Surname like '%'+ @Wildcard + '%'
		   OR sbd.IBANNumber like '%'+ @Wildcard + '%' OR sbd.SwiftCode like '%'+ @Wildcard + '%')

group by s.StaffDetailsID,st.Value,ob.StatusID,isnull(s.Firstname,''),isnull(s.Surname,''),inttyp.Value,ob.OnboardNextDate,s.EmailAddress,  
s.TelNumber1,s.StaffPicture,ojd.DepartmentName,pl.InterviewName,isnull(usr.Firstname,''),isnull(usr.Surname,''),  
istf.StaffPicture,ojd.ProjectID,ojd.ModuleID,ojd.EntityID,ojd.SiteManagerID,  
p.ProjectName, m.ModuleName,manager.Firstname+ ' ' + manager.Surname,e.Company,ob.OnboardingID,  
ob.AssignedTo,assstf.StaffPicture,ass.FirstName , ass.Surname,
ob.ReportingTo,rpt.StaffPicture,rpt.FirstName , rpt.Surname,
ob.InterviewBoardID,
div.Value
)X  
) outtbl  
  
  
SELECT C.*  
FROM #tmptbl C  
WHERE C.[Key] > @Start AND (C.[Key] <= (@end + @Start) OR @end = -1)  
  
If (OBJECT_ID('tempdb..#tmptbl') Is Not Null)  
Begin  
Drop Table #tmptbl  
End  
  
END  
  
SET ARITHABORT OFF
GO