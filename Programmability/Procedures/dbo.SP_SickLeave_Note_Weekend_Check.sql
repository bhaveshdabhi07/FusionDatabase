SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_SickLeave_Note_Weekend_Check]
(
	@StaffID int,
	@LeaveStartDate datetime,
	@LeaveEndDate datetime
)

AS

--DECLARE @StaffID int = 1
--DECLARE @LeaveStartDate datetime = '2023-02-01'
--DECLARE @LeaveEndDate datetime = '2023-02-02'

Set @LeaveEndDate = DateAdd(day,1,@LeaveEndDate)

DECLARE @CountryID int = (Select LD.CountryID From LeaveProfileDetails LD Left Join Staff S ON LD.LeavedefaultID = S.LeaveProfileID where StaffID = @StaffID)
DECLARE @RequiresSickNote bit = 0

DECLARE @CountryName varchar(max) = (Select Value From Lookup where LookupID = @CountryID)



DECLARE @Call as table
(
	Datestamp date,
	SickNote bit
)

DECLARE @Pub as TABLE
(
	PubDate date,
	ThisYear bit,
	CountryID int,
	CompanyOpen bit,
	IsOptional bit,
	IsWorkDay bit
)

Insert Into @Pub (PubDate, ThisYear, CountryID, CompanyOpen, IsOptional, IsWorkDay)
Select
	CONVERT(date,Date),
	thisYear,
	CountryID,
	CompanyOpen,
	IsOptional,
	IsWorkDay
From PublicHoliday

DECLARE @CallStart date = DateAdd(day,-1,@LeaveStartDate)
DECLARE @CallEnd date = DateAdd(day,1,@LeaveStartDate)

WHILE (@CallEnd >= @CallStart)
BEGIN
Insert into @Call (Datestamp, SickNote)
Select
@CallStart,
CASE WHEN DateName(dw,@CallStart) IN ('Saturday','Sunday') THEN 1 ELSE 0 END

SET @CallStart = DateAdd(day,1,@CallStart)
END

Update @Pub
Set PubDate = DateAdd(year,(DatePart(year,@LeaveStartDate) - DatePart(year,PubDate)),PubDate)
Where ISNULL(ThisYear,0) = 0

Update C
Set SickNote = 1
From @Call C
Left Join @Pub P
ON C.Datestamp = P.PubDate
Where P.PubDate IS NOT NULL
AND P.CountryID = @CountryID

--2 Or More days
IF (DATEDIFF(day,@LeaveStartDate,@LeaveEndDate) > 1)
BEGIN
Set @RequiresSickNote = 1
END

--Public Holiday or weekend before
IF ((Select Top 1 SickNote From @Call) = 1)
BEGIN
Set @RequiresSickNote = 1
END

--Public Holiday or Weekend after
IF ((Select Top 1 SickNote From @Call Order By Datestamp DESC) = 1)
BEGIN
Set @RequiresSickNote = 1 
END

--Only Apply to South Africa
IF (@CountryName <> 'South Africa')
BEGIN
Set @RequiresSickNote = 0
END


Select @RequiresSickNote as [RequiresSickNote]
GO