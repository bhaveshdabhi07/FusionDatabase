SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_DASHBOARD_MESSAGES](
@StaffID int,
@UserID int,
@IsAdmin bit,
@IsClient bit,
@EnableClientBirthAnniversary bit,
@FilterSalesConsultant bit
)
as

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2020/12/15
Last modified by  :		Hemendra
Last modified     :		2026/02/18
Comments		  :		Get only active staff Birthday and anniversary , Display unpassed Holiday
***************************************************************************/

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

Declare @NoticeTypeID int
set @NoticeTypeID = (select TOP 1 LookupID from Lookup where Value = 'Message Board' and Class = 'MessageNoteType')

Declare @StartDatelv Datetime
Declare @EndDatelv Datetime
DECLARE @UserDepartment int
SET @StartDatelv = DATEADD(DAY, 2 - DATEPART(WEEKDAY, GETDATE()), CAST(GETDATE() AS DATE))
SET @EndDatelv = DATEADD(DAY, 8 - DATEPART(WEEKDAY, GETDATE()), CAST(GETDATE() AS DATE))
SET @EndDatelv =  DATEADD(second,86399,@EndDatelv)
set @UserDepartment = (select stf.JobDepartment from Staff stf join Users uu on stf.StaffID = uu.StaffID where uu.UserID = @UserID)

select TOP 100
	n.Details,
	n.Summary,
	n.StartDate,
	ISNULL(n.HeaderTextColor,'#000000') as HeaderTextColor
from NoticeBoard n
left join NoticeStaff ns 
	on n.NoticeID = ns.NoticeID
left join NoticeDivision nd 
	on n.NoticeID = nd.NoteID
left join UserDivisions ud 
	on nd.DivisionID = ud.DivisionID
left join Users u 
	on ud.UserID = u.UserID
left join BusinessUnitNote nb 
	on n.NoticeID = nb.NoticeID
left join Staff s 
	on nb.JobDepartmentID = s.JobDepartment
where CAST(n.StartDate as date) <= CAST(GETDATE() as date)
	AND CAST(n.ExpDate as date) >= CAST(GETDATE() as date)
	AND ((n.MessageType = 'Staff' AND ns.StaffID = @StaffID)
		OR (n.MessageType = 'Division' AND u.StaffID = @StaffID)
		OR (n.MessageType = 'Business Unit' AND s.StaffID = @StaffID))
	AND n.NoticeType = @NoticeTypeID

select 
	* 
from (
		(
		select TOP 100
			DATENAME(month, GETDATE()) + ' Client Birthdays & Anniversaries' as Summary,
			'#000000' as HeaderTextColor,
			EC.Firstname + ' ' + EC.Surname + ' (' + e.Company + ')' as [StaffName],
			EC.ContactPicture as StaffPicture,
			EC.BirthDate as BirthDate,
			DATEDIFF(year,EC.BirthDate,GetDate()) as [AgeThisYear],
			DAY(EC.BirthDate) as [Day],
			DATENAME(month, GETDATE()) as [Month],
			DATENAME(year, GETDATE()) as [Year],
			'BirthDay' as [Type]
		from EntityContact EC
		join Entity e 
			on EC.EntityID = e.EntityID
		where @EnableClientBirthAnniversary=1
			and (@FilterSalesConsultant=0 or(@FilterSalesConsultant=1 and EC.SalesConsID=@StaffID))
			and (EC.BirthDate IS NOT NULL
			AND MONTH(EC.BirthDate) = MONTH(GETDATE()))
		)

	Union all
		(
		select TOP 100
			DATENAME(month, GETDATE()) + ' Client Anniversaries' as Summary,
			'#000000' as HeaderTextColor,
			EC.Firstname + ' ' + EC.Surname  + ' (' + e.Company + ')' as [StaffName],
			EC.ContactPicture as StaffPicture,
			EC.BirthDate as BirthDate,
			DATEDIFF(year,EC.BirthDate,GetDate()) as [AgeThisYear],
			DAY(EC.BirthDate) as [Day],
			DATENAME(month, GETDATE()) as [Month],
			DATENAME(year, GETDATE()) as [Year],
			'Anniversary' as Type
		from EntityContact EC
		join Entity e 
			on EC.EntityID = e.EntityID
		where @EnableClientBirthAnniversary=1
			and (@FilterSalesConsultant=0 or(@FilterSalesConsultant=1 and EC.SalesConsID=@StaffID))
			and (EC.AnniversaryDate IS NOT NULL
			AND MONTH(EC.AnniversaryDate) = MONTH(GETDATE()))
		)
	) CBA
