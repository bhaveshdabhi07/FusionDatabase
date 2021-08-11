SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create VIEW [dbo].[Get_Opening_Balance] as
  SELECT
  S.StaffID,LB.Value as [Business Unit], S.StaffNum as [Resource Number], S.Firstname as [First Name], S.Surname,
convert(varchar,S.LeaveOBDate,111) as [OB Date], LT.LeaveType as [Type],  LOB.OpeningBalance as [OB days]
FROM Staff S
LEFT JOIN (SELECT * FROM LeaveOpeningBalance ) LOB
ON S.StaffID = LOB.StaffID
LEFT JOIN LeaveType LT
ON LOB.LeaveTypeID = LT.LeaveTypeID
LEFT JOIN Lookup LB
ON S.JobDepartment = LB.LookupID
--ORDER BY LB.Value, S.StaffNum, LT.LeaveType

GO