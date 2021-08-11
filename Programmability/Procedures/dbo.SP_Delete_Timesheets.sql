SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE procedure [dbo].[SP_Delete_Timesheets] (@userID INT , @DevapptIDs VARCHAR(1000))
AS


/***************************************************************************
Created by        :     Dylan Auton
Created date      :     2018/10/16
Last modified by  :     Hal Fynn
Last modified     :     2019/02/04 13:11

***************************************************************************/

--DECLARE @userID INT
--DECLARE @DevapptIDs VARCHAR(1000)

--SET @userID = 1
--SET @DevapptIDs = '255,256'

DECLARE @Error as varchar(8000)

SET @Error = isnull(@Error,'') + char(13) + ISNULL(
(
SELECT
CASE WHEN COUNT(DevApptStatus) > 0 THEN 'One or more of the selected Timesheet(s) have already been Authorised and cant be deleted' END
FROM DevAppointment D
LEFT JOIN Lookup L
ON L.LookupID = D.DevApptStatus
WHERE UPPER(L.Value) LIKE 'AUTHORISED' AND
(CharIndex( ',' + convert(varchar,DevApptID) +',' ,  ',' + @DevapptIDs + ',') > 0)
),'')

SET @Error = isnull(@Error,'') + char(13) + ISNULL(
(
SELECT
CASE WHEN COUNT(TB.TimesheetBillingID) > 0 THEN 'One or more of the selected Timesheet(s) have already been Billed and cant be deleted' END
FROM Timesheet T
LEFT JOIN TimesheetBilling TB
ON TB.TimesheetID = T.TimesheetID
WHERE TB.TimesheetBillingID IS NOT NULL AND
(CharIndex( ',' + convert(varchar,DevApptID) +',' ,  ',' + @DevapptIDs + ',') > 0)
),'')
 
/* --2019/02/04 -Hal- Users need to be able to delete their own open timesheets
SET @Error = isnull(@Error,'') + char(13) + ISNULL(
(
SELECT Top 1
CASE WHEN isnull(isAuthoriseTasks,0)  = 0 THEN  'User not authorised to delete Timesheets' END
from Staff S
LEFT JOIN Users U
ON U.StaffID = S.StaffID
where U.UserID = @userID
),'')
*/
--2019/02/04 -Hal- Users need to be able to delete their own open timesheets
SET @Error = isnull(@Error,'') + char(13) + ISNULL(
(
SELECT Top 1
'User not authorised to delete Timesheets' 
from Staff S
LEFT JOIN Users U
ON U.StaffID = S.StaffID
CROSS JOIN (SELECT DevapptID, ForUserId FROM DevAppointment where (CharIndex( ',' + convert(varchar,DevApptID) +',' ,  ',' + @DevapptIDs + ',') > 0) AND ForUSerID <> @userID ) DA
where U.UserID = @userID
AND isnull(isAuthoriseTasks,0)  = 0  
),'')

IF replace(isnull(@Error,''),char(13),'') = ''
BEGIN

DELETE FROM DevAppointment WHERE (CharIndex( ',' + convert(varchar,DevApptID) +',' ,  ',' + @DevapptIDs + ',') > 0)
DELETE FROM Timesheet WHERE (CharIndex( ',' + convert(varchar,DevApptID) +',' ,  ',' + @DevapptIDs + ',') > 0)

END
ELSE
BEGIN
SELECT @Error
END
GO