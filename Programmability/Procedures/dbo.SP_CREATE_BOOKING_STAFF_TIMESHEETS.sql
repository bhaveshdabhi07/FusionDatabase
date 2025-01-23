SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_CREATE_BOOKING_STAFF_TIMESHEETS]  
(  
@StaffCalendarID int,  
@UserID int,
@StaffBookingDateID int = null
)  
AS 

--------------------------------------------  
--Created By		:   
--Created Date		:  
--Modified by		:  Bhavesh Dabhi  
--Modified Date		:  23/01/2025  
--Comments			:  skip inactive staff to create timesheet 
--------------------------------------------  
  
DECLARE @StatusForTimesheetCreate varchar(10) = (select top 1 SettingValue from SystemSetting where SettingName = 'TIMESHEET_CREATE_CALENDAR_STATUS')
DECLARE @CancelledStatus varchar(10) = (select top 1 SettingValue from SystemSetting where SettingName = 'STATUSES_FOR_STAFF_BOOKING_CANCELLED')
DECLARE @PostedStatusForCreatingTimesheet varchar(5000) = (select top 1 SettingValue from SystemSetting where SettingName = 'POSTED_STATUS_FOR_TIMESHEET_CREATE')  
DECLARE @ActiveID int = (select top 1 ProjectStateID from ProjectState where ProjectState = 'Active')  
DECLARE @DevApptStatusID int = (select top 1 LookupID from Lookup where Class = 'DevApptStatus' AND Value = 'Posted')  
DECLARE @ModuleStatusID int = (select top 1 LookupID from Lookup where Class = 'modulestatus' AND Value = 'Active')  
  
DECLARE @TodayDate datetime = GETDATE()  
DECLARE @Days bigint = DATEDIFF( DAY, '00010101', cast( @TodayDate as date ) );  
DECLARE @Seconds bigint = DATEDIFF( SECOND, '00:00', cast( @TodayDate as time( 7 ) ) );  
DECLARE @Nanoseconds bigint = DATEPART( NANOSECOND, @TodayDate );  
DECLARE @TimeTicks bigint =  @Days * 864000000000 + @Seconds * 10000000 + @Nanoseconds / 100;  
  
DECLARE @EntityID int  
DECLARE @JobRoleID int  
DECLARE @EntityName varchar(100)  
DECLARE @EntityContactID int  
DECLARE @StartDate datetime  
DECLARE @EndDate datetime  
DECLARE @Description nvarchar(max)  
DECLARE @ProjectID int  
DECLARE @DivisionID int  
  
select @EntityID = sc.EntityID,  
@EntityName = e.Company,  
@EntityContactID = sc.EntityContactID,  
@StartDate = sc.StartDate,  
@EndDate = sc.EndDate,  
@Description = sc.Description, 
@ProjectID = sc.ProjectID
from StaffCalendar sc join Entity e on sc.EntityID = e.EntityID where StaffCalendarID = @StaffCalendarID  
set @JobRoleID = (select Top 1 JobRoleID from StaffBookingJobRole where StaffCalendarID = @StaffCalendarID)
set @DivisionID = (select Top 1 Value from SubLinkLookup where Class = 'StaffJobRoleDivisions' AND LinkedTo = @JobRoleID)  
  
IF(@ProjectID IS NULL)  
BEGIN  
 insert into Projects(EntityID,EntityContactID,ProjectName,ProjectStateID,DateStart,DateEnd,ProjectNotes,isJob,CreatedBy,DateAdded,IsInActive,DivID)  
 values(@EntityID,@EntityContactID,@EntityName + CONVERT(varchar,@StartDate,112),@ActiveID,@StartDate,@EndDate,@Description,0,@UserID,GETDATE(),0,@DivisionID)  
 set @ProjectID=SCOPE_IDENTITY()  
END

update StaffCalendar
set ProjectID = @ProjectID
where StaffCalendarID = @StaffCalendarID
  
--Adding Project Rates Tab Permission  
Declare @ProjectBillingID int = (select top 1 ProjectBillingID from ProjectBilling where ProjectID = @ProjectID)  
IF(@ProjectBillingID IS NULL)  
BEGIN  
 insert into ProjectBilling(ProjectID,BillingTypeID)  
 values(@ProjectID,0)  
END  
  
--Adding Project Date Range  
Declare @ProjectRatesDateRangeID int = (select top 1 ProjectRatesDateRangeID from ProjectRatesDateRange where DateFrom = @StartDate AND DateTo = @EndDate)  
IF(@ProjectRatesDateRangeID IS NULL)  
BEGIN  
 insert into ProjectRatesDateRange(ProjectID,DateFrom,DateTo)  
 values(@ProjectID,@StartDate,@EndDate)  
 set @ProjectRatesDateRangeID=SCOPE_IDENTITY()  
