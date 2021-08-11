SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_GET_APPOINTMENT_MAP]
@EntityName nvarchar(max),
@ForUserID nvarchar(max),
@Division nvarchar(max),
@BusinessUnit nvarchar(max),
@StartDate datetime,
@EndDate datetime,
@IsDailyTracking bit
AS

--Created by	:	Bhavesh Dabhi
--Last modified	:	2020/02/10
--Modified By	:	Bhavesh Dabhi
--Last Modified	:	2020/08/18
--Comments		:	Changed the condition for daily tracking widget

print @IsDailyTracking

select 
a.AppointmentID,
e.Company as CompanyName,
(select top 1 ec.FirstName +' '+ec.Surname from AppointmentContacts ac join EntityContact ec on ac.EntityContactID = ec.EntityContactID where ac.apptID = a.AppointmentID) as ContactName,
a.EndDate,
a.Date as StartDate,
(select top 1 ac.EntityContactID from AppointmentContacts ac where ac.apptID = a.AppointmentID) as EntityContactID,
a.EntityID,
a.ForUserID as userid,
u.FirstName +' '+u.Surname as UserName,
a.Location,
a.Notes
from Appointment a
join Entity e on a.EntityID = e.EntityID
join Users u on a.userid = u.UserID
join Staff s on u.StaffID = s.StaffID
where a.Location IS NOT NULL AND
(@EntityName IS NULL OR e.Company LIKE '%' + @EntityName +'%') AND
(@ForUserID IS NULL OR CharIndex(',' + convert(varchar,a.ForUserID) +',' ,  ',' + @ForUserID + ',') > 0) AND
(@Division IS NULL OR A.ForUserID IN (select UserID from UserDivisions where CharIndex(',' + convert(varchar,DivisionID) +',' ,  ',' + @Division + ',') > 0)) AND
(@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0) AND
((@IsDailyTracking = 0 AND (@StartDate IS NULL OR CAST(a.ActualStartDate as DATE) >= CAST(@StartDate as DATE)) AND
(@EndDate IS NULL OR CAST(a.ActualEndDate as DATE) <= CAST(@EndDate as DATE))) OR
(@IsDailyTracking = 1 AND (@StartDate IS NULL OR a.ActualStartDate >= @StartDate) AND
(@EndDate IS NULL OR a.ActualEndDate <= @EndDate)))
GO