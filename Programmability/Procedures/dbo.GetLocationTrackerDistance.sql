SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[GetLocationTrackerDistance]
--@UserClockIn as IntArray READONLY
(@UserID int,
@Date Datetime = null)
AS

--DECLARE @UserID int =23
SELECT 
ISNULL(SUM(CAST(ROUND(([MAX]-[MIN])/1000, 2) as float)),0) AS [ODO Reading]
FROM 
		(Select 
			MAX(Odometer) AS MAX,
			MIN(Odometer) AS MIN,
			[User_clockInId]
		From LocationTracker T
		Left Join User_clockIn U
		ON T.User_clockInId = U.ID
		Where 
		--T.IsMoving = 1 
		----and T.ActivityType <> 'still'
		--AND 
		U.UserID = @UserID
		AND U.ClockIn BETWEEN CAST(ISNULL(@Date,GetDate()) as date) AND CAST(DATEADD(day,1,ISNULL(@Date,GetDate()))as date)
		Group By [User_clockInId]) L
GO