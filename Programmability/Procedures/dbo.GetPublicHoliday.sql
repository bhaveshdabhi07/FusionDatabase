SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create Procedure [dbo].[GetPublicHoliday]
(@StartDate datetime,
@EndDate  datetime,
@StaffID int)
as
begin
print DATEPART(YYYY, @StartDate)
print DATEPART(YYYY, @EndDate)
if(DATEPART(YYYY, @StartDate) = DATEPART(YYYY, @EndDate))
begin
  select distinct
  ph.PublicHolidayID,
ph.Description,
DateAdd(YYYY,DATEPART(YYYY, @EndDate)-DATEPART(YYYY, ph.Date),ph.Date) as Date,
ph.CompanyOpen,
ph.thisYear,
ph.CountryID,
ph.IsWorkDay
   from Staff stf
join LeaveProfileDetails lpd
on stf.LeaveProfileID = lpd.LeavedefaultID
join Lookup lkp
on lpd.CountryID = lkp.LookupID
join PublicHoliday ph
on lkp.LookupID = ph.CountryID
where stf.isActive='true' and stf.StaffID=@StaffID and lkp.Class='country' and
((ph.Date >= @StartDate and ph.Date <= @EndDate and ph.thisYear = 'true')
or (DateAdd(YYYY,DATEPART(YYYY, @StartDate)-DATEPART(YYYY, ph.Date),ph.Date) >= @StartDate and
DateAdd(YYYY,DATEPART(YYYY, @EndDate)-DATEPART(YYYY, ph.Date),ph.Date) <=  @EndDate and ph.thisYear != 'true'))
end

else
begin
(select distinct
  ph.PublicHolidayID,
ph.Description,
DateAdd(YYYY,DATEPART(YYYY, @StartDate)-DATEPART(YYYY, ph.Date),ph.Date) as Date,
ph.CompanyOpen,
ph.thisYear,
ph.CountryID,
ph.IsWorkDay
   from Staff stf
join LeaveProfileDetails lpd
on stf.LeaveProfileID = lpd.LeavedefaultID
join Lookup lkp
on lpd.CountryID = lkp.LookupID
join PublicHoliday ph
on lkp.LookupID = ph.CountryID
where stf.isActive='true' and stf.StaffID=@StaffID and lkp.Class='country' and
((ph.Date >= @StartDate and ph.Date <= DateAdd(YYYY,DATEPART(YYYY, @StartDate)-DATEPART(YYYY, CONVERT(datetime, '31.12.2001', 104)), CONVERT(datetime, '31.12.2001', 104)) and ph.thisYear = 'true')
or (DateAdd(YYYY,DATEPART(YYYY, @StartDate)-DATEPART(YYYY, ph.Date),ph.Date) >=  @StartDate
and DateAdd(YYYY,DATEPART(YYYY, @StartDate)-DATEPART(YYYY, ph.Date),ph.Date) <=  DateAdd(YYYY,DATEPART(YYYY, @StartDate)-DATEPART(YYYY, CONVERT(datetime, '31.12.2001', 104)), CONVERT(datetime, '31.12.2001', 104)) and ph.thisYear != 'true')))
UNION
(select distinct
  ph.PublicHolidayID,
ph.Description,
DateAdd(YYYY,DATEPART(YYYY, @EndDate)-DATEPART(YYYY, ph.Date),ph.Date) as Date,
ph.CompanyOpen,
ph.thisYear,
ph.CountryID,
ph.IsWorkDay
   from Staff stf
join LeaveProfileDetails lpd
on stf.LeaveProfileID = lpd.LeavedefaultID
join Lookup lkp
on lpd.CountryID = lkp.LookupID
join PublicHoliday ph
on lkp.LookupID = ph.CountryID
where stf.isActive='true' and stf.StaffID=@StaffID and lkp.Class='country' and
((ph.Date >= DateAdd(YYYY,DATEPART(YYYY, @EndDate)-DATEPART(YYYY, CONVERT(datetime, '1.1.2001', 104)), CONVERT(datetime, '1.1.2001', 104)) and ph.Date <= @EndDate and ph.thisYear = 'true')
or (DateAdd(YYYY,DATEPART(YYYY, @EndDate)-DATEPART(YYYY, ph.Date),ph.Date) >=  DateAdd(YYYY,DATEPART(YYYY, @EndDate)-DATEPART(YYYY, CONVERT(datetime, '1.1.2001', 104)), CONVERT(datetime, '1.1.2001', 104)) and
DateAdd(YYYY,DATEPART(YYYY, @EndDate)-DATEPART(YYYY, ph.Date),ph.Date) <=  @EndDate and ph.thisYear != 'true'))) order by Date
end

end
GO