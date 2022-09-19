SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create Procedure [dbo].[SP_WeeklyQlink]
(
	@Start AS INT,
	@Length AS INT,
	@SortBy as int,
	@SortOrder as Nvarchar(max),
	@TimePeriodFrom datetime,
	@TimePeriodTo datetime,
	@EntityID int,
	@ProjectID int,
	@StaffSearch as Nvarchar(max)
)
as
Begin
	Declare @Status1 nvarchar(max)=(select top 1 SettingValue from SystemSetting where SettingName='TIMESHEET_QLINK_AUTHORISE_STATUS')
	Declare @Status2 nvarchar(max)=(select top 1 SettingValue from SystemSetting where SettingName='TIMESHEET_QLINK_DECLINE_STATUS')
	Declare @AuthDevStatus int=(select Top 1 LookupID from Lookup where Class='DevApptStatus' and Value=@Status1)
	Declare @DecDevStatus int=(select Top 1 LookupID from Lookup where Class='DevApptStatus' and Value=@Status2)
	
	select WeekNo,t.UserID,StaffID,StaffNum EmployeeNo,StaffPosition,
	StaffPicture StaffImage,t.EntityID,Company EntityName,AccountNum,t.ProjectID,ProjectName,
	StaffName UserName,Sum(Hoursdone) Hoursdone,
	iif(@TimePeriodFrom>min(WeekStartDate),@TimePeriodFrom,min(WeekStartDate)) WeekStartDate,
	iif(@TimePeriodTo<max(WeekEndDate),@TimePeriodTo,max(WeekEndDate)) WeekEndDate,DateSent,
	iif(Count(iif(@AuthDevStatus=DevApptStatus,WeekStartDate,null))= Count(WeekStartDate),'Authorised',
	iif(Count(iif(@DecDevStatus=DevApptStatus,WeekStartDate,null))= Count(WeekStartDate),'Declined',
	iif((Count(iif(@DecDevStatus=DevApptStatus,WeekStartDate,null))+Count(iif(@AuthDevStatus=DevApptStatus,WeekStartDate,null)))= Count(WeekStartDate),'Authorised / Declined','Pending'))) Status
	into #Timesheets from 
	(select t.*,
	tq.DateSent from (
	select iif(FORMAT(CAST(TimesheetDate AS DATE), 'ddd') ='Sun',
	datepart(week, TimesheetDate)-1,
	datepart(week, TimesheetDate)) as WeekNo,ForUserId UserID,StaffID,StaffNum,StaffPicture,t.EntityID,Company,AccountNum,
	Firstname+' '+Surname StaffName,HoursDone,StaffPosition,t.ProjectID,ProjectName,DevApptStatus,
	DATEADD(dd, -(DATEPART(dw, cast(TimesheetDate as Date))-2), cast(TimesheetDate as Date)) WeekStartDate,
	DATEADD(dd, 8-(DATEPART(dw, cast(TimesheetDate as Date))), cast(TimesheetDate as Date)) WeekEndDate
	from V_TIMESHEET_LIST t
	where (@TimePeriodFrom is null or cast(TimesheetDate as Date)>=cast(@TimePeriodFrom as Date))
	and (@TimePeriodTo is null or cast(TimesheetDate as Date)<=cast(@TimePeriodTo as Date))
	and (@EntityID is null or t.EntityID=@EntityID)
	and (@ProjectID is null or t.ProjectID=@ProjectID)
	and (isnull(@StaffSearch,'')='' or StaffNum like '%'+@StaffSearch+'%'or (Firstname+' '+Surname) like '%'+@StaffSearch+'%')) t
	left join TimesheetQlink tq on t.UserID=tq.UserID 
	and t.EntityID=tq.EntityID and t.ProjectID=tq.ProjectID 
	and iif(@TimePeriodFrom>WeekStartDate,@TimePeriodFrom,WeekStartDate)=tq.StartDate 
	and iif(@TimePeriodTo<WeekEndDate,@TimePeriodTo,WeekEndDate)=tq.EndDate) t
	group By WeekNo,StaffID,t.UserID,StaffNum,StaffPicture,t.EntityID,AccountNum,Company,t.ProjectID,ProjectName,StaffName,
	StaffPosition,DateSent

	Declare @RowCount int
	select @RowCount=count(UserID) from  #Timesheets
	select @RowCount [RowCount],* from  #Timesheets
	order by WeekNo
	OFFSET     @Start ROWS       -- skip 10 rows
	FETCH NEXT @Length ROWS ONLY
End
GO