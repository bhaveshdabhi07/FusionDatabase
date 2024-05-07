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
@BookingIDs nvarchar(max) = null
)
AS

DECLARE @PayrollStaffStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'PAYROLL_STAFF_SHIFT_BOOKING_STATUS')

Declare @JobRoleIDs Table    
(    
  JobRoleID int    
)  

IF(@DivisionID IS NOT NULL)
BEGIN
	insert into @JobRoleIDs
	select JRD.LinkedTo from SubLinkLookup JRD
	where JRD.Class = 'StaffJobRoleDivisions' AND CharIndex(',' + JRD.Value +',' ,  ',' + @DivisionID + ',') > 0

END

Select 
	SC.StaffCalendarID as [BookingID],
	SB.BookingDateID,
		[Division] = JSON_VALUE(  
       REPLACE(  
        (Select _ = ISNULL(DIV.Value,'') From SubLinkLookup JRD
Left Join Lookup DIV 
ON JRD.Value = DIV.LookupID
where JRD.Class = 'StaffJobRoleDivisions' AND JRD.LinkedTo = SC.JobRoleID FOR JSON PATH)  
        ,'"},{"_":"',', '),'$[0]._'),
	E.Company as [Client],
	SC.EntityID,
	 [Department] = JSON_VALUE(  
       REPLACE(  
        (Select _ = ISNULL(l.Value,'') From BookingDepartmentMapping BDM Left Join Lookup l ON BDM.DepartmentID = l.LookupID Where BDM.StaffCalendarID = SC.StaffCalendarID FOR JSON PATH)  
        ,'"},{"_":"',', '),'$[0]._'),
	ISNULL(ST.Value,'None') as [JobRole],
	SC.StartDate,
	SC.EndDate,
	ISNULL(SS.Value,'None') as Status,
	Convert(decimal(18,2),ISNULL(SB.ChargeRate,0) * ISNULL(SB.[TotalHours],ISNULL(SB.[Hours],0))) as [TotalPay],
	(select COUNT(*) from StaffBookingMapping where StaffCalendarID = SC.StaffCalendarID) as TotalStaff,
	SB.Date,
	SB.StartTime,
	SB.EndTime,
	SB.StaffID,
	ISNULL(S.StaffNum,'') as StaffNum,
	S.Firstname + ' ' + S.Surname as StaffName,
	(select TOP 1 CAST(JRD.Value as int) From SubLinkLookup JRD
where JRD.Class = 'StaffJobRoleDivisions' AND JRD.LinkedTo = SC.JobRoleID) as DivisionID,
	ISNULL(SHT.Value,'None') as [ShiftType],
	Convert(decimal(18,2),ISNULL(SB.Payrate,0)) as [Payrate],
	Convert(decimal(18,2),ISNULL(SB.ChargeRate,0)) as [ChargeRate],
	Convert(decimal(18,2),ISNULL(SB.TotalHours,ISNULL(SB.Hours,0))) as Hours,
	SB.StatusID,
	(CASE WHEN ISNULL(SHT.info,'') != '' THEN CAST(SHT.info as bigint) ELSE null END) as StockID
From StaffBookingDate SB
Left Join StaffCalendar SC
ON SB.StaffCalendarID = SC.StaffCalendarID
LEFT JOIN Staff S
ON SB.StaffID = S.StaffID
Left Join Entity E
ON SC.EntityID = E.EntityID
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
Where SC.StaffCalendarID IS NOT NULL
AND (@ClientName IS NULL OR E.Company LIKE '%'+@ClientName+'%')
AND (@CreatedBy is null OR CharIndex(',' + convert(varchar,SC.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)
AND (@DivisionID is null OR SC.JobRoleID IN (select JobRoleID from @JobRoleIDs))
AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
AND ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(SB.Date as date) >= CAST(@StartDate as date) AND CAST(SB.Date as date) <= CAST(@EndDate as date)))
AND (@BookingIDs IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarID) +',' ,  ',' + @BookingIDs + ',') > 0)
AND (SB.StatusID = @PayrollStaffStatus)
GO