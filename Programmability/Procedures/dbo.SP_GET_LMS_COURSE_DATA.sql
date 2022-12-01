SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_LMS_COURSE_DATA]
(
@CourseID int,
@CourseTicketID int,
@CourseDateID int
)
AS
select 
lcd.CourseDateID,
lms.CourseID,
lms.CourseName,
lms.Description,
lms.AttendeeInstruction,
lcd.StartDate as Date,
lcd.StartTime as Time,
lcd.DurationHours,
lcd.DurationMinutes,
lms.MaxEventSize,
lms.EventImage,
lms.EventAttachment,
ISNULL(lms.Address1,'')+' '+ISNULL(lms.Address2,'')+' '+ISNULL(lms.Address3,'')+' '+ISNULL(lms.City,'')
		+' '+ISNULL(lms.State,'')+' ' +ISNULL(lms.Code,'')+' '+ISNULL(lms.Country,'') as Address,
		lct.CourseTicketID as TicketID,
		lct.TicketName,
		lct.TicketCost,
		lct.TicketCostType,
		lct.TicketDetails,
		lct.NoOfTicketsAvailable,
		lct.SellTo
from LMS_COURSE_MASTER lms 
left join LMS_COURSE_DATES lcd on lms.CourseID = lcd.CourseID
left join (select * from LMS_COURSE_TICKET_COST where ISNULL(ShowThisTicket,0) = 1) lct on lms.CourseID = lct.CourseID
where lms.CourseID = @CourseID AND lct.CourseTicketID = @CourseTicketID AND lcd.CourseDateID = @CourseDateID
GO