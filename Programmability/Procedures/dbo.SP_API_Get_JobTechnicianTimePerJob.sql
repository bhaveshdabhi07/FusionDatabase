SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_Get_JobTechnicianTimePerJob]
(
	@ProjectID int
)

AS

--Created By	:	Freddy
--Created Date	:	2022-06-24

--DECLARE @ProjectID int = 7861

Select
	S.Firstname + ' ' + S.Surname as [Technician],
	LEFT(S.FirstName,1) + LEFT(S.Surname,1) as [Initials],
	S.StaffPicture,
	Stat.[Status] as [CurrentStatus],
	CASE WHEN ISNULL(JTT.TotalTime,0) = 0 THEN ISNULL(JTT.TotalTime,0) ELSE ISNULL(JTT.TotalTime,0) / 60 END as [TotalTime],
	CASE WHEN ISNULL(JTT.TotalPauseTime,0) = 0 THEN ISNULL(JTT.TotalPauseTime,0) ELSE ISNULL(JTT.TotalPauseTime,0) / 60 END as [TotalPauseTime]
From JobTechnician JT
Left Join (Select ProjectID, StaffID, SUM(DurationMinutes) as TotalTime, SUM(PauseDurationMinutes) as [TotalPauseTime] From JobTechnicianTimesheet Where ProjectID = @ProjectID Group By ProjectID, StaffID) JTT
ON JT.ProjectID = JTT.ProjectID AND JT.StaffID = JTT.StaffID
Left Join (Select ProjectID, StaffID, MAX(Status) as [Status] From JobTechnicianTimesheet Where ProjectID = @ProjectID Group By ProjectID, StaffID) STAT
ON JT.ProjectID = STAT.ProjectID AND JT.StaffID = STAT.StaffID
Left Join Staff S
ON JT.StaffID = S.StaffID
Where JT.ProjectID = @ProjectID
GO