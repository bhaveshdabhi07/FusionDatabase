SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_PUBLIC_LMS_COURSE](
@Description AS NVARCHAR(MAX) = null,
@StartDate AS datetime,
@EndDate AS datetime,
@CourseID AS Int
)
AS
/***************************************************************************
Created by        :     Harsh Mehta
Created date      :     2022/06/10
Last modified by  :     
Last modified     :     
Comments		  :		
***************************************************************************/
BEGIN

Declare @CourseStatus nvarchar(max)
set @CourseStatus = (select SettingValue from SystemSetting where SettingName = 'LMS_COURSE_STATUS_NOT_DISPLAY_ONLINE')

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
where 
(@Description IS NULL OR lms.CourseName LIKE '%'+@Description+'%' OR lms.Description LIKE '%'+@Description+'%') AND
((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(lcd.StartDate as date) >= CAST(@StartDate as date) AND CAST(lcd.StartDate as date) <= CAST(@EndDate as date))) AND
(RTRIM(LTRIM(ISNULL(@CourseStatus,''))) = '' OR CharIndex(',' + Convert(varchar,lms.StatusID) +',' ,  ',' + @CourseStatus + ',') = 0) AND
(@CourseID IS NULL OR lms.CourseID = @CourseID)
END
GO