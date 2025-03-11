SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Timesheet_Save]
(
@DevApptID Bigint,
@EntityID int,
@ProjectID int,
@ModuleID Bigint,
@TimesheetDate DateTime,
@HoursDone float,
@ReferenceNo varchar(2000),
@Comments varchar(8000),
@ForUserID Int,
@CurrentUserID Int,
@BillingStatusID Int,
@StatusID Int,
@ClientActivityListItemID Int=null,
@Completed bit=null,
@UniqueGroupID bigint=null,
@DocID bigint = null,
@ClientActivityListID Int=null
)
AS
--DECLARE @DevApptID Bigint = 0
--DECLARE @EntityID int = 459
--DECLARE @ProjectID int = 1629
--DECLARE @ModuleID Bigint = 128
--DECLARE @TimesheetDate DateTime = '2020-12-11 08:00:00.000'
--DECLARE @HoursDone float = 3.00
--DECLARE @ReferenceNo varchar(2000) = ''
--DECLARE @Comments varchar(8000) = ''
--DECLARE @ForUserID Int = 1
--DECLARE @CurrentUserID Int = 1
--DECLARE @BillingStatusID Int = 0
--DECLARE @StatusID Int = 139
--DECLARE @ClientActivityListItemID Int=null
--DECLARE @Completed bit=null
--DECLARE @UniqueGroupID bigint=null
--DECLARE @ClientActivityListID Int=null


	--Created by : Hal Fynn
	--Created date : 2018/12/12 15:22
	--Last modified by : Mubin Saiyed
	--Last modified : 2025/02/25
	--Comment		: Added Field to ClientActivityList
	--Do not make any changes to this SP!
BEGIN
	Declare @AllowZero nvarchar(10)
	SET @AllowZero = (select Top 1 SettingValue from SystemSetting where SettingModule='Timesheet' and SettingName='TIMESHEET_ALLOW_ZERO')
	
	Declare @Status nvarchar(100)
	SET @Status = (select Top 1 Value from Lookup where Class='DevApptStatus' and LookupID=@StatusID)

	DECLARE @Results as Table
	(
	DevApptID Bigint,
	TimesheetID Bigint
	)
	DECLARE @Return int = 0
	/*************************************************************************************
	Add new entries
	*************************************************************************************/
	IF isnull(@DevApptID,0) = 0
	BEGIN
	INSERT INTO DevAppointment (EntityID,ProjectID, ModuleID, [Date], [EndDate], IsAllDayAppt, [Notes], [GeneralDescription], CreateUserId, ForUserId, NeedInvoice, DevApptStatus, UniqueGroupID,ClientActivityListID,ClientActivityListItemID,Completed,DatePosted)
	OUTPUT INSERTED.DevApptID INTO @Results(DevApptID)
	SELECT @EntityID, @ProjectID, @ModuleID, @TimesheetDate, DateAdd(minute, @HoursDone * 60.00, @TimesheetDate), 0, @Comments, @ReferenceNo, @CurrentUserID, @ForUserID, @BillingStatusID, @StatusID, @UniqueGroupID,@ClientActivityListID,@ClientActivityListItemID, @Completed,(CASE WHEN @Status in ('Posted','Authorised') THEN getdate() ELSE NULL END)
	WHERE ((@AllowZero <> 'TRUE' AND @HoursDone > 0) OR (@AllowZero = 'TRUE')) AND @HoursDone <= 24
	
	INSERT INTO Timesheet (DevApptID, TimesheetDate, DeveloperID, EntityID, ProjectID, ModuleID, ProjectStatus, HoursDone, NeedInvoice, CapturedDate, UniqueGroupID,DocID,DatePosted)
	SELECT DA.DevApptID, DA.[Date], DA.ForUserId, DA.EntityID, DA.ProjectID, DA.ModuleID, DA.[Notes], @HoursDone, DA.NeedInvoice, GETDATE(),DA.UniqueGroupID,@DocID,(CASE WHEN @Status in ('Posted','Authorised') THEN getdate() ELSE NULL END)
	FROM DevAppointment  DA
	WHERE DA.DevApptID in (SELECT DevApptID FROM @Results)

	Update @Results
    Set TimesheetID = (Select MAX(TimesheetID) From Timesheet Where DevApptID = (Select DevApptID From @Results))
    Where DevApptID = (Select DevApptID From @Results)

	select * from @Results

	IF ((Select ISNULL(TimesheetID,0) From @Results) = 0)
    BEGIN
    Delete From DevAppointment Where DevApptID IN (Select DevApptID From @Results)
    Delete From Timesheet Where TimesheetID IN (Select TimesheetID From @Results)
    Set @Return = 0
    END
    ELSE
    BEGIN
        Set @Return = 1
    END

	END


	/*************************************************************************************
	Update existing entries (where not authorised and therefore NOT in TSBilling)
	*************************************************************************************/
	IF isnull(@DevApptID,0) <> 0
	BEGIN
	UPDATE DevAppointment SET
	EntityID = @EntityID,
	ProjectID =@ProjectID,
	ModuleID = @ModuleID,
	[Date] = @TimesheetDate,
	[EndDate] =  DateAdd(minute, @HoursDone * 60.00, @TimesheetDate),
	[Notes] = @Comments,
	[GeneralDescription] = @ReferenceNo,
	ForUserId = @ForUserID,
	NeedInvoice = @BillingStatusID,
	DevApptStatus = @StatusID,
	Completed = 0, /*always not completed, because it is not authorised.*/
	ClientActivityListID = @ClientActivityListID,
	ClientActivityListItemID = @ClientActivityListItemID,
	DatePosted = CASE WHEN DA.DatePosted is null AND @Status in ('Posted','Authorised') THEN getdate() ELSE DA.DatePosted END ,
	DateAuthorised  = CASE WHEN DA.DateAuthorised is null AND @Status like 'Authorised' THEN getdate() ELSE DA.DateAuthorised END
	FROM DevAppointment DA
	LEFT JOIN Timesheet T ON DA.DevApptID = T.DevApptID
	LEFT JOIN TimesheetBilling TB ON T.TimesheetID = TB.TimesheetID
	WHERE DA.DevapptID = @DevApptID
	AND TB.TimesheetBillingID is null

	UPDATE Timesheet SET
	TimesheetDate = @TimesheetDate,
	DeveloperID = @ForUserID,
	EntityID = @EntityID,
	ProjectID = @ProjectID,
	ModuleID = @ModuleID,
	ProjectStatus = @Comments,
	HoursDone = @HoursDone,
	NeedInvoice = @BillingStatusID,
	DatePosted = DA.DatePosted,
	DateAuthorised =DA.DateAuthorised
	FROM Timesheet T
	LEFT JOIN TimesheetBilling TB ON T.TimesheetID = TB.TimesheetID
	LEFT JOIN (SELECT Top 1 * FROM DevAppointment WHERE DevApptID = @DevApptID ) DA ON T.DevApptID = DA.DevApptID
	WHERE T.DevapptID = @DevApptID
	AND TB.TimesheetBillingID is null



	/*************************************************************************************
	Temporarily added this to remove duplicates  2019/02/26 -Hal
	*************************************************************************************/
	EXEC [SP_Timesheet_Delete_Dupliacte] @ForuserID
	/*************************************************************************************
	...End of duplicate removal
	*************************************************************************************/



	Set @Return = 1
	END
return @Return
END
GO