SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[FN_Lap_Per_Project]
(
	@TimeStatus bit,
	@ProjectID INT = null
)
RETURNS varchar(max)
AS
BEGIN
-- =============================================
-- Author:		MUBIN SAIYED
-- Create date: 2019-02-20
-- =============================================
DECLARE @LastWorkedOn DateTime;
DECLARE @TotalDay int;
DECLARE @ExcludeAuthTime bit;
DECLARE @AuthStatus int;
SET @AuthStatus = (select LookupID from Lookup where Value = 'Authorised' and Class = 'DevApptStatus')

IF (@TimeStatus = 1)
	BEGIN
		set @TotalDay= null;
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
				set @TotalDay= null;			
			End
		ELSE
			Begin
				Set @TotalDay = (SELECT DATEDIFF(DAY, @LastWorkedOn, getdate()));
			END
	END

	RETURN @TotalDay
END
GO