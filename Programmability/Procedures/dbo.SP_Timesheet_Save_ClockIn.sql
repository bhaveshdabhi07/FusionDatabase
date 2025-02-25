SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Timesheet_Save_ClockIn]
AS

--Created by		: Hal Fynn
--Created date		: 2019/09/18 12:24
--Last modified by	: Freddy Schlechter
--Last modified		: 2020/03/16 08:30
--Comment			: Changed DevApptStatus insert on DevAppointment to select top 1 DevApptStatus Where Value = Open


--STEP 1: Automatically clock-out anyone that failed to do so:
UPDATE User_clockIn
SET ClockOut= CI.NewClockOutTime,
FailedToClockOut = 1
FROM User_clockIn C
LEFT JOIN (	SELECT CI.ID, CI.ClockIn, Min(CINext.ClockIn ) As [NextClockIn],
			CASE WHEN  Cast(Min(CINext.ClockIn ) as date) = cast(CI.Clockin as Date) THEN Min(CINext.ClockIn ) ELSE convert(varchar,CI.ClockIn,111) + ' 17:00:00' END as [NewClockOutTime]
			FROM User_clockIn CI
			LEFT JOIN (SELECT * FROM User_ClockIN) CINext
			ON CI.UserID = CINext.UserID AND CINext.ClockIn > CI.ClockIn 
			WHERE CI.ClockOut is null
			AND CINext.ID is not null
			GROUP BY CI.ID, CI.ClockIn
		) CI
	ON C.ID = CI.ID
WHERE C.ClockOut is null
AND CI.ID is not null

--STEP 2: Fix any clock-out times that are earlier than their clock-in times:
UPDATE User_clockIn 
SET ClockOut = CONVERT(varchar, ClockIn ,111) + ' 23:59:59',
FailedToClockOut = 1
WHERE ClockOut < ClockIn 
AND Clockout is not null


--STEP 3: Create Timesheets: 
DECLARE @ResultIDs as Table
(
ClockInID Bigint,
DevApptID Bigint
)

INSERT INTO DevAppointment (EntityID,ProjectID, ModuleID, [Date], [EndDate], IsAllDayAppt, [Notes], [GeneralDescription], CreateUserId, ForUserId, NeedInvoice, DevApptStatus, UniqueGroupID,ClientActivityListID,ClientActivityListItemID,Completed  )
OUTPUT INSERTED.DevApptID,  INSERTED.UniqueGroupID  INTO @ResultIDs(DevApptID, ClockInID )
SELECT P.EntityID, TT.ProjectID, TT.ModuleID, CI.ClockIn, CI.ClockOut, 0, isnull(TT.ReferenceNo,'') + CASE WHEN CI.FailedToClockOut = 1  THEN char(13)  + '(Failed to clock-out)' ELSE '' END  ,TT.[Description],CI.UserID, CI.UserID, TT.NeedInvoice  as [NeedInvoice], (SElect Top 1 LookupID FRom Lookup where Class = 'DevApptStatus' AND Value = 'Open'), CI.ID  , TT.ClientActivityListID,TT.ClientActivityListItemID, null
FROM User_clockIn CI
LEFT JOIN (SELECT * FROM TimesheetTemplate) TT
	ON CI.TimeSheetTemplateID = TT.TimesheetTemplateID 
LEFT JOIN (SELECT ProjectID, EntityID FROM Projects) P
	ON TT.ProjectID = P.ProjectID 
WHERE CI.DevApptID is null
AND CI.ClockOut is not null
AND TT.TimesheetTemplateID is not null
AND P.ProjectID is not null
AND TT.ModuleID is not null

INSERT INTO Timesheet (DevApptID, TimesheetDate, DeveloperID, EntityID, ProjectID, ModuleID, ProjectStatus, HoursDone, NeedInvoice, CapturedDate, UniqueGroupID )
SELECT DA.DevApptID, DA.[Date], DA.ForUserId, DA.EntityID, DA.ProjectID, DA.ModuleID, DA.[Notes], (datediff(SECOND, DA.[Date], DA.[EndDate]) / 60.0000) /60.0000 , DA.NeedInvoice, GETDATE(),DA.UniqueGroupID
FROM DevAppointment  DA
WHERE DA.DevApptID in (SELECT DevApptID FROM @ResultIDs)

UPDATE User_clockIn 
SET DevApptID = R.DevApptID 
FROM User_clockIn CI
LEFT JOIN @ResultIDs R
	ON CI.ID = R.ClockInID 
WHERE R.ClockInID is not null
GO