SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Timesheet_Delete_Dupliacte]
(
@ForUserID int
)

AS

--Created by		: Hal Fynn
--Created date		: 2019/02/26 17:59
--Last modified by	: Hal Fynn
--Last modified		: 2019/02/26 17:59




--Remove the earliest duplicate (under the assumption that the latest update has the correct values)
DECLARE @IDs as table
(TimesheetID bigint)

INSERT INTO @IDs
SELECT  min(T.TimesheetID) 
FROM Timesheet T
LEFT JOIN 
(
	SELECT UniqueGroupID, ProjectID, ModuleID, timesheetdate, DeveloperID , count(TimesheetID)  as [Duplicates]
	FROM Timesheet 
	WHERE DeveloperID = @ForUserID
	AND TimesheetDate >  '2019/01/01'
	GROUP BY  UniqueGroupID, ProjectID, ModuleID, timesheetdate, DeveloperID
	HAVING count(TimesheetID) > 1
) TD
	ON T.UniqueGroupID =TD.UniqueGroupID AND  T.ProjectID = TD.ProjectID  AND  T.ModuleID = TD.ModuleID  AND  T.timesheetdate = TD.Timesheetdate AND T.DeveloperID = TD.DeveloperID 
LEFT JOIN Devappointment DA 
	ON T.DevapptID = DA.DevApptID
LEFT JOIN (SELECT * FROM TimesheetBilling) TB
	ON T.TimesheetID = TB.TimesheetID
WHERE TD.ProjectID is not null
and isnull(TB.IsComplete,0) = 0
Group by T.UniqueGroupID, T.ProjectID, T.ModuleID, T.timesheetdate, T.DeveloperID 


DELETE FROM TimesheetBilling where TimesheetID IN (SELECT TimesheetID FROM @IDs)
DELETE FROM Devappointment where DevApptID  IN (SELECT DevapptID FROM Timesheet where timesheetID IN (SELECT TimesheetID FROM @IDs))
DELETE FROM Timesheet where timesheetID IN (SELECT TimesheetID FROM @IDs)
GO