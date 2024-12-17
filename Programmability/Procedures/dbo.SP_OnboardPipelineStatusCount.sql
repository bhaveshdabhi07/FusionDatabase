SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_OnboardPipelineStatusCount]
(
@start BIGINT = null,
@end BIGINT = null,
@Order Int = null,
@Column varchar(8000) = null,
@UserId int = null,
@RoleID int = null,
@Name as varchar(8000) = null,
@InterviewboardID int = null,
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
Created date      :     23/09/2020
Last modified by  :     Bhavesh Dabhi
Last modified     :     12/12/2024
Comments		  :		Changed Created by To Register ID
***************************************************************************/
SET ARITHABORT ON
BEGIN

IF(@TimelineInterviewDateFrom IS NOT NULL AND @TimelineInterviewDateTo IS NOT NULL)
BEGIN
	SET @TimelineInterviewDateFrom = CONVERT(DATETIME, CONVERT(CHAR(8), @TimelineInterviewDateFrom, 112) + ' 00:00:00')
	SET @TimelineInterviewDateTo = CONVERT(DATETIME, CONVERT(CHAR(8), @TimelineInterviewDateTo, 112) + ' 23:59:59')
END

Declare @StaffDetailIDs Table
	(
	StaffDetailID int
	)

IF(ISNULL(@Positions,'') != '')
BEGIN
	insert into @StaffDetailIDs
	select StaffID from PreAssessmentStatus where CharIndex(',' + convert(varchar,OnboardPositionID) +',' ,  ',' + @Positions + ',') > 0
END

Declare @StatusViewColumn Table
	(
	StatusID int,
	[Status] nvarchar(max),
	Color nvarchar(max),
	Position int,
	UseCustomColor bit
	)

	insert into @StatusViewColumn
	select StatusID,l.Value,StatusColor,Position,UseCustomColor from StatusViewColumn
	JOIN Lookup l on StatusID = l.LookupID
	where UserID=@UserId and ClassType='onboardstatus' and ISNULL(isListStatus,0)=0 AND ISNULL(isHidden,0) !=1 and 
	((@InterviewboardID IS NULL AND TempID IS NULL) OR (@InterviewboardID IS NOT NULL AND TempID = @InterviewboardID))
	 
	Declare @UserCount int=0
	set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
	if @UserCount = 0
	BEGIN
	insert into @StatusViewColumn
	select StatusID,l.Value,StatusColor,Position,UseCustomColor from StatusViewColumn
	JOIN Lookup l on StatusID = l.LookupID
	where RoleID=@RoleID and ClassType='onboardstatus' and ISNULL(isListStatus,0)=0 AND ISNULL(isHidden,0)!=1 
	and ((@InterviewboardID IS NULL AND TempID IS NULL) OR (@InterviewboardID IS NOT NULL AND TempID = @InterviewboardID))
	END

;WITH LookupDetails (LookupID, Value)
AS
(
    SELECT LookupID, Value
    FROM Lookup
    WHERE Class IN ('gender','race','country','citizenship','disability','NoticePeriod','OnboardStatus','OnboardStaffStatus','InterviewLocation',
	'InterviewBoard','HowDidYouHereAboutUs')
)
		Select svc.StatusID StatusID,svc.Status Status,ISNULL(y.Count,0) Count
		,ISNULL(null,'0.00') Total,
		ISNULL(null,'0') TotalQty,ISNULL(null,'0.00') WeightedForecast,ISNULL(null,'0') WeightedQty,
		svc.UseCustomColor,svc.Color as StatusColor
		from @StatusViewColumn svc 
		left join 
		(SELECT X.StatusID,X.Status,COUNT(X.StaffDetailsID) Count
		 FROM 
		(
		select s.StaffDetailsID,st.Value Status,ob.StatusID from StaffDetails s
		 left join StaffBankDetails sbd on s.StaffDetailsID = sbd.StaffDetailID
		 left join (select LookupID,Value from Lookup where Class='title') ttl    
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
	left join OnboardJobDeparment ojd
	on ob.DepartmentID=ojd.OnboardJobDepID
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
	where 1=1 
	and (@Name IS NULL OR (ISNULL(s.Firstname+' ','')+ISNULL(s.Surname,'')) like '%'+ @Name + '%')
	and (@CustomerName IS NULL OR ISNULL(e.Company,'') like '%'+ @CustomerName + '%')
	and (@ProjectName IS NULL OR ISNULL(p.ProjectName,'') like '%'+ @ProjectName + '%' OR ISNULL(p.ProjectNum,'') like '%'+ @ProjectName + '%')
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
	and (@Positions is null or @Positions = '' OR ob.StaffDetailID IN (select StaffDetailID from @StaffDetailIDs))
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
	   OR st.Value like '%'+ @Wildcard + '%' OR os.Value like '%'+ @Wildcard + '%' OR ojd.DepartmentName like '%'+ @Wildcard + '%'
	    OR il.Value like '%'+ @Wildcard + '%' OR iv.FirstName+' '+iv.Surname like '%'+ @Wildcard + '%' OR e.Company like '%'+ @Wildcard + '%'
		 OR  p.ProjectName like '%'+ @Wildcard + '%' OR m.ModuleName like '%'+ @Wildcard + '%' OR ib.Value like '%'+ @Wildcard + '%'
		  OR ISNULL(sopa.Region,sopoa.Region) like '%'+ @Wildcard + '%' OR hh.Value like '%'+ @Wildcard + '%' OR ass.FirstName + ' ' + ass.Surname like '%'+ @Wildcard + '%'
		   OR sbd.IBANNumber like '%'+ @Wildcard + '%' OR sbd.SwiftCode like '%'+ @Wildcard + '%')
	group by s.StaffDetailsID,st.Value,ob.StatusID
		) X 
		WHERE X.StatusID !=0 
		Group By X.StatusID,X.Status) y
		on svc.StatusID= y.StatusID
		order by svc.Position
END
GO