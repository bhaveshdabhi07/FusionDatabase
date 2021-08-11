SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[FN_Color_Time_Per_WorkCode]
(
@ProjectID INT = null,
@ModuleID INT = null
)
RETURNS varchar(max)
AS
BEGIN
-- =============================================
-- Author:	SHIMYON PARMAR
-- Create date: 2018-11-16
-- =============================================
DECLARE @Color varchar(max) = '';
DECLARE @projecthours float;
DECLARE @HoursSpent float;
DECLARE @HoursDone float;
DECLARE @LastWorkedOn DateTime;
DECLARE @TotalDay int;

Set @HoursDone = (SELECT SUM(ISNULL(HoursDone, 0)) FROM Timesheet T WHERE T.ProjectID = @ProjectID);
Set @HoursSpent = (SELECT ISNULL(T.EstHours, 0) As EstHours FROM Modules T WHERE T.ModuleID = @ModuleID);
IF (@HoursDone IS NULL AND @HoursDone = 0)
BEGIN
IF (@HoursSpent IS NOT NULL AND @HoursSpent <> 0)
Set @projecthours = 100
END
ELSE
BEGIN
IF (@HoursSpent IS NOT NULL AND @HoursSpent <> 0)
Set @projecthours = (@HoursDone * 100) / @HoursSpent
END

--@projecthours
If (@projecthours IS NOT NULL)
BEGIN
Set @Color = ISNULL((SELECT top 1 Name + '|' + Color FROM ProjectsHour WHERE ProjectID = @ProjectID and @projecthours between StartValue and EndValue),'')
IF (@Color = '')
BEGIN
Set @Color = ISNULL((SELECT  top 1 Name + '|' + Color FROM ProjectsHour WHERE ProjectID IS NULL and @projecthours between StartValue and EndValue),'')
END
END
ELSE
BEGIN
Set @Color = ISNULL((SELECT  top 1 Name + '|' + Color FROM ProjectsHour WHERE ProjectID = @ProjectID AND StartValue = 0),'')
IF (@Color = '')
BEGIN
Set @Color = ISNULL((SELECT  top 1 Name + '|' + Color FROM ProjectsHour WHERE ProjectID IS NULL AND StartValue = 0),'')
END
END
RETURN @Color
END
GO