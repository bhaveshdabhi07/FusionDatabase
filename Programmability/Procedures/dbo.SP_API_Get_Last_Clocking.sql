SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_Get_Last_Clocking]
(
	@JobID int
)

AS

--Created By	:	Freddy
--Created Date	:	2022/07/04

Select 
	MAX(JT.TechnicianTimesheetID) as TechnicianTimesheetID,
	JT.ProjectID as JobID,
	JT.StaffID,
	S.Firstname + ' ' + S.Surname as [Technician],
	LEFT(S.FirstName,1) + LEFT(S.Surname,1) as [Initials],
	S.StaffPicture,
	MAX(JT.StartTime) as StartTime,
	MAX(JT.EndTime) as EndTime,
	MAX(JT.DurationMinutes) as DurationMinutes,
	MAX(JT.[Status]) as [CurrentStatus]
From JobTechnicianTimesheet JT
Left Join Staff S
ON JT.StaffID = S.StaffID
Where ProjectID = @JobID
Group By JT.ProjectID, JT.StaffID, S.Firstname, S.Surname, S.StaffPicture
GO