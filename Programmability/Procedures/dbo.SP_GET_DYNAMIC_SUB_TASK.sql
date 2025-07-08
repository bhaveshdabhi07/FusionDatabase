SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_DYNAMIC_SUB_TASK]
(
@StartDate datetime,
@EndDate datetime
)
------------------------------------------------
--created by    : 
--created date  :
--modified by   : Bhavesh Dabhi
--date modified : 2025/07/08
--comment		: Update SP for SQL 2016
------------------------------------------------
AS
DECLARE @pivotColumns NVARCHAR(MAX);
DECLARE @selectColumns NVARCHAR(MAX);
DECLARE @sumColumns NVARCHAR(MAX);
DECLARE @totalExpression NVARCHAR(MAX);
DECLARE @sql NVARCHAR(MAX);

-- Get pivot column list (just column names)
SET @pivotColumns = STUFF((
    select DISTINCT ', '+ QUOTENAME(CLI.Description)  FROM Timesheet TM
    LEFT JOIN DevAppointment DV ON DV.DevApptID = TM.DevApptID
    LEFT JOIN ClientActivityListItem CLI ON CLI.ClientActivityListItemID = DV.ClientActivityListItemID
    for xml path('')),1,1,'')


SET @selectColumns =  STUFF((
    select DISTINCT ', '+ 'ISNULL(' + QUOTENAME(CLI.Description) + ', 0) AS ' + QUOTENAME(CLI.Description) FROM Timesheet TM
    LEFT JOIN DevAppointment DV ON DV.DevApptID = TM.DevApptID
    LEFT JOIN ClientActivityListItem CLI ON CLI.ClientActivityListItemID = DV.ClientActivityListItemID
    for xml path('')),1,1,'')

SET @totalExpression =  STUFF((
    select DISTINCT ' + '+ 'ISNULL(' + QUOTENAME(CLI.Description) + ', 0)' FROM Timesheet TM
    LEFT JOIN DevAppointment DV ON DV.DevApptID = TM.DevApptID
    LEFT JOIN ClientActivityListItem CLI ON CLI.ClientActivityListItemID = DV.ClientActivityListItemID
    for xml path('')),1,1,'')

SET @sumColumns =  STUFF((
    select DISTINCT ', '+ 'SUM(' + QUOTENAME(CLI.Description) + ') AS ' + QUOTENAME(CLI.Description) FROM Timesheet TM
    LEFT JOIN DevAppointment DV ON DV.DevApptID = TM.DevApptID
    LEFT JOIN ClientActivityListItem CLI ON CLI.ClientActivityListItemID = DV.ClientActivityListItemID
    for xml path('')),1,1,'')

-- Dynamic SQL, Date Filter Applied in Where Clause
SET @sql = '
WITH PivotedData AS (
  SELECT 
      [Emp No],
      Employee,
      ProjectName AS [Project Name],
      ModuleName AS [Module Name],
      GeneralDescription AS [Task],
      Status,
      ' + @selectColumns + ',
      (' + @totalExpression + ') AS [Line Total]
  FROM (
      SELECT 
          TM.HoursDone,
          P.ProjectName,
          M.ModuleName,
          ISNULL(CL.GeneralDescription, '''') AS GeneralDescription,
          ISNULL(CLI.Description, '''') AS Description,
          CONCAT(U.Firstname, '' '', U.Surname) AS Employee,
          S.STAFFNUM AS [Emp No],
          L.Value AS [Status]
      FROM Timesheet TM
      LEFT JOIN DevAppointment DV ON DV.DevApptID = TM.DevApptID
      LEFT JOIN ClientActivityListItem CLI ON CLI.ClientActivityListItemID = DV.ClientActivityListItemID
      LEFT JOIN ClientActivityList CL ON CL.ClientActivityListID = DV.ClientActivityListID
      LEFT JOIN Projects P ON P.ProjectID = TM.ProjectID
      LEFT JOIN Modules M ON M.ModuleID = TM.ModuleID
      LEFT JOIN USERS U ON U.USERID = DV.ForUserID
      LEFT JOIN STAFF S ON S.STAFFID = U.STAFFID
      LEFT JOIN (SELECT * FROM Lookup WHERE Class = ''DevApptStatus'') L ON L.LOOKUPID = DV.DevApptStatus
	  Where DV.[Date] between '''+CONVERT(varchar,@StartDate,120)+''' and '''+CONVERT(varchar,@EndDate,120)+'''
  ) AS SourceTable
  PIVOT (
      SUM(HoursDone)
      FOR Description IN (' + @pivotColumns + ')
  ) AS PivotTable
)
SELECT * FROM PivotedData
UNION ALL
SELECT 
    ''TOTAL'' AS [Emp No],
    '''' AS Employee,
    '''' AS [Project Name],
    '''' AS [Module Name],
    '''' AS [Task],
    '''' AS [Status],
    ' + @sumColumns + ',
    SUM([Line Total]) AS TOTAL
FROM PivotedData;
';

print @sql

-- Run it
EXEC sp_executesql @sql;


GO