order by DAY(CBA.BirthDate),MONTH(CBA.BirthDate)



DECLARE @FilterByDivision varchar(50)
set @FilterByDivision = (select SettingValue from SystemSetting where SettingName = 'FILTER_BIRTHDAYS_BY_DIVISION')

DECLARE @Today datetime = GetDate()

Select TOP 100
	A.Summary,
	A.HeaderTextColor,
	A.StaffName,
	A.BirthDate,
	A.AgeThisYear,
	A.[Day],
	A.[Month],
	A.[Year],
	A.BusinessUnit
From (
	Select  
		DATENAME(month, GETDATE()) + ' Birthdays' as Summary,  
		'#000000' as HeaderTextColor,  
		ISNULL(S.NickName,S.Firstname) + ' ' + S.Surname as [StaffName],  
		S.StaffPicture,  
		S.BirthDate,  
		DATEDIFF(year,S.Birthdate,GetDate()) as [AgeThisYear],
		DATEPART(week,S.Birthdate) as [WeekNum],  
		DAY(S.BirthDate) as [Day],  
		DATENAME(month, GETDATE()) as [Month],  
		DATENAME(year, GETDATE()) as [Year],  
		ISNULL(l.Value,'') as BusinessUnit,
		CASE WHEN DATEPART(DAY,S.Birthdate) = DATEPART(DAY,GETDATE()) THEN 1
			WHEN DATEPART(DAY,S.Birthdate) > DATEPART(DAY,GETDATE()) THEN 2
			ELSE 3 
		END as [RANK]
	From Staff S  
	left join (SELECT LookupID, Value FROM Lookup) l 
		on S.JobDepartment = l.LookupID  
	LEFT JOIN UserDivisions UD
		ON UD.userID = @UserID
			AND UD.DivisionID = S.Departmentid
	where ISNULL(S.isActive,0) = 1
		AND ISNULL(S.DoNotShowBDMsgBoard,0) = 0  
		AND S.BirthDate IS NOT NULL  
		AND DATEPART(month,S.BirthDate) = DATEPART(month,GETDATE())  
		AND ((@FilterByDivision = 'TRUE' AND UD.UserDivisionID IS NOT NULL) OR @FilterByDivision != 'TRUE')  
		AND @IsClient = 0 
	) A
Order By A.RANK, A.[Day], A.StaffName


Select TOP 100
	DATENAME(month, GETDATE()) + ' New Starters' as Summary,
	'#000000' as HeaderTextColor,
	S.Firstname + ' ' + S.Surname as [StaffName],
	S.StaffPicture,
	S.BirthDate,
	ISNULL(p.Value,'') as Position,
	ISNULL(l.Value,'') as BusinessUnit
From Staff S
left join (SELECT LookupID, Value FROM Lookup) l 
	on S.JobDepartment = l.LookupID
left join (SELECT LookupID, Value FROM Lookup) p 
	on S.position = p.LookupID
LEFT JOIN UserDivisions UD
		ON UD.userID = @UserID
			AND UD.DivisionID = S.Departmentid
where ISNULL(S.isActive,0) = 1 
	AND ISNULL(S.DoNotShowBDMsgBoard,0) = 0
	AND ((ISNULL(@IsAdmin, 0) = 1) OR (UD.UserDivisionID IS NOT NULL))
	AND S.DateEmployed IS NOT NULL
	AND MONTH(S.DateEmployed) = MONTH(GETDATE()) 
	AND YEAR(S.DateEmployed) = YEAR(GETDATE())
	AND @IsClient = 0
order by S.DateEmployed


IF(@IsClient = 0)
BEGIN

DECLARE @EnableBusinessLeaves varchar(50)
set @EnableBusinessLeaves = (select SettingValue from SystemSetting where SettingName = 'ENABLE_WHOS_ON_LEAVE_BUSINESS_UNITS_WEEK')

