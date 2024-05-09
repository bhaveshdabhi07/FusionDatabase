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
Last modified by  :		Bhavesh Dabhi
Last modified     :		2024/05/09
Comments		  :		Added Staff Work Anniversary
***************************************************************************/

Declare @NoticeTypeID int
set @NoticeTypeID = (select TOP 1 LookupID from Lookup where Value = 'Message Board' and Class = 'MessageNoteType')

Declare @StartDatelv Datetime
Declare @EndDatelv Datetime
DECLARE @UserDepartment int
set @StartDatelv = DATEADD(DAY, 2 - DATEPART(WEEKDAY, GETDATE()), CAST(GETDATE() AS DATE))
set @EndDatelv = DATEADD(DAY, 8 - DATEPART(WEEKDAY, GETDATE()), CAST(GETDATE() AS DATE))
set @UserDepartment = (select stf.JobDepartment from Staff stf join Users uu on stf.StaffID = uu.StaffID where uu.UserID = @UserID)


select
n.Details,
n.Summary,
n.StartDate,
ISNULL(n.HeaderTextColor,'#000000') as HeaderTextColor
from NoticeBoard n
left join NoticeStaff ns on n.NoticeID = ns.NoticeID
left join NoticeDivision nd on n.NoticeID = nd.NoteID
left join UserDivisions ud on nd.DivisionID = ud.DivisionID
left join Users u on ud.UserID = u.UserID
left join BusinessUnitNote nb on n.NoticeID = nb.NoticeID
left join Staff s on nb.JobDepartmentID = s.JobDepartment
where CAST(n.StartDate as date) <= CAST(GETDATE() as date)
AND CAST(n.ExpDate as date) >= CAST(GETDATE() as date)
AND ((n.MessageType = 'Staff' AND ns.StaffID = @StaffID)
OR (n.MessageType = 'Division' AND u.StaffID = @StaffID)
OR (n.MessageType = 'Business Unit' AND s.StaffID = @StaffID)
)
AND n.NoticeType = @NoticeTypeID

select * from ((select
DATENAME(month, GETDATE()) + ' Client Birthdays & Anniversaries' as Summary,
'#000000' as HeaderTextColor,
EC.Firstname + ' ' + EC.Surname + ' (' + e.Company + ')' as [StaffName],
EC.ContactPicture StaffPicture,
EC.BirthDate BirthDate,
DATEDIFF(year,EC.BirthDate,GetDate()) as [AgeThisYear],
DAY(EC.BirthDate) as [Day],
DATENAME(month, GETDATE()) as [Month],
DATENAME(year, GETDATE()) as [Year],
'BirthDay' Type
from EntityContact EC
join Entity e on EC.EntityID = e.EntityID
where @EnableClientBirthAnniversary=1
and (@FilterSalesConsultant=0 or(@FilterSalesConsultant=1 and EC.SalesConsID=@StaffID))
and (EC.BirthDate IS NOT NULL
AND MONTH(EC.BirthDate) = MONTH(GETDATE())))
Union all
(select
DATENAME(month, GETDATE()) + ' Client Anniversaries' as Summary,
'#000000' as HeaderTextColor,
EC.Firstname + ' ' + EC.Surname  + ' (' + e.Company + ')' as [StaffName],
EC.ContactPicture StaffPicture,
EC.BirthDate BirthDate,
DATEDIFF(year,EC.BirthDate,GetDate()) as [AgeThisYear],
DAY(EC.BirthDate) as [Day],
DATENAME(month, GETDATE()) as [Month],
DATENAME(year, GETDATE()) as [Year],
'Anniversary' Type
from EntityContact EC
join Entity e on EC.EntityID = e.EntityID
where @EnableClientBirthAnniversary=1
and (@FilterSalesConsultant=0 or(@FilterSalesConsultant=1 and EC.SalesConsID=@StaffID))
and (EC.AnniversaryDate IS NOT NULL
AND MONTH(EC.AnniversaryDate) = MONTH(GETDATE())))) as CBA
order by DAY(CBA.BirthDate),MONTH(CBA.BirthDate)

IF(@IsClient = 0)
BEGIN

DECLARE @FilterByDivision varchar(50)
set @FilterByDivision = (select SettingValue from SystemSetting where SettingName = 'FILTER_BIRTHDAYS_BY_DIVISION')

