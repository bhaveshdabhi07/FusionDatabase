SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Authorise_Timesheet] 
(@TimesheetID int,
@UserID int)

AS

--Created by		: Hal Fynn
--Created date		: 2015/10/26 17:19
--Last modified by	: Hal Fynn
--Last modified		: 2019/09/26 13:28
--Do not make any changes to this SP!

SET ANSI_WARNINGS OFF
SET NOCOUNT ON

DECLARE @AuthorizeStatus int = null
IF(@UserID is not null)
BEGIN
SET @AuthorizeStatus = (select Top 1 LookupID from ClientUserConfig where UserID = @UserID AND Type = 'TimesheetAuthoriseStatus')
END

INSERT INTO TimesheetBilling(TimesheetID, DivisionID, EntityID, ProjectID, ModuleID, TimesheetDate, TotalHours, Subject, Notes,
ClientRef, UserID, LineStatusID, BillingStatusID )
SELECT T.TimesheetID, P.DivID, T.EntityID, T.ProjectID, T.ModuleID, T.TimesheetDate, T.HoursDone, 
ltrim(rtrim(replace(DA.[Subject],'#',''))), DA.Notes,
DA.GeneralDescription, T.DeveloperID, 1 , isnull(T.NeedInvoice,0)
FROM Timesheet T
LEFT JOIN (SELECT TimesheetBillingID, TimesheetID FROM TimesheetBilling) TB
ON T.TimesheetID = TB.TimesheetID
LEFT JOIN (SELECT ProjectID,DivID,IsJob FROM Projects )P
ON T.ProjectID = P.ProjectID
LEFT JOIN (SELECT DevApptID, Notes,GeneralDescription,Subject FROM DevAppointment) DA
ON T.DevApptID = DA.DevApptID
where T.TimesheetID = @TimesheetID
AND TB.TimesheetBillingID is null
--Dylan 20160421 chnage to keep job timesheets out of billing
AND ISNULL(P.Isjob,0) = 0
 

UPDATE DevAppointment
SET DevapptStatus = ISNULL(@AuthorizeStatus, (SELECT TOP 1 LookupID FROM Lookup where class like 'devapptstatus' and value like '%authorise%')),
DateAuthorised = getdate(),
DatePosted = CASE WHEN DA.DatePosted is null THEN getdate() ELSE DA.DatePosted END
FROM DevAppointment DA
LEFT JOIN (SELECT TimesheetID, DevApptID FROM Timesheet) T
ON DA.DevapptID = T.DevApptID
WHERE T.TimesheetID = @TimesheetID
AND T.TimesheetID IN (SELECT TimesheetID FROM Timesheet)


SET ANSI_WARNINGS ON
SET NOCOUNT OFF

GO