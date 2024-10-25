SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Staff_Booking_Invoice_List]
(@Start AS BIGINT,
@Length AS BIGINT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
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
--Created by	:	BHAVESH DABHI
--Created date	:	2024/06/07	
--Modified by	: 	BHAVESH DABHI
--Last modified :	2024/07/01	
--Comments		:	Added reference search for staff booking date

if @Length = -1 Set @Length = 9223372036854775807 

IF OBJECT_ID(N'tempdb..#StaffCalIDs', 'U') IS NOT NULL BEGIN DROP TABLE #StaffCalIDs END    
 CREATE TABLE #StaffCalIDs    
 (    
  ID int Identity(1,1),    
  StaffCalendarID int    
 )      
      
  IF (@JobRoles IS NOT NULL)    
 Begin    
  insert into #StaffCalIDs(StaffCalendarID)    
  select StaffCalendarID from StaffBookingJobRole scj 
  where (CharIndex(',' + convert(varchar,scj.JobRoleID) +',' ,  ',' + @JobRoles + ',') > 0)
 End  

   IF (@DivisionID IS NOT NULL)    
 Begin    
  insert into #StaffCalIDs(StaffCalendarID)    
  select StaffCalendarID from StaffBookingJobRole scj 
  join LookupDivision ld on scj.JobRoleID = ld.LookupID
  where (CharIndex(',' + convert(varchar,ld.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
 End 

DECLARE @PayrollStaffStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'PAYROLL_STAFF_SHIFT_BOOKING_STATUS')

Declare @Count int=0

 IF OBJECT_ID(N'tempdb..#BookingList', 'U') IS NOT NULL BEGIN DROP TABLE #BookingList END
CREATE TABLE #BookingList
(
ID int Identity(1,1),
BookingID int,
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
DivisionID int,
PONumber varchar(100),
AccountNo varchar(100),
TotalDoc int,
Email varchar(200),
BookingDateIDStr varchar(5000)
)

INSERT INTO #BookingList
Select 
	SC.StaffCalendarID as [BookingID],
	jrdiv.Divisions as Division,
	E.Company as [Client],
	SC.EntityID,
	 tmp.List_Output as Department,
	 jr.JobRoles as [JobRole],
	SC.StartDate,
	SC.EndDate,
	ISNULL(SS.Value,'None') as Status,
	ttpr.TotalPay,
	SBM.TotalStaff,
	MAX(JRD.DivisionID) as DivisionID,
	SC.PONumber,
	E.accountnum as AccountNo,
	ISNULL(ED.TotalDoc,0) as TotalDoc,
	EC.Email,
	ttpr.BookingDateIDStr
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
LEFT OUTER JOIN 
(
SELECT  StaffCalendarID
       ,STUFF((SELECT DISTINCT ', ' + CAST(DIV.Value AS VARCHAR(10)) [text()]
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
       ,STUFF((SELECT ', ' + CAST(DIV.Value AS VARCHAR(10)) [text()]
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
       ,STUFF((SELECT ', ' + CAST(l.Value AS VARCHAR(10)) [text()]
         FROM BookingDepartmentMapping BDM Left Join Lookup l ON BDM.DepartmentID = l.LookupID
		 where BDM.StaffCalendarID = t.StaffCalendarID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') List_Output
FROM BookingDepartmentMapping t
where (@Departments is null OR CharIndex(',' + convert(varchar,t.DepartmentID) +',' ,  ',' + @Departments + ',') > 0)
GROUP BY StaffCalendarID) tmp ON tmp.StaffCalendarID = SC.StaffCalendarID 

LEFT OUTER JOIN 
(
SELECT stfbd.StaffCalendarID,
STUFF((SELECT ', ' + CAST(sbd.BookingDateID AS VARCHAR(10)) [text()]
         FROM StaffBookingDate sbd
		 where stfbd.StaffCalendarID = sbd.StaffCalendarID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as BookingDateIDStr,
Convert(decimal(18,2),SUM(ISNULL(stfbd.ChargeRate,0) * ISNULL(stfbd.[TotalHours],ISNULL(stfbd.[Hours],0)))) as [TotalPay]
FROM StaffBookingDate stfbd where ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(stfbd.Date as date) >= CAST(@StartDate as date) AND CAST(stfbd.Date as date) <= CAST(@EndDate as date)))
AND (stfbd.StatusID = @PayrollStaffStatus) AND (@Reference IS NULL OR stfbd.Reference LIKE '%'+@Reference+'%')
GROUP BY StaffCalendarID) ttpr ON ttpr.StaffCalendarID = SC.StaffCalendarID 

Where SC.StaffCalendarID IS NOT NULL
AND (@ClientName IS NULL OR E.Company LIKE '%'+@ClientName+'%')
AND (@CreatedBy is null OR CharIndex(',' + convert(varchar,SC.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,JRD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
AND ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(SB.Date as date) >= CAST(@StartDate as date) AND CAST(SB.Date as date) <= CAST(@EndDate as date)))
AND (@BookingIDs IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarID) +',' ,  ',' + @BookingIDs + ',') > 0)
AND (@JobRoles is null OR CharIndex(',' + convert(varchar,sbj.JobRoleID) +',' ,  ',' + @JobRoles + ',') > 0)
AND (@Departments is null OR (@Departments is not null AND tmp.StaffCalendarID IS NOT NULL))
AND (@Reference IS NULL OR SB.Reference LIKE '%'+@Reference+'%')
AND (SB.StatusID = @PayrollStaffStatus)
group by 
SC.StaffCalendarID,
	jrdiv.Divisions,
	E.Company,
	SC.EntityID,
	tmp.List_Output,
	SC.StartDate,
	SC.EndDate,
	ISNULL(SS.Value,'None'),
	jr.JobRoles,
	SBM.TotalStaff,
	SC.PONumber,
	E.accountnum,
	ED.TotalDoc,
	EC.Email,
	ttpr.TotalPay,
	ttpr.BookingDateIDStr

select * from #BookingList q
order by
CASE WHEN @SortColumn = 0 AND @SortDir is null
THEN BookingID END DESC,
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
THEN PONumber END ASC,
  CASE WHEN @SortColumn = 7 AND @SortDir = 'desc'
THEN PONumber END DESC,
CASE WHEN @SortColumn = 8 AND @SortDir = 'asc'
THEN StartDate END ASC,
  CASE WHEN @SortColumn = 8 AND @SortDir = 'desc'
THEN StartDate END DESC,
CASE WHEN @SortColumn = 9 AND @SortDir = 'asc'
THEN EndDate END ASC,
  CASE WHEN @SortColumn = 9 AND @SortDir = 'desc'
THEN EndDate END DESC,
CASE WHEN @SortColumn = 10 AND @SortDir = 'asc'
THEN TotalStaff END ASC,
  CASE WHEN @SortColumn = 10 AND @SortDir = 'desc'
THEN TotalStaff END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

select COUNT(*) from #BookingList

END
GO