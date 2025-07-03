SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Staff_Booking_Invoicing_Report]
(@Start AS BIGINT = 0,
@Length AS BIGINT = -1,
@SortColumn as int = 0,
@SortDir as Nvarchar(max) = null,
@StartDate datetime = null,
@EndDate datetime = null,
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
BEGIN
--------------------------------------------  
--Created By		:   
--Created Date		:  
--Modified by	: 	Freddy
--Last modified :	2025/07/03
--Comments		:	Changed the Reference field back to what it was as Kirsten realized that she was wrong the first time
--------------------------------------------  

if @Length = -1 Set @Length = 9223372036854775807 

DECLARE @PayrollStaffStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'PAYROLL_STAFF_SHIFT_BOOKING_STATUS')

Declare @Count int=0

 IF OBJECT_ID(N'tempdb..#BookingList', 'U') IS NOT NULL BEGIN DROP TABLE #BookingList END
CREATE TABLE #BookingList
(
ID int Identity(1,1),
BookingID int,
BookingDateID int,
Division varchar(5000),
Client varchar(5000),
EntityID int,
Department varchar(5000),
JobRole varchar(5000),
StartDate datetime,
EndDate datetime,
Status varchar(5000),
TotalPay decimal(18,2),
TotalStaff int,
[Date] datetime,
StartTime time(7),
EndTime time(7),
StaffID int,
StaffNum varchar(50),
StaffName varchar(200),
DivisionID int,
ShiftType varchar(50),
StaffJobRole varchar(5000),
Payrate decimal(18,2),
ChargeRate decimal(18,2),
[Hours] decimal(18,2),
StatusID int,
StockID bigint,
Reference varchar(500),
PONumber varchar(100),
AccountNo varchar(100),
TimesheetID int,
TotalDoc int,
Email varchar(200),
TotalDateDoc int
)

INSERT INTO #BookingList
Select 
	SC.StaffCalendarID as [BookingID],
	SB.BookingDateID,
	jrdiv.Divisions as Division,
	E.Company as [Client],
	SC.EntityID,
	tmp.List_Output as Department,
	jr.JobRoles as [JobRole],
	SC.StartDate,
	SC.EndDate,
	ISNULL(SS.Value,'None') as Status,
	Convert(decimal(18,2),ISNULL(SB.ChargeRate,0) * ISNULL(SB.[TotalHours],ISNULL(SB.[Hours],0))) as [TotalPay],
	SBM.TotalStaff,
	SB.[Date],
	SB.StartTime,
	SB.EndTime,
	SB.StaffID,
	ISNULL(S.StaffNum,'') as StaffNum,
	ISNULL(S.Firstname,'') + ISNULL(' ' + S.Surname,'') as StaffName,
	MAX(JRD.DivisionID) as DivisionID,
	ISNULL(SHT.Value,'None') as [ShiftType],
	ISNULL(sjr.Value,'None') as [StaffJobRole],
	Convert(decimal(18,2),ISNULL(SB.Payrate,0)) as [Payrate],
	Convert(decimal(18,2),ISNULL(SB.ChargeRate,0)) as [ChargeRate],
	Convert(decimal(18,2),ISNULL(SB.TotalHours,ISNULL(SB.Hours,0))) as Hours,
	SB.StatusID,
	(CASE WHEN isNumeric(ISNULL(SHT.info,0)) != 0 THEN CAST(SHT.info as bigint) ELSE null END) as StockID,
	SB.Reference as [Reference],
	SC.PONumber,
	E.accountnum as AccountNo,
	T.TimesheetID,
	ISNULL(ED.TotalDoc,0) as TotalDoc,
	EC.Email,
	dateDoc.TotalDateDoc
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
Left Join Lookup SS
ON SC.StaffCalendarStatusID = SS.LookupID
Left Join Users U
ON SC.CreatedBy = U.UserID
Left Join Lookup SHT
ON SB.ShiftTypeID = SHT.LookupID
Left Join Lookup sjr
ON SB.JobRoleID = sjr.LookupID
Left Join Users EB
ON SB.ExportedBy = EB.UserID
left join StaffBookingJobRole sbj
 ON sbj.StaffCalendarID = SC.StaffCalendarID AND sbj.JobRoleID = ISNULL(SB.JobRoleID,sbj.JobRoleID)