Select TOP 100
	'Who''s on leave this week' as Summary,
	'#000000' as HeaderTextColor,
	S.Firstname + ' ' + S.Surname as [StaffName],
	S.StaffPicture,
	S.BirthDate,
	ISNULL(p.Value,'') as Position,
	ISNULL(l.Value,'') as BusinessUnit,
	lv.StartDate,
	lv.EndDate
From (SELECT StaffID,Firstname,Surname,StaffPicture,BirthDate,JobDepartment,position,Departmentid,isActive,DoNotShowBDMsgBoard FROM Staff) S
join Leave lv 
	on S.StaffID = lv.UserID
left join (SELECT LookupID, Value FROM Lookup) l 
	on S.JobDepartment = l.LookupID
left join (SELECT LookupID, Value FROM Lookup) p 
	on S.position = p.LookupID
LEFT JOIN UserDivisions UD
		ON UD.userID = @UserID
			AND UD.DivisionID = S.Departmentid
where ISNULL(S.isActive,0) = 1 
	AND ISNULL(S.DoNotShowBDMsgBoard,0) = 0
	AND ((ISNULL(@IsAdmin, 0) = 1) OR (UD.UserDivisionID IS NOT NULL))
	AND lv.StartDate IS NOT NULL 
	AND lv.EndDate IS NOT NULL
	AND ((lv.StartDate >= @StartDatelv AND lv.StartDate <= @EndDatelv) OR
		 (lv.EndDate >= @StartDatelv AND lv.EndDate <= @EndDatelv) OR
		 (GETDATE() >= lv.StartDate AND GETDATE() <= lv.EndDate ))
	AND lv.isGranted = 1 
	and (lv.IsRejected is null or lv.IsRejected = 0)
	AND ((@EnableBusinessLeaves = 'TRUE' AND S.JobDepartment = @UserDepartment) OR @EnableBusinessLeaves != 'TRUE')
	AND @IsClient = 0
order by lv.StartDate
END

DECLARE @EnableBusinessLeavesMonth varchar(50)
DECLARE @EndOfMonth datetime
set @EnableBusinessLeavesMonth = (select SettingValue from SystemSetting where SettingName = 'ENABLE_WHOS_ON_LEAVE_BUSINESS_UNITS_MONTH')
set @EndOfMonth = EOMONTH(GETDATE())
SET @EndOfMonth =  DATEADD(second,86399,@EndOfMonth)

Select TOP 100
	'Who''s on leave this month' as Summary,
	'#000000' as HeaderTextColor,
	S.Firstname + ' ' + S.Surname as [StaffName],
	S.StaffPicture,
	S.BirthDate,
	ISNULL(p.Value,'') as Position,
	ISNULL(l.Value,'') as BusinessUnit,
	lv.StartDate,
	lv.EndDate
From (SELECT StaffID,Firstname,Surname,StaffPicture,BirthDate,JobDepartment,position,Departmentid,isActive,DoNotShowBDMsgBoard FROM Staff) S
join Leave lv 
	on S.StaffID = lv.UserID
left join (SELECT LookupID, Value FROM Lookup) l 
	on S.JobDepartment = l.LookupID
left join (SELECT LookupID, Value FROM Lookup) p 
	on S.position = p.LookupID
LEFT JOIN UserDivisions UD
		ON UD.userID = @UserID
			AND UD.DivisionID = S.Departmentid
where ISNULL(S.isActive,0) = 1 
	AND ISNULL(S.DoNotShowBDMsgBoard,0) = 0
	AND ((ISNULL(@IsAdmin, 0) = 1) OR (UD.UserDivisionID IS NOT NULL))
	AND lv.StartDate IS NOT NULL 
	AND lv.EndDate IS NOT NULL
	AND ((lv.StartDate > @EndDatelv AND lv.StartDate <= @EndOfMonth) OR
		 (lv.EndDate > @EndDatelv AND lv.EndDate <= @EndOfMonth))
	AND lv.isGranted = 1 
	and (lv.IsRejected is null or lv.IsRejected = 0)
	AND ((@EnableBusinessLeavesMonth = 'TRUE' AND S.JobDepartment = @UserDepartment) OR @EnableBusinessLeavesMonth != 'TRUE')
	AND @IsClient = 0
