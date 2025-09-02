SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_USER_TRAVELLING_CORDS]
(@UserID as nvarchar(max),
@Division nvarchar(max),
@BusinessUnit nvarchar(max),
@StartDate as Datetime,
@EndDate as Datetime,
@Type as int
)
AS

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2019-07-11
Last modified by  :     Bhavesh Dabhi	
Last modified     :     2025-09-02
Comments          :     Resolved the issue of order by

***************************************************************************/
IF(@Type is not null AND @Type = 1)
BEGIN
IF(@StartDate is null AND @EndDate is null)
BEGIN
	select ci.UserID,lt.Latitude,lt.Longitude,ci.CreatedDate from User_clockIn ci
	join LocationTracker lt on ci.ID = lt.User_clockInId
	join Users u on ci.UserID = u.UserID
	join Staff s on u.StaffID = s.StaffID
	where (@UserID is null OR CharIndex(',' + convert(varchar, ci.UserID) +',' ,  ',' + @UserID + ',') > 0) 
	AND CAST(lt.TimeStamp as DATE) = CAST(GETDATE() as DATE)
	AND (@Division IS NULL OR ci.UserID IN (select UserID from UserDivisions where CharIndex(',' + convert(varchar,DivisionID) +',' ,  ',' + @Division + ',') > 0))
	AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
	AND lt.Accuracy < 20
	order by lt.TimeStamp desc
END
ELSE
BEGIN
	select ci.UserID,lt.Latitude,lt.Longitude,ci.CreatedDate from User_clockIn ci
	join LocationTracker lt on ci.ID = lt.User_clockInId
	join Users u on ci.UserID = u.UserID
	join Staff s on u.StaffID = s.StaffID
	where (@UserID is null OR CharIndex(',' + convert(varchar, ci.UserID) +',' ,  ',' + @UserID + ',') > 0) 
	AND (CAST(lt.TimeStamp as DATE) >= CAST(@StartDate as DATE) AND 
	CAST(lt.TimeStamp as DATE) <= CAST(@EndDate as DATE))
	AND (@Division IS NULL OR ci.UserID IN (select UserID from UserDivisions where CharIndex(',' + convert(varchar,DivisionID) +',' ,  ',' + @Division + ',') > 0))
	AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
	AND lt.Accuracy < 20
	order by lt.TimeStamp desc
END
END
ELSE
BEGIN
	select ci.UserID,lt.Latitude,lt.Longitude,lt.TimeStamp as LastTime,u.FirstName +' '+u.Surname as Username from User_clockIn ci
	join LocationTracker lt on ci.ID = lt.User_clockInId
	join Users u on ci.UserID = u.UserID
	join Staff s on u.StaffID = s.StaffID
	where (@UserID is null OR CharIndex(',' + convert(varchar, ci.UserID) +',' ,  ',' + @UserID + ',') > 0) 
	AND (CAST(lt.TimeStamp as DATE) = CAST(getDate() as DATE))
	AND (@Division IS NULL OR ci.UserID IN (select UserID from UserDivisions where CharIndex(',' + convert(varchar,DivisionID) +',' ,  ',' + @Division + ',') > 0))
	AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
	AND lt.Accuracy < 20
	order by lt.TimeStamp desc
END
GO