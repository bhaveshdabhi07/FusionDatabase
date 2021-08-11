SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[GetLocationTrackerDistance_jobsapp]
@UserClockIn as IntArray READONLY
AS
SELECT 
CAST(ROUND(([MAX]-[MIN])/1000, 2) as float) AS [ODO Reading]
FROM 
		(Select 
			MAX(Odometer) AS MAX,
			MIN(Odometer) AS MIN,
			[User_clockInId]
		From LocationTracker_jobsapp
		Where IsMoving = 1
		Group By [User_clockInId]) L
Where [User_clockInId] IN (select ID from @UserClockIn)
GO