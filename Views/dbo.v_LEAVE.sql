SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE VIEW [dbo].[v_LEAVE]
AS
SELECT 
LeaveID,
UserID,
isnull(S.Firstname,'') + ' ' + isnull(S.Surname,'') as [Employee], 
L.LeaveTypeID,
ISNULL(lt.leavetype, 'None') as [LeaveType],
ISNULL(lp.leaveperiod, 'None') as [LeavePeriod],
startdate as [StartDate], 
enddate as [EndDate],
datediff(d,l.startdate,l.enddate)+ 1 as [DaysBooked],
cast(round(nodaystaken,2) as varchar) as [ActualDaysLeave],
case isnull(isGranted,0) WHEN 0 THEN 'No' ELSE 'Yes' END AS [LeaveGranted],
divid as [DivisionID],
lk.value as [Division] ,
l.Appr1,
l.Appr2,
l.Appr3,
SickNoteFileName
FROM leave l 
LEFT JOIN Staff S ON l.userid = S.Staffid 
LEFT JOIN leavetype lt ON l.leavetypeid = lt.leavetypeid
LEFT JOIN leaveperiod lp on l.periodtypeid = lp.leaveperiodid
LEFT JOIN lookup lk on l.divid = lk.lookupid

GO