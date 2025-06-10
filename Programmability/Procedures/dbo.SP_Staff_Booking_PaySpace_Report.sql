SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Staff_Booking_PaySpace_Report]
(
@StartDate datetime = null,
@EndDate datetime = null,
@DivisionID nvarchar(max) = null,
@ClientName varchar(500) = null,
@BookingIDs nvarchar(max) = null,
@TimesheetCreatedStartDate datetime = null,
@TimesheetCreatedEndDate datetime = null
)
AS
--------------------------------------------  
--Created By		:  Hemendra Vanpariya
--Created Date		:  27/05/2025 
--Modified by		:  
--Modified Date		:   
--Comments			:   
--------------------------------------------  
WITH JobRoleDivisions AS (
    SELECT  
        LookupID,
        STUFF((
            SELECT ', ' + CAST(DIV.Value AS VARCHAR(10))
            FROM LookupDivision JRD
            LEFT JOIN Lookup DIV ON JRD.DivisionID = DIV.LookupID
            WHERE JRD.LookupID = LD.LookupID
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS Divisions
    FROM LookupDivision LD
    GROUP BY LookupID
)

SELECT * FROM (
    -- First part: Hours
    SELECT 
        SB.BookingDateID,
        ISNULL(S.StaffNum, '') AS EmployeeNumber,
        ISNULL(SHT.Value, 'None') AS ShiftType,
        'Hours' AS InputType,
        CONVERT(DECIMAL(18,2), ISNULL(SB.TotalHours, SB.Hours)) AS InputValue,
        JRD.Divisions AS Division,
        CAST(SC.StaffCalendarID AS NVARCHAR(10)) + ' (' + E.Company + ')' AS ProjectCode,
        '' AS ActivityCode,
        '' AS ClosingRecoveryAmount,
       '' AS Comments,
        '' AS AddOrOverwrite,
		SC.StaffCalendarID,
		JRD.LookupID as DivisionID,
		SB.Date,
		T.CapturedDate,
		t.TimesheetID,
		CONVERT(DECIMAL(18,2), ISNULL(SB.Payrate, 0)) AS PayRates
		
    FROM StaffBookingDate SB
    INNER JOIN Staff S ON SB.StaffID = S.StaffID
    LEFT JOIN StaffCalendar SC ON SB.StaffCalendarID = SC.StaffCalendarID
    LEFT JOIN Lookup SHT ON SB.ShiftTypeID = SHT.LookupID
    LEFT JOIN Entity E ON SC.EntityID = E.EntityID
    LEFT JOIN JobRoleDivisions JRD ON JRD.LookupID = SC.JobRoleID
	Left JOIN Timesheet T  
	ON T.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), SB.Date, 112) + ' ' + CONVERT(CHAR(8), SB.StartTime, 108)) AND T.DeveloperID = s.StaffID

    UNION ALL

    -- Second part: Rate
    SELECT 
        SB.BookingDateID,
        ISNULL(S.StaffNum, '') AS EmployeeNumber,
        ISNULL(SHT.Value, 'None') AS ShiftType,
        'Rate' AS InputType,
        CONVERT(DECIMAL(18,2), ISNULL(SB.Payrate, 0)) AS InputValue,
        JRD.Divisions AS Division,
        CAST(SC.StaffCalendarID AS NVARCHAR(10)) + ' (' + E.Company + ')' AS ProjectCode,
        '' AS ActivityCode,
        '' AS ClosingRecoveryAmount,
        '' AS Comments,
        '' AS AddOrOverwrite,
		SC.StaffCalendarID,
		JRD.LookupID as DivisionID,
		SB.Date,
		T.CapturedDate,
		t.TimesheetID,
		CONVERT(DECIMAL(18,2), ISNULL(SB.Payrate, 0)) AS PayRates
    FROM StaffBookingDate SB
    INNER JOIN Staff S ON SB.StaffID = S.StaffID
    LEFT JOIN StaffCalendar SC ON SB.StaffCalendarID = SC.StaffCalendarID
    LEFT JOIN Lookup SHT ON SB.ShiftTypeID = SHT.LookupID
    LEFT JOIN Entity E ON SC.EntityID = E.EntityID
    LEFT JOIN JobRoleDivisions JRD ON JRD.LookupID = SC.JobRoleID
     Left JOIN Timesheet T  
	 ON T.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), SB.Date, 112) + ' ' + CONVERT(CHAR(8), SB.StartTime, 108)) AND T.DeveloperID = s.StaffID 
) dt
Where   (@ClientName IS NULL OR ProjectCode LIKE '%'+@ClientName+'%')
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(Date as date) >= CAST(@StartDate as date) AND CAST(Date as date) <= CAST(@EndDate as date)))
AND (@BookingIDs IS NULL OR CharIndex(',' + convert(varchar,StaffCalendarID) +',' ,  ',' + @BookingIDs + ',') > 0)
AND ((@TimesheetCreatedStartDate IS NULL AND @TimesheetCreatedEndDate IS NULL) OR (CAST(CapturedDate as date) >= CAST(@TimesheetCreatedStartDate as date) AND CAST(CapturedDate as date) <= CAST(@TimesheetCreatedEndDate as date)))

ORDER BY 
    ProjectCode,
    BookingDateID,
    CASE InputType
        WHEN 'Hours' THEN 1
        WHEN 'Rate' THEN 2
        ELSE 3
    END;
GO