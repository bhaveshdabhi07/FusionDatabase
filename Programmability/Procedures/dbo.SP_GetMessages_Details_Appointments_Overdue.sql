SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_GetMessages_Details_Appointments_Overdue]
(@UserID int
)
as


--Created by         :      Freddy Schlechter
--Created date             :      2019/05/14 20:55
--Last modified by   :      Bhavesh Dabhi
--Last modified            :      2019/07/23 17:00

SELECT 
	A.AppointmentID,
	A.EntityID,
	E.Company as CompanyName,
	EC.FirstName + ' ' + EC.Surname as ContactName,
	A.[Date] as DateCreated,
	A.[Subject] as [Subject],
	A.[Location] as [Location],
	(CASE WHEN A.Held = 1 THEN 'Meeting Held (Complete)' WHEN A.NotHeld = 1 THEN 'Meeting Not Held' WHEN A.Cancelled = 1 THEN 'Meeting Cancelled' WHEN A.newSale = 1 THEN  'New Appointment' ELSE 'Open' END) as MeetingType,
	(select StatusColor from StatusViewColumn where ClassType = 'AppointmentMeetingType' AND isListStatus = 1 AND StatusID = 
	(CASE WHEN A.Held = 1 THEN 2 WHEN A.NotHeld = 1 THEN 3 WHEN A.Cancelled = 1 THEN 4 WHEN A.newSale = 1 THEN 5 ELSE 1 END)
	 AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [StatusColor],
	 A.ProjectID
FROM Appointment A
Left Join Entity E
ON A.EntityID = E.EntityID
Left Join EntityContact EC
ON A.EntityContactID = EC.EntityContactID
left join Users u on A.ForUserID = u.UserID
WHERE ForUserID = @UserID AND isnull(Dismissed,0) = 0 AND Isnull(Held,0) = 0 AND isnull(NotHeld,0) = 0
AND Cast(A.[Date] as date) < cast(getdate() as date)
GO