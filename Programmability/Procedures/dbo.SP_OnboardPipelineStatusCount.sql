SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_OnboardPipelineStatusCount]
(
@start BIGINT = null,
@end BIGINT = null,
@Order Int = null,
@Column varchar(max) = null,
@UserId int = null,
@RoleID int = null,
@Name as Nvarchar(max),
@InterviewboardID int = null,
@CustomerName as Nvarchar(max),
@ProjectName as Nvarchar(max),
@Workcode as Nvarchar(max),
@ProjectManager as Nvarchar(max),
@InterviewTypeIDs as Nvarchar(max),
@InterviewerIDs as Nvarchar(max),
@InterviewNameIDs as Nvarchar(max),
@InterviewLocationIDs as Nvarchar(max),
@PassportNumber as Nvarchar(max),
@RefNo as Nvarchar(max),
@Regions as Nvarchar(max),
@Positions as Nvarchar(max),
@AssignedToList as Nvarchar(max) = null,
@ReportingToList as Nvarchar(max) = null,
@DateCreatedFromDate datetime = null,    
@DateCreatedToDate datetime = null,
@DivisionList as Nvarchar(max) = null,
@TimelineInterviewStatusList as Nvarchar(max) = null,
@TimelineInterviewDateFrom datetime = null,    
@TimelineInterviewDateTo datetime = null
)
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     23/09/2020
Last modified by  :     Bhavesh Dabhi
Last modified     :     16/04/2024
Comments		  :		Added filters for Division, timeline interview status and timeline interview date
***************************************************************************/
SET ARITHABORT ON
BEGIN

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
	left join Onboarding ob
	on s.StaffDetailsID=ob.StaffDetailID 
	left join (select LookupID,Value from Lookup where Class='OnboardStatus') st
	on ob.StatusID=st.LookupID 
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
(@TimelineInterviewStatusList !='' AND @TimelineInterviewDateFrom IS NULL AND @TimelineInterviewDateTo IS NULL AND s.StaffDetailsID IN (select lst.StaffDetailID from OnboardStatus_Log lst where lst.StatusType = 'Onboard' AND CHARINDEX(','+ convert(varchar
  
,lst.StatusID)+',',','+@TimelineInterviewStatusList+',')>0)) OR    
(@TimelineInterviewStatusList ='' AND @TimelineInterviewDateFrom IS NOT NULL AND @TimelineInterviewDateTo IS NOT NULL AND s.StaffDetailsID IN (select lst.StaffDetailID from OnboardStatus_Log lst where lst.StatusType = 'Onboard' AND CAST(lst.Date as DATE) 
  
>= CAST(@TimelineInterviewDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineInterviewDateTo as DATE))) OR    
(@TimelineInterviewStatusList !='' AND @TimelineInterviewDateFrom IS NOT NULL AND @TimelineInterviewDateTo IS NOT NULL AND s.StaffDetailsID IN (select lst.StaffDetailID from OnboardStatus_Log lst where lst.StatusType = 'Onboard' AND CAST(lst.Date as DATE)
  
 >= CAST(@TimelineInterviewDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineInterviewDateTo as DATE) AND  CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineInterviewStatusList+',')>0))    
)

	and (@InterviewNameIDs is null or @InterviewNameIDs = '' OR 
	s.StaffDetailsID in (select StaffID from PreAssessmentStatus 
	where OnboardPositionID is not null and CharIndex(',' + convert(varchar,OnboardPositionID) +',' ,  ',' + @InterviewNameIDs + ',') > 0))
	and (@ReportingToList is null or @ReportingToList = '' OR CharIndex(',' + convert(varchar,ob.ReportingTo) +',' ,  ',' + @ReportingToList + ',') > 0)
		) X 
		WHERE X.StatusID !=0 
		Group By X.StatusID,X.Status) y
		on svc.StatusID= y.StatusID
		order by svc.Position
END
GO