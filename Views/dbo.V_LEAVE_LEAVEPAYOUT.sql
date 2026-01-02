SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_LEAVE_LEAVEPAYOUT]
AS
SELECT  
    lv.LeaveID,
    lv.UserID,
    CAST(lv.LeaveTypeID AS INT) AS LeaveTypeID,
    lv.PeriodTypeID,
    lv.DivID,
    sf.JobDepartment,
    lv.DateCreated,
    lv.StartDate,
    lv.EndDate,
    ISNULL(lv.NoDaysTaken,0)   AS NoDaysTaken,
    CAST(ISNULL(lv.NoDaysTaken,0) * 8 AS DECIMAL(18,2)) AS LeaveHours,
    lv.LeaveCycle,
    lv.Comments,
    CAST(lv.isGranted AS BIT) AS IsGranted,
    lv.JobPositionID,
    lv.TimeSheet,
    lv.LeaveProfileID,
    lv.Appr1,
    lv.Appr2,
    lv.Appr3,
    lv.isAppr1,
    lv.isAppr2,
    lv.isAppr3,
    lv.StudyNoteFileName,
    CAST(lv.IsRejected AS BIT) AS IsRejected,
    lv.DateApproved,
    lv.ApproveComments,
    ISNULL(lv.NoDaysTaken,0)   AS ActualLeaveDays,
    sf.Firstname,
    sf.Surname,
    Isnull(sf.Firstname+' ','')+Isnull(sf.Surname,'') AS UserName,
    lvt.LeaveType              AS LeaveTypeName,
    ISNULL(lvt.Color,'#000000') AS LeaveTypeColor,
    lvper.LeavePeriod          AS PeriodTypeName,
    lpd.LeaveName              AS LeaveProfileName,
    sf.StaffNum                AS EmpNo,
    div.Value                  AS DivisionName,
    bu.Value                   AS BusinessUnitName,
    po.Value                   AS PositionName,
    ctry.Value                 AS CountryName,
	CASE
    WHEN lv.IsRejected = 1 THEN 'Rejected'
    WHEN lv.IsGranted = 1 THEN 'Approved'
    ELSE 'Pending' END AS LeaveStatus,
    sf.StaffPicture AS StaffImage,
	ISNULL(
    STUFF(
          CASE 
              WHEN (lv.Appr1 = 0 OR lv.Appr1 IS NULL)
                   AND NULLIF(CONCAT(Ap2.Firstname, ' ', Ap2.Surname), ' ') IS NULL
              THEN ''
              ELSE ',' + CONCAT(Ap2.Firstname, ' ', Ap2.Surname)
          END
        + CASE 
              WHEN (lv.Appr2 = 0 OR lv.Appr2 IS NULL)
                   AND NULLIF(CONCAT(Ap1.Firstname, ' ', Ap1.Surname), ' ') IS NULL
              THEN ''
              ELSE ',' + CONCAT(Ap1.Firstname, ' ', Ap1.Surname)
          END
        + CASE 
              WHEN (lv.Appr2 = 0 OR lv.Appr2 IS NULL)
                   AND NULLIF(CONCAT(Ap3.Firstname, ' ', Ap3.Surname), ' ') IS NULL
              THEN ''
              ELSE ',' + CONCAT(Ap3.Firstname, ' ', Ap3.Surname)
          END
		,1,1,'')
	,'') AS PendingApprovers,

	ISNULL(
		STUFF(
			  CASE 
				  WHEN NULLIF(CONCAT(Ap2.Firstname, ' ', Ap2.Surname), ' ') IS NULL
				  THEN ''
				  ELSE ',' + CONCAT(Ap2.Firstname, ' ', Ap2.Surname)
			  END
			+ CASE 
				  WHEN NULLIF(CONCAT(Ap1.Firstname, ' ', Ap1.Surname), ' ') IS NULL
				  THEN ''
				  ELSE ',' + CONCAT(Ap1.Firstname, ' ', Ap1.Surname)
			  END
			+ CASE 
				  WHEN NULLIF(CONCAT(Ap3.Firstname, ' ', Ap3.Surname), ' ') IS NULL
				  THEN ''
				  ELSE ',' + CONCAT(Ap3.Firstname, ' ', Ap3.Surname)
			  END
		,1,1,'')
	,'') AS Approvers,
	Ap1.StaffPicture StaffPictureAppr1,
	Ap2.StaffPicture StaffPictureAppr2,
	Ap3.StaffPicture StaffPictureAppr3,
	Isnull(Ap1.Firstname+' ','')+Isnull(Ap1.Surname,'') as Appr1Name,  
	Isnull(Ap2.Firstname+' ','')+Isnull(Ap2.Surname,'') as Appr2Name,
	Isnull(Ap3.Firstname+' ','')+Isnull(Ap3.Surname,'') as Appr3Name,
	sf.isActive AS IsStaffActive,
	ed.PublicID AS SickNotePublicID,
	ed.Name OrginalSickFileName,
    CAST(0 AS BIT) AS IsLeavePayout

