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

With TechTimesheet as 
(Select ROW_NUMBER() OVER (PARTITION BY StaffID ORDER BY TechnicianTimesheetID DESC) as RowNo,
ProjectID, 
StaffID,
PauseComments,
Status as [Status],
JobTimeStatusID
From JobTechnicianTimesheet Where ProjectID = @ProjectID)

Select
	S.StaffID,
	S.Firstname + ' ' + S.Surname as [Technician],
	LEFT(S.FirstName,1) + LEFT(S.Surname,1) as [Initials],
	S.StaffPicture,
	Stat.[Status] as [CurrentStatus],
	Stat.JobTimeStatusID as ClockInStatusID,
	ISNULL(JTT.PauseComments,STAT.PauseComments) as PauseComments,
	ROUND(CAST(CASE WHEN Convert(float,ISNULL(JTT.TotalTime,0)) = 0 THEN Convert(float,ISNULL(JTT.TotalTime,0)) ELSE Convert(float,ISNULL(JTT.TotalTime,0) / 60) END as float),2) as [TotalTime],
	ROUND(CAST(CASE WHEN ISNULL(JTT.TotalPauseTime,0) = 0 THEN ISNULL(JTT.TotalPauseTime,0) ELSE Convert(float,ISNULL(JTT.TotalPauseTime,0) / 60) END as float),2) as [TotalPauseTime]
From JobTechnician JT
Left Join (Select ProjectID, StaffID, MAX(PauseComments) as PauseComments, Convert(float,SUM(DurationMinutes)) as TotalTime, convert(float,SUM(PauseDurationMinutes)) as [TotalPauseTime] From JobTechnicianTimesheet Where ProjectID = @ProjectID Group By ProjectID, StaffID) JTT
ON JT.ProjectID = JTT.ProjectID AND JT.StaffID = JTT.StaffID
Left Join (select * from TechTimesheet where RowNo = 1) STAT
ON JT.ProjectID = STAT.ProjectID AND JT.StaffID = STAT.StaffID
Left Join Staff S
ON JT.StaffID = S.StaffID
Where JT.ProjectID = @ProjectID AND JT.IsTechnician='true'
GO