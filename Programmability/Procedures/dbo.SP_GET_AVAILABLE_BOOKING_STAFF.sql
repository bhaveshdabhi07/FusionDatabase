SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_AVAILABLE_BOOKING_STAFF]
(@Start AS BIGINT,
@Length AS BIGINT,
@SortColumn as int ,
@SortDir as varchar(10),
@BasicData  as varchar(8000),
@JobRoleIDs as varchar(8000),
@StartDate as datetime = null,
@EndDate as datetime = null,
@EntityID as int,
@IsPrefefferedStaff as bit,
@StaffCalendarID as int
)
AS
BEGIN
--Created by :		BHAVESH DABHI
--Created date :	2023/10/02	
--Modified by : 	Bhavesh Dabhi
--Last modified :	2024/11/19
--Comments    :		Increased length of cell no field

if @Length = -1 Set @Length = 9223372036854775807 

Declare @Count int=0
Declare @DayCount int=0
Declare @UseCustomDates bit=(select top 1 Isnull(UseCustomDates,'false') from StaffCalendar where StaffCalendarID=@StaffCalendarID)
IF(@UseCustomDates = 'false')
	BEGIN
		set @DayCount = DATEDIFF(day,@StartDate,@EndDate) + 1
	END
ELSE
	BEGIN
		set @DayCount = (select  COUNT(BookingCustomDateMappingID) from StaffBookingCustomDates where StaffCalendarID=@StaffCalendarID)
	END

DECLARE @AvailableStatusID int = (select LookupID from Lookup where Value = 'Available' AND Class = 'StaffAvailabilityStatus')
DECLARE @NotAvailableStatusID int = (select LookupID from Lookup where Value = 'Not Available' AND Class = 'StaffAvailabilityStatus')

DECLARE @CancelStatus int = (select CAST(SettingValue as int) from SystemSetting where SettingName = 'CANCELLED_CALENDAR_STATUS')
DECLARE @StaffCancelStatus int = (select CAST(SettingValue as int) from SystemSetting where SettingName = 'STATUSES_FOR_STAFF_BOOKING_CANCELLED')

DECLARE @SDate datetime = @StartDate
DECLARE @EDate datetime = @EndDate

IF OBJECT_ID(N'tempdb..#AvailDateList', 'U') IS NOT NULL BEGIN DROP TABLE #AvailDateList END
CREATE TABLE #AvailDateList 
(
	ID int Identity(1,1),
	StaffID int,
	Date datetime
)

IF OBJECT_ID(N'tempdb..#NotAvailDateList', 'U') IS NOT NULL BEGIN DROP TABLE #NotAvailDateList END
CREATE TABLE #NotAvailDateList 
(
	ID int Identity(1,1),
	StaffID int,
	Date datetime
)

WHILE @SDate <= @EDate
begin
	IF(@UseCustomDates = 'false')
		BEGIN
			insert into #AvailDateList(StaffID,Date)
			select StaffID,@SDate from BookingStaffAvailability
			where CAST(@SDate as date) >= CAST(FromDate as date) AND CAST(@SDate as date) <= CAST(ToDate as date)
			AND StaffAvailabilityStatusID = @AvailableStatusID

			insert into #NotAvailDateList(StaffID,Date)
			select StaffID,@SDate from BookingStaffAvailability
			where CAST(@SDate as date) >= CAST(FromDate as date) AND CAST(@SDate as date) <= CAST(ToDate as date)
			AND StaffAvailabilityStatusID = @NotAvailableStatusID
		END
	ELSE
		BEGIN
			Declare @DateCount int=(select COUNT(BookingCustomDateMappingID) from StaffBookingCustomDates 
								where StaffCalendarID=@StaffCalendarID and Date=@SDate)
			IF @DateCount > 0
			BEGIN
				insert into #AvailDateList(StaffID,Date)
				select StaffID,@SDate from BookingStaffAvailability 
				where CAST(@SDate as date) >= CAST(FromDate as date) AND CAST(@SDate as date) <= CAST(ToDate as date) 
				AND StaffAvailabilityStatusID = @AvailableStatusID

				insert into #NotAvailDateList(StaffID,Date)
				select StaffID,@SDate from BookingStaffAvailability 
				where CAST(@SDate as date) >= CAST(FromDate as date) AND CAST(@SDate as date) <= CAST(ToDate as date) 
				AND StaffAvailabilityStatusID = @NotAvailableStatusID
			END
		END
	SET @SDate = Dateadd(Day,1, @SDate);
end;

IF OBJECT_ID(N'tempdb..#StaffAvailList', 'U') IS NOT NULL BEGIN DROP TABLE #StaffAvailList END
CREATE TABLE #StaffAvailList 
(
	ID int Identity(1,1),
	StaffID int,
	AvailCount int
)
insert into #StaffAvailList(StaffID,AvailCount)
select StaffID,Count(*) from #AvailDateList group by StaffID

