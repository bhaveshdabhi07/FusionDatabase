SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Staff_Booking_Invoicing_Report]
(
@StartDate datetime,
@EndDate datetime,
@DivisionID nvarchar(max) = null,
@CreatedBy nvarchar(max) = null,
@Status nvarchar(max) = null,
@ClientName varchar(500) = null,
@BookingIDs nvarchar(max) = null,
@JobRoles nvarchar(max) = null,
@Departments nvarchar(max) = null,
@Reference nvarchar(max) = null
)
AS
--------------------------------------------  
--Created By		:   
--Created Date		:  
--Modified by		:  Bhavesh Dabhi  
--Modified Date		:  10/06/2024  
--Comments			:  Added Department And Reference Filters
--------------------------------------------  
DECLARE @PayrollStaffStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'PAYROLL_STAFF_SHIFT_BOOKING_STATUS')

Select 
	SC.StaffCalendarID as [BookingID],
	SB.BookingDateID,
	jrdiv.Divisions as Division,
	E.Company as [Client],
	SC.EntityID,
	 tmp.List_Output as Department,
	 ISNULL(ST.Value,'None') as [JobRole],
	SC.StartDate,
	SC.EndDate,
	ISNULL(SS.Value,'None') as Status,
	Convert(decimal(18,2),ISNULL(SB.ChargeRate,0) * ISNULL(SB.[TotalHours],ISNULL(SB.[Hours],0))) as [TotalPay],
	SBM.TotalStaff,
	SB.Date,
	SB.StartTime,
	SB.EndTime,
	SB.StaffID,
	ISNULL(S.StaffNum,'') as StaffNum,
	ISNULL(S.Firstname,'') + ISNULL(' ' + S.Surname,'') as StaffName,
	MAX(JRD.DivisionID) as DivisionID,
	ISNULL(SHT.Value,'None') as [ShiftType],
	Convert(decimal(18,2),ISNULL(SB.Payrate,0)) as [Payrate],
	Convert(decimal(18,2),ISNULL(SB.ChargeRate,0)) as [ChargeRate],
	Convert(decimal(18,2),ISNULL(SB.TotalHours,ISNULL(SB.Hours,0))) as Hours,
	SB.StatusID,
	(CASE WHEN isNumeric(ISNULL(SHT.info,0)) != 0 THEN CAST(SHT.info as bigint) ELSE null END) as StockID,
	SB.Reference,
	SC.PONumber,
	E.accountnum as AccountNo,
	T.TimesheetID,
	ISNULL(ED.TotalDoc,0) as TotalDoc,
	EC.Email
From StaffBookingDate SB
Left Join StaffCalendar SC
ON SB.StaffCalendarID = SC.StaffCalendarID
LEFT JOIN Staff S
ON SB.StaffID = S.StaffID
LEFT JOIN Users devUser
ON SB.StaffID = devUser.StaffID
Left Join Entity E
ON SC.EntityID = E.EntityID
Left Join EntityContact EC
ON SC.EntityContactID = EC.EntityContactID
Left Join Lookup ST
ON SC.JobRoleID = ST.LookupID
Left Join Lookup SS
ON SC.StaffCalendarStatusID = SS.LookupID
Left Join Users U
ON SC.CreatedBy = U.UserID
Left Join Lookup SHT
ON SB.ShiftTypeID = SHT.LookupID
Left Join Users EB
ON SB.ExportedBy = EB.UserID
Left Join LookupDivision JRD 
on JRD.LookupID = SC.JobRoleID
Left JOIN Timesheet T  
 ON T.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), SB.Date, 112) + ' ' + CONVERT(CHAR(8), SB.StartTime, 108)) AND T.DeveloperID = devUser.UserID   
 AND T.DocID = SC.StaffCalendarID AND T.ModuleID = SB.ModuleID AND T.ProjectID = SC.ProjectID AND T.EntityID = E.EntityID
left join (Select StaffCalendarID, COUNT(*) as TotalStaff From StaffBookingMapping Group By StaffCalendarID) SBM 
on SBM.StaffCalendarID = SC.StaffCalendarID
left join (Select StaffCalendarID, COUNT(*) as TotalDoc From EntityDocument Group By StaffCalendarID) ED 
on ED.StaffCalendarID = SC.StaffCalendarID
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
FROM BookingDepartmentMapping t where (@Departments is null OR CharIndex(',' + convert(varchar,t.DepartmentID) +',' ,  ',' + @Departments + ',') > 0)
GROUP BY StaffCalendarID) tmp ON tmp.StaffCalendarID = SC.StaffCalendarID 

Where SC.StaffCalendarID IS NOT NULL
AND (@ClientName IS NULL OR E.Company LIKE '%'+@ClientName+'%')
AND (@CreatedBy is null OR CharIndex(',' + convert(varchar,SC.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,JRD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
AND ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(SB.Date as date) >= CAST(@StartDate as date) AND CAST(SB.Date as date) <= CAST(@EndDate as date)))
AND (@BookingIDs IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarID) +',' ,  ',' + @BookingIDs + ',') > 0)
AND (@JobRoles is null OR CharIndex(',' + convert(varchar,SC.JobRoleID) +',' ,  ',' + @JobRoles + ',') > 0)
AND (@Departments is null OR (@Departments is not null AND tmp.StaffCalendarID IS NOT NULL))
AND (@Reference IS NULL OR SB.Reference LIKE '%'+@Reference+'%')
AND (SB.StatusID = @PayrollStaffStatus)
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
	SHT.info,
	SB.Reference,
	SC.PONumber,
	E.accountnum,
	T.TimesheetID,
	ED.TotalDoc,
	EC.Email
GO