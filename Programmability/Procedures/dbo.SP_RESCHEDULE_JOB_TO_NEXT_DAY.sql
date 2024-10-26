SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_RESCHEDULE_JOB_TO_NEXT_DAY]
AS

--Created By	:	Bhavesh
--Created Date	:	Not Sure
--Modified By	:	dylan
--modified Date	:	2024/10/02
--Comments		:	rewrote

DECLARE @MoveJobToNextDay varchar(50) = (select SettingValue from SystemSetting where SettingName = 'MOVE_JOB_TO_NEXT_DAY')
DECLARE @StatusesForReschedJobs varchar(max) = (select SettingValue from SystemSetting where SettingName = 'RESCHEDULE_JOB_DATE_IF_STATUS_SET_TO')

DECLARE @ProjIDs AS TABLE(ID INT, oldstart DATETIME, oldend DATETIME)

--update the start and end date of all jobs in the set status's
UPDATE Projects 
SET
	DateStart = DATEADD(DAY,1,DateStart),
	DateEnd = DATEADD(DAY,1,DateEnd)
OUTPUT inserted.ProjectID, deleted.DateStart, deleted.DateEnd INTO @projIDs
WHERE  isjob = 1
	AND CAST(DateStart as date) < CAST(GETDATE() as date)
	AND ProjectStateID IN (SELECT value FROM STRING_SPLIT(@StatusesForReschedJobs, ','))

--log that we have updated the dates
INSERT INTO JobDetailLog(JobID, [Type], OldValue, NewValue, [Date], UserID)
SELECT 
	P.ProjectID,
	'JobDateChanged',
	FORMAT(PS.oldstart,'dd/MM/yyyy hh:mm') + ' - ' + FORMAT(ps.oldend,'dd/MM/yyyy hh:mm'),
	FORMAT(P.DateStart,'dd/MM/yyyy hh:mm') + ' - ' + FORMAT(P.DateEnd,'dd/MM/yyyy hh:mm'),
	GETDATE(),
	1
FROM Projects P
LEFT JOIN @ProjIDs PS
	ON P.ProjectID = PS.ID
WHERE PS.ID IS NOT NULL

--update the customer due date if a tecvh HAS NOT been assigned
Update P
	Set CustomerDueDate = DateStart
FROM Projects P
LEFT JOIN @ProjIDs PS
	ON P.ProjectID = PS.ID
WHERE PS.ID IS NOT NULL
	AND NOT EXISTS(Select 1 From JobTechnician Where ProjectID = P.projectID and IsTechnician='true')

--insert call log
INSERT INTO CallLog([CallCreatorID], [CallDate], [EntityContactID], [DivID], [UserID], [CallDescription], [ApptDate], [AdvCall], 
			[CreateByID], [Date], [Enddate], [ReminderDate], [CallLogEntityID], ProjectID, isComplete, CallTypeID)
SELECT 
	1,
	GETDATE(),
	P.EntityContactID,
	P.DivID,
	1,
	'Job Overdue',
	DATEADD(Day, -1, GETDATE()),
	1,
	1,
	P.DateStart,
	P.DateStart,
	P.DateStart,
	P.EntityID,
	P.ProjectID,
	0,
	(SELECT TOP 1 LookupID FROM lookup WHERE class = 'calllog call type')
FROM Projects P
LEFT JOIN @ProjIDs PS
	ON P.ProjectID = PS.ID
WHERE PS.ID IS NOT NULL
GO