IF OBJECT_ID(N'tempdb..#StaffNotAvailList', 'U') IS NOT NULL BEGIN DROP TABLE #StaffNotAvailList END
CREATE TABLE #StaffNotAvailList 
(
	ID int Identity(1,1),
	StaffID int,
	NotAvailCount int
)
insert into #StaffNotAvailList(StaffID,NotAvailCount)
select StaffID,Count(*) from #NotAvailDateList group by StaffID

IF OBJECT_ID(N'tempdb..#BookingList', 'U') IS NOT NULL BEGIN DROP TABLE #BookingList END
CREATE TABLE #BookingList 
(
	ID int Identity(1,1),
	StaffID int,
	BookingDays int
)
insert into #BookingList(StaffID,BookingDays)
select sbd.StaffID,Count(*) from StaffBookingDate sbd 
join StaffCalendar sc on sbd.StaffCalendarID = sc.StaffCalendarID
where isnull(sbd.StatusID,0)  != @StaffCancelStatus AND sc.StaffCalendarStatusID != @CancelStatus
AND CAST([Date] as date) >= CAST(@StartDate as date) AND CAST([Date] as date) <= CAST(@EndDate as date)
group by sbd.StaffID

IF OBJECT_ID(N'tempdb..#StaffIDs', 'U') IS NOT NULL BEGIN DROP TABLE #StaffIDs END
CREATE TABLE #StaffIDs 
(
	ID int Identity(1,1),
	StaffID int
)

insert into #StaffIDs(StaffID)
select StaffID from StaffJobRoleMapping where CharIndex(',' + convert(varchar,JobRoleID) +',' ,  ',' + @JobRoleIDs + ',') > 0

select StaffID into #PrefferedStaffIDs from EntityPreferredStaff where EntityID=@EntityID
select StaffID into #NotBookStaffIDs from EntityNotBookStaff where EntityID=@EntityID

select sbd.StaffID,max(sbd.Date) LastBookedDate into #StaffLastBookedDate from StaffBookingDate sbd
join StaffCalendar sc on sbd.StaffCalendarID = sc.StaffCalendarID
where sc.EntityID=@EntityID
Group by sbd.StaffID 

Declare @SancPermitTypeID int=(select top 1 LookupID from Lookup where Class='StaffPermitType' and Value='Sanc')
Declare @PermitTypeID int=(select top 1 LookupID from Lookup where Class='StaffPermitType' and Value='Permit')
Declare @IndemnityPermitTypeID int=(select top 1 LookupID from Lookup where Class='StaffPermitType' and Value='Indemnity')

IF OBJECT_ID(N'tempdb..#StaffList', 'U') IS NOT NULL BEGIN DROP TABLE #StaffList END
CREATE TABLE #StaffList
(
ID int Identity(1,1),
StaffID int,
StaffName varchar(5000),
StaffNum varchar(5000),
StaffPicture varchar(5000),
JobRoles varchar(5000),
Status varchar(100),
Suburb varchar(100),
Cell varchar(20),
Email varchar(50),
LastBookedDate datetime,
IsPreferred bit,
SancNo varchar(100),
SancExpiryDate datetime,
SancStatus varchar(20),
IndemnityNo varchar(100),
IndemnityExpiryDate datetime,
IndemnityStatus varchar(20),
PermitNo varchar(100),
PermitExpiryDate datetime,
PermitStatus varchar(20)
)

