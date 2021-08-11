SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_GeoFenceReport]
(@DateFrom datetime,
@DateTo datetime,
@ProjectID int)
AS

------ Geo Fencing Report ------
--CREATED BY: Charl Wessels - van As--
--Date Created: 11/11/2020 23:16/2020--
--Modified By	:	Freddy Schlechter
--Modified Date	:	2021-03-24
--Comment		:	Updated DateTo to get data for the End of the Date To instead of the Start

--Possible Variables--
--DECLARE @DateFrom Date = '2020-10-01 00:00:00.000'
--DECLARE @DateTo Date = '2020-10-31 00:00:00.000'
--DECLARE @ProjectID Int = 4156

SET @DateTo = DATEADD(Day,1,@DateTo)

SELECT 
ts.TimesheetID,
u.Firstname + ' ' + u.Surname AS [StaffMember],
ts.TimesheetDate AS [TimeSheetDate],
ts.CapturedDate AS [DateCaptured],
CAST(
	CASE 
		WHEN REPLACE(REPLACE(REPLACE(REPLACE(ts.Location,'{"lat":',''),'"lng":',''),'{',''),'}','') = ''
		THEN '0'
		ELSE REPLACE(REPLACE(REPLACE(REPLACE(ts.Location,'{"lat":',''),'"lng":',''),'{',''),'}','')
	END AS nvarchar) AS [LocationatTimeofCapture],
CAST(
	CASE
		WHEN REPLACE(SUBSTRING(ts.Location,0,CHARINDEX(',',ts.Location,0)),'{"lat":','') = ''
		THEN '0'
		ELSE REPLACE(SUBSTRING(ts.Location,0,CHARINDEX(',',ts.Location,0)),'{"lat":','')
	END AS nvarchar) AS [TSLat],
CAST(
	CASE
		WHEN REPLACE(REPLACE(REPLACE(SUBSTRING(ts.Location,CHARINDEX(',',ts.Location)+1,LEN(ts.Location)),'"lng":',''),'{',''),'}','') = ''
		THEN '0'
		ELSE REPLACE(REPLACE(REPLACE(SUBSTRING(ts.Location,CHARINDEX(',',ts.Location)+1,LEN(ts.Location)),'"lng":',''),'{',''),'}','')
	END AS nvarchar) AS [TSLong],
p.ProjectName AS [ForProject],
p.GpsLocation AS [ProjectLocation],
SUBSTRING(p.GpsLocation,0,CHARINDEX(',',p.GpsLocation,0)) AS [ProjLat],
SUBSTRING(p.GpsLocation,CHARINDEX(',',p.GpsLocation)+1,LEN(p.GpsLocation)) AS [ProjLong],
	CASE 
		WHEN REPLACE(REPLACE(REPLACE(REPLACE(ISNULL(ts.Location,''),'{"lat":',''),'"lng":',''),'{',''),'}','') = ''
		THEN '0' ELSE CONVERT(DECIMAL(6,2),(((GEOGRAPHY::Point(ISNULL(REPLACE(SUBSTRING(ts.Location,0,CHARINDEX(',',ts.Location,0)),'{"lat":',''),0), REPLACE(REPLACE(ISNULL(REPLACE(SUBSTRING(ts.Location,CHARINDEX(',',ts.Location)+1,LEN(ts.Location)),'"lng":',''),0),'{',''),'}',''), 4326).STDistance(GEOGRAPHY::Point(SUBSTRING(p.GpsLocation,0,CHARINDEX(',',p.GpsLocation,0)), SUBSTRING(p.GpsLocation,CHARINDEX(',',p.GpsLocation)+1,LEN(p.GpsLocation)), 4326)))/1609.344)/8)*5) END AS MILESFROMPROJECT,
	CASE 
		WHEN REPLACE(REPLACE(REPLACE(REPLACE(ISNULL(ts.Location,''),'{"lat":',''),'"lng":',''),'{',''),'}','') = ''
		THEN '0' ELSE CONVERT(DECIMAL(6,2),(((GEOGRAPHY::Point(ISNULL(REPLACE(SUBSTRING(ts.Location,0,CHARINDEX(',',ts.Location,0)),'{"lat":',''),0), REPLACE(REPLACE(ISNULL(REPLACE(SUBSTRING(ts.Location,CHARINDEX(',',ts.Location)+1,LEN(ts.Location)),'"lng":',''),0),'{',''),'}',''), 4326).STDistance(GEOGRAPHY::Point(SUBSTRING(p.GpsLocation,0,CHARINDEX(',',p.GpsLocation,0)), SUBSTRING(p.GpsLocation,CHARINDEX(',',p.GpsLocation)+1,LEN(p.GpsLocation)), 4326)))/1000)/8)*5) END AS KMFROMPROJECT,
m.ModuleName AS [CapturedFor]
FROM timesheet ts
LEFT JOIN Users u
ON ts.DeveloperID = u.UserID
LEFT JOIN Projects p
ON ts.ProjectID = p.ProjectID
LEFT JOIN modules m
ON p.ProjectID = m.ProjectID AND ts.ModuleID = M.ModuleID
WHERE ts.TimesheetDate BETWEEN @DateFrom AND @DateTo
AND p.ProjectID = @ProjectID
GO