Left Join LookupDivision JRD 
on JRD.LookupID = ISNULL(SB.JobRoleID,sbj.JobRoleID)
Left JOIN Timesheet T  
 ON T.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), SB.Date, 112) + ' ' + CONVERT(CHAR(8), SB.StartTime, 108)) AND T.DeveloperID = devUser.UserID   
 AND T.DocID = SC.StaffCalendarID AND T.ModuleID = SB.ModuleID AND T.ProjectID = SC.ProjectID AND T.EntityID = E.EntityID
left join (Select StaffCalendarID, COUNT(*) as TotalStaff From StaffBookingMapping Group By StaffCalendarID) SBM 
on SBM.StaffCalendarID = SC.StaffCalendarID
left join (Select StaffCalendarID, COUNT(*) as TotalDoc From EntityDocument Group By StaffCalendarID) ED 
on ED.StaffCalendarID = SC.StaffCalendarID
left join (Select StaffBookingDateID, COUNT(*) as TotalDateDoc From EntityDocument Group By StaffBookingDateID) dateDoc 
on dateDoc.StaffBookingDateID = SB.BookingDateID
LEFT OUTER JOIN 
(
SELECT  StaffCalendarID
       ,STUFF((SELECT DISTINCT ', ' + DIV.Value [text()]
         FROM StaffBookingJobRole sbj
		 join LookupDivision JRD ON sbj.JobRoleID = JRD.LookupID
			Left Join Lookup DIV 
			ON JRD.DivisionID = DIV.LookupID
			where sbj.StaffCalendarID = t.StaffCalendarID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') Divisions
FROM StaffBookingJobRole t
GROUP BY StaffCalendarID) jrdiv ON jrdiv.StaffCalendarID = SC.StaffCalendarID 

LEFT OUTER JOIN 
(
SELECT  StaffCalendarID
       ,STUFF((SELECT ', ' + DIV.Value [text()]
         FROM StaffBookingJobRole sbj
			Left Join Lookup DIV 
			ON sbj.JobRoleID = DIV.LookupID
			where sbj.StaffCalendarID = t.StaffCalendarID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') JobRoles
FROM StaffBookingJobRole t
GROUP BY StaffCalendarID) jr ON jr.StaffCalendarID = SC.StaffCalendarID 

LEFT OUTER JOIN 
(
SELECT  StaffCalendarID
       ,STUFF((SELECT ', ' + l.Value [text()]
         FROM BookingDepartmentMapping BDM Left Join Lookup l ON BDM.DepartmentID = l.LookupID
		 where BDM.StaffCalendarID = t.StaffCalendarID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') List_Output
FROM BookingDepartmentMapping t where (@Departments is null OR CharIndex(',' + convert(varchar,t.DepartmentID) +',' ,  ',' + @Departments + ',') > 0)
GROUP BY StaffCalendarID) tmp ON tmp.StaffCalendarID = SC.StaffCalendarID 

Where SC.StaffCalendarID IS NOT NULL
AND (@ClientName IS NULL OR @ClientName = '' OR E.Company LIKE '%'+@ClientName+'%')
AND (@CreatedBy is null OR CharIndex(',' + convert(varchar,SC.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,JRD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
AND ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(SB.Date as date) >= CAST(@StartDate as date) AND CAST(SB.Date as date) <= CAST(@EndDate as date)))
AND (@BookingIDs IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarID) +',' ,  ',' + @BookingIDs + ',') > 0)
AND (@JobRoles is null OR CharIndex(',' + convert(varchar,sbj.JobRoleID) +',' ,  ',' + @JobRoles + ',') > 0)
AND (@Departments is null OR (@Departments is not null AND tmp.StaffCalendarID IS NOT NULL))
AND (@Reference IS NULL OR @Reference = '' OR SB.Reference LIKE '%'+@Reference+'%')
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
	ISNULL(sjr.Value,'None'),
	SB.Payrate,
	SB.StatusID,
	SHT.info,
	SB.Reference,
	SC.PONumber,
	E.accountnum,
	T.TimesheetID,
	ED.TotalDoc,
	EC.Email,
	dateDoc.TotalDateDoc,
	jr.JobRoles

select * from #BookingList q
order by
CASE WHEN @SortColumn = 0 AND @SortDir is null
THEN [Date] END ,StaffName,
CASE WHEN @SortColumn = 1 AND @SortDir = 'asc'
THEN BookingID END ASC,
  CASE WHEN @SortColumn = 1 AND @SortDir = 'desc'
THEN BookingID END DESC,
CASE WHEN @SortColumn = 2 AND @SortDir = 'asc'
THEN Division END ASC,
  CASE WHEN @SortColumn = 2 AND @SortDir = 'desc'
THEN Division END DESC,
CASE WHEN @SortColumn = 3 AND @SortDir = 'asc'
THEN Client END ASC,
  CASE WHEN @SortColumn = 3 AND @SortDir = 'desc'
THEN Client END DESC,
CASE WHEN @SortColumn = 4 AND @SortDir = 'asc'
THEN Department END ASC,
  CASE WHEN @SortColumn = 4 AND @SortDir = 'desc'
THEN Department END DESC,
CASE WHEN @SortColumn = 5 AND @SortDir = 'asc'
THEN JobRole END ASC,
  CASE WHEN @SortColumn = 5 AND @SortDir = 'desc'
THEN JobRole END DESC,
CASE WHEN @SortColumn = 6 AND @SortDir = 'asc'
THEN AccountNo END ASC,
  CASE WHEN @SortColumn = 6 AND @SortDir = 'desc'
THEN AccountNo END DESC,
CASE WHEN @SortColumn = 7 AND @SortDir = 'asc'
THEN [Date] END ASC,
  CASE WHEN @SortColumn = 7 AND @SortDir = 'desc'
THEN [Date] END DESC,
CASE WHEN @SortColumn = 8 AND @SortDir = 'asc'
THEN Reference END ASC,
  CASE WHEN @SortColumn = 8 AND @SortDir = 'desc'
THEN Reference END DESC,
CASE WHEN @SortColumn = 9 AND @SortDir = 'asc'
THEN TimesheetID END ASC,
  CASE WHEN @SortColumn = 9 AND @SortDir = 'desc'
THEN TimesheetID END DESC,
CASE WHEN @SortColumn = 10 AND @SortDir = 'asc'
THEN StartTime END ASC,
  CASE WHEN @SortColumn = 10 AND @SortDir = 'desc'
THEN StartTime END DESC,
CASE WHEN @SortColumn = 11 AND @SortDir = 'asc'
THEN EndTime END ASC,
  CASE WHEN @SortColumn = 11 AND @SortDir = 'desc'
THEN EndTime END DESC,
CASE WHEN @SortColumn = 12 AND @SortDir = 'asc'
THEN [Hours] END ASC,
  CASE WHEN @SortColumn = 12 AND @SortDir = 'desc'
THEN [Hours] END DESC,
CASE WHEN @SortColumn = 13 AND @SortDir = 'asc'
THEN StaffNum END ASC,
  CASE WHEN @SortColumn = 13 AND @SortDir = 'desc'
THEN StaffNum END DESC,
CASE WHEN @SortColumn = 14 AND @SortDir = 'asc'
THEN StaffName END ASC,
  CASE WHEN @SortColumn = 14 AND @SortDir = 'desc'
THEN StaffName END DESC,
CASE WHEN @SortColumn = 15 AND @SortDir = 'asc'
THEN ShiftType END ASC,
  CASE WHEN @SortColumn = 15 AND @SortDir = 'desc'
THEN ShiftType END DESC,
CASE WHEN @SortColumn = 16 AND @SortDir = 'asc'
THEN ChargeRate END ASC,
  CASE WHEN @SortColumn = 16 AND @SortDir = 'desc'
THEN ChargeRate END DESC,
CASE WHEN @SortColumn = 17 AND @SortDir = 'asc'
THEN TotalPay END ASC,
  CASE WHEN @SortColumn = 17 AND @SortDir = 'desc'
THEN TotalPay END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

select COUNT(*) from #BookingList

END
GO