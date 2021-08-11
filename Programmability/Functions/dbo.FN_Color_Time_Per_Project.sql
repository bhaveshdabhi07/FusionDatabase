SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[FN_Color_Time_Per_Project]
(
	@TimeStatus bit,
	@ProjectID INT = null
)
RETURNS varchar(max)
AS
BEGIN
-- =============================================
-- Author:		SHIMYON PARMAR
-- Create Date: 2018-11-16
-- =============================================
-- =============================================
-- Modified By:		SHIMYON PARMAR
-- Modified Date: 2019-02-28
-- =============================================
DECLARE @Return varchar(max) = '';
DECLARE @projecthours float;
DECLARE @HoursSpent float;
DECLARE @HoursDone float;
DECLARE @LastWorkedOn DateTime;
DECLARE @TotalDay int;
DECLARE @ExcludeAuthTime bit;
DECLARE @AuthStatus int;
SET @AuthStatus = (select LookupID from Lookup where Value = 'Authorised' and Class = 'DevApptStatus')

IF (@TimeStatus = 1)
	BEGIN
		Set @ExcludeAuthTime = (SELECT TOP 1 (CASE WHEN SettingValue = 'FALSE' THEN 0 ELSE 1 END) FROM SystemSetting where SettingName = 'EXCLUDE_AUTHORIZED_TIME_STATUS_CONFIG')
		IF (@ExcludeAuthTime = 1)
		BEGIN
			Set @HoursDone = (SELECT SUM(ISNULL(HoursDone, 0)) FROM Timesheet T JOIN DevAppointment da on T.DevApptID = da.DevApptID WHERE T.ProjectID = @ProjectID AND da.DevApptStatus != @AuthStatus);
		END
		ELSE
		BEGIN
			Set @HoursDone = (SELECT SUM(ISNULL(HoursDone, 0)) FROM Timesheet T JOIN DevAppointment da on T.DevApptID = da.DevApptID WHERE T.ProjectID = @ProjectID);	
		END
		Set @HoursSpent = (SELECT top 1 ISNULL(T.HoursSpent, 0) As HoursSpent FROM Projects T WHERE T.ProjectID = @ProjectID);

		IF (@HoursDone IS NULL OR @HoursDone = 0)
			BEGIN
				IF (@HoursSpent IS NOT NULL AND @HoursSpent <> 0)
					Set @projecthours = Null					--Set @projecthours = 100
			END
		ELSE
			BEGIN
				IF (@HoursSpent IS NOT NULL AND @HoursSpent <> 0)
					Set @projecthours = (@HoursDone * 100) / @HoursSpent
			END
			
		--@projecthours
		If (@projecthours IS NOT NULL)
			BEGIN
				Set @Return = ISNULL((SELECT top 1 Name + '|' + Color FROM ProjectsHour WHERE ProjectID = @ProjectID and @projecthours between StartValue and EndValue),'')
				IF (@Return = '')
					BEGIN
						Set @Return = ISNULL((SELECT top 1 Name + '|' + Color FROM ProjectsHour WHERE ProjectID IS NULL and @projecthours between StartValue and EndValue),'')
					END
			END
		ELSE
			BEGIN
				Set @Return = ISNULL((SELECT top 1 Name + '|' + Color FROM ProjectsHour WHERE ProjectID = @ProjectID AND StartValue = 0),'')
				IF (@Return = '')
					BEGIN
						Set @Return = ISNULL((SELECT top 1 Name + '|' + Color FROM ProjectsHour WHERE ProjectID IS NULL AND StartValue = 0),'')
					END
			END
		RETURN @Return
	END
ELSE
	BEGIN
		Set @ExcludeAuthTime = (SELECT TOP 1 (CASE WHEN SettingValue = 'FALSE' THEN 0 ELSE 1 END) FROM SystemSetting where SettingName = 'EXCLUDE_AUTHORIZED_TIME_LAPS_CONFIG')
		IF(@ExcludeAuthTime = 1)
		BEGIN
			Set @LastWorkedOn = (SELECT top 1 TimesheetDate FROM Timesheet T JOIN DevAppointment da on T.DevApptID = da.DevApptID WHERE T.ProjectID = @ProjectID AND da.DevApptStatus != @AuthStatus order by TimesheetDate desc);	
		END
		ELSE
		BEGIN
			Set @LastWorkedOn = (SELECT top 1 TimesheetDate FROM Timesheet T WHERE T.ProjectID = @ProjectID order by TimesheetDate desc);
		END
		IF (@LastWorkedOn Is Null)
			Begin
				-- set @LastWorkedOn =  getdate();
				Set @Return = ISNULL((SELECT top 1 Name + '|' + Color FROM ProjectsTimeLaps Order By EndValue),'')
			End
		ELSE
			Begin
				Set @TotalDay = (SELECT DATEDIFF(DAY, @LastWorkedOn, getdate()));
				Set @Return = ISNULL((SELECT top 1 Name + '|' + Color FROM ProjectsTimeLaps WHERE @TotalDay between StartValue and EndValue),'')
			END
	END

	RETURN @Return
END
GO