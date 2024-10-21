SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Staff_Booking_Payroll_Report]
(
@StartDate datetime = null,
@EndDate datetime = null,
@DivisionID nvarchar(max) = null,
@CreatedBy nvarchar(max) = null,
@Status nvarchar(max) = null,
@ClientName varchar(500) = null,
@BookingIDs nvarchar(max) = null,
@Assignee nvarchar(max) = null,
@TimesheetCreatedStartDate datetime = null,
@TimesheetCreatedEndDate datetime = null
)
AS
--------------------------------------------  
--Created By		:   
--Created Date		:  
--Modified by		:  Bhavesh Dabhi  
--Modified Date		:  18/10/2024  
--Comments			:  Changed job role to staff job role
--------------------------------------------  
DECLARE @PostedStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'POSTED_STATUS_FOR_TIMESHEET_CREATE')
DECLARE @PayrollStaffStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'PAYROLL_STAFF_SHIFT_BOOKING_STATUS')
DECLARE @InvoiceStaffStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'INVOICE_STAFF_SHIFT_BOOKING_STATUS')
DECLARE @JournalStaffStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'JOURNALS_DEFAULT_SHIFT_STATUS')

Select 
	SC.StaffCalendarID as [BookingID],
	jrdiv.Divisions as Division,
	E.Company as [Client],
	 tmp.List_Output as Department,
	JobRole = JSON_VALUE(      
        REPLACE(      
         (Select _ = CAST(jr.Value AS VARCHAR(max)) From StaffBookingJobRole sbj Left Join Lookup jr ON sbj.JobRoleID = jr.LookupID Where sbj.StaffCalendarID = sc.StaffCalendarID FOR JSON PATH)      
         ,'"},{"_":"',', '),'$[0]._'),   
	SC.StartDate,
	SC.EndDate,
	ISNULL(SS.Value,'None') as Status,
	Convert(decimal(18,2),ISNULL(SB.Payrate,0) * ISNULL(SB.[TotalHours],ISNULL(SB.[Hours],0))) as [TotalPay],
	SBM.TotalStaff,
	SB.Date,
	SB.StartTime,
	SB.EndTime,
	ISNULL(S.StaffNum,'') as StaffNum,
	S.Firstname + ' ' + S.Surname as StaffName,
	MAX(JRD.DivisionID) as DivisionID,
	ISNULL(SHT.Value,'None') as [ShiftType],
	Convert(decimal(18,2),ISNULL(SB.Payrate,0)) as [Payrate],
	EB.FirstName + ' ' + EB.Surname as ExportedBy,
	SB.DateExported,
	Convert(decimal(18,2),ISNULL(SB.TotalHours,SB.Hours)) as Hours,
	SB.StatusID,
	sca.Assignee,
	SB.Reference,
	ISNULL(ST.Value,'None') as [StaffJobRole]
From StaffBookingDate SB
Left Join StaffCalendar SC
ON SB.StaffCalendarID = SC.StaffCalendarID
LEFT JOIN Staff S
ON SB.StaffID = S.StaffID
LEFT JOIN Users SU
ON S.StaffID = SU.StaffID
Left Join Entity E
ON SC.EntityID = E.EntityID
Left Join Lookup ST
ON SB.JobRoleID = ST.LookupID
Left Join Lookup SS
ON SC.StaffCalendarStatusID = SS.LookupID
Left Join Users U
ON SC.CreatedBy = U.UserID
Left Join Lookup SHT
ON SB.ShiftTypeID = SHT.LookupID
Left Join Users EB
ON SB.ExportedBy = EB.UserID
Left JOIN Timesheet T  
 ON T.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), SB.Date, 112) + ' ' + CONVERT(CHAR(8), SB.StartTime, 108)) AND T.DeveloperID = SU.UserID   
 AND T.DocID = SC.StaffCalendarID AND T.ModuleID = SB.ModuleID AND T.ProjectID = SC.ProjectID AND T.EntityID = E.EntityID 
 Left Join StaffBookingJobRole sbj