FROM Leave lv
JOIN Staff sf ON lv.UserID = sf.StaffID
LEFT JOIN Lookup div ON lv.DivID = div.LookupID
LEFT JOIN Lookup bu  ON sf.JobDepartment = bu.LookupID
LEFT JOIN Lookup po  ON sf.position = po.LookupID
LEFT JOIN LeaveProfileDetails lpd ON sf.LeaveProfileID = lpd.LeavedefaultID
LEFT JOIN Lookup ctry ON lpd.CountryID = ctry.LookupID
LEFT JOIN LeaveType lvt ON lv.LeaveTypeID = lvt.LeaveTypeID
LEFT JOIN LeavePeriod lvper ON lv.PeriodTypeID = lvper.LeavePeriodID
left join Staff Ap1  ON lv.Appr1 = ap1.StaffID  
left join Staff Ap2  ON lv.Appr2 = ap2.StaffID  
left join Staff Ap3  ON lv.Appr3 = ap3.StaffID
left join EntityDocument ed  ON lv.LeaveID = ed.LeaveID 
UNION ALL

SELECT  
    lp.LeavePayoutID           AS LeaveID,
    lp.StaffID                 AS UserID,
    CAST(lp.LeaveTypeID AS INT)AS LeaveTypeID,
    lp.PeriodTypeID,
    sf.Departmentid            AS DivID,
    sf.JobDepartment,
    lp.DateCreated,
    lp.PayoutDate              AS StartDate,
    lp.PayoutDate              AS EndDate,
    ISNULL(lp.NoOfDaysPaidOut,0),
    CAST(ISNULL(lp.NoOfDaysPaidOut,0) * 8 AS DECIMAL(18,2)) AS LeaveHours,
    NULL AS LeaveCycle,
    lp.PayoutReason AS Comments,
    NULL AS IsGranted,
    NULL AS JobPositionID,
    NULL AS TimeSheet,
    sf.LeaveProfileID,
    NULL AS Appr1,
    NULL AS Appr2,
    NULL AS Appr3,
    NULL AS isAppr1,
    NULL AS isAppr2,
    NULL AS isAppr3,
    NULL AS StudyNoteFileName,
    NULL AS IsRejected,
    lp.DateCreated AS DateApproved,
	NULL ApproveComments,
    ISNULL(lp.NoOfDaysPaidOut,0) AS ActualLeaveDays,
    sf.Firstname,
    sf.Surname,
    Isnull(sf.Firstname+' ','')+Isnull(sf.Surname,'') AS UserName,
	lvt.LeaveType              AS LeaveTypeName,
    ISNULL(lvt.Color,'#000000') AS LeaveTypeColor,
    lvper.LeavePeriod          AS PeriodTypeName,
    lpd.LeaveName              AS LeaveProfileName,
    sf.StaffNum                AS EmpNo,
    div.Value                  AS DivisionName,
    bu.Value                   AS BusinessUnitName,
    po.Value                   AS PositionName,
    ctry.Value                 AS CountryName,
	NULL AS LeaveStatus,
    sf.StaffPicture AS StaffImage,
	NULL AS PendingApprovers,
	NULL AS Approvers,
	NULL StaffPictureAppr1,
	NULL StaffPictureAppr2,
	NULL StaffPictureAppr3,
	NULL as Appr1Name,  
	NULL as Appr2Name,
	NULL as Appr3Name,
	sf.isActive,
	NULL AS SickNotePublicID,
	NULL OrginalSickFileName,
    CAST(1 AS BIT) AS IsLeavePayout

FROM LeavePayout lp
JOIN Staff sf ON lp.StaffID = sf.StaffID
LEFT JOIN Lookup div ON sf.Departmentid = div.LookupID
LEFT JOIN Lookup bu  ON sf.JobDepartment = bu.LookupID
LEFT JOIN Lookup po  ON sf.position = po.LookupID
LEFT JOIN LeaveProfileDetails lpd ON sf.LeaveProfileID = lpd.LeavedefaultID
LEFT JOIN Lookup ctry ON lpd.CountryID = ctry.LookupID
LEFT JOIN LeaveType lvt ON lp.LeaveTypeID = lvt.LeaveTypeID
LEFT JOIN LeavePeriod lvper ON lp.PeriodTypeID = lvper.LeavePeriodID
GO