SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[GetLeaveReport]
 @StaffID integer
AS
SELECT 
	isnull(LD.Value,'') as [Business Unit],
	[Approver] as [Leave Senior],
	isnull(S.Firstname,'') + ' ' + isnull(S.Surname,'') as [Full Name], 
	ISNULL(lt.leavetype, 'None') as [Leave Type],
	CONVERT(nvarchar, l.DateCreated, 103) as [Date Requested], 
	l.startdate as [First Day], 
	enddate as [Last Day],
	
	Round(CASE 
		WHEN charindex('Half',LP.LeavePeriod) > 0  THEN round(nodaystaken,2)
		WHEN charindex('Full',LP.LeavePeriod) > 0  THEN round(nodaystaken,2)
		WHEN charindex('Hourly',LP.LeavePeriod) > 0  THEN (datediff(n,l.startdate,l.enddate) /60.0) / HoursPErDay
	END,2) as [Actual Days Leave],
	replace(isnull(L.comments ,'') ,'Annual leave.','') as [Comments],
	'Status' = case isnull(L.isGranted,0) WHEN 0 THEN (CASE ISNULL(L.IsRejected,0) WHEN 0 THEN 'Pending' ELSE 'Rejected' END) ELSE 'Approved' END 
	
     
FROM 
(
	SELECT convert(varchar,LeaveID) + '#L' as [LeaveID], UserID, LeaveTypeID, PeriodTypeID,StartDate,EndDate,NoDaysTaken,IsGranted, l.IsRejected,l.DivID, Appr1, Appr2, Appr3, DateApproved,DateCreated,Comments FROM leave l
	UNION ALL
	SELECT convert(varchar,LeavePayoutID) + '#P', StaffID, -1,0,PayoutDate,PayoutDate,-isnull(NoOfDaysPaidOut,0),1,1, -1,LastEditedBy, null,null,LastEditedDate,DateCreated,'' FROM LeavePayout
) L
LEFT JOIN Staff S ON l.userid = S.Staffid 
LEFT JOIN (SELECT LEaveTypeID, LeaveType,cr FROM leavetype UNION ALL SELECT -1 ,'Exit/Payout',0) lt ON l.leavetypeid = lt.leavetypeid
LEFT JOIN leaveperiod lp on l.periodtypeid = lp.leaveperiodid
LEFT JOIN (SELECT LookupID, Value, Class FROM Lookup WHERE Class LIKE 'jobdepartment')LD ON LD.LookupID = S.JobDepartment
LEFT JOIN LOOKUP LDiv ON S.DepartmentID = LDiv.Lookupid
LEFT JOIN (SELECT LeaveDefaultID, HoursPErDay FROM LeaveProfileDetails) LPD ON S.LeaveProfileID = LPD.LeaveDefaultID 
LEFT JOIN Lookup LC ON S.citizenship = LC.Lookupid
LEFT JOIN (SELECT StaffID, isnull(Firstname,'') + ' ' + isnull(SurName,'') as [Approver] FROM Staff) SA1
ON isnull(L.Appr1,isnull(L.Appr2, isnull(L.Appr3,0)))  = SA1.StaffID
where S.Appr1=@StaffID and isgranted=1 and startdate>DATEADD(day,-1,GETDATE())

union

SELECT 
	isnull(LD.Value,'') as [Business Unit],
	[Approver] as [Leave Senior],
	isnull(S.Firstname,'') + ' ' + isnull(S.Surname,'') as [Full Name], 
	ISNULL(lt.leavetype, 'None') as [Leave Type],
	CONVERT(nvarchar, l.DateCreated, 103) as [Date Requested], 
		l.startdate as [First Day], 
	enddate as [Last Day],
	
	
	Round(CASE 
		WHEN charindex('Half',LP.LeavePeriod) > 0  THEN round(nodaystaken,2)
		WHEN charindex('Full',LP.LeavePeriod) > 0  THEN round(nodaystaken,2)
		WHEN charindex('Hourly',LP.LeavePeriod) > 0  THEN (datediff(n,l.startdate,l.enddate) /60.0) / HoursPErDay
	END,2) as [Actual Days Leave],
	replace(isnull(L.comments ,'') ,'Annual leave.','') as [Comments],
	'Status' = case isnull(L.isGranted,0) WHEN 0 THEN (CASE ISNULL(L.IsRejected,0) WHEN 0 THEN 'Pending' ELSE 'Rejected' END) ELSE 'Approved' END 
	
     