on sbj.StaffCalendarID = SC.StaffCalendarID
Left Join LookupDivision JRD 
on JRD.LookupID = sbj.JobRoleID
left join (Select StaffCalendarID, COUNT(*) as TotalStaff From StaffBookingMapping Group By StaffCalendarID) SBM 
on SBM.StaffCalendarID = SC.StaffCalendarID
LEFT OUTER JOIN 
(
SELECT  LookupID
       ,STUFF((SELECT ', ' + CAST(DIV.Value AS VARCHAR(10)) [text()]
         FROM LookupDivision JRD
			Left Join Lookup DIV 
			ON JRD.DivisionID = DIV.LookupID
			where JRD.LookupID = t.LookupID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') Divisions
FROM LookupDivision t
GROUP BY LookupID) jrdiv ON jrdiv.LookupID = SC.JobRoleID 

LEFT OUTER JOIN 
(
SELECT  StaffCalendarID
       ,STUFF((SELECT ', ' + CAST(l.Value AS VARCHAR(10)) [text()]
         FROM BookingDepartmentMapping BDM Left Join Lookup l ON BDM.DepartmentID = l.LookupID
		 where BDM.StaffCalendarID = t.StaffCalendarID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') List_Output
FROM BookingDepartmentMapping t
GROUP BY StaffCalendarID) tmp ON tmp.StaffCalendarID = SC.StaffCalendarID 
LEFT JOIN StaffCalendarAssignee SCAA on SCAA.StaffCalendarID = SC.StaffCalendarID
LEFT OUTER JOIN
(
SELECT  StaffCalendarID
       ,STUFF((SELECT ', ' + CAST(ISNULL(UU.FirstName + ' ' + UU.Surname,'') AS VARCHAR(10)) [text()]
         FROM StaffCalendarAssignee SCAA
Left Join Users UU ON SCAA.StaffID = UU.UserID
         WHERE StaffCalendarID = t.StaffCalendarID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') Assignee
FROM StaffCalendarAssignee t
GROUP BY StaffCalendarID) sca ON sca.StaffCalendarID = SC.StaffCalendarID
Where SC.StaffCalendarID IS NOT NULL
AND (@ClientName IS NULL OR E.Company LIKE '%'+@ClientName+'%')
AND (@CreatedBy is null OR CharIndex(',' + convert(varchar,SC.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,JRD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
AND ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(SB.Date as date) >= CAST(@StartDate as date) AND CAST(SB.Date as date) <= CAST(@EndDate as date)))
AND (@BookingIDs IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarID) +',' ,  ',' + @BookingIDs + ',') > 0)
AND (@Assignee IS NULL OR CharIndex(',' + CAST(SCAA.StaffID as varchar) +',' ,  ',' + @Assignee + ',') > 0)
AND ((@TimesheetCreatedStartDate IS NULL AND @TimesheetCreatedEndDate IS NULL) OR (CAST(T.CapturedDate as date) >= CAST(@TimesheetCreatedStartDate as date) AND CAST(T.CapturedDate as date) <= CAST(@TimesheetCreatedEndDate as date)))
AND (SB.StatusID = @PostedStatus OR SB.StatusID = @PayrollStaffStatus OR SB.StatusID = @InvoiceStaffStatus OR SB.StatusID = @JournalStaffStatus)
group by 
SC.StaffCalendarID,
	SB.BookingDateID,
	jrdiv.Divisions,
	E.Company,
	SC.EntityID,
	tmp.List_Output,
	SC.StartDate,
	SC.EndDate,
	ISNULL(SS.Value,'None'),
	ISNULL(ST.Value,'None'),
	SB.ChargeRate,
	SB.[TotalHours],
	SB.[Hours],
	SBM.TotalStaff,
	SB.Date,
	SB.StartTime,
	SB.EndTime,
	SB.StaffID,
	S.StaffNum,
	S.Firstname,
	S.Surname,
	ISNULL(SHT.Value,'None'),
	SB.Payrate,
	SB.StatusID,
	sca.Assignee,
	EB.FirstName,
	EB.Surname,
	SB.DateExported,
	SB.Reference
GO