DECLARE @Today datetime = GetDate()

Select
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
left join Lookup l on S.JobDepartment = l.LookupID  
where ISNULL(S.isActive,0) = 1 AND ISNULL(S.DoNotShowBDMsgBoard,0) = 0  
AND S.BirthDate IS NOT NULL  
AND DATEPART(month,S.BirthDate) = DATEPART(month,GETDATE())  
AND ((@FilterByDivision = 'TRUE' AND (S.Departmentid IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID))) OR @FilterByDivision != 'TRUE')  ) A
Order By A.RANK, A.[Day], A.StaffName
END

IF(@IsClient = 0)
BEGIN
Select
DATENAME(month, GETDATE()) + ' New Starters' as Summary,
'#000000' as HeaderTextColor,
S.Firstname + ' ' + S.Surname as [StaffName],
S.StaffPicture,
S.BirthDate,
ISNULL(p.Value,'') as Position,
ISNULL(l.Value,'') as BusinessUnit
From Staff S
left join Lookup l on S.JobDepartment = l.LookupID
left join Lookup p on S.position = p.LookupID
where ISNULL(S.isActive,0) = 1 AND ISNULL(S.DoNotShowBDMsgBoard,0) = 0
AND ((ISNULL(@IsAdmin, 0) = 1) OR (S.Departmentid IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)))
AND S.DateEmployed IS NOT NULL
AND MONTH(S.DateEmployed) = MONTH(GETDATE()) AND YEAR(S.DateEmployed) = YEAR(GETDATE())
order by S.DateEmployed
END

IF(@IsClient = 0)
BEGIN

DECLARE @EnableBusinessLeaves varchar(50)
set @EnableBusinessLeaves = (select SettingValue from SystemSetting where SettingName = 'ENABLE_WHOS_ON_LEAVE_BUSINESS_UNITS_WEEK')

Select
'Who''s on leave this week' as Summary,
'#000000' as HeaderTextColor,
S.Firstname + ' ' + S.Surname as [StaffName],
S.StaffPicture,
S.BirthDate,
ISNULL(p.Value,'') as Position,
ISNULL(l.Value,'') as BusinessUnit,
lv.StartDate,
lv.EndDate
From Staff S
join Leave lv on S.StaffID = lv.UserID
left join Lookup l on S.JobDepartment = l.LookupID
left join Lookup p on S.position = p.LookupID
where ISNULL(S.isActive,0) = 1 AND ISNULL(S.DoNotShowBDMsgBoard,0) = 0
AND ((ISNULL(@IsAdmin, 0) = 1) OR (S.Departmentid IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)))

AND lv.StartDate IS NOT NULL AND lv.EndDate IS NOT NULL
AND ((CAST(lv.StartDate as date) >= @StartDatelv AND CAST(lv.StartDate as date) <= @EndDatelv) OR
(CAST(lv.EndDate as date) >= @StartDatelv AND CAST(lv.EndDate as date) <= @EndDatelv) OR
(CAST(GETDATE() as date) >= CAST(lv.StartDate as date) AND CAST(GETDATE() as date) <= CAST(lv.EndDate as date)))
AND lv.isGranted = 1 and (lv.IsRejected is null or lv.IsRejected = 0)
AND ((@EnableBusinessLeaves = 'TRUE' AND S.JobDepartment = @UserDepartment) OR @EnableBusinessLeaves != 'TRUE')
order by lv.StartDate
END

IF(@IsClient = 0)
BEGIN

DECLARE @EnableBusinessLeavesMonth varchar(50)
DECLARE @EndOfMonth datetime
set @EnableBusinessLeavesMonth = (select SettingValue from SystemSetting where SettingName = 'ENABLE_WHOS_ON_LEAVE_BUSINESS_UNITS_MONTH')
set @EndOfMonth = EOMONTH(GETDATE())

Select
'Who''s on leave this month' as Summary,
'#000000' as HeaderTextColor,
S.Firstname + ' ' + S.Surname as [StaffName],
S.StaffPicture,
S.BirthDate,
ISNULL(p.Value,'') as Position,
ISNULL(l.Value,'') as BusinessUnit,
lv.StartDate,
lv.EndDate
From Staff S
join Leave lv on S.StaffID = lv.UserID
left join Lookup l on S.JobDepartment = l.LookupID
left join Lookup p on S.position = p.LookupID
where ISNULL(S.isActive,0) = 1 AND ISNULL(S.DoNotShowBDMsgBoard,0) = 0
AND ((ISNULL(@IsAdmin, 0) = 1) OR (S.Departmentid IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)))