END  
  
IF OBJECT_ID(N'tempdb..#BookingDatesList', 'U') IS NOT NULL BEGIN DROP TABLE #BookingDatesList END  
CREATE TABLE #BookingDatesList  
(  
 ID int Identity(1,1),  
 BookingDateID int,  
 StaffID int,  
 Date datetime,  
 StartTime time(7),  
 EndTime time(7),  
 ShiftTypeID int,  
 ShiftType varchar(100),  
 Hours float,  
 Notes varchar(max),  
 Subject varchar(max),  
 PayRate decimal(18,2),  
 ChargeRate decimal(18,2),
 ModuleID int,
 StaffJobRoleID int
)  

insert into #BookingDatesList  
select sbd.BookingDateID,sbd.StaffID,sbd.Date,sbd.StartTime,sbd.EndTime,sbd.ShiftTypeID,l.Value,ISNULL(sbd.TotalHours,sbd.Hours),sbd.Notes,  
sbd.Reference,sbd.Payrate,sbd.ChargeRate,sbd.ModuleID,sbd.JobRoleID
from StaffBookingDate sbd  
join StaffCalendar sc on sbd.StaffCalendarID = sc.StaffCalendarID  
left join Lookup l on sbd.ShiftTypeID = LookupID  
where sbd.StaffCalendarID = @StaffCalendarID AND ReplaceTo IS NULL AND ReplaceReasonID IS NULL 
AND (ISNULL(@PostedStatusForCreatingTimesheet,'') != '' AND CharIndex(',' + convert(varchar,sbd.StatusID) +',' ,  ',' + @PostedStatusForCreatingTimesheet + ',') > 0)
AND (@StaffBookingDateID IS NULL OR sbd.BookingDateID = @StaffBookingDateID)


Declare @BookingDateID int
Declare @StaffID int  
Declare @Date datetime  
Declare @StartTime time(7)  
Declare @EndTime time(7)  
Declare @ShiftTypeID int  
Declare @ShiftType varchar(100)  
Declare @Hours float  
Declare @Notes varchar(max)  
Declare @Subject varchar(max)  
Declare @PayRate decimal(18,2)  
Declare @ChargeRate decimal(18,2)
DECLARE @ModuleID int
DECLARE @StaffJobRoleID int
  
DECLARE db_cursor CURSOR FOR   
SELECT BookingDateID,StaffID,Date,StartTime,EndTime,ShiftTypeID,ShiftType,Hours,Notes,Subject,PayRate,ChargeRate,ModuleID,StaffJobRoleID
FROM #BookingDatesList   
  
OPEN db_cursor    
FETCH NEXT FROM db_cursor INTO @BookingDateID,@StaffID,@Date,@StartTime,@EndTime,@ShiftTypeID,@ShiftType,@Hours,@Notes,@Subject,@PayRate,@ChargeRate,@ModuleID,@StaffJobRoleID 
  