FROM 
(
	SELECT convert(varchar,LeaveID) + '#L' as [LeaveID], UserID, LeaveTypeID, PeriodTypeID,StartDate,EndDate,NoDaysTaken,IsGranted, l.IsRejected,l.DivID, Appr1, Appr2, Appr3, DateApproved,DateCreated,Comments FROM leave l
	UNION ALL
	SELECT convert(varchar,LeavePayoutID) + '#P', StaffID, -1,0,PayoutDate,PayoutDate,-isnull(NoOfDaysPaidOut,0),1,1, -1,LastEditedBy, null,null,LastEditedDate,DateCreated,'' FROM LeavePayout
) L
LEFT JOIN Staff S ON l.userid = S.Staffid 
LEFT JOIN (SELECT LEaveTypeID, LeaveType,cr FROM leavetype UNION ALL SELECT -1 ,'Exit/Payout',0) lt ON l.leavetypeid = lt.leavetypeid
LEFT JOIN leaveperiod lp on l.periodtypeid = lp.leaveperiodid
LEFT JOIN (SELECT LookupID, Value, Class FROM Lookup WHERE Class LIKE 'jobdepartment')LD ON LD.LookupID = S.JobDepartment
LEFT JOIN LOOKUP LDiv ON S.DepartmentID = LDiv.Lookupid
LEFT JOIN (SELECT LeaveDefaultID, HoursPErDay FROM LeaveProfileDetails) LPD ON S.LeaveProfileID = LPD.LeaveDefaultID 
LEFT JOIN Lookup LC ON S.citizenship = LC.Lookupid
LEFT JOIN (SELECT StaffID, isnull(Firstname,'') + ' ' + isnull(SurName,'') as [Approver] FROM Staff) SA1
ON isnull(L.Appr1,isnull(L.Appr2, isnull(L.Appr3,0)))  = SA1.StaffID
where S.Appr1 in
(
SELECT 
S.StaffID
     
FROM 
(
	SELECT convert(varchar,LeaveID) + '#L' as [LeaveID], UserID, LeaveTypeID, PeriodTypeID,StartDate,EndDate,NoDaysTaken,IsGranted, l.IsRejected,l.DivID, Appr1, Appr2, Appr3, DateApproved,DateCreated,Comments FROM leave l
	UNION ALL
	SELECT convert(varchar,LeavePayoutID) + '#P', StaffID, -1,0,PayoutDate,PayoutDate,-isnull(NoOfDaysPaidOut,0),1,1, -1,LastEditedBy, null,null,LastEditedDate,DateCreated,'' FROM LeavePayout
) L
LEFT JOIN Staff S ON l.userid = S.Staffid 
LEFT JOIN (SELECT LEaveTypeID, LeaveType,cr FROM leavetype UNION ALL SELECT -1 ,'Exit/Payout',0) lt ON l.leavetypeid = lt.leavetypeid
LEFT JOIN leaveperiod lp on l.periodtypeid = lp.leaveperiodid
LEFT JOIN (SELECT LookupID, Value, Class FROM Lookup WHERE Class LIKE 'jobdepartment')LD ON LD.LookupID = S.JobDepartment
LEFT JOIN LOOKUP LDiv ON S.DepartmentID = LDiv.Lookupid
LEFT JOIN (SELECT LeaveDefaultID, HoursPErDay FROM LeaveProfileDetails) LPD ON S.LeaveProfileID = LPD.LeaveDefaultID 
LEFT JOIN Lookup LC ON S.citizenship = LC.Lookupid
LEFT JOIN (SELECT StaffID, isnull(Firstname,'') + ' ' + isnull(SurName,'') as [Approver] FROM Staff) SA1
ON isnull(L.Appr1,isnull(L.Appr2, isnull(L.Appr3,0)))  = SA1.StaffID
where S.Appr1=@StaffID and isgranted=1 and startdate>DATEADD(day,-1,GETDATE())
)

and isgranted=1 and startdate>DATEADD(day,-1,GETDATE())
GO