order by lv.StartDate

Declare @StartDate Datetime
Declare @EndDate Datetime
set @StartDate = DATEADD(yy, DATEDIFF(yy, 0, GETDATE()), 0)
set @EndDate = DATEADD (dd, -1, DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) +1, 0))
SET @EndDate =  DATEADD(second,86399,@EndDate)

select TOP 100
	'Holidays' as Summary,
	'#000000' as HeaderTextColor,
	p.PublicHolidayID,
	p.[Description],
	dateadd(year, (YEAR(GETDATE()) - year(p.[Date])), p.[Date]) as [Date],
	p.CompanyOpen,
	p.thisYear,
	p.CountryID,
	p.IsWorkDay,
	l.Value as CountryName
from Staff s
join LeaveProfileDetails lpd 
	on s.LeaveProfileID = lpd.LeavedefaultID
join (SELECT LookupID, Value FROM Lookup) l 
	on lpd.CountryID = l.LookupID
join PublicHoliday p 
	on l.LookupID = p.CountryID
where  S.StaffID = @StaffID 
	AND ((p.[Date] >= @StartDate AND p.[Date] <= @EndDate)
		OR (MONTH(p.[Date]) >= MONTH(@StartDate) AND MONTH(p.[Date]) <= MONTH(@EndDate) AND ISNULL(p.thisYear,0) = 0))
		and DATEADD(YEAR, (YEAR(GETDATE()) - YEAR(p.[Date])), p.[Date])  >= CAST(GETDATE() AS DATE)
	AND @IsClient = 0


DECLARE @DisplayNewOnboardedStaff varchar(50)
set @DisplayNewOnboardedStaff = (select SettingValue from SystemSetting where SettingName = 'DISPLAY_NEWLY_ONBOARDED_STAFF')
DECLARE @OnboardStaffStatus varchar(50)
set @OnboardStaffStatus = (select SettingValue from SystemSetting where SettingName = 'NEWLY_ONBOARDED_STATUS')


select DISTINCT TOP 100
	'Newly Onboarded Staff' as Summary,
	'#000000' as HeaderTextColor,
	s.StaffDetailsID,
	S.Firstname + ' ' + S.Surname as [StaffName],  
	S.StaffPicture,
	os.Date
from StaffDetails s
join Onboarding o 
	on s.StaffDetailsID = o.StaffDetailID
join (select Date,CurrentStatus,StaffDetailID,OnboardingID from OnboardStatus_Log where StatusType = 'Onboard') os 
	on s.StaffDetailsID = os.StaffDetailID 
		and o.OnboardingID = os.OnboardingID
join (SELECT LookupID, Value FROM Lookup) st 
	on os.CurrentStatus = st.Value
where st.LookupID = @OnboardStaffStatus
	AND @IsClient = 0
	AND @DisplayNewOnboardedStaff = 'TRUE'
order by os.Date desc



DECLARE @EnableWorkAnniversary varchar(50)
set @EnableWorkAnniversary = (select SettingValue from SystemSetting where SettingName = 'ENABLE_STAFF_WORK_ANNIVERSARY')

Select TOP 100
	A.Summary,
	A.HeaderTextColor,
	A.StaffName,
	A.[Day],
	A.[Month],
	A.[Year]
From (
	select
		DATENAME(month, GETDATE()) + ' Work Anniversary' as Summary,
		'#000000' as HeaderTextColor,
		S.Firstname + ' ' + S.Surname as [StaffName],
		S.StaffPicture as StaffPicture,
		S.DateEmployed as BirthDate,
		DATEDIFF(year,S.DateEmployed,GetDate()) as [AgeThisYear],
		DAY(S.DateEmployed) as [Day],
		DATENAME(month, GETDATE()) as [Month],
		DATENAME(year, GETDATE()) as [Year],
		'Anniversary' as Type
	from Staff S
	where @EnableWorkAnniversary='TRUE'
		AND (S.DateEmployed IS NOT NULL AND MONTH(S.DateEmployed) = MONTH(GETDATE()))
		AND @IsClient = 0 and ISNULL(S.isActive,0) = 1
	) A
order by DAY(A.BirthDate),
			MONTH(A.BirthDate)
GO