WHILE @@FETCH_STATUS = 0    
BEGIN    
  
  DECLARE @IsActive bit = (select top 1 ISNULL(isActive,0) as IsActive from Staff where StaffID = @StaffID)  
  IF(@IsActive = 1)
  BEGIN
		DECLARE @ForUserID int = (select top 1 UserID from Users where StaffID = @StaffID)  
		Declare @RoleName nvarchar(100)= (select  top 1 Value from Lookup where LookupID=ISNULL(@StaffJobRoleID,@JobRoleID)) 
		Declare @PayrollItemID int
		Declare @BillingCodeID int
		select @PayrollItemID=Hierarchy,@BillingCodeID= (CASE WHEN ISNULL(info,'') = '' THEN null ELSE CONVERT(int,info) END) from Lookup where LookupID=@ShiftTypeID
		Declare @ModuleName nvarchar(100)= @RoleName+' - '+@ShiftType  
		IF(@ModuleID IS NULL)  
		BEGIN  
				insert into Modules(ProjectID,ModuleName,Status,IsActive,isOpen,PayrollItemID,StockID,StartDate,EndDate)  
				values(@ProjectID,@ModuleName,@ModuleStatusID,1,1,@PayrollItemID,@BillingCodeID,@StartDate,@EndDate)  
				set @ModuleID=SCOPE_IDENTITY() 
		END  
		ELSE
		BEGIN
				update Modules
				set PayrollItemID = @PayrollItemID,
				StockID = @BillingCodeID,
				StartDate = @StartDate,
				EndDate = @EndDate
				where ModuleID = @ModuleID
		END

		update StaffBookingDate
		set ModuleID = @ModuleID
		where BookingDateID = @BookingDateID

		DECLARE @ModuleAssigneeID int = (select ModAssID from ModuleAssignees where ModuleID = @ModuleID AND StaffID = @StaffID)  
		IF(@ModuleAssigneeID IS NULL)  
		BEGIN  
			insert into ModuleAssignees(ModuleID,StaffID)  
			values(@ModuleID,@StaffID)  
		END  
  
		 --Adding Project Pay Rates  
		Declare @PayRateID int = (select top 1 RateCardAmountID from RateCardAmount   
		where ProjectID = @ProjectID and ModuleID=@ModuleID and ConsultantID=@StaffID and ISNULL(IsCostToCompany,0)=1  
		and ISNULL(IsFixedMonthlyRate,0)=0 and ValidFrom=@StartDate and ValidTo=@EndDate and ISNULL(IsCostPlusMarkup,0)=0 and  
		ISNULL(IsCostPlusValue,0)=0)  
		IF(@PayRateID IS NULL)  
		BEGIN  
		 insert into RateCardAmount(RateCardID,ModuleID,RateAmount,ConsultantID,ProjectID,IsCostToCompany,IsFixedMonthlyRate,IsFixedClientRate,ValidFrom,ValidTo,IsCostPlusMarkup,IsCostPlusValue)  
		 values(0,@ModuleID,@PayRate,@StaffID, @ProjectID,1,0,0,@StartDate,@EndDate,0,0)  
		END  
		 ELSE
		BEGIN
			update RateCardAmount
			set RateAmount = @PayRate
			where RateCardAmountID = @PayRateID
		END
  
		 --Adding Project Charge Rates  
		Declare @SellRateID int = (select top 1 RateCardAmountID from RateCardAmount   
		where ProjectID = @ProjectID and ModuleID=@ModuleID and ConsultantID=@StaffID and IsCostToCompany=0  
		and IsFixedMonthlyRate=0 and ValidFrom=@StartDate and ValidTo=@EndDate and IsCostPlusMarkup=0 and  
		IsCostPlusValue=0)  
		IF(@SellRateID IS NULL)  
		BEGIN  
		 insert into RateCardAmount(RateCardID,ModuleID,RateAmount,ConsultantID,ProjectID,IsCostToCompany,IsFixedMonthlyRate,IsFixedClientRate,ValidFrom,ValidTo,IsCostPlusMarkup,IsCostPlusValue)  
		 values(0,@ModuleID,@ChargeRate,@StaffID, @ProjectID,0,0,0,@StartDate,@EndDate,0,0)  
		END  
		ELSE
		BEGIN
			update RateCardAmount
			set RateAmount = @ChargeRate
			where RateCardAmountID = @SellRateID
		END
  
		set @Date = CONVERT(DATETIME, CONVERT(CHAR(8), @Date, 112) + ' ' + CONVERT(CHAR(8), @StartTime, 108))  
  
		DECLARE @DevApptID int = ISNULL((select DevApptID from Timesheet where ProjectID = @ProjectID AND   
		ModuleID = @ModuleID AND TimesheetDate=@Date AND DeveloperID=@ForUserID AND DocID = @StaffCalendarID),0)  

		exec SP_Timesheet_Save @DevApptID,@EntityID,@ProjectID,@moduleID,@Date,@Hours,@Subject,@Notes,@ForUserID,@UserID,0,@DevApptStatusID,null,null,@TimeTicks,@StaffCalendarID  
   END
   ELSE 
   BEGIN
		update StaffBookingDate
		set StatusID = @CancelledStatus
		where BookingDateID = @BookingDateID
   END

   FETCH NEXT FROM db_cursor INTO @BookingDateID,@StaffID,@Date,@StartTime,@EndTime,@ShiftTypeID,@ShiftType,@Hours,@Notes,@Subject,@PayRate,@ChargeRate,@ModuleID,@StaffJobRoleID
END   
  
CLOSE db_cursor    
DEALLOCATE db_cursor  
  
  
DECLARE @OldStatus int = (select top 1 StaffCalendarStatusID from StaffCalendar where StaffCalendarID = @StaffCalendarID)  
IF(ISNULL(@StatusForTimesheetCreate,'') != '' AND @OldStatus != CAST(@StatusForTimesheetCreate as int))  
BEGIN  
 insert into StaffBookingStatus_Log([StaffCalendarID],[OldStatusID],[NewStatusID],[Date],[UserID])
 values(@StaffCalendarID,@OldStatus,@StatusForTimesheetCreate,GETDATE(),@UserID)  
  
 update StaffCalendar  
 set StaffCalendarStatusID = @StatusForTimesheetCreate  
 where StaffCalendarID = @StaffCalendarID  
END
GO