INSERT INTO #StaffList
SElect DISTINCT
s.StaffID,
s.Firstname + ' ' + ISNULL(s.Surname,'') as StaffName,
s.StaffNum,
s.StaffPicture,
STUFF((SELECT ', ' + CAST(ISNULL(l.Value,'') AS VARCHAR(max)) [text()]
         FROM StaffJobRoleMapping sjm
join Lookup l
ON sjm.JobRoleID = l.LookupID
         WHERE sjm.StaffID = s.StaffID AND  CharIndex(',' + convert(varchar,sjm.JobRoleID) +',' ,  ',' + @JobRoleIDs + ',') > 0
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as JobRoles,
(CASE WHEN al.StaffID IS NOT NULL AND (al.AvailCount - ISNULL(bl.BookingDays,0)) >= @DayCount THEN 'Available'
WHEN al.StaffID IS NOT NULL AND (al.AvailCount - ISNULL(bl.BookingDays,0)) != 0 AND (al.AvailCount - ISNULL(bl.BookingDays,0)) < @DayCount THEN 'Partially Booked'
WHEN al.StaffID IS NOT NULL AND bl.StaffID IS NOT NULL AND (al.AvailCount - bl.BookingDays) = 0 THEN 'Booked'
WHEN al.StaffID IS NOT NULL AND bl.StaffID IS NULL THEN 'Available'
WHEN al.StaffID IS NULL AND bl.StaffID IS NULL AND nal.StaffID IS NOT NULL THEN 'Not Available'
WHEN al.StaffID IS NULL AND bl.StaffID IS NOT NULL AND bl.BookingDays >= @DayCount THEN 'Booked'
WHEN al.StaffID IS NULL AND bl.StaffID IS NOT NULL AND bl.BookingDays < @DayCount THEN 'Partially Available'
ELSE 'No Availability Captured' END) as Status,
(select TOP 1 Address3 from StaffAddress where StaffID = s.StaffID AND (AddressType = 'Physical Address' OR AddressType = 'Postal Address')) as Suburb,
s.Cell,
s.Email,
lbd.LastBookedDate,
iif(ps.StaffID is null,'false','true') IsPreferred,
sn.PermitValue SancNo,
sn.ExpiryDate SancExpiryDate,
IIF(sn.ExpiryDate IS NOT NULL,IIF(sn.ExpiryDate<=CONVERT(date, GETDATE()),'Expired','Valid'),'') SancStatus,
ind.PermitValue IndemnityNo,
ind.ExpiryDate IndemnityExpiryDate,
IIF(ind.ExpiryDate IS NOT NULL,IIF(ind.ExpiryDate<=CONVERT(date, GETDATE()),'Expired','Valid'),'') IndemnityStatus,
pn.PermitValue PermitNo,
pn.ExpiryDate PermitExpiryDate,
IIF(pn.ExpiryDate IS NOT NULL,IIF(pn.ExpiryDate<=CONVERT(date, GETDATE()),'Expired','Valid'),'') PermitStatus
From Staff s
LEFT JOIN StaffPermits sn on s.StaffID=sn.StaffID and sn.PermitTypeID=@SancPermitTypeID
LEFT JOIN StaffPermits pn on s.StaffID=pn.StaffID and pn.PermitTypeID=@PermitTypeID
LEFT JOIN StaffPermits ind on s.StaffID=ind.StaffID and ind.PermitTypeID=@IndemnityPermitTypeID
left join #BookingList bl on s.StaffID = bl.StaffID
left join #StaffAvailList al on s.StaffID = al.StaffID
left join #StaffNotAvailList nal on s.StaffID = nal.StaffID
left join #PrefferedStaffIDs ps on s.StaffID = ps.StaffID
left join #StaffLastBookedDate lbd on s.StaffID = lbd.StaffID
where ISNULL(s.isActive,0) = 1 AND (s.StaffID NOT IN (select StaffID from #NotBookStaffIDs)) AND
(@BasicData IS NULL OR s.Firstname LIKE '%'+@BasicData+'%' OR s.Surname LIKE '%'+@BasicData+'%' OR s.StaffNum LIKE '%'+@BasicData+'%') AND
(@JobRoleIDs IS NULL OR s.StaffID IN (select StaffID from #StaffIDs)) AND
(isnull(@IsPrefefferedStaff,0)=0 or ps.StaffID is not null)


select * from #StaffList q
order by
CASE WHEN @SortColumn = 0 AND @SortDir is null
THEN StaffID END DESC,
CASE WHEN @SortColumn = 6 AND @SortDir = 'asc'
THEN StaffName END ASC,
  CASE WHEN @SortColumn = 6 AND @SortDir = 'desc'
THEN StaffName END DESC,
CASE WHEN @SortColumn = 7 AND @SortDir = 'asc'
THEN StaffNum END ASC,
  CASE WHEN @SortColumn = 7 AND @SortDir = 'desc'
THEN StaffNum END DESC,
CASE WHEN @SortColumn = 8 AND @SortDir = 'asc'
THEN JobRoles END ASC,
  CASE WHEN @SortColumn = 8 AND @SortDir = 'desc'
THEN JobRoles END DESC,
CASE WHEN @SortColumn = 9 AND @SortDir = 'asc'
THEN Suburb END ASC,
  CASE WHEN @SortColumn = 9 AND @SortDir = 'desc'
THEN Suburb END DESC,
CASE WHEN @SortColumn = 10 AND @SortDir = 'asc'
THEN Cell END ASC,
  CASE WHEN @SortColumn = 10 AND @SortDir = 'desc'
THEN Cell END DESC,
CASE WHEN @SortColumn = 11 AND @SortDir = 'asc'
THEN LastBookedDate END ASC,
  CASE WHEN @SortColumn = 11 AND @SortDir = 'desc'
THEN LastBookedDate END DESC,
CASE WHEN @SortColumn = 12 AND @SortDir = 'asc'
THEN Status END ASC,
  CASE WHEN @SortColumn = 12 AND @SortDir = 'desc'
THEN Status END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

select COUNT(*) from #StaffList

END
GO