AND lv.StartDate IS NOT NULL AND lv.EndDate IS NOT NULL
AND ((CAST(lv.StartDate as date) > @EndDatelv AND CAST(lv.StartDate as date) <= @EndOfMonth) OR
(CAST(lv.EndDate as date) > @EndDatelv AND CAST(lv.EndDate as date) <= @EndOfMonth))
AND lv.isGranted = 1 and (lv.IsRejected is null or lv.IsRejected = 0)
AND ((@EnableBusinessLeavesMonth = 'TRUE' AND S.JobDepartment = @UserDepartment) OR @EnableBusinessLeavesMonth != 'TRUE')
order by lv.StartDate
END

IF(@IsClient = 0)
BEGIN
Declare @StartDate Datetime
Declare @EndDate Datetime
set @StartDate = DATEADD(yy, DATEDIFF(yy, 0, GETDATE()), 0)
set @EndDate = DATEADD (dd, -1, DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) +1, 0))

select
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
from
Staff s
join LeaveProfileDetails lpd on s.LeaveProfileID = lpd.LeavedefaultID
join Lookup l on lpd.CountryID = l.LookupID
join PublicHoliday p on l.LookupID = p.CountryID
where  S.StaffID = @StaffID AND
((CAST(p.[Date] as date) >= CAST(@StartDate as date) AND CAST(p.[Date] as date) <= CAST(@EndDate as date))
OR (MONTH(p.[Date]) >= MONTH(@StartDate) AND MONTH(p.[Date]) <= MONTH(@EndDate) AND ISNULL(p.thisYear,0) = 0))
END

IF(@IsClient = 0)
BEGIN
DECLARE @DisplayNewOnboardedStaff varchar(50)
set @DisplayNewOnboardedStaff = (select SettingValue from SystemSetting where SettingName = 'DISPLAY_NEWLY_ONBOARDED_STAFF')
DECLARE @OnboardStaffStatus varchar(50)
set @OnboardStaffStatus = (select SettingValue from SystemSetting where SettingName = 'NEWLY_ONBOARDED_STATUS')

IF(@DisplayNewOnboardedStaff = 'TRUE')
BEGIN
	--Declare @SDate Datetime
	--Declare @EDate Datetime
	--set @SDate = CAST(GETDATE() AS DATE)
	--set @EDate = DATEADD(DAY, -6, CAST(GETDATE() AS DATE))

	select DISTINCT
	'Newly Onboarded Staff' as Summary,
	'#000000' as HeaderTextColor,
	s.StaffDetailsID,
	S.Firstname + ' ' + S.Surname as [StaffName],  
	S.StaffPicture,
	os.Date
	from StaffDetails s
	join Onboarding o on s.StaffDetailsID = o.StaffDetailID
	join (select Date,CurrentStatus,StaffDetailID,OnboardingID from OnboardStatus_Log where StatusType = 'Onboard') os on s.StaffDetailsID = os.StaffDetailID and o.OnboardingID = os.OnboardingID
	join (select * from Lookup where Class = 'OnboardStatus') st on os.CurrentStatus = st.Value
	where st.LookupID = @OnboardStaffStatus
	order by os.Date desc
END
END

IF(@IsClient = 0)
BEGIN
DECLARE @EnableWorkAnniversary varchar(50)
set @EnableWorkAnniversary = (select SettingValue from SystemSetting where SettingName = 'ENABLE_STAFF_WORK_ANNIVERSARY')
Select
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
S.StaffPicture StaffPicture,
S.DateEmployed as BirthDate,
DATEDIFF(year,S.DateEmployed,GetDate()) as [AgeThisYear],
DAY(S.DateEmployed) as [Day],
DATENAME(month, GETDATE()) as [Month],
DATENAME(year, GETDATE()) as [Year],
'Anniversary' Type
from Staff S
where @EnableWorkAnniversary='TRUE'
and (S.DateEmployed IS NOT NULL AND MONTH(S.DateEmployed) = MONTH(GETDATE()))) A
order by DAY(A.BirthDate),MONTH(A.BirthDate)
END
GO