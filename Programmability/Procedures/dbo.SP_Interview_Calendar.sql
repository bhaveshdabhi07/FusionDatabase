SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Interview_Calendar]
(
@UserIDs nvarchar(max),
@StartDate datetime,
@EndDate datetime,
@DepartmentIDs nvarchar(max)
)
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2020/11/03
Last modified by  :    Mubin Saiyed 
Last modified     :     2020/04/06
Note			  :	    Added new parameter for departments

***************************************************************************/
BEGIN

	Declare @UserInterviewName Table
	(
		[StaffID] [varchar](max) NULL,
		[InterviewName] [varchar](max) NULL
	)
	insert into @UserInterviewName
	select distinct 
		StaffID,
		STUFF((
				SELECT ',' + op1.PositionName
				FROM PreAssessmentStatus ps1
join StaffOnboardPositions op1 on ps1.OnboardPositionID = op1.OnboardPositionID
        WHERE ps1.StaffID=ps.StaffID
        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
from PreAssessmentStatus ps where ps.OnboardPositionID is not null

	Declare @InterviewTable Table
	(
		[id] [int] NULL,
		[title] [varchar](max) NULL,
		[StartDate] [datetime] NULL,
		[EnDate] [datetime] NULL,
		[backgroundColor] [varchar](max) NULL,
		[textColor] [varchar](max) NULL,
		[UserName] [varchar](max) NULL,
		[InterviewType] [varchar](max) NULL,
		[Department] [varchar](max) NULL,
		[Interviewer] [varchar](max) NULL,
		[InterviewName] [varchar](max) NULL,
		[InterviewLocation] [varchar](max) NULL,
		[InterviewerPic] [varchar](max) NULL,
		[UserPic] [varchar](max) NULL,
		[OnboardStaffStatusID] [int] NULL,
		[OnboardStaffStatus] [varchar](max) NULL
	)
	DECLARE @baccolor varchar(max)
	DECLARE @textcolor varchar(max)
	set @baccolor = ISNULL((select Value from Configs where Name = 'CALENDER_APPT_COLOR'),'#66ccff')
	set @textcolor = ISNULL((select Value from Configs where Name = 'CALENDER_APPT_TXTCOLOR'),'#66ccff')

	insert into @InterviewTable 
	SELECT
		onb.StaffDetailID AS id,
		'('+sd.FirstName +' '+sd.Surname+') ('+ isnull(jd.DepartmentName,'')+') ('+isnull(un.InterviewName,'')+') ('+isnull(it.Value,'')+') ('+isnull(il.Value,'')')',
        onb.OnboardNextDate as StartDate,
		onb.OnboardNextDate as EnDate,
		@baccolor as backgroundColor,
		@textcolor as textColor,
		(sd.FirstName +' '+sd.Surname) as UserName,
		it.Value,
		jd.DepartmentName,
		usr.FirstName+' '+usr.Surname,
		un.InterviewName,
		il.Value,
		stf.StaffPicture,
		sd.StaffPicture,
		sd.OnboardStaffStatusID,
		os.Value
      from Onboarding onb
	join StaffDetails sd on onb.StaffDetailID=sd.StaffDetailsID
	left join (select LookupID,Value from lookup where Class='InterviewType') it on onb.InterviewTypeID=it.LookupID
	left join (select LookupID,Value from lookup where Class='InterviewLocation') il on onb.InterviewLocationID=il.LookupID
	left join (select LookupID,Value from lookup where Class='OnboardStaffStatus') os on sd.OnboardStaffStatusID=os.LookupID
	left join OnboardJobDeparment jd on onb.DepartmentID=jd.OnboardJobDepID
	left join Users usr on onb.InterviewerID=usr.UserID
	left join Staff stf on usr.StaffID=stf.StaffID
	left join @UserInterviewName un on onb.StaffDetailID=un.StaffID
      WHERE ((@StartDate is null and @EndDate is null) or 
	  (CAST(onb.OnboardNextDate as date) >= CAST(@StartDate as date) AND CAST(onb.OnboardNextDate  as date) <= CAST(@EndDate as date))) 
	  AND
	  (ISNULL(@UserIDs,'') ='' OR 
	  CHARINDEX(','+CONVERT(varchar,ISnull(onb.InterviewerID,0))+',',','+@UserIDs+',')>0)
	  AND
	  (ISNULL(@DepartmentIDs,'') ='' OR 
	  CHARINDEX(','+CONVERT(varchar,ISnull(onb.DepartmentID,0))+',',','+@DepartmentIDs+',')>0)

	select * FROM  @InterviewTable
END
GO